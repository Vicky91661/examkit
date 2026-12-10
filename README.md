# ExamKit

Flutter app for Indian competitive exam aspirants: one profile and one set of
original documents, turned into correctly sized upload files and ready-to-copy
form details for any exam, plus everyday PDF and photo tools. Works offline.

## Run

```bash
flutter pub get
flutter test          # image engine + every bundled exam preset
flutter run           # on a connected Android phone or emulator
```

## Structure

```text
lib/
  main.dart                     app entry, theme
  shared/page_editor.dart       crop-corners / rotate / filter editor; ML Kit scanner wrapper
  app/router.dart               bottom nav: Home · Exams · Tools · Vault · Profile
  core/
    imaging/                    image engine: crop, clean ink, resize, fit to KB, validate
    imaging/document_scan.dart  edge detection, perspective crop, rotate, document filters
    pdf/pdf_tools.dart          photos→PDF, ID copy (pdf), merge / remove / reorder / rotate (pdfrx)
    storage/app_files.dart      app-private folders, share, save to device
  features/
    exams/                      preset models, repository, catalog, detail + copy panel, kit builder
    vault/                      master originals (photo, signature, left thumb, declaration) and certificates
    profile/                    Master Profile schema, storage, section editor
    tools/                      resize, photos to PDF, ID copy, merge, edit pages
    home/                       dashboard, data-only-on-this-phone banner
  shared/widgets.dart           pickers, output card with checks, buttons
assets/specs/                   exam presets (JSON); index.json lists them
test/                           unit tests
```

## Adding or fixing an exam preset

1. Copy an existing file in `assets/specs/`, change the values from the official notification.
2. Add the file name to `assets/specs/index.json`.
3. Set `"verified": true` only after checking every value against the official
   notification PDF. Put that PDF's link in `"sourceUrl"`, the check date
   (`YYYY-MM-DD`) in `"lastVerified"`, and bump `"specVersion"`.
4. Run `flutter test`: every preset must be reachable from sample images, and
   `test/verified_presets_test.dart` fails if a verified preset does not cite a PDF and a date.

See *Milestone 5* below for which presets are verified.

## Milestone 1 (this build)

- Exam catalog (8 presets), spec card, one-tap kit generation with pass/fail checks, share all
- Copy panel: profile values formatted per form (upper case, date format), tap to copy
- Master Profile (10 sections) and Vault (4 originals)
- Tools: resize photo (px/cm, KB window), photos to PDF, ID card copy, merge PDFs, remove/reorder/rotate pages
- Anonymous only; data-loss banner; Android system backup disabled

## Milestone 2 (this build)

- **Encryption at rest:** profile and Vault are AES-256-GCM encrypted; the key lives in Android Keystore / iOS Keychain. Milestone 1 data is encrypted on first launch.
- **App lock:** 4-digit PIN (salted PBKDF2 hash), optional fingerprint, relocks after 2 minutes in the background, 30-second wait after 5 wrong tries. While on, Android blocks screenshots and hides the app in recents.
- **Backup file:** `.examkit` file encrypted with a passphrase (PBKDF2 + AES-GCM); restore on any phone from Settings.
- **Delete all my data** in Settings. Generated files are deleted after 24 hours.
- **PDF tools:** compress to a level or a target size (pages become images), PDF to JPG images.
- **Open from other apps (Android):** photos and PDFs shared from WhatsApp, Gallery or Files, or opened with "Open with", go straight to a tool or the Vault.
- **Exam updates from a server:** build with `--dart-define=SPEC_BASE_URL=https://…/specs`. The folder has the same layout as `assets/specs`, and `index.json` needs a higher `version`. The app checks once a day and from Settings. Downloads are fully parsed before replacing the cache, and the bundled presets are the fallback.
- **ML Kit (on-device):** document scanner in Photos to PDF (Android); face detection for a face-centred crop of every exam photo and a photo check (no face, several faces, too small, head turned or tilted, eyes closed, too dark or bright, dark background).

## Milestone 3: account and cloud backup (code done, needs Firebase)

- **Optional sign-in:** Google account (free on Firebase; phone OTP was dropped because every SMS costs money), under Profile → Account and on the start screen. Everything else still works without an account.
- **Cloud backup:** uses the same `.examkit` format as the backup file, encrypted on the phone with a passphrase before upload. Firebase stores only ciphertext.
  - The passphrase is kept in the phone's secure storage, so backups run by themselves when the student leaves the app and something has changed.
  - The passphrase is only typed again to restore on a new phone.
- **Restore on a new phone:** right after signing in, if the account already has a backup, the app offers to restore it.
- **Safety rules:**
  - An empty phone never uploads, so a new install or "Delete all my data" cannot wipe the cloud copy.
  - Turning backup on never overwrites an existing cloud copy without offering it first.
- **Account controls:** back up now, stop backing up, delete the cloud copy, sign out (data stays on the phone), delete account.
- **Without Firebase config** the app builds and runs as before, and Account says sign-in is not set up.

### Turning it on

1. Create a project at [console.firebase.google.com](https://console.firebase.google.com).
2. Add an Android app with package name `in.examkit.examkit`.
3. Add the SHA-1 and SHA-256 fingerprints of every key that signs the app: the debug key, the upload key and, after the first Play upload, Play's **app signing key** (Play Console → Test and release → App integrity). To print the first two, run `cd android && ./gradlew signingReport`. Google sign-in fails with a configuration error without them.
4. Under **Security → Authentication → Sign-in method**, enable **Google**. If **Phone** is enabled from earlier builds, disable it so no SMS can be billed.
5. Download `google-services.json` into `android/app/` **after** steps 3 and 4: it must contain an `oauth_client` entry, which Google sign-in reads. The Gradle build applies the Google services plugin only when this file exists.
6. Under **Databases & Storage → Storage**, click **Get started** and create the default bucket. This needs the pay-as-you-go **Blaze** plan; buckets in US-CENTRAL1, US-EAST1 or US-WEST1 get Google Cloud's no-cost tier (backups are encrypted on the phone, so the region holds only ciphertext). Then replace the rules with `firebase/storage.rules` and publish them.
7. Rebuild the APK.

Google sign-in on Firebase is free. iOS also needs `GoogleService-Info.plist` and the reversed client id URL scheme. That is not done yet.

### Release signing

Play needs every upload signed with the same **upload key**.

- The keystore is outside the project, in `~/.android-keys/examkit/upload-keystore.jks`, with a copy of its passwords in `key.properties` next to it.
- `android/key.properties` points the release build at it. It is ignored by git, like `*.jks`.
- Without `android/key.properties`, release builds are signed with the debug key; they run, but Play rejects them.
- **Back up the whole `~/.android-keys/examkit/` folder** in two private places (e.g. an encrypted USB drive and a password manager). With Play App Signing a lost upload key can be reset through Play support, but it takes days.

Build for Play:

```
flutter build appbundle --release --target-platform android-arm,android-arm64 --dart-define=FEED_URL=https://vicky91661.github.io/examkit/feed.json
```

The bundle is `build/app/outputs/bundle/release/app-release.aab`. Raise `version:` in `pubspec.yaml` (the number after `+`) before every upload.

### Privacy policy

`pages/privacy.html` is published by the feed workflow at `https://vicky91661.github.io/examkit/privacy.html`. Fill in the developer name and contact email before linking it from Play.

## Milestone 4: beta-ready v1

- **My Files** (Tools → My files, or the folder icon on Tools): every generated kit, PDF, photo and backup, grouped by day, newest first. Open (image and PDF viewer), share, save to the phone, delete. Files are now kept for 30 days instead of 24 hours (`AppFiles.keepDays`).
- **Age eligibility** (Tools, and on exams whose preset has an `age` rule): age on the cutoff date from the profile's date of birth, with category relaxation (SC/ST +5, OBC-NCL +3) and PwD +10 on top.
  - Rules are stored as the birth-date window the notification gives, so "20–30 years" (not yet 30 on the cutoff) is exact.
  - From Tools, students type the cutoff date and age range themselves.
  - Ex-servicemen see a note instead of a calculation, because their relaxation depends on length of service.
  - Five presets have an `age` rule: UPSC CSE, IBPS PO, SBI PO, SSC CGL and NEET UG. Each is assumed for the next cycle from past notifications and labelled as such. Check them against the new notifications.
- **Certificates in the Vault:** besides the 4 upload originals, the Vault keeps common certificates as photos or PDFs. "Scan pages into one PDF" uses the same document scanner as Photos to PDF; without it, gallery photos are auto-cropped to the document. Each certificate slot holds any number of files (front and back, semester marksheets, last year's and this year's EWS); the 4 upload originals stay one file each. Files in a slot can be put in order by dragging the handle on the left, or with Move up / Move down in each file's menu. A slot with 2 or more files can be combined into one PDF (photos become pages, PDFs are merged, in order) for forms that want a single file. Groups:
  - ID proof: Aadhaar, PAN, voter ID, driving licence
  - Education: Class 10, Class 12, graduation, post-graduation
  - Category and residence: caste (incl. Bihar EBC Annexure-I / BC Annexure-II), OBC-NCL (central format), non-creamy layer (state format), EWS (central and state formats), income, domicile, disability (UDID)
  - Other

  Each file can be viewed, shared, given an issue date, deleted, or made smaller (PDF compress or image resize). Each certificate can store its issue date (asked right after adding a category certificate, or set later from the menu); the list shows "Issued <date>". An income, NCL or EWS file issued before 1 April of the current financial year is flagged in red as possibly out of date, and the group header counts slots whose newest dated file is out of date (so keeping last year's copy next to a new one doesn't raise a warning). Without a date, these three show a prompt to add one. A PDF shared into the app can be saved to any certificate slot. View and Share use a decrypted temp copy, cleared on the next view/share and at app start. Certificates are included in backups.
- **Scanning (Photos to PDF, ID copy):**
  - "Scan with camera" opens the ML Kit document scanner on Android: live edge detection, auto-capture, crop, filters. If the phone can't run it (and on iOS), it falls back to a camera photo plus ExamKit's own editor.
  - Photos from the gallery are cropped to the document automatically when its edges are clear: Otsu threshold on a 256-px copy, largest region, 4 extreme corners, with checks that reject the background and blobs.
  - Any page can be opened in the page editor: drag 4 corners with a magnifier, auto-detect or whole photo, rotate, and pick a filter. Filters: Original; Enhanced (shadow removal by dividing by a blurred background, then a contrast curve); Greyscale; Black & white (shadow-removed, then thresholded). The original photo is kept, so edits can be redone.
  - Photos to PDF has three states: an empty screen with Scan / Choose photos; a page list (drag handle, crop/filter tags, edit, delete, add more, collapsible PDF settings) with a sticky Create PDF button; and a result screen with a preview, Save / Share, Edit pages and New PDF. The page list and Create button are hidden once the PDF is made.
  - ID copy uses the same scanner and editor for each side, and has the same result screen.
- **Photo print sheet** (Tools): the Vault photo, or any photo, cropped around the face at 300 dpi to 35×45 mm, 25×35 mm or 2×2 inch. An optional name and date strip goes underneath. Laid out with cut lines on A4 (30 passport photos) or a 4×6 inch photo print (6).

### Preset `age` format

```json
"age": {"cutoff": "2027-08-01", "bornNotBefore": "1995-08-02", "bornNotAfter": "2006-08-01",
        "relaxation": {"SC": 5, "ST": 5, "OBC (NCL)": 3}, "pwd": 10, "label": "CSE 2027, 21–32 years"}
```

- `relaxation` and `pwd` are optional; the defaults are the central government norms above.
- Leave out `bornNotBefore` when there is no upper limit.

## Milestone 5: verified presets

Every value below was read from the official PDF named in each preset's `sourceUrl` (checked 2026-12-10):

| Preset | Official source | Status |
|---|---|---|
| IBPS PO / MT | CRP PO/MT-XVI notification (01.07.2026) + photo/signature guidelines | Verified |
| SBI PO | Advt. CRPD/PO/2026-27/09 (18.06.2026) | Verified |
| SSC CGL | CGL 2026 notice (21-05-2026) | Verified |
| JEE Main | JEE (Main) 2027 Information Bulletin | Verified |
| NEET-UG | NEET (UG) 2026 Information Bulletin | Verified (age rule rolled to 2027 via the GMER rule it quotes) |
| CTET | CTET September 2026 Information Bulletin | Verified |
| UPSC CSE | CSE 2026 notice No. 05/2026-CSE | **Partly**: age and the three-signature rule are confirmed. Photo/signature sizes are on the login-only portal and still unconfirmed |
| RRB NTPC | none found (CEN 06/2026 detailed notice not reachable) | Unverified |

Changes from the old guesses:
- IBPS age cutoff is 01.07.2026, not 01.08.
- JEE/NEET signatures are 10–100 KB, not 4–30.
- NEET 2026 has no postcard-photo upload. It asks for a both-hands fingers-and-thumb image, which the app can't make yet, so that's now a note instead of a wrong left-thumb slot.
- UPSC wants three signatures stacked in one image.
- "SSC CGL / CHSL / MTS" and "SBI PO / Clerk" are now just CGL and PO, because those are what the sources cover.

The target of 25 exams isn't reached. Adding an exam needs its official PDF first.

### State exams (state PSC and state police)

Same rule: every value comes from the official notice linked in `sourceUrl`, checked 2026-12-10. Notices in Kruti Dev / scanned Hindi were read with OCR, and every number was confirmed on the page image.

| Preset | Official notice | Uploads generated |
|---|---|---|
| UP Police SI 2026 | UPPRPB notice 04.12.2026 | Signature 140×60, 30–50 KB (photo is live-captured) |
| UPPSC PCS 2026 | Advt. A-1/E-1/2026 | — (sizes are in the OTR, not the ad) |
| Bihar Police SI | BPSSC Advt. 09/2026 | Photo + signature, 15–25 KB |
| Bihar Police Constable | CSBC Advt. 01/2025 | Photo + signature, 15–25 KB |
| MP Police Constable (GD) 2026 | MPESB rule book 09/09/2026 | — (MP Online wants one photo+signature image; no size given) |
| MP Police ASI / Subedar 2026 | MPESB rule book 17/09/2026 | — (same) |
| MPPSC State Service 2026 | Advt. 29/2025 | — |
| CGPSC State Service 2025 | Advt. 06/2025 + corrigenda | — |
| TN Police SI 2025 | TNUSRB Notification 01/2025 | Photo 3.5×4.5 cm, thumb 4×2 cm, signature 6×2 cm (no KB limit given; capped at 100 KB) |
| TN Police Constable 2025 | TNUSRB Notification 2/2025 | — |
| Haryana Police Constable | HSSC Advt. 01/2026 (CET Phase-II) | — |
| Gujarat Lokrakshak 2026-27 | GPRB/202627/1 (open till 16.12.2026) | Photo + signature, ≤15 KB |
| Gujarat PSI 2026-27 | GPRB/202627/4 (open till 16.12.2026) | Photo + signature, ≤15 KB |
| SSC SI in Delhi Police & CAPF 2026 (all-India) | SSC notice 10.09.2026 | Signature 4×2 cm, 10–20 KB |
| West Bengal Police Constable | WBPRB Information to Applicants 2024 | Photo 138×177, 10–50 KB; signature 350×63, 5–20 KB |
| West Bengal Police SI (UB/AB) | WBPRB Information to Applicants 2024 | Same as constable |
| Assam Police Constable (AB/UB) | SLPRB advt. 05-12-2025 | Photo ≤450 KB, signature ≤100 KB |
| Assam Police SI (UB/Comm.) | SLPRB advt. 12-12-2025 | Photo ≤450 KB, signature ≤100 KB |
| APSC CCE 2025 | APSC Advt. 01/2026 (10.04.2026) | Photo + signature, 50–200 KB |
| Uttarakhand Police Constable / Fireman | UKSSSC Advt. 84/2026 (17.11.2026) + corrigendum 04.12.2026 | — (signature/thumb 150×100 px, but no KB limit; photo is live) |
| Uttarakhand Police SI / Platoon Cdr | UKSSSC Advt. 85/2026 (25.11.2026) | — (signature/thumb 150×100 px, but no KB limit; photo is live) |
| Maharashtra Police Constable 2024-25 | Revised candidate instructions 12.11.2025 | — (no sizes given) |
| Kerala PSC (all exams, OTR) | Kerala PSC OTR + photo instructions | Photo 150×200 with name/date, ≤30 KB; signature 150×100, ≤30 KB |

Age rules now support:
- `"relaxation": {"General (UR)|F": 5}`: a key ending in `|F` applies to women.
- `"domicile": "Bihar"`: candidates from other states get no relaxation of any kind. The age screen asks, defaulting from the profile's domicile state.
- `"maxRelax": 15`: a ceiling on total relaxation (e.g. "never above 45").
- `"bornNotAfter"` may be left out when a notice prints no minimum age.

Presets can carry `"state"`; the exam list shows state chips and starts on the profile's domicile state. Presets with `"uploads": []` hide the Generate button and say why.

**Not yet covered** (as of 2026-12-10):
- Rajasthan (RPSC RAS/SI, police constable): RPSC pages are encrypted or return 404; police.rajasthan.gov.in returns 503.
- Bihar BPSC 72nd CCE: not advertised yet (the 71st is at document verification).
- Punjab police: the portal mixes years, and no current advertisement was identified.
- UP Police constable: no current advertisement found.
- Karnataka (KPSC Gazetted Probationers 2026-27): the notification is a 90-page scanned Kannada PDF; it needs Kannada OCR or a manual read.
- Jharkhand JPSC CCS 2025: the advertisement isn't linked on jpsc.gov.in; the exam is already at the Mains stage.
- Odisha OPSC: the PDFs open only through ASP.NET postbacks.
- AP, Telangana, HP, HPSC: the sites are unreachable or are JS-only pages.

## Milestone 6: in-app form filling

Tools → **Fill forms** (or **Fill the form in ExamKit** on an exam page) opens the official portal inside the app. Log in as usual, open the application form, and tap **Fill this page**.

- **Matching** is done in `lib/features/autofill/data/form_fill.dart`. It is pure Dart and unit-tested (`test/form_fill_test.dart`).
  - Each field's label, name, id, placeholder and section heading are matched against the Master Profile: names, father/mother, DOB (as a text box, a date input, or day/month/year dropdowns), gender, category, contact, address, Aadhaar, and education by level.
  - Dropdowns and radios are matched by option text with synonyms (e.g. "Other Backward Class" = OBC).
  - When unsure, a field is left empty and listed for the student to choose.
- **Page scripts** (`fill_script.dart`) read the fields (including same-origin frames) and set values in a way frameworks notice (native setter, then input/change/blur). Filled boxes get a green outline, and **Undo** restores the old values.
- **Never filled:** captcha, OTP, passwords and checkboxes (declarations). File inputs are only filled when you tap **Attach files** (Milestone 10). Nothing is ever submitted.
- **Only on official sites:** the page must be HTTPS on a host in `trustedHostSuffixes` (`assets/portals/portals.json`). Otherwise the button is disabled. This stops a look-alike link from collecting the profile.
- **Uploads:** on Android, the portal's "Choose file" opens a sheet listing this exam's newest kit files, Vault files, or any file on the phone.
- **Live photo** (camera) requests are allowed only on official sites and only after the student confirms.
- **Copy details** sheet: the old copy panel, available as a fallback on any page.
- **Portal list:** `assets/portals/portals.json` holds 26 entries. Each portal URL was checked on 2026-12-10 (IBPS blocks automated requests, so it was not checked). When adding a host, also add it to `trustedHostSuffixes`; `test/portals_test.dart` checks that every portal is trusted and that its exam ids exist.

Limits:
- Portals change their markup. When a field is missed, the student fills it by hand or uses Copy details.
- Cross-origin frames can't be read.
- iOS: file inputs use the system picker (kit files must first be saved via Files).

## Milestone 7: OCR import and certificate reminders

### Fill from a document

Profile → **Fill from Aadhaar or marksheet** (or **Read details into profile** on an Aadhaar or marksheet file in the Vault).

- **Reading:** text is read on the phone with ML Kit (`ocr_reader.dart`). On Android the Latin and Devanagari models ship with the app; on iOS only Latin.
- **PDFs:** for a PDF with a text layer (DigiLocker), the text is read directly. Otherwise the page is rendered and then read. A locked e-Aadhaar PDF asks for its password.
- **Parsing:** `lib/features/ocr/data/ocr_parse.dart` is pure Dart and tested in `test/ocr_parse_test.dart`.
  - Pieces on the same printed row are joined first, so a label and its value read together.
  - **Aadhaar:** name, Hindi name, date of birth, gender, and the last 4 digits only, taken from a number that passes the Verhoeff checksum or from a masked number. The back gives the father (S/O, D/O only), address, district, state and PIN.
  - **Marksheets:** board (from ~35 known boards), roll number, passing year (never the birth year), percentage, CGPA or total → percent, name, parents' names, date of birth, and the Class 12 stream.
  - When a value isn't clearly there, nothing is suggested.
- **Privacy:** the "text that was read" view masks Aadhaar and VID numbers to the last 4 digits.
- **Review before saving:** each value is shown before saving. Empty profile fields are ticked; a different existing value is shown as "Replaces: …" and is unticked. Every value can be edited.
- **Vault:** a newly picked document can also be kept in the Vault.

### Certificate expiry

- **Valid till:** each certificate file can have a valid-till date, as printed on it. Without one, EWS, NCL and income certificates with an issue date are valid till 31 March ending the financial year they were issued in.
- **Slot rule:** a slot counts its newest certificate.
- **Where it shows:**
  - Vault rows show "Valid till …", "… · N days left" or "Lapsed on …".
  - Group cards count lapsed and soon-to-lapse certificates.
  - Home shows a "Certificates to renew" card.
- **Notifications:** local notifications 30 days and 7 days before a certificate lapses, and the day after, at 10:00 (`lib/features/reminders/`). They are rescheduled whenever the Vault, the setting or the language changes, and survive a reboot. Settings → Certificate reminders turns them off. Tapping a notification opens the Vault.
- **Build:** `flutter_local_notifications` is pinned to 22.x, because 23.x needs compileSdk 37. Core library desugaring is on.

## Milestone 8: application tracker

Exams tab → **My applications** (also **Track this application** on an exam page, **Save to my applications** in the portal browser, and **Coming up** on Home).

- **What's stored:** one record per exam and year.
  - Status: planning → applied → admit card out → exam given → result out.
  - Application number and registration (OTR) number, each with a copy button.
  - A password **hint** only; the password itself is never stored.
  - Fee paid, amount, transaction ID.
  - Eight key dates (last date, fee last date, correction window open/close, admit card, exam, answer key, result).
  - Result note, notes, and files (confirmation page, fee receipt, admit card).
  - Exams not in the catalog can be typed in.
- **Storage:** `lib/features/tracker/`. The list sits in one AES-256-GCM file (`tracker/applications.enc`) and files are encrypted like Vault documents. Edits save as you type (after a short pause) and when leaving the screen. Saving an edit never changes the file list; only adding or removing a file does.
- **Which dates still count:**
  - "Last date" stops counting once applied, and "fee last date" once the fee is paid.
  - The admit card date stops counting once the card is out.
  - Nothing counts once the result is in.
  - This drives the list order, **Coming up** and the reminders (`Application.isRelevant`).
- **Reminders** (`lib/features/reminders/application_plan.dart`):
  - Deadlines: 3 days early and on the day, at 09:00.
  - Exam: the evening before at 18:00 and that morning at 06:00.
  - Other dates: on the day at 09:00.
  - They use their own notification channel. Tapping one opens the application.
  - Settings → Reminders turns off both these and the certificate reminders.
- **Backup:** applications and their files are in the `.examkit` backup and cloud backup. Restoring a backup made before the tracker existed leaves the tracker as it is.
- **Tests:** `test/tracker_test.dart` covers the model, date rules, reminder plan, notification ids and the backup round trip. `test/tracker_screen_test.dart` is the first widget test: status, debounced typing, saving when leaving mid-edit, and a deleted application.

## Milestone 9: notification feed

Exams tab → the megaphone icon (**Exam notices**), with a badge for new ones. New notices also show on Home, and each exam page has a **Follow** switch and that exam's notices.

- **What a notice is:** one official document (notification, annual calendar, schedule, correction window, admit card, answer key, result) with the dates it states. Every notice links to that document. Dates come only from official documents that were opened and read; nothing is estimated.
- **Bundled feed** (`assets/feed/feed.json`, updated 2026-12-10):

  | Exam | Source | Dates |
  |---|---|---|
  | JEE Main 2027, session 1 | NTA information bulletin (24 Oct 2026) | last date / fee 22 Nov 2026, correction 27–29 Nov, admit card 13 Jan 2027, exam from 20 Jan |
  | JEE Main 2027, session 2 | same bulletin | last date 3 Feb 2027, correction 8–10 Feb, admit card 25 Mar, exam from 2 Apr. Shown for reference only (`applyToTracker: false`) |
  | UPSC CSE 2027 | UPSC annual calendar 2027 (20 May 2026), tentative | last date 2 Feb 2027, prelims 23 May 2027 |
  | Uttarakhand Police Constable | UKSSSC advt 84/2026 | last date 25 Dec 2026, correction 28–30 Dec, exam 4 Apr 2027 (provisional) |
  | Uttarakhand Police SI | UKSSSC advt 85/2026 | last date 31 Dec 2026, correction 4–6 Jan 2027, exam 18 Apr 2027 (provisional) |
  | UP Police SI 2026 | UPPRPB notice 25/2026 (4 Dec 2026) | last date and fee 4 Jan 2027 (fee reconciliation till 7 Jan) |

- **Following:** an exam is followed if you switch it on, or while you have an unfinished application for it.
  - Followed exams get last-date and fee-last-date reminders (3 days early and on the day, 09:00) from the official dates, until you track an application. After that, the application's own reminders take over.
  - Notices count as "new" for 30 days after publication, until you open Exam notices.
- **Tracker link:**
  - **Track this application** picks the cycle the notices are about (JEE Main 2027 is applied for in 2026), or else this year.
  - An application whose dates are missing or differ from the official ones shows an **Official dates** card. **Use official dates** takes them all.
  - A later notice overrides an earlier one, so a notification replaces calendar dates (`officialDates`).
- **Updates:** the app reads the bundled feed and, if built with `--dart-define=FEED_URL=https://…/feed.json`, checks that URL at most every 6 hours, or when you pull to refresh.
  - A download is used only if it parses in full and has a higher `version`. A bad upload is never cached.
  - To publish: edit `feed.json`, bump `version` and `updated`, run `flutter test test/feed_test.dart`, and upload the file.
  - The tests check that every `sourceUrl` is https on an official host (`trustedHostSuffixes` in `assets/portals/portals.json`), every `examId` is in the catalog, ids are unique, and the dates are in order.
- **Backup:** followed exams are in the `.examkit` and cloud backups. "Delete all data" clears them.
- **Code:** `lib/features/feed/` (model `notice.dart`, loading and follow state `feed_repository.dart`, screens `presentation/notices_screen.dart`). Reminders are planned in `lib/features/reminders/application_plan.dart` (`planFeedReminders`, ids from 200000).
- **Tests:** `test/feed_test.dart` covers the bundled feed checks, parsing, override order, differences, current cycle, feed reminders, "new" and following. `test/notices_screen_test.dart` covers the notices tabs and seen state, and **Use official dates**.

## Milestone 10: fill everything

The portal browser (Tools → **Fill forms**) now fills as much of a form as it can, and learns the rest from you.

- **Fills automatically:** on official sites, each page and each new form step is filled as it appears. It also fills dropdowns whose options load later (district after state). A snackbar says how many fields were filled and offers **Undo**.
  - Only empty fields are filled. A field you change yourself, or one already filled once, is not touched again on that page.
  - Turn it off with the menu → **Fill automatically**; **Fill this page** still works by hand.
- **Fill this page** runs up to three rounds while dropdowns keep loading new options, then lists what to choose yourself.
- **Remembers your answers:** when you type an answer on an official page, ExamKit offers to remember it (bookmark button, also asked when you leave the portal). Next time any official form asks the same question, it is filled too.
  - If the profile has that field but it was empty, the answer goes into the profile.
  - Otherwise it is a **saved answer**, for questions the profile doesn't have (father's occupation, preferred exam city, medium of exam, and so on).
  - If one question has different answers in different sections of a page (two "Name of school" boxes), each is kept for its section.
  - **Never remembered:** passwords, OTPs, captchas, registration and transaction numbers, card and bank details, full Aadhaar, PAN, passport, voter ID, driving licence, and anything that looks like an Aadhaar, PAN or card number.
  - Saved answers sit in the encrypted profile file (keys `ans:…`), so file backup, cloud backup and "Delete all data" include them. Profile → **Saved form answers** lists them for correcting or deleting, and they also appear in **Copy details**.
- **Attaches kit files:** after **Fill this page**, empty upload boxes for the photo, signature, left thumb or declaration are matched to this exam's newest kit file and listed under "Attach from your kit". **Attach files** puts them in, as if chosen in the picker, and the portal's own upload then runs. Boxes that are unclear (one box for photo and signature) or that only take PDF are left alone.
- **Profile:** new fields Religion (Personal) and a Post-graduation section (degree, university, year, percentage), matched on forms in English and Hindi.
- **Portal widgets:** besides plain inputs, the fill reads and sets Angular dropdowns (SSC's `app-dropdown`, `mat-select`, `ng-select`, ARIA comboboxes) by opening them and clicking the option, native selects hidden behind select2 / chosen / bootstrap-select, and Angular Material date pickers (through the calendar, since those boxes block typing). Read-only date boxes get only the date of birth.
- **Better matching:** board dropdowns match short forms ("BSEB" picks Bihar School Examination Board, not Bihar Board of Open Schooling); "Roll number" and "Year" after a "Matriculation board" question use the same level; "Highest qualification" lists are chosen from the filled education levels; "Have you changed your name?" is no longer taken as the name.
- **UP Police:** the UP SI portal now opens the board's OTR site `https://www.upprpb.in/` (linked as "One Time Registration (OTR)" from the official `uppbpb.gov.in` home page), and `upprpb.in` is a trusted host.
- **Fixed:** "Father's occupation" or "Mother's income" boxes were matched as the parent's name. Text prompts (portal address, PDF password) no longer use a disposed controller while closing.
- **Code:**
  - Pure Dart and unit-tested: `lib/features/autofill/data/saved_answers.dart` (learn, remember, look up) and `upload_match.dart`.
  - Page scripts: `fill_script.dart` (`watchScript` reports your own changes, which are trusted events, so ExamKit's fills are never learned; it also reports new content; `attachScript` uses `DataTransfer`).
  - Messages from the page are only taken while the page is on an official host, and are only ever offered to you for saving.
- **Tests:** `test/fill_matching_test.dart` covers boards, level carry-over, highest qualification, the name-change question, read-only dates and trusted hosts. `test/saved_answers_test.dart` covers learning and privacy rules, round trip, per-section answers, filling text and choices from answers, the new fields, upload matching, and checks that the scripts parse (with `node --check` when Node is installed). `test/saved_answers_screen_test.dart` covers editing and deleting.

Limits:
- Can't be checked without a phone: the WebView itself (auto-fill timing, Undo, the save prompt) and attaching files (needs Chromium's `DataTransfer`; Android System WebView and iOS 14.1+ support it).
- Live portal check (10 Dec 2026, desktop Chrome with a phone user agent, ExamKit's own scripts and a made-up profile; nothing submitted, no OTP requested):
  - **SSC OTR** (registration step 1): 24 fields, 20 filled, and the page reported no invalid fields. Not filled: the three Aadhaar fields (never filled by design) and "Have you changed your name?" (left at the page's "No").
  - **NTA:** JEE Main 2027 Session 1 registration is closed, and its login (application number, captcha) is never filled. The open NTA form tried leads to a DigiLocker / Meri Pehchaan sign-in; only the mobile box is filled there. The form behind it needs a real DigiLocker account, so it wasn't reached.
  - **UP Police OTR** (`upprpb.in`): the account step has email and mobile, both filled and accepted. Personal details open only after email and mobile OTPs, so they weren't reached.
- To repeat the check: `tool/portal_check/` (see the comments in `check.js`; needs Node and `npm i puppeteer-core` in a separate folder, passed as `NODE_PATH`).
- Single-page portals that swap content without new elements may need **Fill this page**.

## Milestone 11: latest jobs

Exams → **Latest jobs** (briefcase button), also a "Jobs open now" card on Home. It works like a job aggregator site, but every job comes from the recruiting body's own notice, and **Apply** opens the official form in ExamKit's portal browser.

- **Tabs:** Open now (nearest last date first), Upcoming (by opening date), Admit card, Answer key, Result. **My state + all-India** filters by the profile's domicile state.
- **Each job:** organisation, number of posts, status (Opens on / N days left / last day today), last date, fee, links to the official notice and the exam page.
- **Eligibility hint**, computed on the phone: age from the exam preset's rule (or the job's own), with category, PwD and domicile relaxation, and the highest education level filled in the profile against the job's minimum. Shown as "Likely eligible", "Over the age limit" and so on, always with "Confirm in the official notice".
- **Apply → auto-fill:**
  1. A checklist: core profile fields still empty (with **Fill profile**), whether this exam's photo/signature kit exists (with **Make kit**), and an OTR note when the notice requires one-time registration.
  2. **Open the form** opens the job's official link in the portal browser with the exam set, so automatic filling uses its field map, saved answers and kit attachments.
  3. Back from the portal: **Did you submit the form?** Yes adds it to My applications as Applied with the notice's official dates (so the reminders follow); Not yet adds it as Planned.
  Apply shows only while the job is open and its link is on a trusted official host.
- **Data:** feed notices take an optional `job` block (`org`, `posts`, `applyFrom`, `applyUrl`, `fee`, `qualification`, `age`, `state`, `otr`). Feed version 2 adds jobs for UP Police SI 2026 (1,668 posts, fee Rs 500 / Rs 400, OTR on `upprpb.in`), Uttarakhand SI (Advt 85, 200 posts) and Uttarakhand Constable (Advt 84, 1,694 posts); the UK notices name `sssc.uk.gov.in` as the place to apply. Values were read from the official PDFs; UP SI's minimum qualification is left out because that page of the scan was not readable.
- **Why not copy aggregator sites:** they are unofficial (sarkariresult.com.cm says so in its disclaimer), and on 10 Dec 2026 its UP Police Constable page sent "Apply Online" to a WhatsApp channel and gave two different minimum ages.
- **Keeping it current:** there is no government API, so `tool/feed_watch/` adds a watcher and two GitHub workflows. `feed-watch.yml` checks 13 official notice pages every 6 hours and opens an issue listing new PDFs. A person adds the ones that matter to `feed.json` from the PDF itself, and `feed-publish.yml` checks the file and publishes it on GitHub Pages for `FEED_URL`. Setup and the entry template: [tool/feed_watch/README.md](tool/feed_watch/README.md).
- **Code:** `lib/features/feed/data/job.dart` (status, sorting, eligibility, checklist; pure and tested), `lib/features/feed/presentation/jobs_screen.dart`, and `lib/features/autofill/data/kit_files.dart` (shared with the portal browser).
- **Tests:** `test/jobs_test.dart`: status and days left, sorting, age and qualification hints, feed parsing and refusals, every bundled Apply link on a trusted host, the screen, and the tracker hand-off.

## Languages

The app is in English, हिन्दी, मराठी, বাংলা, தமிழ் and తెలుగు. By default it follows the phone's language; it can be changed from the translate icon on Home or in Settings → Language.

- **Translations are a first draft.** Have a native speaker of each language review them before release.
- All text lives in `tool/l10n/strings.py`, one row per string with all six languages. After editing it, run:
  ```
  python3 tool/l10n/build_arb.py && flutter gen-l10n
  ```
  The script stops if a translation's placeholders (`{count}`, `{doc}` …) differ from the English text.
- Do not edit `lib/l10n/arb/*.arb` or `lib/l10n/gen/` by hand; both are generated.
- Logic code returns codes (`PhotoProblem`, `CheckKind`, `SpecUpdateStatus` …), and `lib/l10n/labels.dart` turns them into text.
- **Some text stays in English on purpose:**
  - Profile values and the copy panel, because exam forms need English and ASCII digits.
  - Exam preset names, upload labels and notes, which come from `assets/specs`.

### Known limits

- iOS: no share-in yet (needs a Share Extension target) and no screenshot blocking.
- iOS needs 15.0 or later (ML Kit text recognition, face detection). OCR on iOS reads Latin text only, so Hindi names come from Android or typing.
- `receive_sharing_intent` is compiled against SDK 36 (see `android/build.gradle.kts`).

## Next

- On a phone, with real accounts: test automatic filling, Undo, saved answers and attaching kit files; finish the NTA (DigiLocker) and UP Police (after OTP) forms and check IBPS, then tune the field rules
- Connect a Firebase project and test sign-in and cloud backup on a phone
- Native-speaker review of the translations
- Confirm UPSC photo/signature sizes (portal instructions) and RRB NTPC (CEN 06/2026)
- Add more exams from their official PDFs (31 so far)
- Put the project on GitHub, turn on Pages and the two feed workflows (tool/feed_watch/README.md), build releases with `FEED_URL`, and review the watcher's issues as they arrive
- App: a both-hands finger-impression document type for NEET
- Try OCR on real Aadhaar cards and marksheets from several boards, and tune the parsers
