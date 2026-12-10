#!/usr/bin/env python3
"""Watches official recruitment pages for new notices (PDF links).

It only *finds* new documents. A person reads each one and adds it to
assets/feed/feed.json; nothing is published automatically, so every value in
the feed still comes from an official document someone opened.

Usage:
  python3 tool/feed_watch/watch.py [--sources FILE] [--state FILE] [--out DIR]

Writes <out>/new.json and <out>/new.md (empty list / no file when nothing is
new) and updates the state file. The first time a source is seen, its current
links are recorded as a baseline and not reported.
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import ssl
import sys
import urllib.error
import urllib.parse
import urllib.request
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
UA = "Mozilla/5.0 (compatible; ExamKit-FeedWatch/1.0)"

# Links are only kept on government hosts (and the source's own host), so
# adverts and mirror sites on a page are never reported.
OFFICIAL_SUFFIXES = (".gov.in", ".nic.in")

# A page redesign can make every link look new; keep the report readable.
MAX_PER_SOURCE = 25


class _Links(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.links: list[tuple[str, str]] = []
        self._href: str | None = None
        self._text: list[str] = []

    def handle_starttag(self, tag, attrs):
        if tag == "a":
            self._href = dict(attrs).get("href")
            self._text = []

    def handle_data(self, data):
        if self._href is not None:
            self._text.append(data)

    def handle_endtag(self, tag):
        if tag == "a" and self._href is not None:
            self.links.append((self._href, " ".join(" ".join(self._text).split())))
            self._href = None


def links_in(html: str, base: str) -> list[tuple[str, str]]:
    """(absolute url, link text) for every <a href> in the page."""
    p = _Links()
    p.feed(html)
    out = []
    for href, text in p.links:
        href = (href or "").strip()
        if not href or href.startswith(("#", "javascript:", "mailto:", "tel:")):
            continue
        url = urllib.parse.urljoin(base, href)
        # Spaces in file names are common on these sites.
        url = urllib.parse.quote(url, safe=":/?&=%#+,;~@!$'()*")
        out.append((url, text))
    return out


def is_official(url: str, source_url: str) -> bool:
    host = (urllib.parse.urlsplit(url).hostname or "").lower()
    own = (urllib.parse.urlsplit(source_url).hostname or "").lower()
    bare_own = own[4:] if own.startswith("www.") else own
    return host.endswith(OFFICIAL_SUFFIXES) or host == own or host.endswith("." + bare_own) or host == bare_own


def notice_links(source: dict, html: str) -> list[dict]:
    """The links on a source page that look like notices, de-duplicated."""
    include = re.compile(source.get("include", r"\.pdf($|\?)"), re.I)
    exclude = re.compile(source["exclude"], re.I) if source.get("exclude") else None
    seen: set[str] = set()
    out = []
    for url, text in links_in(html, source["url"]):
        if url in seen or not is_official(url, source["url"]):
            continue
        if not include.search(url) and not include.search(text):
            continue
        if exclude and (exclude.search(url) or exclude.search(text)):
            continue
        seen.add(url)
        out.append({"url": url, "text": text[:200]})
    return out


def _context() -> ssl.SSLContext:
    # Some state servers still need legacy TLS renegotiation. Certificates
    # are always verified: a page that fails that is reported, not read.
    ctx = ssl.create_default_context()
    ctx.options |= getattr(ssl, "OP_LEGACY_SERVER_CONNECT", 0x4)
    return ctx


def fetch(url: str, timeout: int = 30) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "text/html,*/*"})
    with urllib.request.urlopen(req, timeout=timeout, context=_context()) as r:
        raw = r.read(5_000_000)
        charset = r.headers.get_content_charset() or "utf-8"
    return raw.decode(charset, errors="replace")


def known_feed_urls(feed_path: Path) -> set[str]:
    if not feed_path.exists():
        return set()
    feed = json.loads(feed_path.read_text(encoding="utf-8"))
    return {n["sourceUrl"] for n in feed.get("notices", [])}


def run(sources: list[dict], state: dict, known: set[str], today: str, get=fetch):
    """Returns (new items, errors, updated state). Pure apart from [get]."""
    new, errors = [], []
    state = {k: dict(v) for k, v in state.items()}
    for s in sources:
        try:
            found = notice_links(s, get(s["url"]))
        except (urllib.error.URLError, TimeoutError, OSError, ValueError) as e:
            errors.append({"source": s["id"], "name": s["name"], "url": s["url"], "error": str(e)[:200]})
            continue
        if not found:
            errors.append({"source": s["id"], "name": s["name"], "url": s["url"],
                           "error": "no notice links found (page layout changed, or it loads by script)"})
            continue  # don't start a baseline from an empty page
        baseline = s["id"] not in state
        seen = state.setdefault(s["id"], {})
        for item in found:
            if item["url"] in seen:
                continue
            seen[item["url"]] = today
            if not baseline and item["url"] not in known:
                new.append({"source": s["id"], "name": s["name"], "page": s["url"],
                            "examIds": s.get("examIds", []), **item})
    return new, errors, state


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
            if len(items) > MAX_PER_SOURCE:
                lines.append(f"{len(items)} new links; the first {MAX_PER_SOURCE} are listed. Check the page: {items[0]['page']}")
            for n in items[:MAX_PER_SOURCE]:
                exams = f" (exams: {', '.join(n['examIds'])})" if n["examIds"] else ""
                lines.append(f"- [ ] [{n['text'] or n['url']}]({n['url']}){exams}")
            lines.append("")
    if errors:
        lines += ["## Pages that could not be checked", ""]
        lines += [f"- {e['name']} ({e['url']}): {e['error']}" for e in errors]
        lines.append("")
    return "\n".join(lines)


def main(argv=None) -> int:
    a = argparse.ArgumentParser()
    a.add_argument("--sources", default=HERE / "sources.json", type=Path)
    a.add_argument("--state", default=HERE / "seen.json", type=Path)
    a.add_argument("--feed", default=ROOT / "assets/feed/feed.json", type=Path)
    a.add_argument("--out", default=HERE / "out", type=Path)
    args = a.parse_args(argv)

    sources = json.loads(args.sources.read_text(encoding="utf-8"))["sources"]
    state = json.loads(args.state.read_text(encoding="utf-8")) if args.state.exists() else {}
    today = dt.date.today().isoformat()
    new, errors, state = run(sources, state, known_feed_urls(args.feed), today)

    args.state.write_text(json.dumps(state, indent=1, ensure_ascii=False, sort_keys=True) + "\n", encoding="utf-8")
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "new.json").write_text(json.dumps({"new": new, "errors": errors}, indent=1, ensure_ascii=False) + "\n",
                                       encoding="utf-8")
    md = args.out / "new.md"
    if new:
        md.write_text(report(new, errors, today), encoding="utf-8")
    elif md.exists():
        md.unlink()
    print(f"{len(sources)} pages checked, {len(new)} new notices, {len(errors)} problems")
    for e in errors:
        print(f"  ! {e['name']}: {e['error']}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
