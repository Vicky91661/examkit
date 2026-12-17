// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navExams => 'Exams';

  @override
  String get navTools => 'Tools';

  @override
  String get navVault => 'Vault';

  @override
  String get navProfile => 'Profile';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get share => 'Share';

  @override
  String get saved => 'Saved';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get replace => 'Replace';

  @override
  String get continueLabel => 'Continue';

  @override
  String get ok => 'OK';

  @override
  String get retake => 'Retake';

  @override
  String get settings => 'Settings';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get doesNotMeetSpec => 'Does not meet the spec';

  @override
  String get checkFormat => 'Format';

  @override
  String get checkDimensions => 'Dimensions';

  @override
  String get checkFileSize => 'File size';

  @override
  String checkNeeds(String value, String required) {
    return '$value (needs $required)';
  }

  @override
  String get notJpg => 'Not a JPG';

  @override
  String get notAnImage => 'This file is not a supported image.';

  @override
  String specUnreachable(int maxKb) {
    return 'Even at the lowest quality the image is above $maxKb KB.';
  }

  @override
  String get paddedNote =>
      'The image was smaller than the minimum, so its file size was raised to the minimum without changing the picture.';

  @override
  String get chooseAPdf => 'Choose a PDF';

  @override
  String get chooseAnotherPdf => 'Choose another PDF';

  @override
  String get couldNotOpenPdf => 'Could not open this PDF.';

  @override
  String pageN(int n) {
    return 'Page $n';
  }

  @override
  String pageProgress(int done, int total) {
    return 'Page $done of $total';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get dragToReorder => 'drag to reorder';

  @override
  String get language => 'Language';

  @override
  String get phoneLanguage => 'Phone language';

  @override
  String get homeDataBanner =>
      'Your data is only on this phone. If you uninstall the app or lose the phone, it is gone. Save a backup file to keep it safe.';

  @override
  String get backUp => 'Back up';

  @override
  String get homePrepareTitle => 'Prepare an exam form';

  @override
  String get homePrepareSubtitle =>
      'Photo, signature and other files in the exact size, plus your details ready to copy';

  @override
  String get homeComplete => 'complete';

  @override
  String get homeUploadsReady => 'photo, signature, thumb, declaration';

  @override
  String get quickTools => 'Quick tools';

  @override
  String get couldNotLoadExams => 'Could not load exams.';

  @override
  String get searchExams => 'Search exam, body or state (e.g. SSC CGL, Bihar)';

  @override
  String get noExamFound =>
      'No exam found. For any other size, use Tools → Resize photo.';

  @override
  String uploadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uploads',
      one: '1 upload',
    );
    return '$_temp0';
  }

  @override
  String get notVerified => 'Not yet checked against the official notification';

  @override
  String get examNotFound => 'Exam not found';

  @override
  String get checkNotification => 'Check the official notification';

  @override
  String get filesToUpload => 'Files to upload';

  @override
  String addDocInVault(String doc) {
    return 'Add your $doc in the Vault';
  }

  @override
  String get generateKit => 'Generate exam kit';

  @override
  String get openOfficialSite => 'Open official website';

  @override
  String get formFieldsTitle => 'Form fields: tap to copy';

  @override
  String get formFieldsHelp =>
      'Values come from your profile, already formatted for this form. They stay in English, as the form needs.';

  @override
  String get notFilled => 'Not filled. Add in Profile';

  @override
  String copiedField(String field) {
    return 'Copied: $field';
  }

  @override
  String examKitTitle(String exam) {
    return '$exam kit';
  }

  @override
  String get examKit => 'Exam kit';

  @override
  String get photoMayBeRejected => 'Your photo may be rejected';

  @override
  String get generating => 'Generating…';

  @override
  String shareAllFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share all $count files',
      one: 'Share 1 file',
    );
    return '$_temp0';
  }

  @override
  String get generateAgain => 'Generate again';

  @override
  String addDocFirst(String doc) {
    return 'Add your $doc in the Vault first';
  }

  @override
  String get openVault => 'Open Vault';

  @override
  String uploadFilesShareText(String exam) {
    return '$exam upload files';
  }

  @override
  String get vaultIntro =>
      'Add each original once. Every exam file is made from these, and they are never changed.';

  @override
  String docSaved(String doc) {
    return '$doc saved';
  }

  @override
  String get photoLooksGood => 'Photo looks good';

  @override
  String get checkYourPhoto => 'Check your photo';

  @override
  String get photoAllGood =>
      'Face found, straight, eyes open, good light and background.';

  @override
  String get keepAnyway => 'Keep anyway';

  @override
  String addedOn(String date) {
    return 'Added $date';
  }

  @override
  String deleteDocTitle(String doc) {
    return 'Delete $doc?';
  }

  @override
  String get deleteDocBody => 'This removes it from this phone.';

  @override
  String get docPhoto => 'Photograph';

  @override
  String get docPhotoHint =>
      'Recent colour photo, plain light background, face clearly visible';

  @override
  String get docSignature => 'Signature';

  @override
  String get docSignatureHint =>
      'Sign on plain white paper with a black pen, photograph it in good light';

  @override
  String get docLeftThumb => 'Left thumb impression';

  @override
  String get docLeftThumbHint =>
      'Thumb impression in blue or black ink on white paper';

  @override
  String get docDeclaration => 'Handwritten declaration';

  @override
  String get docDeclarationHint =>
      'The declaration text written by hand in English on white paper';

  @override
  String get ppNoFace => 'No face found. Face the camera in good light.';

  @override
  String get ppManyFaces =>
      'More than one face. Only you should be in the photo.';

  @override
  String get ppTooSmall =>
      'Face is too small. Come closer so your face fills more of the photo.';

  @override
  String get ppTurned => 'Look straight at the camera.';

  @override
  String get ppTilted => 'Keep your head straight, not tilted.';

  @override
  String get ppEyesClosed => 'Eyes look closed. Keep both eyes open.';

  @override
  String get ppTooDark => 'Face is too dark. Face a window or a bright light.';

  @override
  String get ppTooBright => 'Face is too bright. Avoid direct flash.';

  @override
  String get ppBackground =>
      'Background should be plain and light (white or light colour wall).';

  @override
  String get myProfile => 'My profile';

  @override
  String percentComplete(int pct) {
    return '$pct% complete';
  }

  @override
  String get profileIntro =>
      'Fill this once. Exam forms copy from here. Type the values in English, as forms need.';

  @override
  String filledOf(int filled, int total) {
    return '$filled of $total filled';
  }

  @override
  String sectionSaved(String section) {
    return '$section saved';
  }

  @override
  String get tapToChoose => 'Tap to choose';

  @override
  String get secPersonal => 'Personal';

  @override
  String get secFamily => 'Family';

  @override
  String get secContact => 'Contact';

  @override
  String get secAddress => 'Address';

  @override
  String get secCategory => 'Category & reservation';

  @override
  String get secIdentity => 'Identity';

  @override
  String get secClass10 => 'Class 10';

  @override
  String get secClass12 => 'Class 12';

  @override
  String get secGraduation => 'Graduation';

  @override
  String get secPhysical => 'Physical';

  @override
  String get fFullName => 'Full name (as in 10th certificate)';

  @override
  String get fFirstName => 'First name';

  @override
  String get fMiddleName => 'Middle name';

  @override
  String get fLastName => 'Last name / surname';

  @override
  String get fNameHindi => 'Name in Hindi (Devanagari)';

  @override
  String get fDob => 'Date of birth';

  @override
  String get fGender => 'Gender';

  @override
  String get fMaritalStatus => 'Marital status';

  @override
  String get fNationality => 'Nationality';

  @override
  String get fFatherName => 'Father\'s name';

  @override
  String get fMotherName => 'Mother\'s name';

  @override
  String get fGuardianName => 'Guardian\'s name (if any)';

  @override
  String get fMobile => 'Mobile number';

  @override
  String get fAltMobile => 'Alternate mobile';

  @override
  String get fEmail => 'Email';

  @override
  String get fAddrLine1 => 'House / street';

  @override
  String get fAddrLine2 => 'Locality / village';

  @override
  String get fCity => 'City / town';

  @override
  String get fDistrict => 'District';

  @override
  String get fState => 'State';

  @override
  String get fPin => 'PIN code';

  @override
  String get fCategory => 'Category';

  @override
  String get fPwd => 'Person with disability (PwD)';

  @override
  String get fPwdType => 'PwD type and percentage';

  @override
  String get fExServiceman => 'Ex-serviceman';

  @override
  String get fDomicileState => 'Domicile state';

  @override
  String get fAadhaarLast4 => 'Aadhaar (last 4 digits only)';

  @override
  String get fAadhaarHint => 'Only the last 4 digits are stored';

  @override
  String get fBoard => 'Board';

  @override
  String get fRollNo => 'Roll number';

  @override
  String get fPassingYear => 'Passing year';

  @override
  String get fPercent => 'Percentage / CGPA';

  @override
  String get fStream => 'Stream / subjects';

  @override
  String get fDegree => 'Degree';

  @override
  String get fUniversity => 'University';

  @override
  String get fHeight => 'Height (cm)';

  @override
  String get fIdMark1 => 'Identification mark 1';

  @override
  String get fIdMark2 => 'Identification mark 2';

  @override
  String get optMale => 'Male';

  @override
  String get optFemale => 'Female';

  @override
  String get optTransgender => 'Transgender';

  @override
  String get optUnmarried => 'Unmarried';

  @override
  String get optMarried => 'Married';

  @override
  String get optDivorced => 'Divorced';

  @override
  String get optWidowed => 'Widowed';

  @override
  String get optYes => 'Yes';

  @override
  String get optNo => 'No';

  @override
  String get optGeneral => 'General (UR)';

  @override
  String get toolResize => 'Resize photo';

  @override
  String get toolResizeSub => 'Any size in px or cm, to a KB limit';

  @override
  String get toolImagesToPdf => 'Photos to PDF';

  @override
  String get toolImagesToPdfSub => 'Scan pages or pick photos';

  @override
  String get toolIdCopy => 'ID card copy';

  @override
  String get toolIdCopySub => 'Front and back on one A4';

  @override
  String get toolMerge => 'Merge PDFs';

  @override
  String get toolMergeSub => 'Join files in any order';

  @override
  String get toolOrganise => 'Edit PDF pages';

  @override
  String get toolOrganiseSub => 'Remove, reorder, rotate';

  @override
  String get toolCompress => 'Compress PDF';

  @override
  String get toolCompressSub => 'Shrink to a size like 200 KB';

  @override
  String get toolPdfToImages => 'PDF to images';

  @override
  String get toolPdfToImagesSub => 'Save each page as JPG';

  @override
  String get pickPhotoToResize => 'Pick a photo to resize';

  @override
  String get pickPhoto => 'Pick photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get pixels => 'Pixels';

  @override
  String get centimetres => 'Centimetres';

  @override
  String get widthCm => 'Width (cm)';

  @override
  String get widthPx => 'Width (px)';

  @override
  String get heightCm => 'Height (cm)';

  @override
  String get heightPx => 'Height (px)';

  @override
  String get keepProportions => 'Leave one blank to keep the proportions.';

  @override
  String get minKb => 'Min KB';

  @override
  String get maxKb => 'Max KB';

  @override
  String get thisIsA => 'This is a';

  @override
  String get kindAnyPhoto => 'Any photo (no clean-up)';

  @override
  String get kindPassport => 'Passport photo';

  @override
  String get kindSignature => 'Signature / thumb (whiten paper)';

  @override
  String get resizeButton => 'Resize';

  @override
  String get resizedPhoto => 'Resized photo';

  @override
  String originalInfo(int w, int h) {
    return 'Original: $w×$h px';
  }

  @override
  String get errMaxKb => 'Enter a maximum KB larger than the minimum';

  @override
  String get errCmNeeded => 'Enter width and height in cm';

  @override
  String get scanDocuments => 'Scan documents';

  @override
  String get scannerUnavailable =>
      'The document scanner is not available on this phone.';

  @override
  String get addPagesHint => 'Add pages with the camera or from your gallery';

  @override
  String get fileName => 'File name';

  @override
  String get pageSize => 'Page size';

  @override
  String get pageSizeFit => 'Fit to image';

  @override
  String get createPdf => 'Create PDF';

  @override
  String get pdfReady => 'PDF ready';

  @override
  String get idCopyIntro =>
      'Photograph the card on a dark surface, filling most of the frame. The PDF prints both sides at real card size on one A4 sheet.';

  @override
  String get tapToAddFront => 'Tap to add front';

  @override
  String get tapToAddBack => 'Tap to add back';

  @override
  String get createA4Copy => 'Create A4 copy';

  @override
  String get idCopyReady => 'ID copy ready to print';

  @override
  String get addPdfs => 'Add PDFs';

  @override
  String get mergeHint => 'Add two or more PDFs to join them';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get mergeButton => 'Merge into one PDF';

  @override
  String get mergedPdf => 'Merged PDF';

  @override
  String get couldNotOpenFile => 'Could not open a file.';

  @override
  String get openAPdf => 'Open a PDF';

  @override
  String get openAnotherPdf => 'Open another PDF';

  @override
  String get organiseHint =>
      'Open a PDF to remove, reorder or rotate its pages';

  @override
  String pagesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages kept',
      one: '1 page kept',
    );
    return '$_temp0';
  }

  @override
  String pagesRemoved(int count) {
    return '$count removed';
  }

  @override
  String get rotate => 'Rotate';

  @override
  String get removePage => 'Remove page';

  @override
  String get saveNewPdf => 'Save new PDF';

  @override
  String get editedPdf => 'Edited PDF';

  @override
  String get compressing => 'Compressing…';

  @override
  String get enterTarget => 'Enter a target size';

  @override
  String couldNotReachTarget(String target, String size) {
    return 'Could not get under $target. This is the smallest possible ($size). Remove pages to go smaller.';
  }

  @override
  String get alreadySmall =>
      'This PDF is already small; compressing did not make it smaller. Use the original.';

  @override
  String get compressHint => 'Choose a PDF to make it smaller';

  @override
  String get targetSize => 'Target size';

  @override
  String get level => 'Level';

  @override
  String get under => 'Under';

  @override
  String get compression => 'Compression';

  @override
  String get compressNote =>
      'Pages are saved as images, so text can no longer be selected. Fine for scans, certificates and marksheets.';

  @override
  String get compressButton => 'Compress';

  @override
  String get compressedPdf => 'Compressed PDF';

  @override
  String tryingLevel(String level) {
    return 'Trying: $level…';
  }

  @override
  String get levelLight => 'Light';

  @override
  String get levelMedium => 'Medium';

  @override
  String get levelStrong => 'Strong';

  @override
  String get levelSmallest => 'Smallest';

  @override
  String get pdfToImagesHint => 'Choose a PDF to save its pages as JPG images';

  @override
  String get qualitySmall => 'Small';

  @override
  String get qualityNormal => 'Normal';

  @override
  String get qualitySharp => 'Sharp';

  @override
  String get convertToJpg => 'Convert to JPG';

  @override
  String shareAllImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share all $count images',
      one: 'Share 1 image',
    );
    return '$_temp0';
  }

  @override
  String get onlyPhotosAndPdfs =>
      'Only photos and PDFs can be opened in ExamKit';

  @override
  String makePdfOfPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Make a PDF of $count photos',
      one: 'Make a PDF of 1 photo',
    );
    return '$_temp0';
  }

  @override
  String get saveToVault => 'Save to Vault';

  @override
  String get removeOrReorderPages => 'Remove or reorder pages';

  @override
  String get savePagesAsImages => 'Save pages as images';

  @override
  String get mergeWithOthers => 'Merge with other PDFs';

  @override
  String mergeNPdfs(int count) {
    return 'Merge $count PDFs';
  }

  @override
  String get whatToDo => 'What do you want to do?';

  @override
  String get saveThisPhotoAs => 'Save this photo as';

  @override
  String savedToVault(String doc) {
    return '$doc saved to Vault';
  }

  @override
  String get appLockOn => 'App lock is on';

  @override
  String get setBackupPassphrase => 'Set a backup passphrase';

  @override
  String get backupPassphrase => 'Backup passphrase';

  @override
  String get passphraseWarning =>
      'You will need this to restore. If you forget it, the backup cannot be opened by anyone, including us.';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get repeatPassphrase => 'Repeat passphrase';

  @override
  String get useAtLeast8 => 'Use at least 8 characters';

  @override
  String get passphrasesDontMatch => 'The two passphrases do not match';

  @override
  String get backupReady => 'Backup file ready';

  @override
  String get backupKeepNote =>
      'Keep it somewhere other than this phone: Google Drive, email to yourself, or a pen drive. It is encrypted with your passphrase.';

  @override
  String get backupFailed => 'Backup failed.';

  @override
  String get replaceDataTitle => 'Replace data on this phone?';

  @override
  String replaceDataBody(int count) {
    return 'Your profile and $count Vault documents will be replaced with the ones in this backup.';
  }

  @override
  String get restore => 'Restore';

  @override
  String get restored => 'Restored';

  @override
  String get deleteAllTitle => 'Delete all my data?';

  @override
  String get deleteAllBody =>
      'Your profile, Vault documents, generated files and app lock are removed from this phone. This cannot be undone.';

  @override
  String get deleteEverything => 'Delete everything';

  @override
  String get allDataDeleted => 'All data deleted';

  @override
  String get secSecurity => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockSub =>
      'Ask for a PIN when the app opens. Also hides the app in recent apps and blocks screenshots.';

  @override
  String get unlockFingerprint => 'Unlock with fingerprint';

  @override
  String get dataEncrypted => 'Your data is encrypted';

  @override
  String get dataEncryptedSub =>
      'Profile and Vault are stored encrypted on this phone with a key only this phone has.';

  @override
  String get secBackup => 'Backup';

  @override
  String get saveBackupFile => 'Save a backup file';

  @override
  String get saveBackupFileSub =>
      'Encrypted with a passphrase you choose. Restore it on any phone.';

  @override
  String get restoreBackup => 'Restore from a backup file';

  @override
  String get checkExamUpdates => 'Check for exam updates';

  @override
  String get checkExamUpdatesSub =>
      'Download the latest upload sizes for all exams';

  @override
  String get secPrivacy => 'Privacy';

  @override
  String get deleteAllData => 'Delete all my data';

  @override
  String get wrongPassphrase => 'Wrong passphrase, or the file was changed.';

  @override
  String get notABackup => 'This is not an ExamKit backup file.';

  @override
  String get updNotConfigured => 'Exam updates are not set up in this build.';

  @override
  String get updUnreachable => 'Could not reach the update server.';

  @override
  String updUpToDate(int count) {
    return 'Exam sizes are up to date ($count exams).';
  }

  @override
  String updUpdated(int count) {
    return 'Updated: $count exams.';
  }

  @override
  String get updFailed => 'Update failed. Keeping the current exam sizes.';

  @override
  String get account => 'Account';

  @override
  String get accountsOff =>
      'Sign-in is not set up in this version of the app. Everything else works without an account.';

  @override
  String get signInTitle => 'Sign in with Google';

  @override
  String get signInWhy =>
      'Optional. Signing in lets you back up your profile and Vault to the cloud and restore them on a new phone. Everything else works without an account.';

  @override
  String get loginTooMany => 'Too many attempts. Try again after some time.';

  @override
  String get noInternet => 'Could not connect. Check your internet connection.';

  @override
  String get somethingWrong => 'Something went wrong. Try again.';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get cloudBackup => 'Cloud backup';

  @override
  String get cloudBackupExplain =>
      'Your data is encrypted on this phone with your passphrase before upload. No one else can read it, including us. After that, changes are backed up when you leave the app.';

  @override
  String get turnOnCloudBackup => 'Turn on cloud backup';

  @override
  String lastBackup(String time) {
    return 'Last backup: $time';
  }

  @override
  String get notBackedUpYet => 'Not backed up yet';

  @override
  String get backUpNow => 'Back up now';

  @override
  String get backedUp => 'Backed up';

  @override
  String get nothingToBackUp =>
      'Nothing to back up yet. Fill your profile or add documents first.';

  @override
  String get cloudFoundTitle => 'Backup found';

  @override
  String cloudFoundBody(String date) {
    return 'There is a cloud backup from $date. Restore it to this phone? The profile and Vault on this phone will be replaced.';
  }

  @override
  String get notNow => 'Not now';

  @override
  String get restoreFromCloud => 'Restore from cloud backup';

  @override
  String get stopCloudBackup => 'Stop backing up from this phone';

  @override
  String get deleteCloudCopy => 'Delete cloud backup';

  @override
  String get deleteCloudCopyBody =>
      'The encrypted copy in the cloud is deleted. Data on this phone is not touched.';

  @override
  String get cloudCopyDeleted => 'Cloud backup deleted';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutBody =>
      'Your data stays on this phone. Cloud backup stops until you sign in again.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'Your cloud backup and your account are deleted. Data on this phone is not touched.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get cloudNotFound => 'No cloud backup found for this number.';

  @override
  String get cloudNeedsLogin =>
      'For safety, sign out and sign in again, then delete the account.';

  @override
  String get accountCardSignedOut => 'Back up to the cloud';

  @override
  String get accountCardSignedOutSub =>
      'Sign in with Google so a lost phone does not mean lost data';

  @override
  String get toolMyFiles => 'My files';

  @override
  String get toolMyFilesSub => 'Everything you made, ready to share again';

  @override
  String get toolAge => 'Age eligibility';

  @override
  String get toolAgeSub => 'Check the age limit with relaxation';

  @override
  String get toolPhotoSheet => 'Print photos on A4';

  @override
  String get toolPhotoSheetSub =>
      'As many copies as you need, at the real size';

  @override
  String get noFilesYet =>
      'Files you create appear here: exam kits, PDFs and resized photos.';

  @override
  String filesKeptNote(int days) {
    return 'Files are kept on this phone for $days days. Use Save to keep a copy longer.';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get deleteFileTitle => 'Delete this file?';

  @override
  String get fileDeleted => 'File deleted';

  @override
  String get open => 'Open';

  @override
  String get openProfile => 'Open Profile';

  @override
  String get ageNoDob => 'Add your date of birth in Profile first.';

  @override
  String get cutoffDate => 'Age counted on';

  @override
  String get minAgeLabel => 'Minimum age';

  @override
  String get maxAgeLabel => 'Upper age limit';

  @override
  String get maxAgeHelp =>
      'As in notifications: for \"20–30 years\", enter 30. You must not have turned 30 on the date above.';

  @override
  String ageOnDate(String date, int years, int months, int days) {
    return 'On $date your age is $years years, $months months, $days days.';
  }

  @override
  String get ageEligible => 'You are within the age limit';

  @override
  String get ageTooYoung => 'You are below the minimum age';

  @override
  String get ageTooOld => 'You are above the upper age limit';

  @override
  String bornFrom(String date) {
    return 'Born on or after $date';
  }

  @override
  String bornUntil(String date) {
    return 'Born on or before $date';
  }

  @override
  String relaxationApplied(int years) {
    return 'Includes $years years of relaxation for your category or disability';
  }

  @override
  String get exServicemanNote =>
      'Ex-servicemen get extra relaxation that depends on length of service. Check the notification.';

  @override
  String get ageDisclaimer =>
      'Age limits and dates change every cycle. Confirm with the official notification before applying.';

  @override
  String get checkAgeButton => 'Check';

  @override
  String get photoSheetIntro =>
      'Makes a page of identical photos at the real printed size. Print at 100% scale, not \"fit to page\".';

  @override
  String get vaultPhoto => 'Vault photo';

  @override
  String get photoSizeLabel => 'Photo size';

  @override
  String get sizePassport => 'Passport (35×45 mm)';

  @override
  String get sizeStamp => 'Stamp (25×35 mm)';

  @override
  String get sizeSquare => '2×2 inch (51×51 mm)';

  @override
  String get paper => 'Paper';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperPhoto => '4×6 inch photo print';

  @override
  String get addNameDate => 'Print name and date under the photo';

  @override
  String get createSheet => 'Create print sheet';

  @override
  String get sheetReady => 'Print sheet ready';

  @override
  String get ageFemale => 'Female candidate';

  @override
  String ageDomicile(String state) {
    return 'Domicile of $state';
  }

  @override
  String get ageDomicileHelp =>
      'Age relaxation is only for the state\'s domiciles; others get the general limits.';

  @override
  String get examsAll => 'All';

  @override
  String get examsNational => 'All India';

  @override
  String get noUploadsToMake =>
      'ExamKit can\'t make this exam\'s upload files yet. Follow the notes above.';

  @override
  String get docGroupExamUploads => 'For exam forms';

  @override
  String get docGroupIdentity => 'ID proof';

  @override
  String get docGroupEducation => 'Education';

  @override
  String get docGroupCategory => 'Category and residence';

  @override
  String get docGroupOther => 'Other';

  @override
  String docsAddedCount(int added, int total) {
    return '$added of $total added';
  }

  @override
  String get docAadhaar => 'Aadhaar card';

  @override
  String get docAadhaarHint =>
      'Both sides. Some forms ask for the front and back together.';

  @override
  String get docPan => 'PAN card';

  @override
  String get docPanHint => 'Front side';

  @override
  String get docVoterId => 'Voter ID card';

  @override
  String get docVoterIdHint => 'Both sides';

  @override
  String get docDrivingLicence => 'Driving licence';

  @override
  String get docDrivingLicenceHint => 'Needed for driver posts';

  @override
  String get docClass10 => 'Class 10 marksheet / certificate';

  @override
  String get docClass10Hint =>
      'Most exams take your date of birth only from this';

  @override
  String get docClass12 => 'Class 12 marksheet / certificate';

  @override
  String get docClass12Hint => 'Marksheet and pass certificate';

  @override
  String get docGraduation => 'Graduation degree / marksheets';

  @override
  String get docGraduationHint =>
      'Degree or provisional certificate, and the marksheets';

  @override
  String get docPostGraduation => 'Post-graduation degree / marksheets';

  @override
  String get docPostGraduationHint => 'If you have one';

  @override
  String get docCaste => 'Caste certificate';

  @override
  String get docCasteHint =>
      'SC, ST or OBC. In Bihar: EBC (Annexure-I) or BC (Annexure-II).';

  @override
  String get docNclCentral => 'OBC-NCL certificate (central format)';

  @override
  String get docNclCentralHint =>
      'For UPSC, SSC, banks, railways and NTA exams: Government of India format';

  @override
  String get docNclState => 'Non-creamy layer certificate (state format)';

  @override
  String get docNclStateHint =>
      'For state exams, e.g. BC/EBC non-creamy layer in Bihar';

  @override
  String get docEwsCentral => 'EWS certificate (central format)';

  @override
  String get docEwsCentralHint =>
      'Income and Asset Certificate in the Government of India format, for central exams';

  @override
  String get docEwsState => 'EWS certificate (state format)';

  @override
  String get docEwsStateHint => 'For state exams, in your state\'s own format';

  @override
  String get docIncome => 'Income certificate';

  @override
  String get docIncomeHint => 'Issued by your tehsil, circle or block office';

  @override
  String get docDomicile => 'Domicile / residence certificate';

  @override
  String get docDomicileHint =>
      'Needed for state reservation and age relaxation';

  @override
  String get docDisability => 'Disability certificate (UDID)';

  @override
  String get docDisabilityHint => 'For PwBD reservation and age relaxation';

  @override
  String get docOther => 'Other document';

  @override
  String get docOtherHint =>
      'Ex-servicemen, NCC, sports, hill-area or any other certificate';

  @override
  String get docRenewYearly =>
      'Usually must be issued in the current financial year. Check the notice.';

  @override
  String get docScanPages => 'Scan pages into one PDF';

  @override
  String get docChoosePdf => 'Choose a PDF';

  @override
  String get docView => 'View';

  @override
  String get docMakeSmaller => 'Make smaller';

  @override
  String get saveThisFileAs => 'Save this file as';

  @override
  String docIssuedOn(String date) {
    return 'Issued $date';
  }

  @override
  String get docSetIssueDate => 'Set issue date';

  @override
  String get docIssueDatePrompt => 'Date printed on the certificate';

  @override
  String docIssuedBeforeFy(String date) {
    return 'Issued before $date, so it may be too old for new notices. Check the notice.';
  }

  @override
  String get docNoIssueDate =>
      'Add the issue date to be warned when it\'s out of date.';

  @override
  String docsOutdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count may be out of date',
      one: '1 may be out of date',
    );
    return '$_temp0';
  }

  @override
  String docFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String docFileN(int n) {
    return 'File $n';
  }

  @override
  String get docAddAnother => 'Add another file';

  @override
  String get docCombinePdf => 'Combine into one PDF';

  @override
  String get docMoveUp => 'Move up';

  @override
  String get docMoveDown => 'Move down';

  @override
  String get docDragToReorder => 'Drag to change the order';

  @override
  String get editPage => 'Edit page';

  @override
  String get done => 'Done';

  @override
  String get dragCornersHint =>
      'Drag the corners onto the edges of the document';

  @override
  String get edgesNotFound =>
      'No edges found. Drag the corners onto the document yourself.';

  @override
  String get autoDetectEdges => 'Auto-detect edges';

  @override
  String get wholePhoto => 'Whole photo';

  @override
  String get cropTab => 'Crop';

  @override
  String get filterTab => 'Filter';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterEnhanced => 'Enhanced';

  @override
  String get filterGrayscale => 'Greyscale';

  @override
  String get filterBlackWhite => 'Black & white';

  @override
  String get scanWithCamera => 'Scan with camera';

  @override
  String get scanWithCameraHint =>
      'Finds the edges, straightens and cleans up each page';

  @override
  String get choosePhotos => 'Choose photos';

  @override
  String get addPages => 'Add pages';

  @override
  String get tapPageToEdit =>
      'Tap a page to crop, rotate or change its look. Drag ⋮⋮ to reorder.';

  @override
  String get edgesFoundAdjust =>
      'Edges found and cropped. Tap a page to adjust.';

  @override
  String get editPages => 'Edit pages';

  @override
  String get startNewPdf => 'New PDF';

  @override
  String get pdfSettings => 'PDF settings';

  @override
  String get makeAnotherCopy => 'Make another copy';

  @override
  String get gotIt => 'Got it';

  @override
  String get undo => 'Undo';

  @override
  String get allow => 'Allow';

  @override
  String get reload => 'Reload';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get copyLink => 'Copy link';

  @override
  String get copyPanel => 'Copy details';

  @override
  String get copyPanelHelp =>
      'Tap a value to copy it, then paste it into the form.';

  @override
  String get toolFillTitle => 'Fill forms';

  @override
  String get toolFillSubtitle =>
      'Open an official portal and fill it from your profile';

  @override
  String get fillInExamKit => 'Fill the form in ExamKit';

  @override
  String get fillThisPage => 'Fill this page';

  @override
  String get fillNotOfficial => 'Not an official site';

  @override
  String get fillOnlyOfficial =>
      'ExamKit fills forms only on official government and exam-body sites, to keep your details safe.';

  @override
  String get fillNoFields =>
      'No form fields on this page. Open the application form first.';

  @override
  String get fillProfileEmpty =>
      'Your profile is empty. Add your details in Profile first.';

  @override
  String get fillNothingToDo =>
      'Nothing new to fill here. Fields already filled were left as they are.';

  @override
  String get fillFailed =>
      'Could not read this page. Use Copy details instead.';

  @override
  String fillDone(int n) {
    return 'Filled $n fields';
  }

  @override
  String get fillCheckBeforeSubmit =>
      'Filled fields are outlined in green. Check each one before you submit. ExamKit never submits for you.';

  @override
  String get fillChooseYourself => 'Choose these yourself:';

  @override
  String get fillOverwrite => 'Fill again, replacing values';

  @override
  String get fillPickFile => 'Choose a file to upload';

  @override
  String get fillFromKit => 'From this exam\'s kit';

  @override
  String get fillNoKitYet =>
      'No kit made for this exam yet. Make one from the exam page.';

  @override
  String get fillOtherFile => 'Other';

  @override
  String get fillChooseFromPhone => 'Choose from phone';

  @override
  String get fillCameraTitle => 'Allow camera?';

  @override
  String fillCameraBody(String site) {
    return '$site wants to use the camera, for example to take a live photo.';
  }

  @override
  String get fillIntroTitle => 'How form filling works';

  @override
  String get fillIntro1 => 'Log in and open the application form as usual.';

  @override
  String get fillIntro2 =>
      'Tap Fill this page. Your profile details go into the matching boxes.';

  @override
  String get fillIntro3 =>
      'Check every value. Captcha, OTP, declarations and the submit button are always left to you.';

  @override
  String get fillIntro4 =>
      'It works only on official sites. Your details never leave your phone.';

  @override
  String get portalsNational => 'National exams';

  @override
  String get portalsState => 'State exams';

  @override
  String get portalSearch => 'Search portals';

  @override
  String get portalOpenOther => 'Open another official site';

  @override
  String get portalUrlHint => 'https://….gov.in';

  @override
  String get portalOpen => 'Open';

  @override
  String get remindersChannel => 'Certificate expiry';

  @override
  String get remindersChannelSub =>
      'Reminders before an income, EWS or NCL certificate lapses';

  @override
  String reminderSoonTitle(String doc, String date) {
    return '$doc is valid till $date';
  }

  @override
  String get reminderSoonBody =>
      'Apply for a new one now so it\'s ready for your next form.';

  @override
  String reminderExpiredTitle(String doc) {
    return '$doc has lapsed';
  }

  @override
  String reminderExpiredBody(String date) {
    return 'It was valid till $date. Get a new one before you apply.';
  }

  @override
  String get remindersSetting => 'Reminders';

  @override
  String get remindersSettingSub =>
      'Application dates you track, and certificates in the Vault before they lapse';

  @override
  String docsExpireSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lapse soon',
      one: '1 lapses soon',
    );
    return '$_temp0';
  }

  @override
  String docExpiredOn(String date) {
    return 'Lapsed on $date';
  }

  @override
  String docDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'last day today',
    );
    return '$_temp0';
  }

  @override
  String docValidTill(String date) {
    return 'Valid till $date';
  }

  @override
  String get docSetValidUntil => 'Set valid-till date';

  @override
  String get docClearValidUntil => 'Remove valid-till date';

  @override
  String get docValidUntilPrompt =>
      'Valid till (as printed on the certificate)';

  @override
  String get homeCertsLapsing => 'Certificates to renew';

  @override
  String get ocrTitle => 'Fill from a document';

  @override
  String get ocrProfileCard => 'Fill from Aadhaar or marksheet';

  @override
  String get ocrProfileCardSub =>
      'Take a photo; check each detail before it\'s saved';

  @override
  String get ocrReadIntoProfile => 'Read details into profile';

  @override
  String get ocrChooseDoc => 'Which document?';

  @override
  String get ocrReadsAadhaar =>
      'Name, date of birth, gender, address, last 4 digits';

  @override
  String get ocrReadsMarksheet =>
      'Board, roll number, year, marks, parents\' names';

  @override
  String get ocrPhotoTips =>
      'Lay it flat in good light, with the whole page in the frame and no glare.';

  @override
  String get ocrFromVault => 'From the Vault';

  @override
  String get ocrNewPhotoOrPdf => 'Take a photo or choose a file';

  @override
  String get ocrNewPhotoOrPdfSub =>
      'Camera, gallery, scanner or a PDF (DigiLocker PDFs work best)';

  @override
  String get ocrReading => 'Reading the document on your phone…';

  @override
  String get ocrPrivacy =>
      'Read on your phone; nothing is uploaded. From Aadhaar only the last 4 digits are kept.';

  @override
  String get ocrCheckEach =>
      'Check each value against the document. Edit anything read wrongly; untick what you don\'t want.';

  @override
  String get ocrAlreadyInProfile => 'Already in your profile';

  @override
  String ocrReplaces(String value) {
    return 'Replaces: $value';
  }

  @override
  String ocrAddToProfile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count details',
      one: 'Add 1 detail',
      zero: 'Save',
    );
    return '$_temp0';
  }

  @override
  String ocrSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count details to your profile',
      one: 'Added 1 detail to your profile',
      zero: 'Saved',
    );
    return '$_temp0';
  }

  @override
  String ocrAlsoSaveToVault(String doc) {
    return 'Also keep this $doc in the Vault';
  }

  @override
  String get ocrNothingFound =>
      'No details could be read. Try a sharper photo in good light, or a DigiLocker PDF.';

  @override
  String get ocrTryAgain => 'Try another photo';

  @override
  String get ocrShowText => 'Show the text that was read';

  @override
  String get ocrFailed => 'Couldn\'t read this file. Try a photo instead.';

  @override
  String get ocrLockedPdf =>
      'This PDF is locked. Enter its password, or use a photo instead.';

  @override
  String get ocrPdfPassword => 'PDF password';

  @override
  String get ocrPdfPasswordHint =>
      'For e-Aadhaar: the first 4 letters of your name in capitals, then your birth year (e.g. RAHU2001).';

  @override
  String get myApplications => 'My applications';

  @override
  String get trackAnExam => 'Track an exam';

  @override
  String get trackerEmpty =>
      'Keep every application in one place: application number, fee, last date, admit card and exam date, with reminders. Tap Track an exam to start.';

  @override
  String get feePaid => 'Fee paid';

  @override
  String get feeNotPaid => 'Fee not paid';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String appNoShort(String no) {
    return 'Application no. $no';
  }

  @override
  String trackOtherExam(String name) {
    return 'Track \"$name\" (not in the list)';
  }

  @override
  String get deleteApplication => 'Delete application';

  @override
  String deleteApplicationBody(String name) {
    return 'Delete $name and its files from this phone? This doesn\'t affect the application on the portal.';
  }

  @override
  String get applicationNotFound => 'This application was deleted.';

  @override
  String get copy => 'Copy';

  @override
  String get openExamPage => 'Open exam page';

  @override
  String get applicationYear => 'Year';

  @override
  String get openPortal => 'Open portal';

  @override
  String get applicationStatus => 'Status';

  @override
  String get applicationNumbers => 'Numbers';

  @override
  String get applicationNo => 'Application number';

  @override
  String get registrationNo => 'Registration / OTR number';

  @override
  String get registrationNoHelp =>
      'One Time Registration ID, if the portal uses one (UPSC, SSC, state PSCs)';

  @override
  String get passwordHint => 'Password hint';

  @override
  String get passwordHintHelp =>
      'Only a hint to help you remember, never the password itself';

  @override
  String get fee => 'Fee';

  @override
  String get feeAmount => 'Amount (₹)';

  @override
  String get transactionId => 'Transaction / reference ID';

  @override
  String get importantDates => 'Important dates';

  @override
  String get importantDatesHelp =>
      'Add the dates from the notification. You\'ll be reminded before each one.';

  @override
  String get addDate => 'Add date';

  @override
  String get resultNote => 'Result (qualified, marks, rank…)';

  @override
  String get applicationFiles => 'Files';

  @override
  String get addApplicationFile =>
      'Add confirmation page, receipt or admit card';

  @override
  String get notes => 'Notes';

  @override
  String get trackerPrivacy =>
      'Saved encrypted on this phone, and in your backup if you use one.';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications',
      one: '1 application',
    );
    return '$_temp0';
  }

  @override
  String get openMyApplication => 'Open my application';

  @override
  String get trackThisApplication => 'Track this application';

  @override
  String get comingUp => 'Coming up';

  @override
  String get seeAll => 'See all';

  @override
  String get saveToTracker => 'Save to my applications';

  @override
  String get kdLastDate => 'Last date to apply';

  @override
  String get kdFeeLastDate => 'Last date for fee';

  @override
  String get kdCorrectionFrom => 'Correction window opens';

  @override
  String get kdCorrectionTill => 'Correction window closes';

  @override
  String get kdAdmitCard => 'Admit card release';

  @override
  String get kdExamDate => 'Exam date';

  @override
  String get kdAnswerKey => 'Answer key';

  @override
  String get kdResult => 'Result';

  @override
  String get stPlanned => 'Planning to apply';

  @override
  String get stApplied => 'Applied';

  @override
  String get stAdmitCard => 'Admit card out';

  @override
  String get stAppeared => 'Exam given';

  @override
  String get stResult => 'Result out';

  @override
  String get fkConfirmation => 'Confirmation page';

  @override
  String get fkFeeReceipt => 'Fee receipt';

  @override
  String get fkAdmitCard => 'Admit card';

  @override
  String get fkOther => 'Other file';

  @override
  String reminderAppTitle(String exam, String what) {
    return '$exam: $what';
  }

  @override
  String reminderAppEarly(String date) {
    return 'In 3 days, on $date. Don\'t wait for the last day; portals slow down.';
  }

  @override
  String reminderAppToday(String date) {
    return 'Today, $date.';
  }

  @override
  String get reminderExamEve =>
      'Tomorrow. Keep your admit card, original photo ID and photos ready, and check the reporting time.';

  @override
  String get reminderExamDay =>
      'Today. Carry your admit card and original photo ID, and reach before the gate closes. All the best!';

  @override
  String get remindersAppChannel => 'Application dates';

  @override
  String get remindersAppChannelSub =>
      'Last dates, admit card, exam day and results for the exams you track';

  @override
  String get notices => 'Exam notices';

  @override
  String get noticesFollowing => 'Following';

  @override
  String get noticesAll => 'All';

  @override
  String get noticesNone => 'No notices yet.';

  @override
  String get noticesNoneFollowing =>
      'Follow an exam, or track an application, to see its notices here.';

  @override
  String get noticeNew => 'New';

  @override
  String get noticeTentative => 'Tentative';

  @override
  String get noticeTentativeHelp =>
      'Dates can change. Check the official notice.';

  @override
  String get noticeSource => 'Official notice';

  @override
  String noticePublished(String date) {
    return 'Published $date';
  }

  @override
  String get noticeReferenceOnly =>
      'For reference: these dates aren\'t added to your application.';

  @override
  String get followExam => 'Follow';

  @override
  String get followingExam => 'Following';

  @override
  String get followHelp => 'Get reminders for last dates from official notices';

  @override
  String get followedViaApplication =>
      'Followed while you track this application';

  @override
  String get feedUpdated => 'Notices updated';

  @override
  String get feedUpToDate => 'Notices are up to date';

  @override
  String get feedOffline =>
      'Couldn\'t check for new notices. Try again when you\'re online.';

  @override
  String get feedNotConfigured =>
      'This build shows the notices it shipped with.';

  @override
  String get officialDatesTitle => 'Official dates';

  @override
  String get officialDatesBody =>
      'The official notice has dates that aren\'t in your application:';

  @override
  String officialDateYours(String date) {
    return 'yours: $date';
  }

  @override
  String get useOfficialDates => 'Use official dates';

  @override
  String get officialDatesApplied => 'Official dates added';

  @override
  String get homeNewNotices => 'New exam notices';

  @override
  String get nkCalendar => 'Annual calendar';

  @override
  String get nkNotification => 'Notification';

  @override
  String get nkDates => 'Schedule';

  @override
  String get nkCorrection => 'Correction window';

  @override
  String get nkAdmitCard => 'Admit card';

  @override
  String get nkAnswerKey => 'Answer key';

  @override
  String get nkResult => 'Result';

  @override
  String get nkOther => 'Notice';

  @override
  String get fillAuto => 'Fill automatically';

  @override
  String get rememberTitle => 'Remember for next forms';

  @override
  String get rememberHelp =>
      'You typed these yourself. ExamKit can fill the same questions on other official forms. They are kept encrypted with your profile.';

  @override
  String get rememberToProfile => 'Goes into your profile';

  @override
  String get rememberDiscard => 'Don\'t save';

  @override
  String rememberSaved(int n) {
    return 'Saved $n answers';
  }

  @override
  String get fillAttachTitle => 'Attach from your kit:';

  @override
  String get fillAttach => 'Attach files';

  @override
  String fillAttached(int n) {
    return 'Attached $n files. Check the preview on the page.';
  }

  @override
  String get savedAnswersTitle => 'Saved form answers';

  @override
  String savedAnswersSub(int n) {
    return '$n answers for questions not in your profile';
  }

  @override
  String get savedAnswersHelp =>
      'Answers you typed on official portals. ExamKit fills the same questions on other forms.';

  @override
  String get savedAnswersEmpty =>
      'Nothing saved yet. When you type an answer on a portal that isn\'t in your profile, ExamKit offers to remember it.';

  @override
  String get savedAnswersDeleteAll => 'Delete all saved answers';

  @override
  String get editAnswer => 'Edit answer';

  @override
  String get secPostGraduation => 'Post-graduation';

  @override
  String get fReligion => 'Religion';

  @override
  String get optHindu => 'Hindu';

  @override
  String get optMuslim => 'Muslim';

  @override
  String get optChristian => 'Christian';

  @override
  String get optSikh => 'Sikh';

  @override
  String get optBuddhist => 'Buddhist';

  @override
  String get optJain => 'Jain';

  @override
  String get optParsi => 'Parsi';

  @override
  String get optOther => 'Other';

  @override
  String get jobsTitle => 'Latest jobs';

  @override
  String get jobsOpenNow => 'Open now';

  @override
  String get jobsUpcoming => 'Upcoming';

  @override
  String get jobsEmpty =>
      'Nothing here right now. Pull down to check for new notices.';

  @override
  String get jobsOfficialOnly =>
      'Every job comes from the recruiting body\'s own notice. Apply opens the official site.';

  @override
  String get jobsMyState => 'My state + all-India';

  @override
  String jobPosts(int n) {
    return '$n posts';
  }

  @override
  String jobClosesIn(int n) {
    return 'Open · $n days left';
  }

  @override
  String get jobLastDayToday => 'Open · last day today';

  @override
  String get jobOpen => 'Open';

  @override
  String jobOpensOn(String date) {
    return 'Opens $date';
  }

  @override
  String jobLastDate(String date) {
    return 'Last date $date';
  }

  @override
  String get jobFee => 'Fee';

  @override
  String get jobApply => 'Apply';

  @override
  String get jobApplied => 'Applied';

  @override
  String get fitLikely => 'Likely eligible';

  @override
  String get fitTooYoung => 'Too young on the cutoff date';

  @override
  String get fitTooOld => 'Over the age limit';

  @override
  String get fitQualification => 'Needs a higher qualification';

  @override
  String get fitNeedDob => 'Add your date of birth to check age';

  @override
  String get fitHint =>
      'A hint from your profile. Confirm in the official notice.';

  @override
  String get applyChecklistTitle => 'Before you open the form';

  @override
  String get applyProfileReady =>
      'Your profile has what forms usually ask for.';

  @override
  String applyProfileMissing(String fields) {
    return 'Empty in your profile: $fields';
  }

  @override
  String get applyFillProfile => 'Fill profile';

  @override
  String get applyKitReady => 'Photo and signature kit for this exam is ready.';

  @override
  String get applyKitMissing => 'No photo and signature kit for this exam yet.';

  @override
  String get applyMakeKit => 'Make kit';

  @override
  String get applyNoAutofill =>
      'ExamKit can\'t fill in this website\'s form. Keep your profile open and type your details yourself.';

  @override
  String get applyOtrNote =>
      'This notice needs One Time Registration (OTR) first. Register on the same site, then apply.';

  @override
  String get applyOpenForm => 'Open the form';

  @override
  String get applyDidSubmit => 'Did you submit the form?';

  @override
  String get applyDidSubmitBody =>
      'ExamKit adds it to My applications with the official dates and reminds you.';

  @override
  String get applyYesSubmitted => 'Yes, submitted';

  @override
  String get applyNotYet => 'Not yet';

  @override
  String get applyTrackedApplied => 'Added to My applications as Applied';

  @override
  String get applyTrackedPlanned =>
      'Added to My applications. You\'ll be reminded before the last date.';

  @override
  String homeJobsOpen(int n) {
    return 'Jobs open now: $n';
  }

  @override
  String loginNotSetUp(String code) {
    return 'Sign-in is not set up for this app yet ($code). Try again later.';
  }

  @override
  String get welcomeTitle => 'Welcome to ExamKit';

  @override
  String get welcomeSubtitle =>
      'Sign in with your Google account to keep your profile, documents and applications safe.';

  @override
  String get welcomeSkipWarning =>
      'You can skip and use everything without an account. But then your profile, documents and applications are kept only on this phone: if you uninstall the app, clear its data, or lose or change the phone, they are gone for good.';

  @override
  String get welcomeSkip => 'Skip for now';

  @override
  String get goalsTitle => 'What are you preparing for?';

  @override
  String get goalsHint =>
      'Pick one or more. Jobs and official notices for these show first; you can change this any time.';

  @override
  String get goalsPickOne => 'Pick at least one';

  @override
  String goalsContinue(int n) {
    return 'Continue ($n selected)';
  }

  @override
  String get goalsEdit => 'Change my goals';

  @override
  String get goalsAsk =>
      'Tell us what you are preparing for, to see matching jobs first';

  @override
  String get goalsMine => 'My exam goals';

  @override
  String get jobsMyGoals => 'My goals';

  @override
  String get goalGroupEntrance => 'Entrance exams';

  @override
  String get goalGroupGovernment => 'Government jobs';

  @override
  String get goalJee => 'JEE (Engineering)';

  @override
  String get goalNeet => 'NEET UG (Medical)';

  @override
  String get goalNeetPg => 'NEET PG';

  @override
  String get goalCuet => 'CUET (UG)';

  @override
  String get goalClat => 'CLAT (Law)';

  @override
  String get goalCat => 'CAT (MBA)';

  @override
  String get goalGate => 'GATE';

  @override
  String get goalUpsc => 'UPSC Civil Services';

  @override
  String get goalStatePsc => 'State PSC / PCS';

  @override
  String get goalSsc => 'SSC (CGL, CHSL, GD)';

  @override
  String get goalRailways => 'Railways (RRB)';

  @override
  String get goalBanking => 'Banking (IBPS, SBI, RBI)';

  @override
  String get goalPolice => 'Police (Constable, SI)';

  @override
  String get goalDefence => 'Defence (NDA, CDS, Agniveer)';

  @override
  String get goalTeaching => 'Teaching (TET, CTET)';

  @override
  String get goalJudiciary => 'Judiciary (PCS-J)';

  @override
  String get goalAgriculture => 'Agriculture (ICAR, ASRB)';

  @override
  String get goalStateJobs => 'Other state govt jobs';

  @override
  String homeHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeHelloAnon => 'Hello!';

  @override
  String get homeHeroSub =>
      'Keep your details and documents ready for every form.';

  @override
  String get homeForYou => 'For you';

  @override
  String get toolsGroupForms => 'Forms and files';

  @override
  String get toolsGroupPhotos => 'Photo, signature and ID';

  @override
  String get toolsGroupPdf => 'PDF tools';

  @override
  String get profileDetails => 'Your details';

  @override
  String get profileMore => 'More';

  @override
  String get vaultCertificates => 'Certificates and ID proofs';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signInGoogleNote =>
      'We only see your name and email address. We never post anything or read your mail.';

  @override
  String get backupSetupTitle => 'Keep your data safe';

  @override
  String get backupSetupSub =>
      'Set a backup passphrase. ExamKit then backs up your profile, documents and applications by itself, encrypted on this phone before upload.';

  @override
  String backupSetupRestoreSub(String date) {
    return 'Your account has a backup from $date. Enter its passphrase to bring everything back to this phone.';
  }

  @override
  String get backupSkipTitle => 'Skip backup?';

  @override
  String get backupSkipBody =>
      'Without backup, uninstalling the app or losing this phone deletes your profile, documents and applications. You can turn it on later from Profile, then Account.';

  @override
  String get backupSkipConfirm => 'Skip anyway';

  @override
  String get homeNotBackedUp =>
      'You are signed in, but your data is not backed up yet. If you uninstall the app or lose this phone, it is gone.';

  @override
  String get sizeStampSmall => 'Small stamp (20×25 mm)';

  @override
  String get photoHowMany => 'How many photos';

  @override
  String photoCountOf(int count, int max) {
    return '$count of $max that fit';
  }

  @override
  String get createPhoto => 'Make photo';

  @override
  String get photoReady => 'Photo ready';

  @override
  String get toolConvert => 'Change photo format';

  @override
  String get toolConvertSub => 'JPG, PNG, WebP, PDF and more';

  @override
  String convertSource(String format, String size) {
    return 'Now: $format, $size';
  }

  @override
  String get convertTo => 'Convert to';

  @override
  String convertQuality(int q) {
    return 'Quality: $q%';
  }

  @override
  String get convertNoTransparency =>
      'This format has no see-through parts: they become white.';

  @override
  String get convertButton => 'Convert';

  @override
  String get convertReady => 'Converted file ready';

  @override
  String get toolSignature => 'E-signature';

  @override
  String get toolSignatureSub => 'Sign with your finger, get a clean signature';

  @override
  String get sigHint =>
      'Sign inside the box. Turn the phone sideways for more room.';

  @override
  String get sigUndo => 'Undo';

  @override
  String get sigClear => 'Clear';

  @override
  String get sigInk => 'Ink';

  @override
  String get sigInkBlack => 'Black';

  @override
  String get sigInkBlue => 'Blue';

  @override
  String get sigTransparent => 'See-through background (PNG)';

  @override
  String get sigEmpty => 'Sign in the box first.';

  @override
  String get sigMake => 'Make signature file';

  @override
  String get sigReady => 'Signature ready';

  @override
  String get sigSaveVault => 'Use as my Vault signature';

  @override
  String get sigResize => 'Resize for a form';

  @override
  String get sigNote =>
      'Many exams want a signature on paper, photographed. Check the notice; for those, use the Vault signature scan instead.';

  @override
  String get docReadingDates => 'Reading the dates on the certificate…';

  @override
  String get docDatesFound => 'Dates read from the certificate';

  @override
  String docFoundValidPrinted(String date) {
    return 'Valid till $date (printed on it)';
  }

  @override
  String get docDatesCheck => 'Check them against the certificate.';

  @override
  String get docDatesOk => 'Correct';

  @override
  String get docDatesChange => 'Change date';

  @override
  String get docIssueNotRead =>
      'Could not read the issue date. Pick the date printed on the certificate.';

  @override
  String docValidTillEstimate(String date) {
    return 'Valid till $date (estimate)';
  }

  @override
  String get docValidityEstimateNote =>
      'No validity is printed, so it is estimated as the financial year it was issued in. Each exam notice says which issue dates it accepts: check it.';

  @override
  String get docReadDates => 'Read dates from certificate';

  @override
  String get toolPhotoMaker => 'Passport & stamp photo maker';

  @override
  String get toolPhotoMakerSub => 'Crop, white background, edit, add signature';

  @override
  String get makerTabCrop => 'Crop';

  @override
  String get makerTabAdjust => 'Adjust';

  @override
  String get makerTabBackground => 'Background';

  @override
  String get makerTabExtras => 'Extras';

  @override
  String get makerCropHint =>
      'Drag and pinch the photo to place your face in the frame.';

  @override
  String get makerRotate => 'Rotate';

  @override
  String get makerFlip => 'Mirror';

  @override
  String get makerStraighten => 'Straighten';

  @override
  String get makerReset => 'Reset';

  @override
  String get adjExposure => 'Exposure';

  @override
  String get adjBrilliance => 'Brilliance';

  @override
  String get adjBrightness => 'Brightness';

  @override
  String get adjContrast => 'Contrast';

  @override
  String get adjHighlights => 'Highlights';

  @override
  String get adjShadows => 'Shadows';

  @override
  String get adjSaturation => 'Saturation';

  @override
  String get adjWarmth => 'Warmth';

  @override
  String get bgOriginal => 'Original';

  @override
  String get bgWhite => 'White';

  @override
  String get bgOffWhite => 'Off-white';

  @override
  String get bgLightBlue => 'Light blue';

  @override
  String get bgLightGrey => 'Light grey';

  @override
  String get bgFinding => 'Finding you in the photo…';

  @override
  String get bgNeedsDownload =>
      'The background tool downloads once through Google Play services. Connect to the internet, wait a minute and try again.';

  @override
  String get bgNoPerson =>
      'Could not find a person in this photo. Use a photo of your face and shoulders.';

  @override
  String get bgHint =>
      'Done on your phone. Check the edges around your hair. Most notices ask for a plain white or light background.';

  @override
  String get borderLabel => 'Border';

  @override
  String get borderNone => 'None';

  @override
  String get borderBlack => 'Black line';

  @override
  String get borderGrey => 'Grey line';

  @override
  String get makerNameLabel => 'Name';

  @override
  String get makerDateLabel => 'Date';

  @override
  String get makerSignature => 'Add my signature below the photo';

  @override
  String get makerSigVault => 'Vault signature';

  @override
  String get makerSigPick => 'Choose image';

  @override
  String get makerSigNone =>
      'No signature in the Vault yet. Choose an image, or make one with E-signature.';

  @override
  String get makerUseVault => 'Use as my Vault photo';

  @override
  String get makerPrint => 'Print on A4';

  @override
  String get printFromMade => 'Made in ExamKit';

  @override
  String get printNoneMade => 'No photos made yet. Use the photo maker first.';

  @override
  String get printReadyMade =>
      'Already made to size: printed as it is, without cropping.';

  @override
  String get unlockApp => 'Unlock ExamKit';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get wrongPin => 'Wrong PIN';

  @override
  String tooManyTries(int seconds) {
    return 'Too many tries. Wait $seconds s';
  }

  @override
  String get setPin => 'Set PIN';

  @override
  String get choosePin => 'Choose a 4-digit PIN';

  @override
  String get enterPinAgain => 'Enter the PIN again';

  @override
  String get pinsDidNotMatch => 'PINs did not match. Start again.';

  @override
  String get toolSignPdf => 'Sign a PDF';

  @override
  String get toolSignPdfSub => 'Put your signature on a form or declaration';

  @override
  String get signPdfHint =>
      'Open a PDF, then put your signature on the pages that need it. Everything stays on your phone.';

  @override
  String get signPdfNoSignature =>
      'No signature yet. Draw one, or use a photo of your signature.';

  @override
  String get signPdfUsingVault => 'Using the signature saved in your Vault';

  @override
  String get signPdfUsingPicked => 'Using the signature you picked';

  @override
  String get signPdfDraw => 'Draw signature';

  @override
  String get signPdfPickImage => 'Use a photo';

  @override
  String signPdfPageOf(int n, int total) {
    return 'Page $n of $total';
  }

  @override
  String get signPdfPlaceHere => 'Sign this page';

  @override
  String get signPdfRemove => 'Remove from this page';

  @override
  String get signPdfDragHint =>
      'Drag the signature into place. Use the slider to change its size.';

  @override
  String get signPdfSize => 'Size';

  @override
  String signPdfSignedPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Signed on $count pages',
      one: 'Signed on 1 page',
      zero: 'Not signed on any page yet',
    );
    return '$_temp0';
  }

  @override
  String get signPdfSave => 'Save signed PDF';

  @override
  String get signPdfNothingPlaced =>
      'Put the signature on at least one page first.';

  @override
  String get signedPdf => 'Signed PDF';

  @override
  String get signPdfNote =>
      'Signed pages are saved as pictures; the other pages stay as they were.';

  @override
  String get toolMaskAadhaar => 'Masked Aadhaar';

  @override
  String get toolMaskAadhaarSub =>
      'Hide the first 8 digits before you share it';

  @override
  String get maskHint =>
      'Pick a photo of your Aadhaar or the e-Aadhaar PDF. The first 8 digits are hidden on your phone; nothing is uploaded.';

  @override
  String get maskPickPhoto => 'Aadhaar photo';

  @override
  String get maskPickPdf => 'e-Aadhaar PDF';

  @override
  String get maskFromVault => 'From Vault';

  @override
  String get maskFinding => 'Finding the Aadhaar number…';

  @override
  String get maskFoundNone =>
      'No Aadhaar number was found. Drag on the picture to cover it yourself.';

  @override
  String maskFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas hidden.',
      one: '1 area hidden.',
    );
    return '$_temp0 Check that every copy of the number is covered.';
  }

  @override
  String get maskEditHint =>
      'Drag on the picture to add a black box. Tap a box to remove it.';

  @override
  String get maskQrNote =>
      'The QR code is not hidden. On older Aadhaar cards it holds the full number, so cover it too if you are unsure.';

  @override
  String get maskMake => 'Make masked copy';

  @override
  String get sharedFileUnreadable =>
      'Could not open this file. Save it to your phone first, then try again.';

  @override
  String get fileDownloading =>
      'Getting the file… Files from Google Drive download first.';

  @override
  String get docChooseFile => 'Choose a file (PDF or photo)';

  @override
  String get imageChooseFile => 'Choose a file (Drive or phone)';

  @override
  String jobAdvtNo(String no) {
    return 'Advt. No. $no';
  }

  @override
  String get jobPay => 'Pay';

  @override
  String get jobTypePermanent => 'Permanent';

  @override
  String get jobTypeContract => 'Contract';

  @override
  String get jobTypeApprentice => 'Apprenticeship';

  @override
  String noticeUpdatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String get noticeUpdatedBy =>
      'Changed by a later notice. The dates shown include the change.';

  @override
  String noticeUpdates(String title) {
    return 'Changes an earlier notice: $title';
  }

  @override
  String get notAPdf => 'This file is not a PDF.';

  @override
  String get onPhone => 'On phone';

  @override
  String get statComplete => 'Complete';

  @override
  String get statInProgress => 'In progress';

  @override
  String statFields(int filled, int total) {
    return '$filled/$total fields';
  }

  @override
  String get statReady => 'Ready';

  @override
  String statLeft(int n) {
    return '$n left';
  }

  @override
  String get statAdded => 'Added';

  @override
  String get officialSourcesOnly => 'Official sources only';

  @override
  String homeMatchedTo(String goals) {
    return 'Matched to $goals';
  }

  @override
  String get examsHeaderSub =>
      'Official exam dates, and photo and signature sizes.';

  @override
  String get toolsHeaderSub =>
      'Photos, signatures and PDFs, ready for any form.';

  @override
  String get searchTools => 'Search tools';

  @override
  String get toolsAll => 'All tools';

  @override
  String get noToolFound => 'No tool matches your search.';

  @override
  String get mostUsed => 'Most used';

  @override
  String vaultReadyOf(int ready, int total) {
    return '$ready of $total ready';
  }

  @override
  String get profileTapToEdit => 'Tap to edit';

  @override
  String get profileComplete => 'Profile complete';

  @override
  String fieldsOf(int filled, int total) {
    return '$filled of $total';
  }

  @override
  String get languageSheetSub => 'Works offline in 6 languages';

  @override
  String get languageNote =>
      'Menus and guides switch right away. Your saved profile stays in English, as official forms need.';

  @override
  String get onPhoneTitle => 'Stored encrypted on your phone';

  @override
  String get onPhoneBody =>
      'Your profile and documents are kept encrypted on this phone. Nothing is uploaded unless you turn on backup.';

  @override
  String get featBackupTitle => 'Encrypted cloud backup';

  @override
  String get featBackupSub => 'Optional. Get everything back on a new phone.';

  @override
  String get featToolsTitle => 'Photo, signature and PDF tools';

  @override
  String get featToolsSub =>
      'Resize and compress to the exact KB limit, offline.';

  @override
  String get featRemindersTitle => 'Deadline reminders';

  @override
  String get featRemindersSub => 'Last dates for the exams you apply to.';

  @override
  String get showPassphrase => 'Show or hide passphrase';

  @override
  String filesSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved files',
      one: '1 saved file',
    );
    return '$_temp0 · $size';
  }

  @override
  String get searchFiles => 'Search saved files';

  @override
  String get filterPhotos => 'Photos';

  @override
  String get filterPdfs => 'PDFs';

  @override
  String get fileDeleteNote => 'The original in your Vault is not changed.';

  @override
  String get preview => 'Preview';

  @override
  String get sheetPreview => 'Sheet preview';

  @override
  String get convertPickHint =>
      'Pick any image from your phone to convert it, offline.';

  @override
  String get viewPdf => 'View PDF';

  @override
  String get viewPhoto => 'View photo';

  @override
  String get fileUseActions => 'Edit or use this file';

  @override
  String get fillUndoKeptDropdowns =>
      'Undone. Drop-down choices were kept: change them yourself if needed.';

  @override
  String get examsFilterState => 'State';

  @override
  String get examsFilterCategory => 'Category';

  @override
  String get examsAllCategories => 'All categories';

  @override
  String get examsFilterMyGoals => 'My goals';

  @override
  String get examsFilterAgeFits => 'Age fits me';

  @override
  String get examsFilterSizes => 'Photo & sign sizes';

  @override
  String get examsStateHint =>
      'You will see that state\'s exams and the all-India exams.';

  @override
  String examsShowing(int shown, int total) {
    return '$shown of $total exams';
  }

  @override
  String get examsClearFilters => 'Clear filters';

  @override
  String get examsHowTo => 'How to find';

  @override
  String get examsTipTitle => 'Find your exam in 3 steps';

  @override
  String get examsTipStep1 =>
      'Type the exam or body name in the search box, e.g. SSC CGL, BPSC or teacher.';

  @override
  String get examsTipStep2 =>
      'Pick your State and a Category, or tap My goals to see only the exams you are preparing for.';

  @override
  String get examsTipStep3 =>
      'Tap Age fits me to hide exams you are too young or too old for. It uses the date of birth in your Profile.';

  @override
  String get examsTipOpen =>
      'Then open an exam to see its dates, age limits and photo and signature sizes.';

  @override
  String get examsNoMatch =>
      'No exam matches your search and filters. Try a shorter word, or clear the filters.';

  @override
  String get examsNeedDob =>
      'Add your date of birth in Profile to use Age fits me.';

  @override
  String get examsNeedGoals =>
      'Choose what you are preparing for to use My goals.';

  @override
  String get examsAgeFits => 'Age fits';

  @override
  String get examsAgeOver => 'Over age';

  @override
  String get examsAgeUnder => 'Under age';

  @override
  String get appNextPlanned => 'Form not submitted yet';

  @override
  String get appNextPlannedBody =>
      'Continue where you left off. Log in with your registration number: most websites keep a half-filled form.';

  @override
  String get appNextPlannedNoLink =>
      'ExamKit doesn\'t have this form\'s link. Open the official website from the notice and log in to continue.';

  @override
  String appClosedOn(String date) {
    return 'Applications closed on $date';
  }

  @override
  String get appContinue => 'Continue application';

  @override
  String get appMarkSubmitted => 'I\'ve submitted it';

  @override
  String get appNextApplied => 'Form submitted';

  @override
  String get appNextAppliedBody =>
      'Keep your application number and confirmation page here, so you can find them on exam day.';

  @override
  String get appAddConfirmation => 'Add confirmation page';

  @override
  String get appOpenWebsite => 'Open the website';

  @override
  String get appNextAdmitCard => 'Admit card is out';

  @override
  String get appNextAdmitCardBody =>
      'Keep your admit card here and check the exam centre and reporting time.';

  @override
  String get appAddAdmitCard => 'Add admit card';

  @override
  String get appNextAppeared => 'Exam given';

  @override
  String get appNextAppearedBody =>
      'Next come the answer key and the result. You\'ll be reminded on their dates.';

  @override
  String get appNextResult => 'Result is out';

  @override
  String get appNextResultBody =>
      'Note your result below, for your own record.';

  @override
  String get appAddDate => 'Add a date';

  @override
  String get appNoDates =>
      'No dates yet. Add them from the notification and you\'ll be reminded before each one.';

  @override
  String get profileActivity => 'Your activity';

  @override
  String get profileAppsNone => 'Track the exams you apply for';

  @override
  String get profileFilesSub => 'Photos, signatures and PDFs you made';

  @override
  String get profileVaultSub => 'Your original documents, kept on this phone';

  @override
  String get profileNoticesSub => 'Official notices for the exams you follow';

  @override
  String appDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left to apply',
      one: '1 day left to apply',
      zero: 'Last day to apply: today',
    );
    return '$_temp0';
  }

  @override
  String profileAppsSub(int active, int done) {
    return '$active in progress · $done finished';
  }

  @override
  String get fTehsil => 'Tehsil / taluk / mandal';

  @override
  String get fPostOffice => 'Post office';

  @override
  String get fPoliceStation => 'Police station';

  @override
  String get fAreaType => 'Rural or urban area';

  @override
  String get fSchool => 'School name';

  @override
  String get fCollege => 'College / institute';

  @override
  String get fSubject => 'Subject / specialisation';

  @override
  String get fPassingMonth => 'Passing month';

  @override
  String get fPassingYearDegree => 'Passing year (expected, if still studying)';

  @override
  String get optRural => 'Rural';

  @override
  String get optUrban => 'Urban';

  @override
  String get docSignatureHindi => 'Signature in Hindi';

  @override
  String get docSignatureHindiHint =>
      'Only some state forms ask for it. Sign in Hindi on plain white paper with a black pen';
}
