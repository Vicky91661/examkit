"""Tests for the notice watcher and the publish check (no network).

Run: python3 -I -m unittest discover -s tool/feed_watch -p 'test_*.py'
"""

import sys
import unittest
import urllib.error
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_feed  # noqa: E402
import watch  # noqa: E402

PAGE = """
<html><body>
<a href="/FilesUploaded/Notice/Advt 25.pdf">SI recruitment 2026 notice</a>
<a href="https://cdnbbsr.s3waas.gov.in/x/uploads/2026/12/1.pdf">Constable advt</a>
<a href="https://mirror-jobs.example.com/copy.pdf">Copied notice</a>
<a href="/about">About us</a>
<a href="javascript:void(0)">Menu</a>
<a href="/FilesUploaded/Notice/Advt 25.pdf">Same notice again</a>
<a href="/uploads/external_links/policeRank.pdf">Police ranks</a>
</body></html>
"""

SRC = {"id": "board", "name": "Board", "url": "https://www.board.gov.in/", "examIds": ["exam-a"]}


class NoticeLinks(unittest.TestCase):
    def test_pdf_links_on_official_hosts_only(self):
        found = watch.notice_links(SRC, PAGE)
        urls = [f["url"] for f in found]
        self.assertIn("https://www.board.gov.in/FilesUploaded/Notice/Advt%2025.pdf", urls)
        self.assertIn("https://cdnbbsr.s3waas.gov.in/x/uploads/2026/12/1.pdf", urls)
        self.assertFalse(any("example.com" in u for u in urls), "mirror sites are never reported")
        self.assertFalse(any(u.endswith("/about") for u in urls))
        self.assertEqual(len(urls), len(set(urls)), "duplicates removed")
        self.assertEqual(found[0]["text"], "SI recruitment 2026 notice")

    def test_include_and_exclude(self):
        urls = [f["url"] for f in watch.notice_links({**SRC, "exclude": "external_links"}, PAGE)]
        self.assertFalse(any("external_links" in u for u in urls))
        custom = watch.notice_links({**SRC, "include": "/about$"}, PAGE)
        self.assertEqual([f["url"] for f in custom], ["https://www.board.gov.in/about"])

    def test_official_hosts(self):
        self.assertTrue(watch.is_official("https://cdn.s3waas.gov.in/a.pdf", "https://x.in/"))
        self.assertTrue(watch.is_official("https://ojas.gujarat.gov.in/a.pdf", "https://ojas.gujarat.gov.in/"))
        self.assertTrue(watch.is_official("https://files.slprbassam.in/a.pdf", "https://www.slprbassam.in/"))
        self.assertFalse(watch.is_official("https://gov.in.example.com/a.pdf", "https://x.gov.in/"))


class Run(unittest.TestCase):
    def test_first_run_is_a_baseline_then_only_new_links(self):
        pages = {SRC["url"]: PAGE}
        new, errors, state = watch.run([SRC], {}, set(), "2026-12-10", get=lambda u: pages[u])
        self.assertEqual(new, [])
        self.assertEqual(errors, [])
        self.assertEqual(len(state["board"]), 3)

        pages[SRC["url"]] = PAGE + '<a href="/FilesUploaded/Notice/Advt 26.pdf">Advt 26</a>' \
            '<a href="https://www.board.gov.in/in-feed.pdf">Already in feed</a>'
        new, errors, state = watch.run([SRC], state, {"https://www.board.gov.in/in-feed.pdf"}, "2026-12-11",
                                       get=lambda u: pages[u])
        self.assertEqual([n["text"] for n in new], ["Advt 26"])
        self.assertEqual(new[0]["examIds"], ["exam-a"])
        self.assertEqual(state["board"]["https://www.board.gov.in/FilesUploaded/Notice/Advt%2026.pdf"], "2026-12-11")

        # Seen once, never reported again.
        new, _, _ = watch.run([SRC], state, set(), "2026-12-12", get=lambda u: pages[u])
        self.assertEqual(new, [])

    def test_unreachable_and_empty_pages_are_reported_not_fatal(self):
        other = {**SRC, "id": "other", "name": "Other", "url": "https://other.gov.in/"}

        def get(u):
            if u == SRC["url"]:
                raise urllib.error.URLError("timed out")
            return "<html>loading…</html>"

        new, errors, state = watch.run([SRC, other], {}, set(), "2026-12-10", get=get)
        self.assertEqual(new, [])
        self.assertEqual([e["source"] for e in errors], ["board", "other"])
        self.assertNotIn("board", state, "a failed page doesn't start its baseline")
        self.assertNotIn("other", state, "nor does an empty one")

    def test_report_caps_each_source(self):
        items = [{"source": "b", "name": "Board", "page": "https://b.gov.in/", "examIds": [],
                  "url": f"https://b.gov.in/{i}.pdf", "text": f"N{i}"} for i in range(40)]
        md = watch.report(items, [], "2026-12-10")
        self.assertIn("40 new links; the first 25 are listed", md)
        self.assertEqual(md.count("- [ ] "), 25)


class CheckFeed(unittest.TestCase):
    FEED = {"version": 3, "updated": "2026-12-10", "notices": [
        {"id": "a", "sourceUrl": "https://x.gov.in/a.pdf", "dates": {"lastDate": "2027-01-04"},
         "job": {"org": "Board", "applyUrl": "https://x.gov.in/apply", "goals": ["police"]}},
    ]}

    def test_valid_feed(self):
        self.assertEqual(check_feed.problems(self.FEED), [])

    def test_problems_found(self):
        bad = {"version": "3", "notices": [
            {"id": "a", "sourceUrl": "http://x.gov.in/a.pdf", "job": {"applyUrl": "http://x"}},
            {"id": "a", "sourceUrl": "https://x.gov.in/b.pdf"},
        ]}
        p = " | ".join(check_feed.problems(bad))
        for want in ["version", "updated", "sourceUrl", "job.org", "applyUrl", "lastDate", "job.goals", "duplicate"]:
            self.assertIn(want, p)

    def test_version_must_rise_when_content_changes(self):
        live = dict(self.FEED)
        self.assertIsNone(check_feed.version_problem(self.FEED, None), "first publish")
        self.assertIsNone(check_feed.version_problem(self.FEED, live), "unchanged")
        changed = {**self.FEED, "updated": "2026-12-11"}
        self.assertIsNotNone(check_feed.version_problem(changed, live))
        self.assertIsNone(check_feed.version_problem({**changed, "version": 4}, live))


if __name__ == "__main__":
    unittest.main()
