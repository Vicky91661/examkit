#!/usr/bin/env python3
"""Watches official recruitment pages for new notices.

It only *finds* new documents. A person reads each one and adds it to
assets/feed/feed.json; nothing is published automatically, so every value in
the feed still comes from an official document someone opened.

A source is read one of two ways:
  - "links" (default): the <a href> links on an HTML page; by default only
    PDF links are kept (see "include" / "exclude").
  - "json": the data address a script-built page loads its list from (SSC,
    RRB). "json" says where the list is and how to build each item's title
    and link, e.g. {"items": "data", "title": "{headline}",
    "link": "https://ssc.gov.in/api/attachment/{attachments.0.path}"}.
    When each item holds a ready-made <a href> instead, {"items": "",
    "html": "title"} reads the links out of that field (UPESSC).

"session": a page on the same host to open first, for sites whose notice
page only opens once a session cookie is set (ASRB).

Usage:
  python3 tool/feed_watch/watch.py [--sources FILE] [--state FILE]
                                   [--health FILE] [--out DIR] [--only ID]
  python3 tool/feed_watch/watch.py --try '{"id": ..., "url": ...}'

Writes <out>/new.json and <out>/new.md (no file when nothing is new), updates
the state file (links already seen) and the health file (when each source
last worked). The first time a source is seen, its current links are recorded
as a baseline and not reported. --try reads one source definition and prints
what it finds without saving anything.
"""

from __future__ import annotations

import argparse
import concurrent.futures
import datetime as dt
import hashlib
import http.cookiejar
import json
import re
import ssl
import sys
import urllib.error
import urllib.parse
import urllib.request
import zlib
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
UA = "Mozilla/5.0 (compatible; ExamKit-FeedWatch/1.1)"

# Links are only kept on government hosts (and the source's own host), so
# adverts and mirror sites on a page are never reported.
OFFICIAL_SUFFIXES = (".gov.in", ".nic.in")

# Never useful to a student, whatever the source.
ALWAYS_EXCLUDE = re.compile(r"\b(e-?tenders?|tenders?|rti|annual[ _-]?report|budget|citizen[ _-]?charter)\b", re.I)

# A page redesign can make every link look new; keep the report readable.
MAX_PER_SOURCE = 25

# Headers a source may set (some data addresses only answer their own site).
ALLOWED_HEADERS = {"origin", "referer", "accept", "accept-language", "x-requested-with"}


class _Links(HTMLParser):
    # A link's surrounding text starts afresh at each of these.
    _BLOCKS = {"td", "th", "li", "p", "div", "tr", "dd", "dt", "h1", "h2", "h3", "h4", "h5", "h6"}

    def __init__(self, text_before: bool = False) -> None:
        super().__init__(convert_charrefs=True)
        self._text_before = text_before
        self.links: list[tuple[str, str]] = []
        self._href: str | None = None
        self._label = ""
        self._text: list[str] = []
        self._before: list[str] = []

    def handle_starttag(self, tag, attrs):
        if tag == "a":
            a = dict(attrs)
            self._href = a.get("href")
            self._label = a.get("aria-label") or a.get("title") or ""
            self._text = []
        elif tag in self._BLOCKS:
            self._before = []

    def handle_data(self, data):
        if self._href is not None:
            self._text.append(data)
        else:
            self._before.append(data)

    def handle_endtag(self, tag):
        if tag == "a" and self._href is not None:
            text = " ".join(" ".join(self._text).split())
            # Icon-only links ("download" images) are named by aria-label/title.
            text = text or " ".join(self._label.split())
            # Sources marked "linkText": "before" (Allahabad HC's recruitment
            # list) put the description in the same table cell, then a bare
            # "PDF" link: the description names it. Other sites put dates or
            # file sizes there, so this is only on where it was checked.
            before = " ".join(" ".join(self._before).split()).strip(" -:|")
            if self._text_before and (not text or _VAGUE.match(text)) and len(before) > 3:
                text = before[-200:]
            self.links.append((self._href, text))
            self._href = None


def _clean_url(url: str) -> str:
    # Spaces in file names are common on these sites.
    return urllib.parse.quote(url, safe=":/?&=%#+,;~@!$'()*")


def links_in(html: str, base: str, text_before: bool = False) -> list[tuple[str, str]]:
    """(absolute url, link text) for every <a href> in the page."""
    p = _Links(text_before)
    p.feed(html)
    out = []
    for href, text in p.links:
        href = (href or "").strip()
        if not href or href.startswith(("#", "javascript:", "mailto:", "tel:")):
            continue
        out.append((_clean_url(urllib.parse.urljoin(base, href)), text))
    return out


def _path(obj, dotted: str):
    """obj["a"]["b"][0] for "a.b.0"; None when any step is missing."""
    for part in dotted.split(".") if dotted else []:
        if isinstance(obj, list) and part.isdigit() and int(part) < len(obj):
            obj = obj[int(part)]
        elif isinstance(obj, dict) and part in obj:
            obj = obj[part]
        else:
            return None
    return obj


_FIELD = re.compile(r"\{([\w.]+)\}")


def _fill(template: str, item) -> str | None:
    """The template with each {field.path} replaced; None if a field is empty."""
    missing = False

    def sub(m):
        nonlocal missing
        v = _path(item, m.group(1))
        if v is None or v == "" or isinstance(v, (dict, list)):
            missing = True
            return ""
        return str(v).replace("\\", "/").strip()

    out = _FIELD.sub(sub, template)
    return None if missing else out


def json_links(source: dict, body: str) -> list[tuple[str, str]]:
    """(url, title) for each item of a JSON source."""
    spec = source["json"]
    data = json.loads(body)
    if isinstance(data, str):
        # Some ASP.NET pages (UPESSC) send their JSON again inside a string.
        data = json.loads(data)
    items = _path(data, spec.get("items", ""))
    if not isinstance(items, list):
        raise ValueError(f"no list at '{spec.get('items', '')}' in the response")
    out = []
    for item in items:
        if spec.get("html"):
            # The field holds a ready-made <a href> (UPESSC's advert list).
            frag = _path(item, spec["html"])
            if isinstance(frag, str):
                out.extend(links_in(frag, source["url"]))
            continue
        link = _fill(spec["link"], item)
        if not link:
            continue
        title = _fill(spec.get("title", ""), item) or ""
        out.append((_clean_url(urllib.parse.urljoin(source["url"], link)), " ".join(title.split())))
    return out


# Link texts that say nothing about the document.
_VAGUE = re.compile(r"^\W*(english|hindi|हिंदी|हिन्दी|click here|here|download|view|pdf|new|details?|notice|link|open)\b[\W\d]*(kb|mb)?\W*$", re.I)


def describe(url: str, text: str) -> str:
    """The link text, with the file name added when the text alone says
    nothing (SBI's adverts are linked as just "English" / "Hindi")."""
    if text and len(text) > 3 and not _VAGUE.match(text):
        return text
    path = urllib.parse.unquote_plus(urllib.parse.urlsplit(url).path)
    m = re.search(r"([^/]+)\.pdf(?:/|$)", path, re.I)
    name = m.group(1) if m else path.rstrip("/").rsplit("/", 1)[-1]
    name = " ".join(re.sub(r"[_+]+", " ", name).split())
    if not name:
        return text
    return f"{name} ({text})" if text else name


def is_official(url: str, source_url: str) -> bool:
    host = (urllib.parse.urlsplit(url).hostname or "").lower()
    own = (urllib.parse.urlsplit(source_url).hostname or "").lower()
    bare_own = own[4:] if own.startswith("www.") else own
    return host.endswith(OFFICIAL_SUFFIXES) or host == own or host.endswith("." + bare_own) or host == bare_own


def notice_links(source: dict, body: str) -> list[dict]:
    """The links in a source's page (or data) that look like notices, de-duplicated."""
    if source.get("kind") == "json":
        candidates = json_links(source, body)
        default_include = "."
    else:
        candidates = links_in(body, source["url"], source.get("linkText") == "before")
        # Also ".pdf/<id>?t=…", as some portals (SBI) serve their documents.
        default_include = r"\.pdf($|[?/#])"
    include = re.compile(source.get("include") or default_include, re.I)
    exclude = re.compile(source["exclude"], re.I) if source.get("exclude") else None
    seen: set[str] = set()
    out = []
    for url, text in candidates:
        if url in seen or not is_official(url, source["url"]):
            continue
        if not include.search(url) and not include.search(text):
            continue
        if ALWAYS_EXCLUDE.search(text) or (exclude and (exclude.search(url) or exclude.search(text))):
            continue
        seen.add(url)
        out.append({"url": url, "text": describe(url, text)[:200]})
    return out


def _context(insecure: bool = False, tls12: bool = False) -> ssl.SSLContext:
    # Some state servers still need legacy TLS renegotiation.
    ctx = ssl.create_default_context()
    ctx.options |= getattr(ssl, "OP_LEGACY_SERVER_CONNECT", 0x4)
    if tls12:
        # A few state servers (MPPSC, PSSSB) reset the connection when offered
        # TLS 1.3 but answer a TLS 1.2 handshake.
        ctx.maximum_version = ssl.TLSVersion.TLSv1_2
    if insecure:
        # Only for sources marked "insecureTls" (incomplete certificate chains
        # or old ciphers on a few state sites). Their links are flagged in the
        # report, and the document itself is still opened by a person.
        ctx.check_hostname = False
        ctx.verify_mode = ssl.CERT_NONE
        try:
            ctx.set_ciphers("DEFAULT@SECLEVEL=1")
        except ssl.SSLError:
            pass
    return ctx


def fetch(url: str, source: dict | None = None, timeout: int = 30) -> str:
    source = source or {}
    headers = {"User-Agent": UA, "Accept": "application/json,*/*" if source.get("kind") == "json" else "text/html,*/*"}
    for k, v in (source.get("headers") or {}).items():
        if k.lower() in ALLOWED_HEADERS:
            headers[k] = str(v)
    headers["Accept-Encoding"] = "gzip, deflate"
    insecure = bool(source.get("insecureTls"))
    # Cookies live only for this one fetch.
    jar = http.cookiejar.CookieJar()

    def open_(u: str, tls12: bool = False):
        opener = urllib.request.build_opener(
            urllib.request.HTTPCookieProcessor(jar),
            urllib.request.HTTPSHandler(context=_context(insecure, tls12)))
        return opener.open(urllib.request.Request(u, headers=headers), timeout=timeout)

    def get(u: str):
        try:
            return open_(u)
        except urllib.error.URLError as e:
            if not _tls13_refused(e):
                raise
            return open_(u, tls12=True)

    session = source.get("session")
    if session:
        # Some pages (ASRB) only open after their home page has set a session
        # cookie; without it they redirect to an error page.
        session_url(session, url)
        with get(session) as r:
            r.read(MAX_BYTES)
    r = get(url)
    with r:
        raw = r.read(MAX_BYTES)
        charset = r.headers.get_content_charset() or "utf-8"
        encoding = (r.headers.get("Content-Encoding") or "").lower()
    return decompress(raw, encoding).decode(charset, errors="replace")


def session_url(session: str, url: str) -> str:
    """A "session" page must be on the same host as the page it opens."""
    if urllib.parse.urlsplit(session).hostname != urllib.parse.urlsplit(url).hostname:
        raise ValueError(f"session page {session} is not on the same host as {url}")
    return session


def _tls13_refused(e: urllib.error.URLError) -> bool:
    """The server dropped the TLS 1.3 handshake (reset, or a handshake error
    other than a bad certificate): worth one more try capped at TLS 1.2."""
    reason = e.reason
    if isinstance(reason, ConnectionResetError):
        return True
    return isinstance(reason, ssl.SSLError) and not isinstance(reason, ssl.SSLCertVerificationError)


MAX_BYTES = 5_000_000


def decompress(raw: bytes, encoding: str = "") -> bytes:
    """The body as sent before compression. Some servers (SBI) gzip the page
    even when the reader didn't ask, so gzip is also recognised by its first
    bytes. Limited to 4x MAX_BYTES so a hostile page can't fill memory."""
    if raw[:2] == b"\x1f\x8b" or "gzip" in encoding:
        wbits = 16 + zlib.MAX_WBITS
    elif "deflate" in encoding:
        wbits = zlib.MAX_WBITS if raw[:1] == b"\x78" else -zlib.MAX_WBITS
    else:
        return raw
    try:
        d = zlib.decompressobj(wbits)
        return d.decompress(raw, 4 * MAX_BYTES)
    except zlib.error as e:
        raise ValueError(f"could not unpack the page ({e})") from e


def known_feed_urls(feed_path: Path) -> set[str]:
    if not feed_path.exists():
        return set()
    feed = json.loads(feed_path.read_text(encoding="utf-8"))
    return {n["sourceUrl"] for n in feed.get("notices", [])}


def check(source: dict, get=fetch) -> tuple[list[dict] | None, str | None]:
    """(links, None) or (None, error) for one source."""
    try:
        found = notice_links(source, get(source["url"], source))
    except (urllib.error.URLError, TimeoutError, OSError, ValueError) as e:
        return None, (str(e) or type(e).__name__)[:200]
    if not found:
        return None, "no notice links found (page layout changed, or it loads by script)"
    return found, None


FP_KEY = "_source"


def fingerprint(source: dict) -> str:
    """Changes when what the watcher reads for [source] changes."""
    keys = ("url", "kind", "include", "exclude", "json")
    raw = json.dumps({k: source.get(k) for k in keys}, sort_keys=True)
    return hashlib.sha1(raw.encode("utf-8")).hexdigest()[:12]


def run(sources: list[dict], state: dict, known: set[str], today: str, get=fetch,
        health: dict | None = None, workers: int = 8):
    """Returns (new items, errors, updated state, updated health). Pure apart from [get]."""
    new, errors = [], []
    state = {k: dict(v) for k, v in state.items()}
    health = {k: dict(v) for k, v in (health or {}).items()}
    active = [s for s in sources if s.get("active", True)]
    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, workers)) as pool:
        results = list(pool.map(lambda s: check(s, get), active))
    for s, (found, error) in zip(active, results):
        h = health.setdefault(s["id"], {})
        h["lastChecked"] = today
        if error:
            errors.append({"source": s["id"], "name": s["name"], "url": s["url"], "error": error})
            h["lastError"] = error
            h["failStreak"] = h.get("failStreak", 0) + 1
            continue  # don't start a baseline from a failed or empty page
        h.update(lastOk=today, links=len(found), failStreak=0)
        h.pop("lastError", None)
        # A new source, or one whose page or patterns changed, starts a fresh
        # baseline instead of reporting everything on the page as new.
        fp = fingerprint(s)
        prev = state.get(s["id"])
        baseline = prev is None or prev.get(FP_KEY, fp) != fp
        seen = state.setdefault(s["id"], {})
        seen[FP_KEY] = fp
        fresh = 0
        for item in found:
            if item["url"] in seen:
                continue
            seen[item["url"]] = today
            if not baseline and item["url"] not in known:
                fresh += 1
                new.append({"source": s["id"], "name": s["name"], "page": s["url"],
                            "examIds": s.get("examIds", []),
                            **({"unverified": True} if s.get("insecureTls") else {}), **item})
        if fresh:
            h["lastNew"] = today
    # Sources removed from the list drop out of the health file.
    ids = {s["id"] for s in sources}
    health = {k: v for k, v in health.items() if k in ids}
    return new, errors, state, health


def report(new: list[dict], errors: list[dict], today: str) -> str:
    lines = [f"# New official notices, {today}", ""]
    if new:
        lines += ["Open each document. If it starts or changes an application, add it to "
                  "`assets/feed/feed.json` (values only from the document), raise `version`, and push.", ""]
        by = {}
        for n in new:
            by.setdefault(n["name"], []).append(n)
        for name, items in by.items():
            lines.append(f"## {name}")
            if items[0].get("unverified"):
                lines.append("_This site's certificate could not be verified; check the link opens on the official site._")
            if len(items) > MAX_PER_SOURCE:
                lines.append(f"{len(items)} new links; the first {MAX_PER_SOURCE} are listed. Check the page: {items[0]['page']}")
            for n in items[:MAX_PER_SOURCE]:
                exams = f" (exams: {', '.join(n['examIds'])})" if n["examIds"] else ""
                text = (n["text"] or n["url"]).replace("[", "(").replace("]", ")")
                lines.append(f"- [ ] [{text}]({n['url']}){exams}")
            lines.append("")
    if errors:
        lines += ["## Pages that could not be checked", ""]
        lines += [f"- {e['name']} ({e['url']}): {e['error']}" for e in errors]
        lines.append("")
    return "\n".join(lines)


def _write_json(path: Path, data) -> None:
    path.write_text(json.dumps(data, indent=1, ensure_ascii=False, sort_keys=True) + "\n", encoding="utf-8")


def try_source(source: dict, get=fetch) -> int:
    for key in ("id", "name", "url"):
        if not source.get(key):
            print(f"missing \"{key}\"", file=sys.stderr)
            return 2
    found, error = check(source, get)
    if error:
        print(f"✗ {source['name']}: {error}")
        return 1
    print(f"✓ {source['name']}: {len(found)} notice links")
    for f in found[:40]:
        print(f"  - {f['text'] or '(no text)'}\n    {f['url']}")
    if len(found) > 40:
        print(f"  … and {len(found) - 40} more")
    return 0


def main(argv=None) -> int:
    a = argparse.ArgumentParser()
    a.add_argument("--sources", default=HERE / "sources.json", type=Path)
    a.add_argument("--state", default=HERE / "seen.json", type=Path)
    a.add_argument("--health", default=HERE / "health.json", type=Path)
    a.add_argument("--feed", default=ROOT / "assets/feed/feed.json", type=Path)
    a.add_argument("--out", default=HERE / "out", type=Path)
    a.add_argument("--only", help="check only this source id")
    a.add_argument("--try", dest="try_", metavar="JSON", help="read one source definition and print what it finds")
    args = a.parse_args(argv)

    if args.try_:
        return try_source(json.loads(args.try_))

    sources = json.loads(args.sources.read_text(encoding="utf-8"))["sources"]
    if args.only:
        sources = [s for s in sources if s["id"] == args.only]
    state = json.loads(args.state.read_text(encoding="utf-8")) if args.state.exists() else {}
    health = json.loads(args.health.read_text(encoding="utf-8")) if args.health.exists() else {}
    today = dt.date.today().isoformat()
    new, errors, state, new_health = run(sources, state, known_feed_urls(args.feed), today, health=health)
    if args.only:  # keep the other sources' health
        new_health = {**health, **new_health}

    _write_json(args.state, state)
    _write_json(args.health, new_health)
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "new.json").write_text(json.dumps({"new": new, "errors": errors}, indent=1, ensure_ascii=False) + "\n",
                                       encoding="utf-8")
    md = args.out / "new.md"
    if new:
        md.write_text(report(new, errors, today), encoding="utf-8")
    elif md.exists():
        md.unlink()
    active = sum(1 for s in sources if s.get("active", True))
    print(f"{active} pages checked, {len(new)} new notices, {len(errors)} problems")
    for e in errors:
        print(f"  ! {e['name']}: {e['error']}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
