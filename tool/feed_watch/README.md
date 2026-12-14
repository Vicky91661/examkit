# Notice feed: watch, review, publish

Indian recruitment bodies don't offer an API: they post PDFs on their sites. ExamKit's notices and jobs come from one file, `assets/feed/feed.json`. The app has it built in, and release builds also download the published copy (at most every 6 hours, or on pull to refresh).

```
official pages ──(every 6 h)──> watch.py ──> GitHub issue "New official notices"
                                                   │ a person opens each PDF
                                                   ▼
                     edit assets/feed/feed.json, raise "version", push to main
                                                   │
                     feed-publish.yml: check_feed.py + the app's parser tests
                                                   ▼
                     GitHub Pages: https://<owner>.github.io/<repo>/feed.json ──> phones
```

Nothing goes from a website to phones without a person reading the official document. The watcher only finds links.

## Admin page (the usual way to review and add)

`pages/admin.html` is published with the feed at `https://<owner>.github.io/<repo>/admin.html`. It works on a phone or a computer and does everything below without editing JSON by hand:

- **Review queue**: the open "New official notices" issues, link by link. **Add to feed** opens the form with the document link filled in; **Not needed** ticks the link off; close the issue when all are done. Below it, the sites that must be checked by hand (`manual_checks`).
- **All notices**: search, check and correct any notice, or remove it.
- **Add a notice**: for anything the watcher missed.

Saving checks the same rules as `check_feed.py` and the app's parser (plus: the apply link must be on a trusted host, dates in order, no duplicate id or document), raises `version`, sets `updated`, and commits `feed.json` to `main` under the admin's GitHub name. That push runs **Publish feed** as usual; the status bar shows when phones have the new version, or links to the run if it failed.

**Who is an admin**: anyone with write access to the repository (Settings → Collaborators). Each admin signs in with their own fine-grained personal access token limited to this repository, with Contents: read and write, Issues: read and write, Actions: read. The token stays in that browser. To remove an admin, remove their access or they revoke the token. Every change is a normal commit, so a mistake can be found in the history and reverted.

## One-time setup

1. Put the project in a GitHub repository (`git init`, then add the remote and push to `main`). It can be private, but on a free plan GitHub Pages needs a public repository; on paid plans Pages works for private repositories too.
2. In the repository: **Settings → Pages → Build and deployment → Source: GitHub Actions**.
3. Under **Settings → Actions → General → Workflow permissions**, allow **Read and write**. The watcher commits `seen.json` and opens issues.
4. Run **Actions → Publish feed → Run workflow** once. The feed is then at `https://<owner>.github.io/<repo>/feed.json`.
5. Build the app with that address:
   ```
   flutter build apk --release --dart-define=FEED_URL=https://<owner>.github.io/<repo>/feed.json
   ```

## When an issue arrives (by hand, without the admin page)

For each link in the issue:

1. Open the PDF. Skip anything that doesn't change a date for students (results of old exams, tenders, transfers).
2. Add a notice to `assets/feed/feed.json`, with values only from that document:
   ```json
   {
     "id": "board-post-2027-advt-12",
     "examId": "exam-id-from-assets/specs, if there is one",
     "exam": "Board Post 2027",
     "year": 2027,
     "kind": "notification",
     "title": "Applications open: Post (N posts)",
     "published": "2027-01-15",
     "dates": {"lastDate": "2027-02-14", "feeLastDate": "2027-02-14", "examDate": "2027-04-20"},
     "sourceUrl": "https://…/the-official.pdf",
     "note": "Advt No. 12/2027. Anything a student must know, in one or two lines.",
     "job": {
       "org": "Full name of the recruiting body",
       "posts": 1234,
       "applyFrom": "2027-01-16",
       "applyUrl": "https://the official site the notice says to apply on/",
       "fee": "General: Rs 500. SC / ST: Rs 250.",
       "qualification": "c12",
       "state": "State name, or leave out for all-India",
       "otr": true,
       "goals": ["police"]
     }
   }
   ```
   - `job.goals` (required): who the job is for, so it shows under the student's goals. One or more of `jee`, `neet`, `neet-pg`, `cuet`, `clat`, `cat`, `gate`, `upsc`, `state-psc`, `ssc`, `railways`, `banking`, `police`, `defence`, `teaching`, `judiciary`, `state-jobs` (see `lib/features/goals/data/goals.dart`).
   - `kind`: `calendar`, `notification`, `dates`, `correction`, `admitCard`, `answerKey`, `result` or `other`.
   - `dates` keys: `lastDate`, `feeLastDate`, `correctionFrom`, `correctionTill`, `admitCard`, `examDate`, `answerKey`, `result`.
   - `job` only for notices that open applications. Leave out any value the document doesn't state clearly. `qualification` is the minimum level (`c10`, `c12`, `ug`, `pg`); leave it out when students who are still appearing may apply. `age` takes the preset format (`cutoff`, `bornNotBefore`, `bornNotAfter`, `relaxation`) for exams without a preset.
   - `applyUrl` must be on a host in `assets/portals/portals.json` → `trustedHostSuffixes`, or the app hides Apply and `test/jobs_test.dart` fails.
3. Raise `"version"` by one and set `"updated"` to today.
4. Run `python3 -I tool/feed_watch/check_feed.py assets/feed/feed.json` and `flutter test test/feed_test.dart test/jobs_test.dart`, then push to `main`. Close the issue.

## Pages the watcher reads

`sources.json` lists 13 official pages whose notice links are in the page itself: UP Police, UKSSSC, JEE (Main), NEET (UG), CTET, BPSSC, CSBC, MPPSC, CGPSC, HSSC, OJAS, APSC and Maharashtra Police. Its `manual_checks` list names the sites to check by hand, because their lists load by script or their servers refuse automated readers: SSC, UPSC, UPPSC, RRB, NTA (all exams), IBPS, MP ESB, WB Police, TNUSRB and SLPRB Assam.

Adding a page: give an `id`, `name`, the `url` of the page that lists notices, and the `examIds` it covers; add `include`/`exclude` patterns if its notice links aren't PDFs or the page has unrelated PDFs. A page seen for the first time is only recorded (a baseline), so it never floods an issue. A page that fails or shows no links is listed in the next issue under "Pages that could not be checked".

Locally:
```
python3 -I tool/feed_watch/watch.py --out /tmp/fw     # check now (updates seen.json)
python3 -I -m unittest discover -s tool/feed_watch -p 'test_*.py'
```
