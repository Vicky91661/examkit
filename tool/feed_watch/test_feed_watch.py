"""Tests for the notice watcher and the publish check (no network).

Run: python3 -I -m unittest discover -s tool/feed_watch -p 'test_*.py'
"""

import json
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

    def test_icon_links_use_their_label_and_tenders_are_skipped(self):
        page = '<a href="/a.pdf" aria-label="Advt 7 of 2027"><img src="pdf.png"></a>' \
               '<a href="/t.pdf">E-Tender for canteen</a>'
        self.assertEqual(watch.notice_links(SRC, page), [{"url": "https://www.board.gov.in/a.pdf", "text": "Advt 7 of 2027"}])

    def test_vague_link_named_by_the_text_before_it_in_the_cell(self):
        page = ("<table><tr><td>1.</td><td><font>Advertisement for Peon, Bijnor</font>&nbsp;"
                "<a href='/event/e_1.pdf'><b>PDF</b></a></td><td>15/12/2026</td></tr>"
                "<tr><td>2.</td><td><a href='/event/e_2.pdf'>PDF</a></td></tr></table>")
        self.assertEqual([x["text"] for x in watch.notice_links({**SRC, "linkText": "before"}, page)],
                         ["Advertisement for Peon, Bijnor", "e 2 (PDF)"])
        # Off by default: other sites put dates or sizes before their links.
        self.assertEqual([x["text"] for x in watch.notice_links(SRC, page)], ["e 1 (PDF)", "e 2 (PDF)"])

    def test_pdf_links_with_a_path_after_the_name(self):
        page = '<a href="/documents/1/ADV_SCO_33.pdf/4f1d?t=17">Advt SCO 33</a><a href="/x.pdfx">Not a pdf</a>'
        self.assertEqual([f["text"] for f in watch.notice_links(SRC, page)], ["Advt SCO 33"])

    def test_vague_link_text_gets_the_file_name(self):
        self.assertEqual(watch.describe("https://sbi.bank.in/d/1/ADV_CRPD_SCO_2026_27_33.pdf/4f1d?t=1", "English"),
                         "ADV CRPD SCO 2026 27 33 (English)")
        self.assertEqual(watch.describe("https://x.gov.in/a/Advt+12.pdf", "Hindi / (521 KB)"), "Advt 12 (Hindi / (521 KB))")
        self.assertEqual(watch.describe("https://x.gov.in/a/Advt12.pdf", ""), "Advt12")
        self.assertEqual(watch.describe("https://x.gov.in/a.pdf", "Constable recruitment 2027"), "Constable recruitment 2027")

    def test_compressed_pages_are_unpacked(self):
        import gzip
        import zlib
        html = b"<a href='/a.pdf'>A</a>"
        self.assertEqual(watch.decompress(gzip.compress(html)), html, "gzip without a header saying so")
        self.assertEqual(watch.decompress(gzip.compress(html), "gzip"), html)
        self.assertEqual(watch.decompress(zlib.compress(html), "deflate"), html)
        self.assertEqual(watch.decompress(html), html)
        with self.assertRaises(ValueError):
            watch.decompress(b"\x1f\x8bnot really gzip")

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


class JsonSources(unittest.TestCase):
    SSC = {"id": "ssc", "name": "SSC", "kind": "json", "url": "https://ssc.gov.in/api/portal/records?x=1",
           "json": {"items": "data", "title": "{headline}", "link": "https://ssc.gov.in/api/attachment/{attachments.0.path}"}}
    BODY = json.dumps({"data": [
        {"headline": "CGL 2027  notice", "attachments": [{"path": "uploads\\masterData\\NoticeBoards\\CGL 2027.pdf"}]},
        {"headline": "No file", "attachments": []},
        {"headline": "Tender for printing", "attachments": [{"path": "uploads/t.pdf"}]},
    ]})

    def test_items_become_links(self):
        found = watch.notice_links(self.SSC, self.BODY)
        self.assertEqual(found, [{"url": "https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/CGL%202027.pdf",
                                  "text": "CGL 2027 notice"}])

    def test_bad_shape_is_an_error(self):
        found, error = watch.check(self.SSC, get=lambda u, s: '{"data": {"oops": 1}}')
        self.assertIsNone(found)
        self.assertIn("no list at 'data'", error)
        found, error = watch.check(self.SSC, get=lambda u, s: "<html>not json</html>")
        self.assertIsNone(found)
        self.assertTrue(error)

    def test_links_off_official_hosts_are_dropped(self):
        src = {**self.SSC, "json": {**self.SSC["json"], "link": "https://mirror.example.com/{headline}"}}
        self.assertEqual(watch.notice_links(src, self.BODY), [])

    def test_html_field_in_double_encoded_json(self):
        # UPESSC: a JSON string holding JSON, each title a ready-made link.
        src = {"id": "upessc", "name": "UPESSC", "kind": "json", "url": "https://upessc.up.gov.in/Home/Get_Advertisments",
               "json": {"items": "", "html": "title"}}
        items = [{"title": '<a href="/Advertisment/a1.pdf" target="_blank">\r\n <b>10/2026 UP-TET form</b></a>',
                  "url": '<a href="https://apply.example.org/">Click Here</a>'},
                 {"title": '<a href="https://mirror.example.com/x.pdf">Copy</a>'},
                 {"title": None}]
        body = json.dumps(json.dumps(items))
        self.assertEqual(watch.notice_links(src, body),
                         [{"url": "https://upessc.up.gov.in/Advertisment/a1.pdf", "text": "10/2026 UP-TET form"}])


class Run(unittest.TestCase):
    def test_first_run_is_a_baseline_then_only_new_links(self):
        pages = {SRC["url"]: PAGE}
        new, errors, state, health = watch.run([SRC], {}, set(), "2026-12-10", get=lambda u, s: pages[u])
        self.assertEqual(new, [])
        self.assertEqual(errors, [])
        self.assertEqual(len(state["board"]), 3 + 1, "3 links and the source's fingerprint")
        self.assertEqual(health["board"], {"lastChecked": "2026-12-10", "lastOk": "2026-12-10", "links": 3, "failStreak": 0})

        pages[SRC["url"]] = PAGE + '<a href="/FilesUploaded/Notice/Advt 26.pdf">Advt 26</a>' \
            '<a href="https://www.board.gov.in/in-feed.pdf">Already in feed</a>'
        new, errors, state, health = watch.run([SRC], state, {"https://www.board.gov.in/in-feed.pdf"}, "2026-12-11",
                                               get=lambda u, s: pages[u], health=health)
        self.assertEqual([n["text"] for n in new], ["Advt 26"])
        self.assertEqual(new[0]["examIds"], ["exam-a"])
        self.assertEqual(state["board"]["https://www.board.gov.in/FilesUploaded/Notice/Advt%2026.pdf"], "2026-12-11")
        self.assertEqual(health["board"]["lastNew"], "2026-12-11")

        # Seen once, never reported again.
        new, _, _, _ = watch.run([SRC], state, set(), "2026-12-12", get=lambda u, s: pages[u])
        self.assertEqual(new, [])

    def test_unreachable_and_empty_pages_are_reported_not_fatal(self):
        other = {**SRC, "id": "other", "name": "Other", "url": "https://other.gov.in/"}

        def get(u, s):
            if u == SRC["url"]:
                raise urllib.error.URLError("timed out")
            return "<html>loading…</html>"

        old = {"board": {"lastOk": "2026-12-01", "failStreak": 2}, "removed": {"lastOk": "2026-01-01"}}
        new, errors, state, health = watch.run([SRC, other], {}, set(), "2026-12-10", get=get, health=old)
        self.assertEqual(new, [])
        self.assertEqual([e["source"] for e in errors], ["board", "other"])
        self.assertNotIn("board", state, "a failed page doesn't start its baseline")
        self.assertNotIn("other", state, "nor does an empty one")
        self.assertEqual(health["board"]["failStreak"], 3)
        self.assertEqual(health["board"]["lastOk"], "2026-12-01", "last success is kept")
        self.assertIn("timed out", health["board"]["lastError"])
        self.assertEqual(health["other"]["failStreak"], 1)
        self.assertNotIn("removed", health, "sources no longer listed drop out")

    def test_changing_a_source_starts_a_new_baseline(self):
        moved = {**SRC, "url": "https://www.board.gov.in/notices/"}
        old_state = {"board": {"https://www.board.gov.in/x.pdf": "2026-12-01", watch.FP_KEY: watch.fingerprint(SRC)}}
        new, _, state, _ = watch.run([moved], old_state, set(), "2026-12-10", get=lambda u, s: PAGE)
        self.assertEqual(new, [], "a moved page is a baseline")
        self.assertEqual(state["board"][watch.FP_KEY], watch.fingerprint(moved))
        # State from before fingerprints existed is not re-baselined.
        legacy = {"board": {"https://www.board.gov.in/x.pdf": "2026-12-01"}}
        new, _, state, _ = watch.run([SRC], legacy, set(), "2026-12-10", get=lambda u, s: PAGE)
        self.assertEqual(len(new), 3)

    def test_paused_sources_are_skipped(self):
        def get(u, s):
            raise AssertionError("a paused source is never fetched")

        new, errors, _, health = watch.run([{**SRC, "active": False}], {}, set(), "2026-12-10", get=get)
        self.assertEqual((new, errors, health), ([], [], {}))

    def test_insecure_sources_are_flagged(self):
        src = {**SRC, "insecureTls": True}
        state = {"board": {}}
        new, _, _, _ = watch.run([src], state, set(), "2026-12-10", get=lambda u, s: PAGE)
        self.assertTrue(all(n["unverified"] for n in new))
        self.assertIn("certificate could not be verified", watch.report(new, [], "2026-12-10"))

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
        ok = {**self.FEED, "notices": self.FEED["notices"] + [
            {"id": "b", "sourceUrl": "https://x.gov.in/b.pdf", "updates": "a", "dates": {"lastDate": "2027-01-10"}}]}
        self.assertEqual(check_feed.problems(ok), [])

    def test_problems_found(self):
        bad = {"version": "3", "notices": [
            {"id": "a", "sourceUrl": "http://x.gov.in/a.pdf", "job": {"applyUrl": "http://x"}},
            {"id": "a", "sourceUrl": "https://x.gov.in/b.pdf"},
        ]}
        bad["notices"].append({"id": "c", "sourceUrl": "https://x.gov.in/c.pdf", "updates": "zz",
                               "job": {"org": "B", "goals": ["police"], "type": "gig", "pay": " "},
                               "dates": {"lastDate": "2027-01-01"}})
        p = " | ".join(check_feed.problems(bad))
        for want in ["version", "updated", "sourceUrl", "job.org", "applyUrl", "lastDate", "job.goals", "duplicate",
                     "updates must be", "job.type", "job.pay"]:
            self.assertIn(want, p)

    def test_apply_hosts(self):
        self.assertEqual(check_feed.problems({**self.FEED, "applyHosts": ["apps.cbexams.com"]}), [])
        for bad in ["https://apps.cbexams.com", "Apps.Cbexams.com", "cbexams.com/x", "localhost", "", 5]:
            self.assertTrue(check_feed.problems({**self.FEED, "applyHosts": [bad]}), bad)
        self.assertTrue(check_feed.problems({**self.FEED, "applyHosts": "apps.cbexams.com"}))

    def test_version_must_rise_when_content_changes(self):
        live = dict(self.FEED)
        self.assertIsNone(check_feed.version_problem(self.FEED, None), "first publish")
        self.assertIsNone(check_feed.version_problem(self.FEED, live), "unchanged")
        changed = {**self.FEED, "updated": "2026-12-11"}
        self.assertIsNotNone(check_feed.version_problem(changed, live))
        self.assertIsNone(check_feed.version_problem({**changed, "version": 4}, live))


class TlsFallback(unittest.TestCase):
    def test_reset_or_handshake_error_retries_with_tls12(self):
        import ssl
        self.assertTrue(watch._tls13_refused(urllib.error.URLError(ConnectionResetError(54, "reset"))))
        self.assertTrue(watch._tls13_refused(urllib.error.URLError(ssl.SSLError(1, "handshake failure"))))
        self.assertFalse(watch._tls13_refused(urllib.error.URLError(ssl.SSLCertVerificationError(1, "expired"))))
        self.assertFalse(watch._tls13_refused(urllib.error.URLError(TimeoutError("timed out"))))
        self.assertEqual(watch._context(tls12=True).maximum_version, ssl.TLSVersion.TLSv1_2)


class Session(unittest.TestCase):
    def test_session_page_must_be_on_the_same_host(self):
        self.assertEqual(watch.session_url("https://asrb.gov.in/", "https://asrb.gov.in/arsexamination"),
                         "https://asrb.gov.in/")
        with self.assertRaises(ValueError):
            watch.session_url("https://example.com/", "https://asrb.gov.in/arsexamination")


if __name__ == "__main__":
    unittest.main()
