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

`pages/admin.html` is published with the feed at `https://<owner>.github.io/<repo>/admin.html`. It is written for people who are not technical, works on a phone, and does everything below without editing JSON:

- **New to check**: the new documents the watcher found, one by one. **Open the document**, then **Add to app** (opens the form with the link, the page's goals and state filled in) or **Not needed**. When every link of a watcher issue is done, the issue closes by itself. Below: the websites to check by hand (`manual_checks`).
- **Fix apply links**: open jobs whose `applyUrl` is missing, a PDF, or a site's home page, with the steps to find the registration / apply page and a **Test the link** button. Saving changes only that link.
- **All jobs & notices**: search, check and change any notice, or remove it.
- **Add new**: a step-by-step form (document → what it is about → exam and title → dates → job details → apply link). Technical fields (the notice id, the exam preset, "don't use in tracker") are under **More options**; the id is made from the exam name. Age limits are entered as minimum/maximum age on a date and saved as the `age` rule (other `age` fields, such as relaxations, are kept).
- **Websites we watch**: the watched pages with their health, add / change / pause / remove, and **Test this website** (the "Try a notice source" workflow). Patterns, JSON reading and headers are under **Technical settings**.

The apply link is checked as it is typed: it must be https on a trusted host (`portals.json`), and a home page or PDF is flagged. If students really do start on such a page (a state single-sign-on page, for example), the admin ticks "I checked", which saves `"applyUrlChecked": true` in the job so it no longer appears under **Fix apply links**. The app ignores that field.

Saving checks the same rules as `check_feed.py` and the app's parser (plus: dates in order, no duplicate id or document), raises `version`, sets `updated`, and commits `feed.json` to `main` under the admin's GitHub name. That push runs **Publish feed** as usual; the status bar says in plain words whether the app has the change yet.

**Who is an admin**: anyone with write access to the repository (Settings → Collaborators). Each admin signs in with their own fine-grained personal access token limited to this repository, with Contents: read and write, Issues: read and write, Actions: read and write (Actions write is only needed for **Try**). The token stays in that browser. To remove an admin, remove their access or they revoke the token. Every change is a normal commit, so a mistake can be found in the history and reverted.

## One-time setup

1. Put the project in a GitHub repository (`git init`, then add the remote and push to `main`). It can be private, but on a free plan GitHub Pages needs a public repository; on paid plans Pages works for private repositories too.
2. In the repository: **Settings → Pages → Build and deployment → Source: GitHub Actions**.
3. Under **Settings → Actions → General → Workflow permissions**, allow **Read and write**. The watcher commits `seen.json` and `health.json` and opens issues.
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
     "note": "Anything a student must know, in one or two lines.",
     "job": {
       "org": "Full name of the recruiting body",
       "posts": 1234,
       "applyFrom": "2027-01-16",
       "applyUrl": "https://the official site the notice says to apply on/",
       "fee": "General: Rs 500. SC / ST: Rs 250.",
       "qualification": "c12",
       "state": "State name, or leave out for all-India",
       "otr": true,
       "goals": ["police"],
       "advtNo": "12/2027",
       "type": "permanent",
       "pay": "Level 5 (Rs 29,200–92,300)"
     }
   }
   ```
   - `job.goals` (required): who the job is for, so it shows under the student's goals. One or more of `jee`, `neet`, `neet-pg`, `cuet`, `clat`, `cat`, `gate`, `upsc`, `state-psc`, `ssc`, `railways`, `banking`, `police`, `defence`, `teaching`, `judiciary`, `agriculture`, `state-jobs` (see `lib/features/goals/data/goals.dart`).
   - `job.advtNo`, `job.type` (`permanent`, `contract` or `apprentice`) and `job.pay` are optional; copy them as the notice prints them.
   - A corrigendum or date extension is its own notice with `"updates": "<id of the original notice>"` (usually `kind` `dates` or `correction`, with only the changed dates). The app applies its dates to the original, so the job shows the new last date and says it was updated. Point it at the original advertisement, not at an earlier update. A notice that others update can't be removed while they point at it.
   - `kind`: `calendar`, `notification`, `dates`, `correction`, `admitCard`, `answerKey`, `result` or `other`.
   - `dates` keys: `lastDate`, `feeLastDate`, `correctionFrom`, `correctionTill`, `admitCard`, `examDate`, `answerKey`, `result`.
   - `job` only for notices that open applications. Leave out any value the document doesn't state clearly. `qualification` is the minimum level (`c10`, `c12`, `ug`, `pg`); leave it out when students who are still appearing may apply. `age` takes the preset format (`cutoff`, `bornNotBefore`, `bornNotAfter`, `relaxation`) for exams without a preset.
   - `applyUrl` must be on a host in `assets/portals/portals.json` → `trustedHostSuffixes` (built into the app; ExamKit may also fill in the student's details there), or on an exact website name listed in the feed's top-level `applyHosts` (e.g. `["apps.cbexams.com"]`; Apply only, no filling, and it reaches phones without an app update). Otherwise the app hides Apply and `test/jobs_test.dart` fails. The admin page's "Allow Apply on …" button adds to `applyHosts`.
3. Raise `"version"` by one and set `"updated"` to today.
4. Run `python3 -I tool/feed_watch/check_feed.py assets/feed/feed.json` and `flutter test test/feed_test.dart test/jobs_test.dart`, then push to `main`. Close the issue.

## Pages the watcher reads

`sources.json` lists about 50 official pages (pages are read like a browser reads them, including gzip-compressed pages such as SBI careers, which are sent compressed even when not asked for) (central bodies, and the PSCs, selection boards, police boards and high courts of the states students most ask about). Its `manual_checks` list names the sites to check by hand, because their lists load by script, their servers refuse automated readers, or they move every cycle (RBI careers, UPPSC, UPSSSC, MP ESB, the Army, Air Force and Coast Guard, and others). The admin page's **Sources** tab is the easiest way to change it; the fields are:

| Field | Meaning |
| --- | --- |
| `id`, `name`, `url` | Stable id (never change it: the seen links are kept under it), display name, and the page that lists notices. |
| `kind` | `links` (default): links on an HTML page. `json`: the data address a script-built page loads its list from. |
| `include` / `exclude` | Regular expressions on the link or its text. Default: PDF links (`links`) or every item (`json`). Tenders, RTI and annual reports are always skipped. |
| `json` | For `json`: `{"items": "data", "title": "{headline}", "link": "https://…/{attachments.0.path}"}`. `items` is the path to the list; `{field.path}` takes a value from each item (backslashes become slashes). Items without the link's fields are skipped. |
| `headers` | Extra request headers, for data addresses that only answer their own site: only `Origin`, `Referer`, `Accept`, `Accept-Language`, `X-Requested-With`. |
| `linkText` | `"before"`: when a link's own text is vague ("PDF", "Click here"), name it by the text before it in the same table cell or list item (Allahabad HC's recruitment list). Off by default: on most sites that text is a date or a file size. Not on the admin form; kept when the source is edited there. |
| `insecureTls` | Read an official site whose certificate chain is broken. Its links are marked in the issue; still check that each opens on the official site. |
| `active` | `false` pauses the page. |
| `group`, `state`, `goals`, `examIds` | For people: central or state, which state, and the goals and exam presets to pre-fill when adding a notice from this page. |

How SSC, UPSC, RRB and IBPS are read: SSC's notice board through its data address (`ssc.gov.in/api/general-website/portal/records`, PDFs at `ssc.gov.in/api/attachment/…`); UPSC through its server-rendered **Active examinations** page; RRB's centralised notices (CEN) through `api.recruitmentrrb.in` (needs the `Origin` header of rrbapply.gov.in); IBPS through its recruitment page's registration links (this also covers the SBI, RBI and other recruitments IBPS runs).

A page seen for the first time, or whose address or patterns changed, is only recorded (a baseline), so it never floods an issue. A page that fails or shows no links is listed in the next issue under "Pages that could not be checked", and `health.json` counts its failures in a row; the **Sources** tab lists the failing ones first under **Failing**. GitHub's own runners are outside India, and many state sites block or ignore them, so **Watch official notices** and **Try a notice source** run on a self-hosted runner in India (labels `self-hosted, macOS, examkit-india`; see below). If a page still keeps failing from there, move it to `manual_checks`.

### The runner in India

The two watcher workflows need a machine on an Indian connection with `python3`, `git` and `gh` in its `PATH`. Today that's the maintainer's Mac, with the runner in `~/actions-runner`, started as a login service (`./svc.sh status`). Checks only run while that Mac is awake and logged in; GitHub holds a waiting run for up to 24 hours. To move it to another machine: in the repository, **Settings → Actions → Runners → New self-hosted runner**, then `./config.sh --url https://github.com/<owner>/<repo> --token <token> --labels examkit-india --unattended` and `./svc.sh install && ./svc.sh start`.

The repository is public, so keep **Settings → Actions → General → Approval for running fork pull request workflows from contributors** on **Require approval for all external contributors**, and never point a `pull_request` workflow at this runner: code from someone else's pull request would run on that machine.

Locally:
```
python3 -I tool/feed_watch/watch.py --out /tmp/fw     # check now (updates seen.json and health.json)
python3 -I tool/feed_watch/watch.py --try '{"id": "x", "name": "X", "url": "https://…"}'   # one definition, saves nothing
python3 -I -m unittest discover -s tool/feed_watch -p 'test_*.py'
```
