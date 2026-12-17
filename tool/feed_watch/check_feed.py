#!/usr/bin/env python3
"""Checks assets/feed/feed.json before it is published.

The app's own parser (Feed.parse, run by test/feed_test.dart and
test/jobs_test.dart) is the full check; this adds what only the publisher can
know: the version must go up whenever the content changes, or phones that
already have the live copy will ignore the new one.

Usage:
  python3 tool/feed_watch/check_feed.py assets/feed/feed.json [--live URL]
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path


JOB_TYPES = ("permanent", "contract", "apprentice")

# Feed.parse's host check: a plain, lower-case host name with at least one dot.
HOST = re.compile(r"^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$")


def problems(feed: dict) -> list[str]:
    out = []
    if not isinstance(feed.get("version"), int):
        out.append("version must be a whole number")
    if not isinstance(feed.get("updated"), str):
        out.append("updated must be a date (YYYY-MM-DD)")
    hosts = feed.get("applyHosts", [])
    if not isinstance(hosts, list):
        out.append("applyHosts must be a list of website names")
    else:
        for h in hosts:
            if not isinstance(h, str) or not HOST.match(h):
                out.append(f'applyHosts: "{h}" must be a website name like apps.example.com (small letters, no https:// or /)')
    ids = set()
    all_ids = {n.get("id") for n in feed.get("notices", [])}
    for n in feed.get("notices", []):
        nid = n.get("id", "?")
        if nid in ids:
            out.append(f"{nid}: duplicate id")
        ids.add(nid)
        if not str(n.get("sourceUrl", "")).startswith("https://"):
            out.append(f"{nid}: sourceUrl must be an https link to the official document")
        up = n.get("updates")
        if up is not None and (up == nid or up not in all_ids):
            out.append(f"{nid}: updates must be the id of another notice in the feed")
        job = n.get("job")
        if job is not None:
            if job.get("type") is not None and job["type"] not in JOB_TYPES:
                out.append(f"{nid}: job.type must be one of {', '.join(JOB_TYPES)}")
            for key in ("advtNo", "pay"):
                if job.get(key) is not None and not str(job[key]).strip():
                    out.append(f"{nid}: job.{key} is empty; leave it out instead")
            if not job.get("org"):
                out.append(f"{nid}: job.org is required")
            url = job.get("applyUrl")
            if url is not None and not str(url).startswith("https://"):
                out.append(f"{nid}: job.applyUrl must be https")
            goals = job.get("goals")
            if not isinstance(goals, list) or not goals:
                out.append(f"{nid}: job.goals must list at least one goal id (police, banking, state-psc, ...)")
            if not (n.get("dates") or {}).get("lastDate"):
                out.append(f"{nid}: a job needs dates.lastDate")
    return out


def version_problem(local: dict, live: dict | None) -> str | None:
    if live is None:
        return None
    same = json.dumps(local, sort_keys=True) == json.dumps(live, sort_keys=True)
    if not same and local.get("version", 0) <= live.get("version", 0):
        return (f"content changed but version is {local.get('version')} (live: {live.get('version')}); "
                "raise version so phones take the new copy")
    return None


def fetch_live(url: str) -> dict | None:
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "ExamKit-FeedCheck/1.0", "Cache-Control": "no-cache"})
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.loads(r.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return None  # first publish
        raise


def main(argv=None) -> int:
    a = argparse.ArgumentParser()
    a.add_argument("feed", type=Path)
    a.add_argument("--live")
    args = a.parse_args(argv)
    local = json.loads(args.feed.read_text(encoding="utf-8"))
    errs = problems(local)
    if args.live:
        v = version_problem(local, fetch_live(args.live))
        if v:
            errs.append(v)
    for e in errs:
        print("✗", e, file=sys.stderr)
    if not errs:
        print(f"feed ok: version {local['version']}, {len(local.get('notices', []))} notices")
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
