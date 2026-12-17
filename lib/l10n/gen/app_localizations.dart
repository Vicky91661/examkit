import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get navExams;

  /// No description provided for @navTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get navTools;

  /// No description provided for @navVault.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get navVault;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @doesNotMeetSpec.
  ///
  /// In en, this message translates to:
  /// **'Does not meet the spec'**
  String get doesNotMeetSpec;

  /// No description provided for @checkFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get checkFormat;

  /// No description provided for @checkDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get checkDimensions;

  /// No description provided for @checkFileSize.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get checkFileSize;

  /// No description provided for @checkNeeds.
  ///
  /// In en, this message translates to:
  /// **'{value} (needs {required})'**
  String checkNeeds(String value, String required);

  /// No description provided for @notJpg.
  ///
  /// In en, this message translates to:
  /// **'Not a JPG'**
  String get notJpg;

  /// No description provided for @notAnImage.
  ///
  /// In en, this message translates to:
  /// **'This file is not a supported image.'**
  String get notAnImage;

  /// No description provided for @specUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Even at the lowest quality the image is above {maxKb} KB.'**
  String specUnreachable(int maxKb);

  /// No description provided for @paddedNote.
  ///
  /// In en, this message translates to:
  /// **'The image was smaller than the minimum, so its file size was raised to the minimum without changing the picture.'**
  String get paddedNote;

  /// No description provided for @chooseAPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get chooseAPdf;

  /// No description provided for @chooseAnotherPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose another PDF'**
  String get chooseAnotherPdf;

  /// No description provided for @couldNotOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF.'**
  String get couldNotOpenPdf;

  /// No description provided for @pageN.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String pageN(int n);

  /// No description provided for @pageProgress.
  ///
  /// In en, this message translates to:
  /// **'Page {done} of {total}'**
  String pageProgress(int done, int total);

  /// No description provided for @pagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String pagesCount(int count);

  /// No description provided for @dragToReorder.
  ///
  /// In en, this message translates to:
  /// **'drag to reorder'**
  String get dragToReorder;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @phoneLanguage.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get phoneLanguage;

  /// No description provided for @homeDataBanner.
  ///
  /// In en, this message translates to:
  /// **'Your data is only on this phone. If you uninstall the app or lose the phone, it is gone. Save a backup file to keep it safe.'**
  String get homeDataBanner;

  /// No description provided for @backUp.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get backUp;

  /// No description provided for @homePrepareTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare an exam form'**
  String get homePrepareTitle;

  /// No description provided for @homePrepareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photo, signature and other files in the exact size, plus your details ready to copy'**
  String get homePrepareSubtitle;

  /// No description provided for @homeComplete.
  ///
  /// In en, this message translates to:
  /// **'complete'**
  String get homeComplete;

  /// No description provided for @homeUploadsReady.
  ///
  /// In en, this message translates to:
  /// **'photo, signature, thumb, declaration'**
  String get homeUploadsReady;

  /// No description provided for @quickTools.
  ///
  /// In en, this message translates to:
  /// **'Quick tools'**
  String get quickTools;

  /// No description provided for @couldNotLoadExams.
  ///
  /// In en, this message translates to:
  /// **'Could not load exams.'**
  String get couldNotLoadExams;

  /// No description provided for @searchExams.
  ///
  /// In en, this message translates to:
  /// **'Search exam, body or state (e.g. SSC CGL, Bihar)'**
  String get searchExams;

  /// No description provided for @noExamFound.
  ///
  /// In en, this message translates to:
  /// **'No exam found. For any other size, use Tools → Resize photo.'**
  String get noExamFound;

  /// No description provided for @uploadsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 upload} other{{count} uploads}}'**
  String uploadsCount(int count);

  /// No description provided for @notVerified.
  ///
  /// In en, this message translates to:
  /// **'Not yet checked against the official notification'**
  String get notVerified;

  /// No description provided for @examNotFound.
  ///
  /// In en, this message translates to:
  /// **'Exam not found'**
  String get examNotFound;

  /// No description provided for @checkNotification.
  ///
  /// In en, this message translates to:
  /// **'Check the official notification'**
  String get checkNotification;

  /// No description provided for @filesToUpload.
  ///
  /// In en, this message translates to:
  /// **'Files to upload'**
  String get filesToUpload;

  /// No description provided for @addDocInVault.
  ///
  /// In en, this message translates to:
  /// **'Add your {doc} in the Vault'**
  String addDocInVault(String doc);

  /// No description provided for @generateKit.
  ///
  /// In en, this message translates to:
  /// **'Generate exam kit'**
  String get generateKit;

  /// No description provided for @openOfficialSite.
  ///
  /// In en, this message translates to:
  /// **'Open official website'**
  String get openOfficialSite;

  /// No description provided for @formFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Form fields: tap to copy'**
  String get formFieldsTitle;

  /// No description provided for @formFieldsHelp.
  ///
  /// In en, this message translates to:
  /// **'Values come from your profile, already formatted for this form. They stay in English, as the form needs.'**
  String get formFieldsHelp;

  /// No description provided for @notFilled.
  ///
  /// In en, this message translates to:
  /// **'Not filled. Add in Profile'**
  String get notFilled;

  /// No description provided for @copiedField.
  ///
  /// In en, this message translates to:
  /// **'Copied: {field}'**
  String copiedField(String field);

  /// No description provided for @examKitTitle.
  ///
  /// In en, this message translates to:
  /// **'{exam} kit'**
  String examKitTitle(String exam);

  /// No description provided for @examKit.
  ///
  /// In en, this message translates to:
  /// **'Exam kit'**
  String get examKit;

  /// No description provided for @photoMayBeRejected.
  ///
  /// In en, this message translates to:
  /// **'Your photo may be rejected'**
  String get photoMayBeRejected;

  /// No description provided for @generating.
  ///
  /// In en, this message translates to:
  /// **'Generating…'**
  String get generating;

  /// No description provided for @shareAllFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Share 1 file} other{Share all {count} files}}'**
  String shareAllFiles(int count);

  /// No description provided for @generateAgain.
  ///
  /// In en, this message translates to:
  /// **'Generate again'**
  String get generateAgain;

  /// No description provided for @addDocFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your {doc} in the Vault first'**
  String addDocFirst(String doc);

  /// No description provided for @openVault.
  ///
  /// In en, this message translates to:
  /// **'Open Vault'**
  String get openVault;

  /// No description provided for @uploadFilesShareText.
  ///
  /// In en, this message translates to:
  /// **'{exam} upload files'**
  String uploadFilesShareText(String exam);

  /// No description provided for @vaultIntro.
  ///
  /// In en, this message translates to:
  /// **'Add each original once. Every exam file is made from these, and they are never changed.'**
  String get vaultIntro;

  /// No description provided for @docSaved.
  ///
  /// In en, this message translates to:
  /// **'{doc} saved'**
  String docSaved(String doc);

  /// No description provided for @photoLooksGood.
  ///
  /// In en, this message translates to:
  /// **'Photo looks good'**
  String get photoLooksGood;

  /// No description provided for @checkYourPhoto.
  ///
  /// In en, this message translates to:
  /// **'Check your photo'**
  String get checkYourPhoto;

  /// No description provided for @photoAllGood.
  ///
  /// In en, this message translates to:
  /// **'Face found, straight, eyes open, good light and background.'**
  String get photoAllGood;

  /// No description provided for @keepAnyway.
  ///
  /// In en, this message translates to:
  /// **'Keep anyway'**
  String get keepAnyway;

  /// No description provided for @addedOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String addedOn(String date);

  /// No description provided for @deleteDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {doc}?'**
  String deleteDocTitle(String doc);

  /// No description provided for @deleteDocBody.
  ///
  /// In en, this message translates to:
  /// **'This removes it from this phone.'**
  String get deleteDocBody;

  /// No description provided for @docPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photograph'**
  String get docPhoto;

  /// No description provided for @docPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Recent colour photo, plain light background, face clearly visible'**
  String get docPhotoHint;

  /// No description provided for @docSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get docSignature;

  /// No description provided for @docSignatureHint.
  ///
  /// In en, this message translates to:
  /// **'Sign on plain white paper with a black pen, photograph it in good light'**
  String get docSignatureHint;

  /// No description provided for @docLeftThumb.
  ///
  /// In en, this message translates to:
  /// **'Left thumb impression'**
  String get docLeftThumb;

  /// No description provided for @docLeftThumbHint.
  ///
  /// In en, this message translates to:
  /// **'Thumb impression in blue or black ink on white paper'**
  String get docLeftThumbHint;

  /// No description provided for @docDeclaration.
  ///
  /// In en, this message translates to:
  /// **'Handwritten declaration'**
  String get docDeclaration;

  /// No description provided for @docDeclarationHint.
  ///
  /// In en, this message translates to:
  /// **'The declaration text written by hand in English on white paper'**
  String get docDeclarationHint;

  /// No description provided for @ppNoFace.
  ///
  /// In en, this message translates to:
  /// **'No face found. Face the camera in good light.'**
  String get ppNoFace;

  /// No description provided for @ppManyFaces.
  ///
  /// In en, this message translates to:
  /// **'More than one face. Only you should be in the photo.'**
  String get ppManyFaces;

  /// No description provided for @ppTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Face is too small. Come closer so your face fills more of the photo.'**
  String get ppTooSmall;

  /// No description provided for @ppTurned.
  ///
  /// In en, this message translates to:
  /// **'Look straight at the camera.'**
  String get ppTurned;

  /// No description provided for @ppTilted.
  ///
  /// In en, this message translates to:
  /// **'Keep your head straight, not tilted.'**
  String get ppTilted;

  /// No description provided for @ppEyesClosed.
  ///
  /// In en, this message translates to:
  /// **'Eyes look closed. Keep both eyes open.'**
  String get ppEyesClosed;

  /// No description provided for @ppTooDark.
  ///
  /// In en, this message translates to:
  /// **'Face is too dark. Face a window or a bright light.'**
  String get ppTooDark;

  /// No description provided for @ppTooBright.
  ///
  /// In en, this message translates to:
  /// **'Face is too bright. Avoid direct flash.'**
  String get ppTooBright;

  /// No description provided for @ppBackground.
  ///
  /// In en, this message translates to:
  /// **'Background should be plain and light (white or light colour wall).'**
  String get ppBackground;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @percentComplete.
  ///
  /// In en, this message translates to:
  /// **'{pct}% complete'**
  String percentComplete(int pct);

  /// No description provided for @profileIntro.
  ///
  /// In en, this message translates to:
  /// **'Fill this once. Exam forms copy from here. Type the values in English, as forms need.'**
  String get profileIntro;

  /// No description provided for @filledOf.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total} filled'**
  String filledOf(int filled, int total);

  /// No description provided for @sectionSaved.
  ///
  /// In en, this message translates to:
  /// **'{section} saved'**
  String sectionSaved(String section);

  /// No description provided for @tapToChoose.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose'**
  String get tapToChoose;

  /// No description provided for @secPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get secPersonal;

  /// No description provided for @secFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get secFamily;

  /// No description provided for @secContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get secContact;

  /// No description provided for @secAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get secAddress;

  /// No description provided for @secCategory.
  ///
  /// In en, this message translates to:
  /// **'Category & reservation'**
  String get secCategory;

  /// No description provided for @secIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get secIdentity;

  /// No description provided for @secClass10.
  ///
  /// In en, this message translates to:
  /// **'Class 10'**
  String get secClass10;

  /// No description provided for @secClass12.
  ///
  /// In en, this message translates to:
  /// **'Class 12'**
  String get secClass12;

  /// No description provided for @secGraduation.
  ///
  /// In en, this message translates to:
  /// **'Graduation'**
  String get secGraduation;

  /// No description provided for @secPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get secPhysical;

  /// No description provided for @fFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name (as in 10th certificate)'**
  String get fFullName;

  /// No description provided for @fFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get fFirstName;

  /// No description provided for @fMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Middle name'**
  String get fMiddleName;

  /// No description provided for @fLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name / surname'**
  String get fLastName;

  /// No description provided for @fNameHindi.
  ///
  /// In en, this message translates to:
  /// **'Name in Hindi (Devanagari)'**
  String get fNameHindi;

  /// No description provided for @fDob.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get fDob;

  /// No description provided for @fGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fGender;

  /// No description provided for @fMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get fMaritalStatus;

  /// No description provided for @fNationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get fNationality;

  /// No description provided for @fFatherName.
  ///
  /// In en, this message translates to:
  /// **'Father\'s name'**
  String get fFatherName;

  /// No description provided for @fMotherName.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s name'**
  String get fMotherName;

  /// No description provided for @fGuardianName.
  ///
  /// In en, this message translates to:
  /// **'Guardian\'s name (if any)'**
  String get fGuardianName;

  /// No description provided for @fMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get fMobile;

  /// No description provided for @fAltMobile.
  ///
  /// In en, this message translates to:
  /// **'Alternate mobile'**
  String get fAltMobile;

  /// No description provided for @fEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fEmail;

  /// No description provided for @fAddrLine1.
  ///
  /// In en, this message translates to:
  /// **'House / street'**
  String get fAddrLine1;

  /// No description provided for @fAddrLine2.
  ///
  /// In en, this message translates to:
  /// **'Locality / village'**
  String get fAddrLine2;

  /// No description provided for @fCity.
  ///
  /// In en, this message translates to:
  /// **'City / town'**
  String get fCity;

  /// No description provided for @fDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get fDistrict;

  /// No description provided for @fState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get fState;

  /// No description provided for @fPin.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get fPin;

  /// No description provided for @fCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fCategory;

  /// No description provided for @fPwd.
  ///
  /// In en, this message translates to:
  /// **'Person with disability (PwD)'**
  String get fPwd;

  /// No description provided for @fPwdType.
  ///
  /// In en, this message translates to:
  /// **'PwD type and percentage'**
  String get fPwdType;

  /// No description provided for @fExServiceman.
  ///
  /// In en, this message translates to:
  /// **'Ex-serviceman'**
  String get fExServiceman;

  /// No description provided for @fDomicileState.
  ///
  /// In en, this message translates to:
  /// **'Domicile state'**
  String get fDomicileState;

  /// No description provided for @fAadhaarLast4.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar (last 4 digits only)'**
  String get fAadhaarLast4;

  /// No description provided for @fAadhaarHint.
  ///
  /// In en, this message translates to:
  /// **'Only the last 4 digits are stored'**
  String get fAadhaarHint;

  /// No description provided for @fBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get fBoard;

  /// No description provided for @fRollNo.
  ///
  /// In en, this message translates to:
  /// **'Roll number'**
  String get fRollNo;

  /// No description provided for @fPassingYear.
  ///
  /// In en, this message translates to:
  /// **'Passing year'**
  String get fPassingYear;

  /// No description provided for @fPercent.
  ///
  /// In en, this message translates to:
  /// **'Percentage / CGPA'**
  String get fPercent;

  /// No description provided for @fStream.
  ///
  /// In en, this message translates to:
  /// **'Stream / subjects'**
  String get fStream;

  /// No description provided for @fDegree.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get fDegree;

  /// No description provided for @fUniversity.
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get fUniversity;

  /// No description provided for @fHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get fHeight;

  /// No description provided for @fIdMark1.
  ///
  /// In en, this message translates to:
  /// **'Identification mark 1'**
  String get fIdMark1;

  /// No description provided for @fIdMark2.
  ///
  /// In en, this message translates to:
  /// **'Identification mark 2'**
  String get fIdMark2;

  /// No description provided for @optMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get optMale;

  /// No description provided for @optFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get optFemale;

  /// No description provided for @optTransgender.
  ///
  /// In en, this message translates to:
  /// **'Transgender'**
  String get optTransgender;

  /// No description provided for @optUnmarried.
  ///
  /// In en, this message translates to:
  /// **'Unmarried'**
  String get optUnmarried;

  /// No description provided for @optMarried.
  ///
  /// In en, this message translates to:
  /// **'Married'**
  String get optMarried;

  /// No description provided for @optDivorced.
  ///
  /// In en, this message translates to:
  /// **'Divorced'**
  String get optDivorced;

  /// No description provided for @optWidowed.
  ///
  /// In en, this message translates to:
  /// **'Widowed'**
  String get optWidowed;

  /// No description provided for @optYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get optYes;

  /// No description provided for @optNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get optNo;

  /// No description provided for @optGeneral.
  ///
  /// In en, this message translates to:
  /// **'General (UR)'**
  String get optGeneral;

  /// No description provided for @toolResize.
  ///
  /// In en, this message translates to:
  /// **'Resize photo'**
  String get toolResize;

  /// No description provided for @toolResizeSub.
  ///
  /// In en, this message translates to:
  /// **'Any size in px or cm, to a KB limit'**
  String get toolResizeSub;

  /// No description provided for @toolImagesToPdf.
  ///
  /// In en, this message translates to:
  /// **'Photos to PDF'**
  String get toolImagesToPdf;

  /// No description provided for @toolImagesToPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Scan pages or pick photos'**
  String get toolImagesToPdfSub;

  /// No description provided for @toolIdCopy.
  ///
  /// In en, this message translates to:
  /// **'ID card copy'**
  String get toolIdCopy;

  /// No description provided for @toolIdCopySub.
  ///
  /// In en, this message translates to:
  /// **'Front and back on one A4'**
  String get toolIdCopySub;

  /// No description provided for @toolMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge PDFs'**
  String get toolMerge;

  /// No description provided for @toolMergeSub.
  ///
  /// In en, this message translates to:
  /// **'Join files in any order'**
  String get toolMergeSub;

  /// No description provided for @toolOrganise.
  ///
  /// In en, this message translates to:
  /// **'Edit PDF pages'**
  String get toolOrganise;

  /// No description provided for @toolOrganiseSub.
  ///
  /// In en, this message translates to:
  /// **'Remove, reorder, rotate'**
  String get toolOrganiseSub;

  /// No description provided for @toolCompress.
  ///
  /// In en, this message translates to:
  /// **'Compress PDF'**
  String get toolCompress;

  /// No description provided for @toolCompressSub.
  ///
  /// In en, this message translates to:
  /// **'Shrink to a size like 200 KB'**
  String get toolCompressSub;

  /// No description provided for @toolPdfToImages.
  ///
  /// In en, this message translates to:
  /// **'PDF to images'**
  String get toolPdfToImages;

  /// No description provided for @toolPdfToImagesSub.
  ///
  /// In en, this message translates to:
  /// **'Save each page as JPG'**
  String get toolPdfToImagesSub;

  /// No description provided for @pickPhotoToResize.
  ///
  /// In en, this message translates to:
  /// **'Pick a photo to resize'**
  String get pickPhotoToResize;

  /// No description provided for @pickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Pick photo'**
  String get pickPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @pixels.
  ///
  /// In en, this message translates to:
  /// **'Pixels'**
  String get pixels;

  /// No description provided for @centimetres.
  ///
  /// In en, this message translates to:
  /// **'Centimetres'**
  String get centimetres;

  /// No description provided for @widthCm.
  ///
  /// In en, this message translates to:
  /// **'Width (cm)'**
  String get widthCm;

  /// No description provided for @widthPx.
  ///
  /// In en, this message translates to:
  /// **'Width (px)'**
  String get widthPx;

  /// No description provided for @heightCm.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightCm;

  /// No description provided for @heightPx.
  ///
  /// In en, this message translates to:
  /// **'Height (px)'**
  String get heightPx;

  /// No description provided for @keepProportions.
  ///
  /// In en, this message translates to:
  /// **'Leave one blank to keep the proportions.'**
  String get keepProportions;

  /// No description provided for @minKb.
  ///
  /// In en, this message translates to:
  /// **'Min KB'**
  String get minKb;

  /// No description provided for @maxKb.
  ///
  /// In en, this message translates to:
  /// **'Max KB'**
  String get maxKb;

  /// No description provided for @thisIsA.
  ///
  /// In en, this message translates to:
  /// **'This is a'**
  String get thisIsA;

  /// No description provided for @kindAnyPhoto.
  ///
  /// In en, this message translates to:
  /// **'Any photo (no clean-up)'**
  String get kindAnyPhoto;

  /// No description provided for @kindPassport.
  ///
  /// In en, this message translates to:
  /// **'Passport photo'**
  String get kindPassport;

  /// No description provided for @kindSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature / thumb (whiten paper)'**
  String get kindSignature;

  /// No description provided for @resizeButton.
  ///
  /// In en, this message translates to:
  /// **'Resize'**
  String get resizeButton;

  /// No description provided for @resizedPhoto.
  ///
  /// In en, this message translates to:
  /// **'Resized photo'**
  String get resizedPhoto;

  /// No description provided for @originalInfo.
  ///
  /// In en, this message translates to:
  /// **'Original: {w}×{h} px'**
  String originalInfo(int w, int h);

  /// No description provided for @errMaxKb.
  ///
  /// In en, this message translates to:
  /// **'Enter a maximum KB larger than the minimum'**
  String get errMaxKb;

  /// No description provided for @errCmNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter width and height in cm'**
  String get errCmNeeded;

  /// No description provided for @scanDocuments.
  ///
  /// In en, this message translates to:
  /// **'Scan documents'**
  String get scanDocuments;

  /// No description provided for @scannerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The document scanner is not available on this phone.'**
  String get scannerUnavailable;

  /// No description provided for @addPagesHint.
  ///
  /// In en, this message translates to:
  /// **'Add pages with the camera or from your gallery'**
  String get addPagesHint;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get fileName;

  /// No description provided for @pageSize.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get pageSize;

  /// No description provided for @pageSizeFit.
  ///
  /// In en, this message translates to:
  /// **'Fit to image'**
  String get pageSizeFit;

  /// No description provided for @createPdf.
  ///
  /// In en, this message translates to:
  /// **'Create PDF'**
  String get createPdf;

  /// No description provided for @pdfReady.
  ///
  /// In en, this message translates to:
  /// **'PDF ready'**
  String get pdfReady;

  /// No description provided for @idCopyIntro.
  ///
  /// In en, this message translates to:
  /// **'Photograph the card on a dark surface, filling most of the frame. The PDF prints both sides at real card size on one A4 sheet.'**
  String get idCopyIntro;

  /// No description provided for @tapToAddFront.
  ///
  /// In en, this message translates to:
  /// **'Tap to add front'**
  String get tapToAddFront;

  /// No description provided for @tapToAddBack.
  ///
  /// In en, this message translates to:
  /// **'Tap to add back'**
  String get tapToAddBack;

  /// No description provided for @createA4Copy.
  ///
  /// In en, this message translates to:
  /// **'Create A4 copy'**
  String get createA4Copy;

  /// No description provided for @idCopyReady.
  ///
  /// In en, this message translates to:
  /// **'ID copy ready to print'**
  String get idCopyReady;

  /// No description provided for @addPdfs.
  ///
  /// In en, this message translates to:
  /// **'Add PDFs'**
  String get addPdfs;

  /// No description provided for @mergeHint.
  ///
  /// In en, this message translates to:
  /// **'Add two or more PDFs to join them'**
  String get mergeHint;

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String filesCount(int count);

  /// No description provided for @mergeButton.
  ///
  /// In en, this message translates to:
  /// **'Merge into one PDF'**
  String get mergeButton;

  /// No description provided for @mergedPdf.
  ///
  /// In en, this message translates to:
  /// **'Merged PDF'**
  String get mergedPdf;

  /// No description provided for @couldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Could not open a file.'**
  String get couldNotOpenFile;

  /// No description provided for @openAPdf.
  ///
  /// In en, this message translates to:
  /// **'Open a PDF'**
  String get openAPdf;

  /// No description provided for @openAnotherPdf.
  ///
  /// In en, this message translates to:
  /// **'Open another PDF'**
  String get openAnotherPdf;

  /// No description provided for @organiseHint.
  ///
  /// In en, this message translates to:
  /// **'Open a PDF to remove, reorder or rotate its pages'**
  String get organiseHint;

  /// No description provided for @pagesKept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page kept} other{{count} pages kept}}'**
  String pagesKept(int count);

  /// No description provided for @pagesRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count} removed'**
  String pagesRemoved(int count);

  /// No description provided for @rotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get rotate;

  /// No description provided for @removePage.
  ///
  /// In en, this message translates to:
  /// **'Remove page'**
  String get removePage;

  /// No description provided for @saveNewPdf.
  ///
  /// In en, this message translates to:
  /// **'Save new PDF'**
  String get saveNewPdf;

  /// No description provided for @editedPdf.
  ///
  /// In en, this message translates to:
  /// **'Edited PDF'**
  String get editedPdf;

  /// No description provided for @compressing.
  ///
  /// In en, this message translates to:
  /// **'Compressing…'**
  String get compressing;

  /// No description provided for @enterTarget.
  ///
  /// In en, this message translates to:
  /// **'Enter a target size'**
  String get enterTarget;

  /// No description provided for @couldNotReachTarget.
  ///
  /// In en, this message translates to:
  /// **'Could not get under {target}. This is the smallest possible ({size}). Remove pages to go smaller.'**
  String couldNotReachTarget(String target, String size);

  /// No description provided for @alreadySmall.
  ///
  /// In en, this message translates to:
  /// **'This PDF is already small; compressing did not make it smaller. Use the original.'**
  String get alreadySmall;

  /// No description provided for @compressHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF to make it smaller'**
  String get compressHint;

  /// No description provided for @targetSize.
  ///
  /// In en, this message translates to:
  /// **'Target size'**
  String get targetSize;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @under.
  ///
  /// In en, this message translates to:
  /// **'Under'**
  String get under;

  /// No description provided for @compression.
  ///
  /// In en, this message translates to:
  /// **'Compression'**
  String get compression;

  /// No description provided for @compressNote.
  ///
  /// In en, this message translates to:
  /// **'Pages are saved as images, so text can no longer be selected. Fine for scans, certificates and marksheets.'**
  String get compressNote;

  /// No description provided for @compressButton.
  ///
  /// In en, this message translates to:
  /// **'Compress'**
  String get compressButton;

  /// No description provided for @compressedPdf.
  ///
  /// In en, this message translates to:
  /// **'Compressed PDF'**
  String get compressedPdf;

  /// No description provided for @tryingLevel.
  ///
  /// In en, this message translates to:
  /// **'Trying: {level}…'**
  String tryingLevel(String level);

  /// No description provided for @levelLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get levelLight;

  /// No description provided for @levelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get levelMedium;

  /// No description provided for @levelStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get levelStrong;

  /// No description provided for @levelSmallest.
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get levelSmallest;

  /// No description provided for @pdfToImagesHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF to save its pages as JPG images'**
  String get pdfToImagesHint;

  /// No description provided for @qualitySmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get qualitySmall;

  /// No description provided for @qualityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get qualityNormal;

  /// No description provided for @qualitySharp.
  ///
  /// In en, this message translates to:
  /// **'Sharp'**
  String get qualitySharp;

  /// No description provided for @convertToJpg.
  ///
  /// In en, this message translates to:
  /// **'Convert to JPG'**
  String get convertToJpg;

  /// No description provided for @shareAllImages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Share 1 image} other{Share all {count} images}}'**
  String shareAllImages(int count);

  /// No description provided for @onlyPhotosAndPdfs.
  ///
  /// In en, this message translates to:
  /// **'Only photos and PDFs can be opened in ExamKit'**
  String get onlyPhotosAndPdfs;

  /// No description provided for @makePdfOfPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Make a PDF of 1 photo} other{Make a PDF of {count} photos}}'**
  String makePdfOfPhotos(int count);

  /// No description provided for @saveToVault.
  ///
  /// In en, this message translates to:
  /// **'Save to Vault'**
  String get saveToVault;

  /// No description provided for @removeOrReorderPages.
  ///
  /// In en, this message translates to:
  /// **'Remove or reorder pages'**
  String get removeOrReorderPages;

  /// No description provided for @savePagesAsImages.
  ///
  /// In en, this message translates to:
  /// **'Save pages as images'**
  String get savePagesAsImages;

  /// No description provided for @mergeWithOthers.
  ///
  /// In en, this message translates to:
  /// **'Merge with other PDFs'**
  String get mergeWithOthers;

  /// No description provided for @mergeNPdfs.
  ///
  /// In en, this message translates to:
  /// **'Merge {count} PDFs'**
  String mergeNPdfs(int count);

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get whatToDo;

  /// No description provided for @saveThisPhotoAs.
  ///
  /// In en, this message translates to:
  /// **'Save this photo as'**
  String get saveThisPhotoAs;

  /// No description provided for @savedToVault.
  ///
  /// In en, this message translates to:
  /// **'{doc} saved to Vault'**
  String savedToVault(String doc);

  /// No description provided for @appLockOn.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get appLockOn;

  /// No description provided for @setBackupPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Set a backup passphrase'**
  String get setBackupPassphrase;

  /// No description provided for @backupPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Backup passphrase'**
  String get backupPassphrase;

  /// No description provided for @passphraseWarning.
  ///
  /// In en, this message translates to:
  /// **'You will need this to restore. If you forget it, the backup cannot be opened by anyone, including us.'**
  String get passphraseWarning;

  /// No description provided for @passphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @repeatPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Repeat passphrase'**
  String get repeatPassphrase;

  /// No description provided for @useAtLeast8.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get useAtLeast8;

  /// No description provided for @passphrasesDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The two passphrases do not match'**
  String get passphrasesDontMatch;

  /// No description provided for @backupReady.
  ///
  /// In en, this message translates to:
  /// **'Backup file ready'**
  String get backupReady;

  /// No description provided for @backupKeepNote.
  ///
  /// In en, this message translates to:
  /// **'Keep it somewhere other than this phone: Google Drive, email to yourself, or a pen drive. It is encrypted with your passphrase.'**
  String get backupKeepNote;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed.'**
  String get backupFailed;

  /// No description provided for @replaceDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace data on this phone?'**
  String get replaceDataTitle;

  /// No description provided for @replaceDataBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile and {count} Vault documents will be replaced with the ones in this backup.'**
  String replaceDataBody(int count);

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get restored;

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all my data?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile, Vault documents, generated files and app lock are removed from this phone. This cannot be undone.'**
  String get deleteAllBody;

  /// No description provided for @deleteEverything.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteEverything;

  /// No description provided for @allDataDeleted.
  ///
  /// In en, this message translates to:
  /// **'All data deleted'**
  String get allDataDeleted;

  /// No description provided for @secSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get secSecurity;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockSub.
  ///
  /// In en, this message translates to:
  /// **'Ask for a PIN when the app opens. Also hides the app in recent apps and blocks screenshots.'**
  String get appLockSub;

  /// No description provided for @unlockFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint'**
  String get unlockFingerprint;

  /// No description provided for @dataEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted'**
  String get dataEncrypted;

  /// No description provided for @dataEncryptedSub.
  ///
  /// In en, this message translates to:
  /// **'Profile and Vault are stored encrypted on this phone with a key only this phone has.'**
  String get dataEncryptedSub;

  /// No description provided for @secBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get secBackup;

  /// No description provided for @saveBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Save a backup file'**
  String get saveBackupFile;

  /// No description provided for @saveBackupFileSub.
  ///
  /// In en, this message translates to:
  /// **'Encrypted with a passphrase you choose. Restore it on any phone.'**
  String get saveBackupFileSub;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup file'**
  String get restoreBackup;

  /// No description provided for @checkExamUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for exam updates'**
  String get checkExamUpdates;

  /// No description provided for @checkExamUpdatesSub.
  ///
  /// In en, this message translates to:
  /// **'Download the latest upload sizes for all exams'**
  String get checkExamUpdatesSub;

  /// No description provided for @secPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get secPrivacy;

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all my data'**
  String get deleteAllData;

  /// No description provided for @wrongPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Wrong passphrase, or the file was changed.'**
  String get wrongPassphrase;

  /// No description provided for @notABackup.
  ///
  /// In en, this message translates to:
  /// **'This is not an ExamKit backup file.'**
  String get notABackup;

  /// No description provided for @updNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Exam updates are not set up in this build.'**
  String get updNotConfigured;

  /// No description provided for @updUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the update server.'**
  String get updUnreachable;

  /// No description provided for @updUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Exam sizes are up to date ({count} exams).'**
  String updUpToDate(int count);

  /// No description provided for @updUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated: {count} exams.'**
  String updUpdated(int count);

  /// No description provided for @updFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed. Keeping the current exam sizes.'**
  String get updFailed;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountsOff.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not set up in this version of the app. Everything else works without an account.'**
  String get accountsOff;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInTitle;

  /// No description provided for @signInWhy.
  ///
  /// In en, this message translates to:
  /// **'Optional. Signing in lets you back up your profile and Vault to the cloud and restore them on a new phone. Everything else works without an account.'**
  String get signInWhy;

  /// No description provided for @loginTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again after some time.'**
  String get loginTooMany;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your internet connection.'**
  String get noInternet;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get somethingWrong;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @cloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get cloudBackup;

  /// No description provided for @cloudBackupExplain.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted on this phone with your passphrase before upload. No one else can read it, including us. After that, changes are backed up when you leave the app.'**
  String get cloudBackupExplain;

  /// No description provided for @turnOnCloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Turn on cloud backup'**
  String get turnOnCloudBackup;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {time}'**
  String lastBackup(String time);

  /// No description provided for @notBackedUpYet.
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet'**
  String get notBackedUpYet;

  /// No description provided for @backUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backUpNow;

  /// No description provided for @backedUp.
  ///
  /// In en, this message translates to:
  /// **'Backed up'**
  String get backedUp;

  /// No description provided for @nothingToBackUp.
  ///
  /// In en, this message translates to:
  /// **'Nothing to back up yet. Fill your profile or add documents first.'**
  String get nothingToBackUp;

  /// No description provided for @cloudFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup found'**
  String get cloudFoundTitle;

  /// No description provided for @cloudFoundBody.
  ///
  /// In en, this message translates to:
  /// **'There is a cloud backup from {date}. Restore it to this phone? The profile and Vault on this phone will be replaced.'**
  String cloudFoundBody(String date);

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @restoreFromCloud.
  ///
  /// In en, this message translates to:
  /// **'Restore from cloud backup'**
  String get restoreFromCloud;

  /// No description provided for @stopCloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Stop backing up from this phone'**
  String get stopCloudBackup;

  /// No description provided for @deleteCloudCopy.
  ///
  /// In en, this message translates to:
  /// **'Delete cloud backup'**
  String get deleteCloudCopy;

  /// No description provided for @deleteCloudCopyBody.
  ///
  /// In en, this message translates to:
  /// **'The encrypted copy in the cloud is deleted. Data on this phone is not touched.'**
  String get deleteCloudCopyBody;

  /// No description provided for @cloudCopyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup deleted'**
  String get cloudCopyDeleted;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this phone. Cloud backup stops until you sign in again.'**
  String get signOutBody;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your cloud backup and your account are deleted. Data on this phone is not touched.'**
  String get deleteAccountBody;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @cloudNotFound.
  ///
  /// In en, this message translates to:
  /// **'No cloud backup found for this number.'**
  String get cloudNotFound;

  /// No description provided for @cloudNeedsLogin.
  ///
  /// In en, this message translates to:
  /// **'For safety, sign out and sign in again, then delete the account.'**
  String get cloudNeedsLogin;

  /// No description provided for @accountCardSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Back up to the cloud'**
  String get accountCardSignedOut;

  /// No description provided for @accountCardSignedOutSub.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google so a lost phone does not mean lost data'**
  String get accountCardSignedOutSub;

  /// No description provided for @toolMyFiles.
  ///
  /// In en, this message translates to:
  /// **'My files'**
  String get toolMyFiles;

  /// No description provided for @toolMyFilesSub.
  ///
  /// In en, this message translates to:
  /// **'Everything you made, ready to share again'**
  String get toolMyFilesSub;

  /// No description provided for @toolAge.
  ///
  /// In en, this message translates to:
  /// **'Age eligibility'**
  String get toolAge;

  /// No description provided for @toolAgeSub.
  ///
  /// In en, this message translates to:
  /// **'Check the age limit with relaxation'**
  String get toolAgeSub;

  /// No description provided for @toolPhotoSheet.
  ///
  /// In en, this message translates to:
  /// **'Print photos on A4'**
  String get toolPhotoSheet;

  /// No description provided for @toolPhotoSheetSub.
  ///
  /// In en, this message translates to:
  /// **'As many copies as you need, at the real size'**
  String get toolPhotoSheetSub;

  /// No description provided for @noFilesYet.
  ///
  /// In en, this message translates to:
  /// **'Files you create appear here: exam kits, PDFs and resized photos.'**
  String get noFilesYet;

  /// No description provided for @filesKeptNote.
  ///
  /// In en, this message translates to:
  /// **'Files are kept on this phone for {days} days. Use Save to keep a copy longer.'**
  String filesKeptNote(int days);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @deleteFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this file?'**
  String get deleteFileTitle;

  /// No description provided for @fileDeleted.
  ///
  /// In en, this message translates to:
  /// **'File deleted'**
  String get fileDeleted;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open Profile'**
  String get openProfile;

  /// No description provided for @ageNoDob.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth in Profile first.'**
  String get ageNoDob;

  /// No description provided for @cutoffDate.
  ///
  /// In en, this message translates to:
  /// **'Age counted on'**
  String get cutoffDate;

  /// No description provided for @minAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum age'**
  String get minAgeLabel;

  /// No description provided for @maxAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Upper age limit'**
  String get maxAgeLabel;

  /// No description provided for @maxAgeHelp.
  ///
  /// In en, this message translates to:
  /// **'As in notifications: for \"20–30 years\", enter 30. You must not have turned 30 on the date above.'**
  String get maxAgeHelp;

  /// No description provided for @ageOnDate.
  ///
  /// In en, this message translates to:
  /// **'On {date} your age is {years} years, {months} months, {days} days.'**
  String ageOnDate(String date, int years, int months, int days);

  /// No description provided for @ageEligible.
  ///
  /// In en, this message translates to:
  /// **'You are within the age limit'**
  String get ageEligible;

  /// No description provided for @ageTooYoung.
  ///
  /// In en, this message translates to:
  /// **'You are below the minimum age'**
  String get ageTooYoung;

  /// No description provided for @ageTooOld.
  ///
  /// In en, this message translates to:
  /// **'You are above the upper age limit'**
  String get ageTooOld;

  /// No description provided for @bornFrom.
  ///
  /// In en, this message translates to:
  /// **'Born on or after {date}'**
  String bornFrom(String date);

  /// No description provided for @bornUntil.
  ///
  /// In en, this message translates to:
  /// **'Born on or before {date}'**
  String bornUntil(String date);

  /// No description provided for @relaxationApplied.
  ///
  /// In en, this message translates to:
  /// **'Includes {years} years of relaxation for your category or disability'**
  String relaxationApplied(int years);

  /// No description provided for @exServicemanNote.
  ///
  /// In en, this message translates to:
  /// **'Ex-servicemen get extra relaxation that depends on length of service. Check the notification.'**
  String get exServicemanNote;

  /// No description provided for @ageDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Age limits and dates change every cycle. Confirm with the official notification before applying.'**
  String get ageDisclaimer;

  /// No description provided for @checkAgeButton.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get checkAgeButton;

  /// No description provided for @photoSheetIntro.
  ///
  /// In en, this message translates to:
  /// **'Makes a page of identical photos at the real printed size. Print at 100% scale, not \"fit to page\".'**
  String get photoSheetIntro;

  /// No description provided for @vaultPhoto.
  ///
  /// In en, this message translates to:
  /// **'Vault photo'**
  String get vaultPhoto;

  /// No description provided for @photoSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo size'**
  String get photoSizeLabel;

  /// No description provided for @sizePassport.
  ///
  /// In en, this message translates to:
  /// **'Passport (35×45 mm)'**
  String get sizePassport;

  /// No description provided for @sizeStamp.
  ///
  /// In en, this message translates to:
  /// **'Stamp (25×35 mm)'**
  String get sizeStamp;

  /// No description provided for @sizeSquare.
  ///
  /// In en, this message translates to:
  /// **'2×2 inch (51×51 mm)'**
  String get sizeSquare;

  /// No description provided for @paper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get paper;

  /// No description provided for @paperA4.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get paperA4;

  /// No description provided for @paperPhoto.
  ///
  /// In en, this message translates to:
  /// **'4×6 inch photo print'**
  String get paperPhoto;

  /// No description provided for @addNameDate.
  ///
  /// In en, this message translates to:
  /// **'Print name and date under the photo'**
  String get addNameDate;

  /// No description provided for @createSheet.
  ///
  /// In en, this message translates to:
  /// **'Create print sheet'**
  String get createSheet;

  /// No description provided for @sheetReady.
  ///
  /// In en, this message translates to:
  /// **'Print sheet ready'**
  String get sheetReady;

  /// No description provided for @ageFemale.
  ///
  /// In en, this message translates to:
  /// **'Female candidate'**
  String get ageFemale;

  /// No description provided for @ageDomicile.
  ///
  /// In en, this message translates to:
  /// **'Domicile of {state}'**
  String ageDomicile(String state);

  /// No description provided for @ageDomicileHelp.
  ///
  /// In en, this message translates to:
  /// **'Age relaxation is only for the state\'s domiciles; others get the general limits.'**
  String get ageDomicileHelp;

  /// No description provided for @examsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get examsAll;

  /// No description provided for @examsNational.
  ///
  /// In en, this message translates to:
  /// **'All India'**
  String get examsNational;

  /// No description provided for @noUploadsToMake.
  ///
  /// In en, this message translates to:
  /// **'ExamKit can\'t make this exam\'s upload files yet. Follow the notes above.'**
  String get noUploadsToMake;

  /// No description provided for @docGroupExamUploads.
  ///
  /// In en, this message translates to:
  /// **'For exam forms'**
  String get docGroupExamUploads;

  /// No description provided for @docGroupIdentity.
  ///
  /// In en, this message translates to:
  /// **'ID proof'**
  String get docGroupIdentity;

  /// No description provided for @docGroupEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get docGroupEducation;

  /// No description provided for @docGroupCategory.
  ///
  /// In en, this message translates to:
  /// **'Category and residence'**
  String get docGroupCategory;

  /// No description provided for @docGroupOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get docGroupOther;

  /// No description provided for @docsAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{added} of {total} added'**
  String docsAddedCount(int added, int total);

  /// No description provided for @docAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar card'**
  String get docAadhaar;

  /// No description provided for @docAadhaarHint.
  ///
  /// In en, this message translates to:
  /// **'Both sides. Some forms ask for the front and back together.'**
  String get docAadhaarHint;

  /// No description provided for @docPan.
  ///
  /// In en, this message translates to:
  /// **'PAN card'**
  String get docPan;

  /// No description provided for @docPanHint.
  ///
  /// In en, this message translates to:
  /// **'Front side'**
  String get docPanHint;

  /// No description provided for @docVoterId.
  ///
  /// In en, this message translates to:
  /// **'Voter ID card'**
  String get docVoterId;

  /// No description provided for @docVoterIdHint.
  ///
  /// In en, this message translates to:
  /// **'Both sides'**
  String get docVoterIdHint;

  /// No description provided for @docDrivingLicence.
  ///
  /// In en, this message translates to:
  /// **'Driving licence'**
  String get docDrivingLicence;

  /// No description provided for @docDrivingLicenceHint.
  ///
  /// In en, this message translates to:
  /// **'Needed for driver posts'**
  String get docDrivingLicenceHint;

  /// No description provided for @docClass10.
  ///
  /// In en, this message translates to:
  /// **'Class 10 marksheet / certificate'**
  String get docClass10;

  /// No description provided for @docClass10Hint.
  ///
  /// In en, this message translates to:
  /// **'Most exams take your date of birth only from this'**
  String get docClass10Hint;

  /// No description provided for @docClass12.
  ///
  /// In en, this message translates to:
  /// **'Class 12 marksheet / certificate'**
  String get docClass12;

  /// No description provided for @docClass12Hint.
  ///
  /// In en, this message translates to:
  /// **'Marksheet and pass certificate'**
  String get docClass12Hint;

  /// No description provided for @docGraduation.
  ///
  /// In en, this message translates to:
  /// **'Graduation degree / marksheets'**
  String get docGraduation;

  /// No description provided for @docGraduationHint.
  ///
  /// In en, this message translates to:
  /// **'Degree or provisional certificate, and the marksheets'**
  String get docGraduationHint;

  /// No description provided for @docPostGraduation.
  ///
  /// In en, this message translates to:
  /// **'Post-graduation degree / marksheets'**
  String get docPostGraduation;

  /// No description provided for @docPostGraduationHint.
  ///
  /// In en, this message translates to:
  /// **'If you have one'**
  String get docPostGraduationHint;

  /// No description provided for @docCaste.
  ///
  /// In en, this message translates to:
  /// **'Caste certificate'**
  String get docCaste;

  /// No description provided for @docCasteHint.
  ///
  /// In en, this message translates to:
  /// **'SC, ST or OBC. In Bihar: EBC (Annexure-I) or BC (Annexure-II).'**
  String get docCasteHint;

  /// No description provided for @docNclCentral.
  ///
  /// In en, this message translates to:
  /// **'OBC-NCL certificate (central format)'**
  String get docNclCentral;

  /// No description provided for @docNclCentralHint.
  ///
  /// In en, this message translates to:
  /// **'For UPSC, SSC, banks, railways and NTA exams: Government of India format'**
  String get docNclCentralHint;

  /// No description provided for @docNclState.
  ///
  /// In en, this message translates to:
  /// **'Non-creamy layer certificate (state format)'**
  String get docNclState;

  /// No description provided for @docNclStateHint.
  ///
  /// In en, this message translates to:
  /// **'For state exams, e.g. BC/EBC non-creamy layer in Bihar'**
  String get docNclStateHint;

  /// No description provided for @docEwsCentral.
  ///
  /// In en, this message translates to:
  /// **'EWS certificate (central format)'**
  String get docEwsCentral;

  /// No description provided for @docEwsCentralHint.
  ///
  /// In en, this message translates to:
  /// **'Income and Asset Certificate in the Government of India format, for central exams'**
  String get docEwsCentralHint;

  /// No description provided for @docEwsState.
  ///
  /// In en, this message translates to:
  /// **'EWS certificate (state format)'**
  String get docEwsState;

  /// No description provided for @docEwsStateHint.
  ///
  /// In en, this message translates to:
  /// **'For state exams, in your state\'s own format'**
  String get docEwsStateHint;

  /// No description provided for @docIncome.
  ///
  /// In en, this message translates to:
  /// **'Income certificate'**
  String get docIncome;

  /// No description provided for @docIncomeHint.
  ///
  /// In en, this message translates to:
  /// **'Issued by your tehsil, circle or block office'**
  String get docIncomeHint;

  /// No description provided for @docDomicile.
  ///
  /// In en, this message translates to:
  /// **'Domicile / residence certificate'**
  String get docDomicile;

  /// No description provided for @docDomicileHint.
  ///
  /// In en, this message translates to:
  /// **'Needed for state reservation and age relaxation'**
  String get docDomicileHint;

  /// No description provided for @docDisability.
  ///
  /// In en, this message translates to:
  /// **'Disability certificate (UDID)'**
  String get docDisability;

  /// No description provided for @docDisabilityHint.
  ///
  /// In en, this message translates to:
  /// **'For PwBD reservation and age relaxation'**
  String get docDisabilityHint;

  /// No description provided for @docOther.
  ///
  /// In en, this message translates to:
  /// **'Other document'**
  String get docOther;

  /// No description provided for @docOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Ex-servicemen, NCC, sports, hill-area or any other certificate'**
  String get docOtherHint;

  /// No description provided for @docRenewYearly.
  ///
  /// In en, this message translates to:
  /// **'Usually must be issued in the current financial year. Check the notice.'**
  String get docRenewYearly;

  /// No description provided for @docScanPages.
  ///
  /// In en, this message translates to:
  /// **'Scan pages into one PDF'**
  String get docScanPages;

  /// No description provided for @docChoosePdf.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get docChoosePdf;

  /// No description provided for @docView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get docView;

  /// No description provided for @docMakeSmaller.
  ///
  /// In en, this message translates to:
  /// **'Make smaller'**
  String get docMakeSmaller;

  /// No description provided for @saveThisFileAs.
  ///
  /// In en, this message translates to:
  /// **'Save this file as'**
  String get saveThisFileAs;

  /// No description provided for @docIssuedOn.
  ///
  /// In en, this message translates to:
  /// **'Issued {date}'**
  String docIssuedOn(String date);

  /// No description provided for @docSetIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Set issue date'**
  String get docSetIssueDate;

  /// No description provided for @docIssueDatePrompt.
  ///
  /// In en, this message translates to:
  /// **'Date printed on the certificate'**
  String get docIssueDatePrompt;

  /// No description provided for @docIssuedBeforeFy.
  ///
  /// In en, this message translates to:
  /// **'Issued before {date}, so it may be too old for new notices. Check the notice.'**
  String docIssuedBeforeFy(String date);

  /// No description provided for @docNoIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Add the issue date to be warned when it\'s out of date.'**
  String get docNoIssueDate;

  /// No description provided for @docsOutdated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 may be out of date} other{{count} may be out of date}}'**
  String docsOutdated(int count);

  /// No description provided for @docFileCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String docFileCount(int count);

  /// No description provided for @docFileN.
  ///
  /// In en, this message translates to:
  /// **'File {n}'**
  String docFileN(int n);

  /// No description provided for @docAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another file'**
  String get docAddAnother;

  /// No description provided for @docCombinePdf.
  ///
  /// In en, this message translates to:
  /// **'Combine into one PDF'**
  String get docCombinePdf;

  /// No description provided for @docMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get docMoveUp;

  /// No description provided for @docMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get docMoveDown;

  /// No description provided for @docDragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to change the order'**
  String get docDragToReorder;

  /// No description provided for @editPage.
  ///
  /// In en, this message translates to:
  /// **'Edit page'**
  String get editPage;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @dragCornersHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the corners onto the edges of the document'**
  String get dragCornersHint;

  /// No description provided for @edgesNotFound.
  ///
  /// In en, this message translates to:
  /// **'No edges found. Drag the corners onto the document yourself.'**
  String get edgesNotFound;

  /// No description provided for @autoDetectEdges.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect edges'**
  String get autoDetectEdges;

  /// No description provided for @wholePhoto.
  ///
  /// In en, this message translates to:
  /// **'Whole photo'**
  String get wholePhoto;

  /// No description provided for @cropTab.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropTab;

  /// No description provided for @filterTab.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterTab;

  /// No description provided for @filterOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get filterOriginal;

  /// No description provided for @filterEnhanced.
  ///
  /// In en, this message translates to:
  /// **'Enhanced'**
  String get filterEnhanced;

  /// No description provided for @filterGrayscale.
  ///
  /// In en, this message translates to:
  /// **'Greyscale'**
  String get filterGrayscale;

  /// No description provided for @filterBlackWhite.
  ///
  /// In en, this message translates to:
  /// **'Black & white'**
  String get filterBlackWhite;

  /// No description provided for @scanWithCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan with camera'**
  String get scanWithCamera;

  /// No description provided for @scanWithCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Finds the edges, straightens and cleans up each page'**
  String get scanWithCameraHint;

  /// No description provided for @choosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get choosePhotos;

  /// No description provided for @addPages.
  ///
  /// In en, this message translates to:
  /// **'Add pages'**
  String get addPages;

  /// No description provided for @tapPageToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap a page to crop, rotate or change its look. Drag ⋮⋮ to reorder.'**
  String get tapPageToEdit;

  /// No description provided for @edgesFoundAdjust.
  ///
  /// In en, this message translates to:
  /// **'Edges found and cropped. Tap a page to adjust.'**
  String get edgesFoundAdjust;

  /// No description provided for @editPages.
  ///
  /// In en, this message translates to:
  /// **'Edit pages'**
  String get editPages;

  /// No description provided for @startNewPdf.
  ///
  /// In en, this message translates to:
  /// **'New PDF'**
  String get startNewPdf;

  /// No description provided for @pdfSettings.
  ///
  /// In en, this message translates to:
  /// **'PDF settings'**
  String get pdfSettings;

  /// No description provided for @makeAnotherCopy.
  ///
  /// In en, this message translates to:
  /// **'Make another copy'**
  String get makeAnotherCopy;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @copyPanel.
  ///
  /// In en, this message translates to:
  /// **'Copy details'**
  String get copyPanel;

  /// No description provided for @copyPanelHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap a value to copy it, then paste it into the form.'**
  String get copyPanelHelp;

  /// No description provided for @toolFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill forms'**
  String get toolFillTitle;

  /// No description provided for @toolFillSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open an official portal and fill it from your profile'**
  String get toolFillSubtitle;

  /// No description provided for @fillInExamKit.
  ///
  /// In en, this message translates to:
  /// **'Fill the form in ExamKit'**
  String get fillInExamKit;

  /// No description provided for @fillThisPage.
  ///
  /// In en, this message translates to:
  /// **'Fill this page'**
  String get fillThisPage;

  /// No description provided for @fillNotOfficial.
  ///
  /// In en, this message translates to:
  /// **'Not an official site'**
  String get fillNotOfficial;

  /// No description provided for @fillOnlyOfficial.
  ///
  /// In en, this message translates to:
  /// **'ExamKit fills forms only on official government and exam-body sites, to keep your details safe.'**
  String get fillOnlyOfficial;

  /// No description provided for @fillNoFields.
  ///
  /// In en, this message translates to:
  /// **'No form fields on this page. Open the application form first.'**
  String get fillNoFields;

  /// No description provided for @fillProfileEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your profile is empty. Add your details in Profile first.'**
  String get fillProfileEmpty;

  /// No description provided for @fillNothingToDo.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to fill here. Fields already filled were left as they are.'**
  String get fillNothingToDo;

  /// No description provided for @fillFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read this page. Use Copy details instead.'**
  String get fillFailed;

  /// No description provided for @fillDone.
  ///
  /// In en, this message translates to:
  /// **'Filled {n} fields'**
  String fillDone(int n);

  /// No description provided for @fillCheckBeforeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Filled fields are outlined in green. Check each one before you submit. ExamKit never submits for you.'**
  String get fillCheckBeforeSubmit;

  /// No description provided for @fillChooseYourself.
  ///
  /// In en, this message translates to:
  /// **'Choose these yourself:'**
  String get fillChooseYourself;

  /// No description provided for @fillOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Fill again, replacing values'**
  String get fillOverwrite;

  /// No description provided for @fillPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file to upload'**
  String get fillPickFile;

  /// No description provided for @fillFromKit.
  ///
  /// In en, this message translates to:
  /// **'From this exam\'s kit'**
  String get fillFromKit;

  /// No description provided for @fillNoKitYet.
  ///
  /// In en, this message translates to:
  /// **'No kit made for this exam yet. Make one from the exam page.'**
  String get fillNoKitYet;

  /// No description provided for @fillOtherFile.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get fillOtherFile;

  /// No description provided for @fillChooseFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Choose from phone'**
  String get fillChooseFromPhone;

  /// No description provided for @fillCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow camera?'**
  String get fillCameraTitle;

  /// No description provided for @fillCameraBody.
  ///
  /// In en, this message translates to:
  /// **'{site} wants to use the camera, for example to take a live photo.'**
  String fillCameraBody(String site);

  /// No description provided for @fillIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'How form filling works'**
  String get fillIntroTitle;

  /// No description provided for @fillIntro1.
  ///
  /// In en, this message translates to:
  /// **'Log in and open the application form as usual.'**
  String get fillIntro1;

  /// No description provided for @fillIntro2.
  ///
  /// In en, this message translates to:
  /// **'Tap Fill this page. Your profile details go into the matching boxes.'**
  String get fillIntro2;

  /// No description provided for @fillIntro3.
  ///
  /// In en, this message translates to:
  /// **'Check every value. Captcha, OTP, declarations and the submit button are always left to you.'**
  String get fillIntro3;

  /// No description provided for @fillIntro4.
  ///
  /// In en, this message translates to:
  /// **'It works only on official sites. Your details never leave your phone.'**
  String get fillIntro4;

  /// No description provided for @portalsNational.
  ///
  /// In en, this message translates to:
  /// **'National exams'**
  String get portalsNational;

  /// No description provided for @portalsState.
  ///
  /// In en, this message translates to:
  /// **'State exams'**
  String get portalsState;

  /// No description provided for @portalSearch.
  ///
  /// In en, this message translates to:
  /// **'Search portals'**
  String get portalSearch;

  /// No description provided for @portalOpenOther.
  ///
  /// In en, this message translates to:
  /// **'Open another official site'**
  String get portalOpenOther;

  /// No description provided for @portalUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://….gov.in'**
  String get portalUrlHint;

  /// No description provided for @portalOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get portalOpen;

  /// No description provided for @remindersChannel.
  ///
  /// In en, this message translates to:
  /// **'Certificate expiry'**
  String get remindersChannel;

  /// No description provided for @remindersChannelSub.
  ///
  /// In en, this message translates to:
  /// **'Reminders before an income, EWS or NCL certificate lapses'**
  String get remindersChannelSub;

  /// No description provided for @reminderSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'{doc} is valid till {date}'**
  String reminderSoonTitle(String doc, String date);

  /// No description provided for @reminderSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Apply for a new one now so it\'s ready for your next form.'**
  String get reminderSoonBody;

  /// No description provided for @reminderExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'{doc} has lapsed'**
  String reminderExpiredTitle(String doc);

  /// No description provided for @reminderExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'It was valid till {date}. Get a new one before you apply.'**
  String reminderExpiredBody(String date);

  /// No description provided for @remindersSetting.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersSetting;

  /// No description provided for @remindersSettingSub.
  ///
  /// In en, this message translates to:
  /// **'Application dates you track, and certificates in the Vault before they lapse'**
  String get remindersSettingSub;

  /// No description provided for @docsExpireSoon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lapses soon} other{{count} lapse soon}}'**
  String docsExpireSoon(int count);

  /// No description provided for @docExpiredOn.
  ///
  /// In en, this message translates to:
  /// **'Lapsed on {date}'**
  String docExpiredOn(String date);

  /// No description provided for @docDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{last day today} =1{1 day left} other{{days} days left}}'**
  String docDaysLeft(int days);

  /// No description provided for @docValidTill.
  ///
  /// In en, this message translates to:
  /// **'Valid till {date}'**
  String docValidTill(String date);

  /// No description provided for @docSetValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Set valid-till date'**
  String get docSetValidUntil;

  /// No description provided for @docClearValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Remove valid-till date'**
  String get docClearValidUntil;

  /// No description provided for @docValidUntilPrompt.
  ///
  /// In en, this message translates to:
  /// **'Valid till (as printed on the certificate)'**
  String get docValidUntilPrompt;

  /// No description provided for @homeCertsLapsing.
  ///
  /// In en, this message translates to:
  /// **'Certificates to renew'**
  String get homeCertsLapsing;

  /// No description provided for @ocrTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill from a document'**
  String get ocrTitle;

  /// No description provided for @ocrProfileCard.
  ///
  /// In en, this message translates to:
  /// **'Fill from Aadhaar or marksheet'**
  String get ocrProfileCard;

  /// No description provided for @ocrProfileCardSub.
  ///
  /// In en, this message translates to:
  /// **'Take a photo; check each detail before it\'s saved'**
  String get ocrProfileCardSub;

  /// No description provided for @ocrReadIntoProfile.
  ///
  /// In en, this message translates to:
  /// **'Read details into profile'**
  String get ocrReadIntoProfile;

  /// No description provided for @ocrChooseDoc.
  ///
  /// In en, this message translates to:
  /// **'Which document?'**
  String get ocrChooseDoc;

  /// No description provided for @ocrReadsAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Name, date of birth, gender, address, last 4 digits'**
  String get ocrReadsAadhaar;

  /// No description provided for @ocrReadsMarksheet.
  ///
  /// In en, this message translates to:
  /// **'Board, roll number, year, marks, parents\' names'**
  String get ocrReadsMarksheet;

  /// No description provided for @ocrPhotoTips.
  ///
  /// In en, this message translates to:
  /// **'Lay it flat in good light, with the whole page in the frame and no glare.'**
  String get ocrPhotoTips;

  /// No description provided for @ocrFromVault.
  ///
  /// In en, this message translates to:
  /// **'From the Vault'**
  String get ocrFromVault;

  /// No description provided for @ocrNewPhotoOrPdf.
  ///
  /// In en, this message translates to:
  /// **'Take a photo or choose a file'**
  String get ocrNewPhotoOrPdf;

  /// No description provided for @ocrNewPhotoOrPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Camera, gallery, scanner or a PDF (DigiLocker PDFs work best)'**
  String get ocrNewPhotoOrPdfSub;

  /// No description provided for @ocrReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the document on your phone…'**
  String get ocrReading;

  /// No description provided for @ocrPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Read on your phone; nothing is uploaded. From Aadhaar only the last 4 digits are kept.'**
  String get ocrPrivacy;

  /// No description provided for @ocrCheckEach.
  ///
  /// In en, this message translates to:
  /// **'Check each value against the document. Edit anything read wrongly; untick what you don\'t want.'**
  String get ocrCheckEach;

  /// No description provided for @ocrAlreadyInProfile.
  ///
  /// In en, this message translates to:
  /// **'Already in your profile'**
  String get ocrAlreadyInProfile;

  /// No description provided for @ocrReplaces.
  ///
  /// In en, this message translates to:
  /// **'Replaces: {value}'**
  String ocrReplaces(String value);

  /// No description provided for @ocrAddToProfile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Save} =1{Add 1 detail} other{Add {count} details}}'**
  String ocrAddToProfile(int count);

  /// No description provided for @ocrSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Saved} =1{Added 1 detail to your profile} other{Added {count} details to your profile}}'**
  String ocrSaved(int count);

  /// No description provided for @ocrAlsoSaveToVault.
  ///
  /// In en, this message translates to:
  /// **'Also keep this {doc} in the Vault'**
  String ocrAlsoSaveToVault(String doc);

  /// No description provided for @ocrNothingFound.
  ///
  /// In en, this message translates to:
  /// **'No details could be read. Try a sharper photo in good light, or a DigiLocker PDF.'**
  String get ocrNothingFound;

  /// No description provided for @ocrTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try another photo'**
  String get ocrTryAgain;

  /// No description provided for @ocrShowText.
  ///
  /// In en, this message translates to:
  /// **'Show the text that was read'**
  String get ocrShowText;

  /// No description provided for @ocrFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this file. Try a photo instead.'**
  String get ocrFailed;

  /// No description provided for @ocrLockedPdf.
  ///
  /// In en, this message translates to:
  /// **'This PDF is locked. Enter its password, or use a photo instead.'**
  String get ocrLockedPdf;

  /// No description provided for @ocrPdfPassword.
  ///
  /// In en, this message translates to:
  /// **'PDF password'**
  String get ocrPdfPassword;

  /// No description provided for @ocrPdfPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'For e-Aadhaar: the first 4 letters of your name in capitals, then your birth year (e.g. RAHU2001).'**
  String get ocrPdfPasswordHint;

  /// No description provided for @myApplications.
  ///
  /// In en, this message translates to:
  /// **'My applications'**
  String get myApplications;

  /// No description provided for @trackAnExam.
  ///
  /// In en, this message translates to:
  /// **'Track an exam'**
  String get trackAnExam;

  /// No description provided for @trackerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Keep every application in one place: application number, fee, last date, admit card and exam date, with reminders. Tap Track an exam to start.'**
  String get trackerEmpty;

  /// No description provided for @feePaid.
  ///
  /// In en, this message translates to:
  /// **'Fee paid'**
  String get feePaid;

  /// No description provided for @feeNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Fee not paid'**
  String get feeNotPaid;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{today} =1{tomorrow} other{in {days} days}}'**
  String inDays(int days);

  /// No description provided for @appNoShort.
  ///
  /// In en, this message translates to:
  /// **'Application no. {no}'**
  String appNoShort(String no);

  /// No description provided for @trackOtherExam.
  ///
  /// In en, this message translates to:
  /// **'Track \"{name}\" (not in the list)'**
  String trackOtherExam(String name);

  /// No description provided for @deleteApplication.
  ///
  /// In en, this message translates to:
  /// **'Delete application'**
  String get deleteApplication;

  /// No description provided for @deleteApplicationBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and its files from this phone? This doesn\'t affect the application on the portal.'**
  String deleteApplicationBody(String name);

  /// No description provided for @applicationNotFound.
  ///
  /// In en, this message translates to:
  /// **'This application was deleted.'**
  String get applicationNotFound;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @openExamPage.
  ///
  /// In en, this message translates to:
  /// **'Open exam page'**
  String get openExamPage;

  /// No description provided for @applicationYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get applicationYear;

  /// No description provided for @openPortal.
  ///
  /// In en, this message translates to:
  /// **'Open portal'**
  String get openPortal;

  /// No description provided for @applicationStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get applicationStatus;

  /// No description provided for @applicationNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get applicationNumbers;

  /// No description provided for @applicationNo.
  ///
  /// In en, this message translates to:
  /// **'Application number'**
  String get applicationNo;

  /// No description provided for @registrationNo.
  ///
  /// In en, this message translates to:
  /// **'Registration / OTR number'**
  String get registrationNo;

  /// No description provided for @registrationNoHelp.
  ///
  /// In en, this message translates to:
  /// **'One Time Registration ID, if the portal uses one (UPSC, SSC, state PSCs)'**
  String get registrationNoHelp;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password hint'**
  String get passwordHint;

  /// No description provided for @passwordHintHelp.
  ///
  /// In en, this message translates to:
  /// **'Only a hint to help you remember, never the password itself'**
  String get passwordHintHelp;

  /// No description provided for @fee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get fee;

  /// No description provided for @feeAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get feeAmount;

  /// No description provided for @transactionId.
  ///
  /// In en, this message translates to:
  /// **'Transaction / reference ID'**
  String get transactionId;

  /// No description provided for @importantDates.
  ///
  /// In en, this message translates to:
  /// **'Important dates'**
  String get importantDates;

  /// No description provided for @importantDatesHelp.
  ///
  /// In en, this message translates to:
  /// **'Add the dates from the notification. You\'ll be reminded before each one.'**
  String get importantDatesHelp;

  /// No description provided for @addDate.
  ///
  /// In en, this message translates to:
  /// **'Add date'**
  String get addDate;

  /// No description provided for @resultNote.
  ///
  /// In en, this message translates to:
  /// **'Result (qualified, marks, rank…)'**
  String get resultNote;

  /// No description provided for @applicationFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get applicationFiles;

  /// No description provided for @addApplicationFile.
  ///
  /// In en, this message translates to:
  /// **'Add confirmation page, receipt or admit card'**
  String get addApplicationFile;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @trackerPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Saved encrypted on this phone, and in your backup if you use one.'**
  String get trackerPrivacy;

  /// No description provided for @applicationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 application} other{{count} applications}}'**
  String applicationsCount(int count);

  /// No description provided for @openMyApplication.
  ///
  /// In en, this message translates to:
  /// **'Open my application'**
  String get openMyApplication;

  /// No description provided for @trackThisApplication.
  ///
  /// In en, this message translates to:
  /// **'Track this application'**
  String get trackThisApplication;

  /// No description provided for @comingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get comingUp;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @saveToTracker.
  ///
  /// In en, this message translates to:
  /// **'Save to my applications'**
  String get saveToTracker;

  /// No description provided for @kdLastDate.
  ///
  /// In en, this message translates to:
  /// **'Last date to apply'**
  String get kdLastDate;

  /// No description provided for @kdFeeLastDate.
  ///
  /// In en, this message translates to:
  /// **'Last date for fee'**
  String get kdFeeLastDate;

  /// No description provided for @kdCorrectionFrom.
  ///
  /// In en, this message translates to:
  /// **'Correction window opens'**
  String get kdCorrectionFrom;

  /// No description provided for @kdCorrectionTill.
  ///
  /// In en, this message translates to:
  /// **'Correction window closes'**
  String get kdCorrectionTill;

  /// No description provided for @kdAdmitCard.
  ///
  /// In en, this message translates to:
  /// **'Admit card release'**
  String get kdAdmitCard;

  /// No description provided for @kdExamDate.
  ///
  /// In en, this message translates to:
  /// **'Exam date'**
  String get kdExamDate;

  /// No description provided for @kdAnswerKey.
  ///
  /// In en, this message translates to:
  /// **'Answer key'**
  String get kdAnswerKey;

  /// No description provided for @kdResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get kdResult;

  /// No description provided for @stPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planning to apply'**
  String get stPlanned;

  /// No description provided for @stApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get stApplied;

  /// No description provided for @stAdmitCard.
  ///
  /// In en, this message translates to:
  /// **'Admit card out'**
  String get stAdmitCard;

  /// No description provided for @stAppeared.
  ///
  /// In en, this message translates to:
  /// **'Exam given'**
  String get stAppeared;

  /// No description provided for @stResult.
  ///
  /// In en, this message translates to:
  /// **'Result out'**
  String get stResult;

  /// No description provided for @fkConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Confirmation page'**
  String get fkConfirmation;

  /// No description provided for @fkFeeReceipt.
  ///
  /// In en, this message translates to:
  /// **'Fee receipt'**
  String get fkFeeReceipt;

  /// No description provided for @fkAdmitCard.
  ///
  /// In en, this message translates to:
  /// **'Admit card'**
  String get fkAdmitCard;

  /// No description provided for @fkOther.
  ///
  /// In en, this message translates to:
  /// **'Other file'**
  String get fkOther;

  /// No description provided for @reminderAppTitle.
  ///
  /// In en, this message translates to:
  /// **'{exam}: {what}'**
  String reminderAppTitle(String exam, String what);

  /// No description provided for @reminderAppEarly.
  ///
  /// In en, this message translates to:
  /// **'In 3 days, on {date}. Don\'t wait for the last day; portals slow down.'**
  String reminderAppEarly(String date);

  /// No description provided for @reminderAppToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}.'**
  String reminderAppToday(String date);

  /// No description provided for @reminderExamEve.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow. Keep your admit card, original photo ID and photos ready, and check the reporting time.'**
  String get reminderExamEve;

  /// No description provided for @reminderExamDay.
  ///
  /// In en, this message translates to:
  /// **'Today. Carry your admit card and original photo ID, and reach before the gate closes. All the best!'**
  String get reminderExamDay;

  /// No description provided for @remindersAppChannel.
  ///
  /// In en, this message translates to:
  /// **'Application dates'**
  String get remindersAppChannel;

  /// No description provided for @remindersAppChannelSub.
  ///
  /// In en, this message translates to:
  /// **'Last dates, admit card, exam day and results for the exams you track'**
  String get remindersAppChannelSub;

  /// No description provided for @notices.
  ///
  /// In en, this message translates to:
  /// **'Exam notices'**
  String get notices;

  /// No description provided for @noticesFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get noticesFollowing;

  /// No description provided for @noticesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get noticesAll;

  /// No description provided for @noticesNone.
  ///
  /// In en, this message translates to:
  /// **'No notices yet.'**
  String get noticesNone;

  /// No description provided for @noticesNoneFollowing.
  ///
  /// In en, this message translates to:
  /// **'Follow an exam, or track an application, to see its notices here.'**
  String get noticesNoneFollowing;

  /// No description provided for @noticeNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get noticeNew;

  /// No description provided for @noticeTentative.
  ///
  /// In en, this message translates to:
  /// **'Tentative'**
  String get noticeTentative;

  /// No description provided for @noticeTentativeHelp.
  ///
  /// In en, this message translates to:
  /// **'Dates can change. Check the official notice.'**
  String get noticeTentativeHelp;

  /// No description provided for @noticeSource.
  ///
  /// In en, this message translates to:
  /// **'Official notice'**
  String get noticeSource;

  /// No description provided for @noticePublished.
  ///
  /// In en, this message translates to:
  /// **'Published {date}'**
  String noticePublished(String date);

  /// No description provided for @noticeReferenceOnly.
  ///
  /// In en, this message translates to:
  /// **'For reference: these dates aren\'t added to your application.'**
  String get noticeReferenceOnly;

  /// No description provided for @followExam.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get followExam;

  /// No description provided for @followingExam.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingExam;

  /// No description provided for @followHelp.
  ///
  /// In en, this message translates to:
  /// **'Get reminders for last dates from official notices'**
  String get followHelp;

  /// No description provided for @followedViaApplication.
  ///
  /// In en, this message translates to:
  /// **'Followed while you track this application'**
  String get followedViaApplication;

  /// No description provided for @feedUpdated.
  ///
  /// In en, this message translates to:
  /// **'Notices updated'**
  String get feedUpdated;

  /// No description provided for @feedUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Notices are up to date'**
  String get feedUpToDate;

  /// No description provided for @feedOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for new notices. Try again when you\'re online.'**
  String get feedOffline;

  /// No description provided for @feedNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This build shows the notices it shipped with.'**
  String get feedNotConfigured;

  /// No description provided for @officialDatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Official dates'**
  String get officialDatesTitle;

  /// No description provided for @officialDatesBody.
  ///
  /// In en, this message translates to:
  /// **'The official notice has dates that aren\'t in your application:'**
  String get officialDatesBody;

  /// No description provided for @officialDateYours.
  ///
  /// In en, this message translates to:
  /// **'yours: {date}'**
  String officialDateYours(String date);

  /// No description provided for @useOfficialDates.
  ///
  /// In en, this message translates to:
  /// **'Use official dates'**
  String get useOfficialDates;

  /// No description provided for @officialDatesApplied.
  ///
  /// In en, this message translates to:
  /// **'Official dates added'**
  String get officialDatesApplied;

  /// No description provided for @homeNewNotices.
  ///
  /// In en, this message translates to:
  /// **'New exam notices'**
  String get homeNewNotices;

  /// No description provided for @nkCalendar.
  ///
  /// In en, this message translates to:
  /// **'Annual calendar'**
  String get nkCalendar;

  /// No description provided for @nkNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get nkNotification;

  /// No description provided for @nkDates.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get nkDates;

  /// No description provided for @nkCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction window'**
  String get nkCorrection;

  /// No description provided for @nkAdmitCard.
  ///
  /// In en, this message translates to:
  /// **'Admit card'**
  String get nkAdmitCard;

  /// No description provided for @nkAnswerKey.
  ///
  /// In en, this message translates to:
  /// **'Answer key'**
  String get nkAnswerKey;

  /// No description provided for @nkResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get nkResult;

  /// No description provided for @nkOther.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get nkOther;

  /// No description provided for @fillAuto.
  ///
  /// In en, this message translates to:
  /// **'Fill automatically'**
  String get fillAuto;

  /// No description provided for @rememberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remember for next forms'**
  String get rememberTitle;

  /// No description provided for @rememberHelp.
  ///
  /// In en, this message translates to:
  /// **'You typed these yourself. ExamKit can fill the same questions on other official forms. They are kept encrypted with your profile.'**
  String get rememberHelp;

  /// No description provided for @rememberToProfile.
  ///
  /// In en, this message translates to:
  /// **'Goes into your profile'**
  String get rememberToProfile;

  /// No description provided for @rememberDiscard.
  ///
  /// In en, this message translates to:
  /// **'Don\'t save'**
  String get rememberDiscard;

  /// No description provided for @rememberSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {n} answers'**
  String rememberSaved(int n);

  /// No description provided for @fillAttachTitle.
  ///
  /// In en, this message translates to:
  /// **'Attach from your kit:'**
  String get fillAttachTitle;

  /// No description provided for @fillAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach files'**
  String get fillAttach;

  /// No description provided for @fillAttached.
  ///
  /// In en, this message translates to:
  /// **'Attached {n} files. Check the preview on the page.'**
  String fillAttached(int n);

  /// No description provided for @savedAnswersTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved form answers'**
  String get savedAnswersTitle;

  /// No description provided for @savedAnswersSub.
  ///
  /// In en, this message translates to:
  /// **'{n} answers for questions not in your profile'**
  String savedAnswersSub(int n);

  /// No description provided for @savedAnswersHelp.
  ///
  /// In en, this message translates to:
  /// **'Answers you typed on official portals. ExamKit fills the same questions on other forms.'**
  String get savedAnswersHelp;

  /// No description provided for @savedAnswersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. When you type an answer on a portal that isn\'t in your profile, ExamKit offers to remember it.'**
  String get savedAnswersEmpty;

  /// No description provided for @savedAnswersDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all saved answers'**
  String get savedAnswersDeleteAll;

  /// No description provided for @editAnswer.
  ///
  /// In en, this message translates to:
  /// **'Edit answer'**
  String get editAnswer;

  /// No description provided for @secPostGraduation.
  ///
  /// In en, this message translates to:
  /// **'Post-graduation'**
  String get secPostGraduation;

  /// No description provided for @fReligion.
  ///
  /// In en, this message translates to:
  /// **'Religion'**
  String get fReligion;

  /// No description provided for @optHindu.
  ///
  /// In en, this message translates to:
  /// **'Hindu'**
  String get optHindu;

  /// No description provided for @optMuslim.
  ///
  /// In en, this message translates to:
  /// **'Muslim'**
  String get optMuslim;

  /// No description provided for @optChristian.
  ///
  /// In en, this message translates to:
  /// **'Christian'**
  String get optChristian;

  /// No description provided for @optSikh.
  ///
  /// In en, this message translates to:
  /// **'Sikh'**
  String get optSikh;

  /// No description provided for @optBuddhist.
  ///
  /// In en, this message translates to:
  /// **'Buddhist'**
  String get optBuddhist;

  /// No description provided for @optJain.
  ///
  /// In en, this message translates to:
  /// **'Jain'**
  String get optJain;

  /// No description provided for @optParsi.
  ///
  /// In en, this message translates to:
  /// **'Parsi'**
  String get optParsi;

  /// No description provided for @optOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get optOther;

  /// No description provided for @jobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest jobs'**
  String get jobsTitle;

  /// No description provided for @jobsOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get jobsOpenNow;

  /// No description provided for @jobsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get jobsUpcoming;

  /// No description provided for @jobsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here right now. Pull down to check for new notices.'**
  String get jobsEmpty;

  /// No description provided for @jobsOfficialOnly.
  ///
  /// In en, this message translates to:
  /// **'Every job comes from the recruiting body\'s own notice. Apply opens the official site.'**
  String get jobsOfficialOnly;

  /// No description provided for @jobsMyState.
  ///
  /// In en, this message translates to:
  /// **'My state + all-India'**
  String get jobsMyState;

  /// No description provided for @jobPosts.
  ///
  /// In en, this message translates to:
  /// **'{n} posts'**
  String jobPosts(int n);

  /// No description provided for @jobClosesIn.
  ///
  /// In en, this message translates to:
  /// **'Open · {n} days left'**
  String jobClosesIn(int n);

  /// No description provided for @jobLastDayToday.
  ///
  /// In en, this message translates to:
  /// **'Open · last day today'**
  String get jobLastDayToday;

  /// No description provided for @jobOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get jobOpen;

  /// No description provided for @jobOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Opens {date}'**
  String jobOpensOn(String date);

  /// No description provided for @jobLastDate.
  ///
  /// In en, this message translates to:
  /// **'Last date {date}'**
  String jobLastDate(String date);

  /// No description provided for @jobFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get jobFee;

  /// No description provided for @jobApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get jobApply;

  /// No description provided for @jobApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get jobApplied;

  /// No description provided for @fitLikely.
  ///
  /// In en, this message translates to:
  /// **'Likely eligible'**
  String get fitLikely;

  /// No description provided for @fitTooYoung.
  ///
  /// In en, this message translates to:
  /// **'Too young on the cutoff date'**
  String get fitTooYoung;

  /// No description provided for @fitTooOld.
  ///
  /// In en, this message translates to:
  /// **'Over the age limit'**
  String get fitTooOld;

  /// No description provided for @fitQualification.
  ///
  /// In en, this message translates to:
  /// **'Needs a higher qualification'**
  String get fitQualification;

  /// No description provided for @fitNeedDob.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth to check age'**
  String get fitNeedDob;

  /// No description provided for @fitHint.
  ///
  /// In en, this message translates to:
  /// **'A hint from your profile. Confirm in the official notice.'**
  String get fitHint;

  /// No description provided for @applyChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you open the form'**
  String get applyChecklistTitle;

  /// No description provided for @applyProfileReady.
  ///
  /// In en, this message translates to:
  /// **'Your profile has what forms usually ask for.'**
  String get applyProfileReady;

  /// No description provided for @applyProfileMissing.
  ///
  /// In en, this message translates to:
  /// **'Empty in your profile: {fields}'**
  String applyProfileMissing(String fields);

  /// No description provided for @applyFillProfile.
  ///
  /// In en, this message translates to:
  /// **'Fill profile'**
  String get applyFillProfile;

  /// No description provided for @applyKitReady.
  ///
  /// In en, this message translates to:
  /// **'Photo and signature kit for this exam is ready.'**
  String get applyKitReady;

  /// No description provided for @applyKitMissing.
  ///
  /// In en, this message translates to:
  /// **'No photo and signature kit for this exam yet.'**
  String get applyKitMissing;

  /// No description provided for @applyMakeKit.
  ///
  /// In en, this message translates to:
  /// **'Make kit'**
  String get applyMakeKit;

  /// No description provided for @applyNoAutofill.
  ///
  /// In en, this message translates to:
  /// **'ExamKit can\'t fill in this website\'s form. Keep your profile open and type your details yourself.'**
  String get applyNoAutofill;

  /// No description provided for @applyOtrNote.
  ///
  /// In en, this message translates to:
  /// **'This notice needs One Time Registration (OTR) first. Register on the same site, then apply.'**
  String get applyOtrNote;

  /// No description provided for @applyOpenForm.
  ///
  /// In en, this message translates to:
  /// **'Open the form'**
  String get applyOpenForm;

  /// No description provided for @applyDidSubmit.
  ///
  /// In en, this message translates to:
  /// **'Did you submit the form?'**
  String get applyDidSubmit;

  /// No description provided for @applyDidSubmitBody.
  ///
  /// In en, this message translates to:
  /// **'ExamKit adds it to My applications with the official dates and reminds you.'**
  String get applyDidSubmitBody;

  /// No description provided for @applyYesSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Yes, submitted'**
  String get applyYesSubmitted;

  /// No description provided for @applyNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get applyNotYet;

  /// No description provided for @applyTrackedApplied.
  ///
  /// In en, this message translates to:
  /// **'Added to My applications as Applied'**
  String get applyTrackedApplied;

  /// No description provided for @applyTrackedPlanned.
  ///
  /// In en, this message translates to:
  /// **'Added to My applications. You\'ll be reminded before the last date.'**
  String get applyTrackedPlanned;

  /// No description provided for @homeJobsOpen.
  ///
  /// In en, this message translates to:
  /// **'Jobs open now: {n}'**
  String homeJobsOpen(int n);

  /// No description provided for @loginNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not set up for this app yet ({code}). Try again later.'**
  String loginNotSetUp(String code);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ExamKit'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your Google account to keep your profile, documents and applications safe.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeSkipWarning.
  ///
  /// In en, this message translates to:
  /// **'You can skip and use everything without an account. But then your profile, documents and applications are kept only on this phone: if you uninstall the app, clear its data, or lose or change the phone, they are gone for good.'**
  String get welcomeSkipWarning;

  /// No description provided for @welcomeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get welcomeSkip;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you preparing for?'**
  String get goalsTitle;

  /// No description provided for @goalsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more. Jobs and official notices for these show first; you can change this any time.'**
  String get goalsHint;

  /// No description provided for @goalsPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one'**
  String get goalsPickOne;

  /// No description provided for @goalsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue ({n} selected)'**
  String goalsContinue(int n);

  /// No description provided for @goalsEdit.
  ///
  /// In en, this message translates to:
  /// **'Change my goals'**
  String get goalsEdit;

  /// No description provided for @goalsAsk.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you are preparing for, to see matching jobs first'**
  String get goalsAsk;

  /// No description provided for @goalsMine.
  ///
  /// In en, this message translates to:
  /// **'My exam goals'**
  String get goalsMine;

  /// No description provided for @jobsMyGoals.
  ///
  /// In en, this message translates to:
  /// **'My goals'**
  String get jobsMyGoals;

  /// No description provided for @goalGroupEntrance.
  ///
  /// In en, this message translates to:
  /// **'Entrance exams'**
  String get goalGroupEntrance;

  /// No description provided for @goalGroupGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government jobs'**
  String get goalGroupGovernment;

  /// No description provided for @goalJee.
  ///
  /// In en, this message translates to:
  /// **'JEE (Engineering)'**
  String get goalJee;

  /// No description provided for @goalNeet.
  ///
  /// In en, this message translates to:
  /// **'NEET UG (Medical)'**
  String get goalNeet;

  /// No description provided for @goalNeetPg.
  ///
  /// In en, this message translates to:
  /// **'NEET PG'**
  String get goalNeetPg;

  /// No description provided for @goalCuet.
  ///
  /// In en, this message translates to:
  /// **'CUET (UG)'**
  String get goalCuet;

  /// No description provided for @goalClat.
  ///
  /// In en, this message translates to:
  /// **'CLAT (Law)'**
  String get goalClat;

  /// No description provided for @goalCat.
  ///
  /// In en, this message translates to:
  /// **'CAT (MBA)'**
  String get goalCat;

  /// No description provided for @goalGate.
  ///
  /// In en, this message translates to:
  /// **'GATE'**
  String get goalGate;

  /// No description provided for @goalUpsc.
  ///
  /// In en, this message translates to:
  /// **'UPSC Civil Services'**
  String get goalUpsc;

  /// No description provided for @goalStatePsc.
  ///
  /// In en, this message translates to:
  /// **'State PSC / PCS'**
  String get goalStatePsc;

  /// No description provided for @goalSsc.
  ///
  /// In en, this message translates to:
  /// **'SSC (CGL, CHSL, GD)'**
  String get goalSsc;

  /// No description provided for @goalRailways.
  ///
  /// In en, this message translates to:
  /// **'Railways (RRB)'**
  String get goalRailways;

  /// No description provided for @goalBanking.
  ///
  /// In en, this message translates to:
  /// **'Banking (IBPS, SBI, RBI)'**
  String get goalBanking;

  /// No description provided for @goalPolice.
  ///
  /// In en, this message translates to:
  /// **'Police (Constable, SI)'**
  String get goalPolice;

  /// No description provided for @goalDefence.
  ///
  /// In en, this message translates to:
  /// **'Defence (NDA, CDS, Agniveer)'**
  String get goalDefence;

  /// No description provided for @goalTeaching.
  ///
  /// In en, this message translates to:
  /// **'Teaching (TET, CTET)'**
  String get goalTeaching;

  /// No description provided for @goalJudiciary.
  ///
  /// In en, this message translates to:
  /// **'Judiciary (PCS-J)'**
  String get goalJudiciary;

  /// No description provided for @goalAgriculture.
  ///
  /// In en, this message translates to:
  /// **'Agriculture (ICAR, ASRB)'**
  String get goalAgriculture;

  /// No description provided for @goalStateJobs.
  ///
  /// In en, this message translates to:
  /// **'Other state govt jobs'**
  String get goalStateJobs;

  /// No description provided for @homeHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeHello(String name);

  /// No description provided for @homeHelloAnon.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get homeHelloAnon;

  /// No description provided for @homeHeroSub.
  ///
  /// In en, this message translates to:
  /// **'Keep your details and documents ready for every form.'**
  String get homeHeroSub;

  /// No description provided for @homeForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get homeForYou;

  /// No description provided for @toolsGroupForms.
  ///
  /// In en, this message translates to:
  /// **'Forms and files'**
  String get toolsGroupForms;

  /// No description provided for @toolsGroupPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photo, signature and ID'**
  String get toolsGroupPhotos;

  /// No description provided for @toolsGroupPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF tools'**
  String get toolsGroupPdf;

  /// No description provided for @profileDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get profileDetails;

  /// No description provided for @profileMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get profileMore;

  /// No description provided for @vaultCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates and ID proofs'**
  String get vaultCertificates;

  /// No description provided for @signInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInGoogle;

  /// No description provided for @signInGoogleNote.
  ///
  /// In en, this message translates to:
  /// **'We only see your name and email address. We never post anything or read your mail.'**
  String get signInGoogleNote;

  /// No description provided for @backupSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your data safe'**
  String get backupSetupTitle;

  /// No description provided for @backupSetupSub.
  ///
  /// In en, this message translates to:
  /// **'Set a backup passphrase. ExamKit then backs up your profile, documents and applications by itself, encrypted on this phone before upload.'**
  String get backupSetupSub;

  /// No description provided for @backupSetupRestoreSub.
  ///
  /// In en, this message translates to:
  /// **'Your account has a backup from {date}. Enter its passphrase to bring everything back to this phone.'**
  String backupSetupRestoreSub(String date);

  /// No description provided for @backupSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip backup?'**
  String get backupSkipTitle;

  /// No description provided for @backupSkipBody.
  ///
  /// In en, this message translates to:
  /// **'Without backup, uninstalling the app or losing this phone deletes your profile, documents and applications. You can turn it on later from Profile, then Account.'**
  String get backupSkipBody;

  /// No description provided for @backupSkipConfirm.
  ///
  /// In en, this message translates to:
  /// **'Skip anyway'**
  String get backupSkipConfirm;

  /// No description provided for @homeNotBackedUp.
  ///
  /// In en, this message translates to:
  /// **'You are signed in, but your data is not backed up yet. If you uninstall the app or lose this phone, it is gone.'**
  String get homeNotBackedUp;

  /// No description provided for @sizeStampSmall.
  ///
  /// In en, this message translates to:
  /// **'Small stamp (20×25 mm)'**
  String get sizeStampSmall;

  /// No description provided for @photoHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many photos'**
  String get photoHowMany;

  /// No description provided for @photoCountOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} that fit'**
  String photoCountOf(int count, int max);

  /// No description provided for @createPhoto.
  ///
  /// In en, this message translates to:
  /// **'Make photo'**
  String get createPhoto;

  /// No description provided for @photoReady.
  ///
  /// In en, this message translates to:
  /// **'Photo ready'**
  String get photoReady;

  /// No description provided for @toolConvert.
  ///
  /// In en, this message translates to:
  /// **'Change photo format'**
  String get toolConvert;

  /// No description provided for @toolConvertSub.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG, WebP, PDF and more'**
  String get toolConvertSub;

  /// No description provided for @convertSource.
  ///
  /// In en, this message translates to:
  /// **'Now: {format}, {size}'**
  String convertSource(String format, String size);

  /// No description provided for @convertTo.
  ///
  /// In en, this message translates to:
  /// **'Convert to'**
  String get convertTo;

  /// No description provided for @convertQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality: {q}%'**
  String convertQuality(int q);

  /// No description provided for @convertNoTransparency.
  ///
  /// In en, this message translates to:
  /// **'This format has no see-through parts: they become white.'**
  String get convertNoTransparency;

  /// No description provided for @convertButton.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convertButton;

  /// No description provided for @convertReady.
  ///
  /// In en, this message translates to:
  /// **'Converted file ready'**
  String get convertReady;

  /// No description provided for @toolSignature.
  ///
  /// In en, this message translates to:
  /// **'E-signature'**
  String get toolSignature;

  /// No description provided for @toolSignatureSub.
  ///
  /// In en, this message translates to:
  /// **'Sign with your finger, get a clean signature'**
  String get toolSignatureSub;

  /// No description provided for @sigHint.
  ///
  /// In en, this message translates to:
  /// **'Sign inside the box. Turn the phone sideways for more room.'**
  String get sigHint;

  /// No description provided for @sigUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get sigUndo;

  /// No description provided for @sigClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get sigClear;

  /// No description provided for @sigInk.
  ///
  /// In en, this message translates to:
  /// **'Ink'**
  String get sigInk;

  /// No description provided for @sigInkBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get sigInkBlack;

  /// No description provided for @sigInkBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get sigInkBlue;

  /// No description provided for @sigTransparent.
  ///
  /// In en, this message translates to:
  /// **'See-through background (PNG)'**
  String get sigTransparent;

  /// No description provided for @sigEmpty.
  ///
  /// In en, this message translates to:
  /// **'Sign in the box first.'**
  String get sigEmpty;

  /// No description provided for @sigMake.
  ///
  /// In en, this message translates to:
  /// **'Make signature file'**
  String get sigMake;

  /// No description provided for @sigReady.
  ///
  /// In en, this message translates to:
  /// **'Signature ready'**
  String get sigReady;

  /// No description provided for @sigSaveVault.
  ///
  /// In en, this message translates to:
  /// **'Use as my Vault signature'**
  String get sigSaveVault;

  /// No description provided for @sigResize.
  ///
  /// In en, this message translates to:
  /// **'Resize for a form'**
  String get sigResize;

  /// No description provided for @sigNote.
  ///
  /// In en, this message translates to:
  /// **'Many exams want a signature on paper, photographed. Check the notice; for those, use the Vault signature scan instead.'**
  String get sigNote;

  /// No description provided for @docReadingDates.
  ///
  /// In en, this message translates to:
  /// **'Reading the dates on the certificate…'**
  String get docReadingDates;

  /// No description provided for @docDatesFound.
  ///
  /// In en, this message translates to:
  /// **'Dates read from the certificate'**
  String get docDatesFound;

  /// No description provided for @docFoundValidPrinted.
  ///
  /// In en, this message translates to:
  /// **'Valid till {date} (printed on it)'**
  String docFoundValidPrinted(String date);

  /// No description provided for @docDatesCheck.
  ///
  /// In en, this message translates to:
  /// **'Check them against the certificate.'**
  String get docDatesCheck;

  /// No description provided for @docDatesOk.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get docDatesOk;

  /// No description provided for @docDatesChange.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get docDatesChange;

  /// No description provided for @docIssueNotRead.
  ///
  /// In en, this message translates to:
  /// **'Could not read the issue date. Pick the date printed on the certificate.'**
  String get docIssueNotRead;

  /// No description provided for @docValidTillEstimate.
  ///
  /// In en, this message translates to:
  /// **'Valid till {date} (estimate)'**
  String docValidTillEstimate(String date);

  /// No description provided for @docValidityEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'No validity is printed, so it is estimated as the financial year it was issued in. Each exam notice says which issue dates it accepts: check it.'**
  String get docValidityEstimateNote;

  /// No description provided for @docReadDates.
  ///
  /// In en, this message translates to:
  /// **'Read dates from certificate'**
  String get docReadDates;

  /// No description provided for @toolPhotoMaker.
  ///
  /// In en, this message translates to:
  /// **'Passport & stamp photo maker'**
  String get toolPhotoMaker;

  /// No description provided for @toolPhotoMakerSub.
  ///
  /// In en, this message translates to:
  /// **'Crop, white background, edit, add signature'**
  String get toolPhotoMakerSub;

  /// No description provided for @makerTabCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get makerTabCrop;

  /// No description provided for @makerTabAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get makerTabAdjust;

  /// No description provided for @makerTabBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get makerTabBackground;

  /// No description provided for @makerTabExtras.
  ///
  /// In en, this message translates to:
  /// **'Extras'**
  String get makerTabExtras;

  /// No description provided for @makerCropHint.
  ///
  /// In en, this message translates to:
  /// **'Drag and pinch the photo to place your face in the frame.'**
  String get makerCropHint;

  /// No description provided for @makerRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get makerRotate;

  /// No description provided for @makerFlip.
  ///
  /// In en, this message translates to:
  /// **'Mirror'**
  String get makerFlip;

  /// No description provided for @makerStraighten.
  ///
  /// In en, this message translates to:
  /// **'Straighten'**
  String get makerStraighten;

  /// No description provided for @makerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get makerReset;

  /// No description provided for @adjExposure.
  ///
  /// In en, this message translates to:
  /// **'Exposure'**
  String get adjExposure;

  /// No description provided for @adjBrilliance.
  ///
  /// In en, this message translates to:
  /// **'Brilliance'**
  String get adjBrilliance;

  /// No description provided for @adjBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get adjBrightness;

  /// No description provided for @adjContrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get adjContrast;

  /// No description provided for @adjHighlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get adjHighlights;

  /// No description provided for @adjShadows.
  ///
  /// In en, this message translates to:
  /// **'Shadows'**
  String get adjShadows;

  /// No description provided for @adjSaturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get adjSaturation;

  /// No description provided for @adjWarmth.
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get adjWarmth;

  /// No description provided for @bgOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get bgOriginal;

  /// No description provided for @bgWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get bgWhite;

  /// No description provided for @bgOffWhite.
  ///
  /// In en, this message translates to:
  /// **'Off-white'**
  String get bgOffWhite;

  /// No description provided for @bgLightBlue.
  ///
  /// In en, this message translates to:
  /// **'Light blue'**
  String get bgLightBlue;

  /// No description provided for @bgLightGrey.
  ///
  /// In en, this message translates to:
  /// **'Light grey'**
  String get bgLightGrey;

  /// No description provided for @bgFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding you in the photo…'**
  String get bgFinding;

  /// No description provided for @bgNeedsDownload.
  ///
  /// In en, this message translates to:
  /// **'The background tool downloads once through Google Play services. Connect to the internet, wait a minute and try again.'**
  String get bgNeedsDownload;

  /// No description provided for @bgNoPerson.
  ///
  /// In en, this message translates to:
  /// **'Could not find a person in this photo. Use a photo of your face and shoulders.'**
  String get bgNoPerson;

  /// No description provided for @bgHint.
  ///
  /// In en, this message translates to:
  /// **'Done on your phone. Check the edges around your hair. Most notices ask for a plain white or light background.'**
  String get bgHint;

  /// No description provided for @borderLabel.
  ///
  /// In en, this message translates to:
  /// **'Border'**
  String get borderLabel;

  /// No description provided for @borderNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get borderNone;

  /// No description provided for @borderBlack.
  ///
  /// In en, this message translates to:
  /// **'Black line'**
  String get borderBlack;

  /// No description provided for @borderGrey.
  ///
  /// In en, this message translates to:
  /// **'Grey line'**
  String get borderGrey;

  /// No description provided for @makerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get makerNameLabel;

  /// No description provided for @makerDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get makerDateLabel;

  /// No description provided for @makerSignature.
  ///
  /// In en, this message translates to:
  /// **'Add my signature below the photo'**
  String get makerSignature;

  /// No description provided for @makerSigVault.
  ///
  /// In en, this message translates to:
  /// **'Vault signature'**
  String get makerSigVault;

  /// No description provided for @makerSigPick.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get makerSigPick;

  /// No description provided for @makerSigNone.
  ///
  /// In en, this message translates to:
  /// **'No signature in the Vault yet. Choose an image, or make one with E-signature.'**
  String get makerSigNone;

  /// No description provided for @makerUseVault.
  ///
  /// In en, this message translates to:
  /// **'Use as my Vault photo'**
  String get makerUseVault;

  /// No description provided for @makerPrint.
  ///
  /// In en, this message translates to:
  /// **'Print on A4'**
  String get makerPrint;

  /// No description provided for @printFromMade.
  ///
  /// In en, this message translates to:
  /// **'Made in ExamKit'**
  String get printFromMade;

  /// No description provided for @printNoneMade.
  ///
  /// In en, this message translates to:
  /// **'No photos made yet. Use the photo maker first.'**
  String get printNoneMade;

  /// No description provided for @printReadyMade.
  ///
  /// In en, this message translates to:
  /// **'Already made to size: printed as it is, without cropping.'**
  String get printReadyMade;

  /// No description provided for @unlockApp.
  ///
  /// In en, this message translates to:
  /// **'Unlock ExamKit'**
  String get unlockApp;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get wrongPin;

  /// No description provided for @tooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait {seconds} s'**
  String tooManyTries(int seconds);

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPin;

  /// No description provided for @choosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN'**
  String get choosePin;

  /// No description provided for @enterPinAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get enterPinAgain;

  /// No description provided for @pinsDidNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs did not match. Start again.'**
  String get pinsDidNotMatch;

  /// No description provided for @toolSignPdf.
  ///
  /// In en, this message translates to:
  /// **'Sign a PDF'**
  String get toolSignPdf;

  /// No description provided for @toolSignPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Put your signature on a form or declaration'**
  String get toolSignPdfSub;

  /// No description provided for @signPdfHint.
  ///
  /// In en, this message translates to:
  /// **'Open a PDF, then put your signature on the pages that need it. Everything stays on your phone.'**
  String get signPdfHint;

  /// No description provided for @signPdfNoSignature.
  ///
  /// In en, this message translates to:
  /// **'No signature yet. Draw one, or use a photo of your signature.'**
  String get signPdfNoSignature;

  /// No description provided for @signPdfUsingVault.
  ///
  /// In en, this message translates to:
  /// **'Using the signature saved in your Vault'**
  String get signPdfUsingVault;

  /// No description provided for @signPdfUsingPicked.
  ///
  /// In en, this message translates to:
  /// **'Using the signature you picked'**
  String get signPdfUsingPicked;

  /// No description provided for @signPdfDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw signature'**
  String get signPdfDraw;

  /// No description provided for @signPdfPickImage.
  ///
  /// In en, this message translates to:
  /// **'Use a photo'**
  String get signPdfPickImage;

  /// No description provided for @signPdfPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String signPdfPageOf(int n, int total);

  /// No description provided for @signPdfPlaceHere.
  ///
  /// In en, this message translates to:
  /// **'Sign this page'**
  String get signPdfPlaceHere;

  /// No description provided for @signPdfRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from this page'**
  String get signPdfRemove;

  /// No description provided for @signPdfDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the signature into place. Use the slider to change its size.'**
  String get signPdfDragHint;

  /// No description provided for @signPdfSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get signPdfSize;

  /// No description provided for @signPdfSignedPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not signed on any page yet} =1{Signed on 1 page} other{Signed on {count} pages}}'**
  String signPdfSignedPages(int count);

  /// No description provided for @signPdfSave.
  ///
  /// In en, this message translates to:
  /// **'Save signed PDF'**
  String get signPdfSave;

  /// No description provided for @signPdfNothingPlaced.
  ///
  /// In en, this message translates to:
  /// **'Put the signature on at least one page first.'**
  String get signPdfNothingPlaced;

  /// No description provided for @signedPdf.
  ///
  /// In en, this message translates to:
  /// **'Signed PDF'**
  String get signedPdf;

  /// No description provided for @signPdfNote.
  ///
  /// In en, this message translates to:
  /// **'Signed pages are saved as pictures; the other pages stay as they were.'**
  String get signPdfNote;

  /// No description provided for @toolMaskAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Masked Aadhaar'**
  String get toolMaskAadhaar;

  /// No description provided for @toolMaskAadhaarSub.
  ///
  /// In en, this message translates to:
  /// **'Hide the first 8 digits before you share it'**
  String get toolMaskAadhaarSub;

  /// No description provided for @maskHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a photo of your Aadhaar or the e-Aadhaar PDF. The first 8 digits are hidden on your phone; nothing is uploaded.'**
  String get maskHint;

  /// No description provided for @maskPickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar photo'**
  String get maskPickPhoto;

  /// No description provided for @maskPickPdf.
  ///
  /// In en, this message translates to:
  /// **'e-Aadhaar PDF'**
  String get maskPickPdf;

  /// No description provided for @maskFromVault.
  ///
  /// In en, this message translates to:
  /// **'From Vault'**
  String get maskFromVault;

  /// No description provided for @maskFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding the Aadhaar number…'**
  String get maskFinding;

  /// No description provided for @maskFoundNone.
  ///
  /// In en, this message translates to:
  /// **'No Aadhaar number was found. Drag on the picture to cover it yourself.'**
  String get maskFoundNone;

  /// No description provided for @maskFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 area hidden.} other{{count} areas hidden.}} Check that every copy of the number is covered.'**
  String maskFound(int count);

  /// No description provided for @maskEditHint.
  ///
  /// In en, this message translates to:
  /// **'Drag on the picture to add a black box. Tap a box to remove it.'**
  String get maskEditHint;

  /// No description provided for @maskQrNote.
  ///
  /// In en, this message translates to:
  /// **'The QR code is not hidden. On older Aadhaar cards it holds the full number, so cover it too if you are unsure.'**
  String get maskQrNote;

  /// No description provided for @maskMake.
  ///
  /// In en, this message translates to:
  /// **'Make masked copy'**
  String get maskMake;

  /// No description provided for @sharedFileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not open this file. Save it to your phone first, then try again.'**
  String get sharedFileUnreadable;

  /// No description provided for @fileDownloading.
  ///
  /// In en, this message translates to:
  /// **'Getting the file… Files from Google Drive download first.'**
  String get fileDownloading;

  /// No description provided for @docChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file (PDF or photo)'**
  String get docChooseFile;

  /// No description provided for @imageChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file (Drive or phone)'**
  String get imageChooseFile;

  /// No description provided for @jobAdvtNo.
  ///
  /// In en, this message translates to:
  /// **'Advt. No. {no}'**
  String jobAdvtNo(String no);

  /// No description provided for @jobPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get jobPay;

  /// No description provided for @jobTypePermanent.
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get jobTypePermanent;

  /// No description provided for @jobTypeContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get jobTypeContract;

  /// No description provided for @jobTypeApprentice.
  ///
  /// In en, this message translates to:
  /// **'Apprenticeship'**
  String get jobTypeApprentice;

  /// No description provided for @noticeUpdatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String noticeUpdatedOn(String date);

  /// No description provided for @noticeUpdatedBy.
  ///
  /// In en, this message translates to:
  /// **'Changed by a later notice. The dates shown include the change.'**
  String get noticeUpdatedBy;

  /// No description provided for @noticeUpdates.
  ///
  /// In en, this message translates to:
  /// **'Changes an earlier notice: {title}'**
  String noticeUpdates(String title);

  /// No description provided for @notAPdf.
  ///
  /// In en, this message translates to:
  /// **'This file is not a PDF.'**
  String get notAPdf;

  /// No description provided for @onPhone.
  ///
  /// In en, this message translates to:
  /// **'On phone'**
  String get onPhone;

  /// No description provided for @statComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get statComplete;

  /// No description provided for @statInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statInProgress;

  /// No description provided for @statFields.
  ///
  /// In en, this message translates to:
  /// **'{filled}/{total} fields'**
  String statFields(int filled, int total);

  /// No description provided for @statReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statReady;

  /// No description provided for @statLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String statLeft(int n);

  /// No description provided for @statAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get statAdded;

  /// No description provided for @officialSourcesOnly.
  ///
  /// In en, this message translates to:
  /// **'Official sources only'**
  String get officialSourcesOnly;

  /// No description provided for @homeMatchedTo.
  ///
  /// In en, this message translates to:
  /// **'Matched to {goals}'**
  String homeMatchedTo(String goals);

  /// No description provided for @examsHeaderSub.
  ///
  /// In en, this message translates to:
  /// **'Official exam dates, and photo and signature sizes.'**
  String get examsHeaderSub;

  /// No description provided for @toolsHeaderSub.
  ///
  /// In en, this message translates to:
  /// **'Photos, signatures and PDFs, ready for any form.'**
  String get toolsHeaderSub;

  /// No description provided for @searchTools.
  ///
  /// In en, this message translates to:
  /// **'Search tools'**
  String get searchTools;

  /// No description provided for @toolsAll.
  ///
  /// In en, this message translates to:
  /// **'All tools'**
  String get toolsAll;

  /// No description provided for @noToolFound.
  ///
  /// In en, this message translates to:
  /// **'No tool matches your search.'**
  String get noToolFound;

  /// No description provided for @mostUsed.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get mostUsed;

  /// No description provided for @vaultReadyOf.
  ///
  /// In en, this message translates to:
  /// **'{ready} of {total} ready'**
  String vaultReadyOf(int ready, int total);

  /// No description provided for @profileTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit'**
  String get profileTapToEdit;

  /// No description provided for @profileComplete.
  ///
  /// In en, this message translates to:
  /// **'Profile complete'**
  String get profileComplete;

  /// No description provided for @fieldsOf.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total}'**
  String fieldsOf(int filled, int total);

  /// No description provided for @languageSheetSub.
  ///
  /// In en, this message translates to:
  /// **'Works offline in 6 languages'**
  String get languageSheetSub;

  /// No description provided for @languageNote.
  ///
  /// In en, this message translates to:
  /// **'Menus and guides switch right away. Your saved profile stays in English, as official forms need.'**
  String get languageNote;

  /// No description provided for @onPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Stored encrypted on your phone'**
  String get onPhoneTitle;

  /// No description provided for @onPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile and documents are kept encrypted on this phone. Nothing is uploaded unless you turn on backup.'**
  String get onPhoneBody;

  /// No description provided for @featBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted cloud backup'**
  String get featBackupTitle;

  /// No description provided for @featBackupSub.
  ///
  /// In en, this message translates to:
  /// **'Optional. Get everything back on a new phone.'**
  String get featBackupSub;

  /// No description provided for @featToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo, signature and PDF tools'**
  String get featToolsTitle;

  /// No description provided for @featToolsSub.
  ///
  /// In en, this message translates to:
  /// **'Resize and compress to the exact KB limit, offline.'**
  String get featToolsSub;

  /// No description provided for @featRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Deadline reminders'**
  String get featRemindersTitle;

  /// No description provided for @featRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Last dates for the exams you apply to.'**
  String get featRemindersSub;

  /// No description provided for @showPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Show or hide passphrase'**
  String get showPassphrase;

  /// No description provided for @filesSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved file} other{{count} saved files}} · {size}'**
  String filesSummary(int count, String size);

  /// No description provided for @searchFiles.
  ///
  /// In en, this message translates to:
  /// **'Search saved files'**
  String get searchFiles;

  /// No description provided for @filterPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get filterPhotos;

  /// No description provided for @filterPdfs.
  ///
  /// In en, this message translates to:
  /// **'PDFs'**
  String get filterPdfs;

  /// No description provided for @fileDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'The original in your Vault is not changed.'**
  String get fileDeleteNote;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @sheetPreview.
  ///
  /// In en, this message translates to:
  /// **'Sheet preview'**
  String get sheetPreview;

  /// No description provided for @convertPickHint.
  ///
  /// In en, this message translates to:
  /// **'Pick any image from your phone to convert it, offline.'**
  String get convertPickHint;

  /// No description provided for @viewPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get viewPdf;

  /// No description provided for @viewPhoto.
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get viewPhoto;

  /// No description provided for @fileUseActions.
  ///
  /// In en, this message translates to:
  /// **'Edit or use this file'**
  String get fileUseActions;

  /// No description provided for @fillUndoKeptDropdowns.
  ///
  /// In en, this message translates to:
  /// **'Undone. Drop-down choices were kept: change them yourself if needed.'**
  String get fillUndoKeptDropdowns;

  /// No description provided for @examsFilterState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get examsFilterState;

  /// No description provided for @examsFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get examsFilterCategory;

  /// No description provided for @examsAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get examsAllCategories;

  /// No description provided for @examsFilterMyGoals.
  ///
  /// In en, this message translates to:
  /// **'My goals'**
  String get examsFilterMyGoals;

  /// No description provided for @examsFilterAgeFits.
  ///
  /// In en, this message translates to:
  /// **'Age fits me'**
  String get examsFilterAgeFits;

  /// No description provided for @examsFilterSizes.
  ///
  /// In en, this message translates to:
  /// **'Photo & sign sizes'**
  String get examsFilterSizes;

  /// No description provided for @examsStateHint.
  ///
  /// In en, this message translates to:
  /// **'You will see that state\'s exams and the all-India exams.'**
  String get examsStateHint;

  /// No description provided for @examsShowing.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} exams'**
  String examsShowing(int shown, int total);

  /// No description provided for @examsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get examsClearFilters;

  /// No description provided for @examsHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to find'**
  String get examsHowTo;

  /// No description provided for @examsTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your exam in 3 steps'**
  String get examsTipTitle;

  /// No description provided for @examsTipStep1.
  ///
  /// In en, this message translates to:
  /// **'Type the exam or body name in the search box, e.g. SSC CGL, BPSC or teacher.'**
  String get examsTipStep1;

  /// No description provided for @examsTipStep2.
  ///
  /// In en, this message translates to:
  /// **'Pick your State and a Category, or tap My goals to see only the exams you are preparing for.'**
  String get examsTipStep2;

  /// No description provided for @examsTipStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap Age fits me to hide exams you are too young or too old for. It uses the date of birth in your Profile.'**
  String get examsTipStep3;

  /// No description provided for @examsTipOpen.
  ///
  /// In en, this message translates to:
  /// **'Then open an exam to see its dates, age limits and photo and signature sizes.'**
  String get examsTipOpen;

  /// No description provided for @examsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No exam matches your search and filters. Try a shorter word, or clear the filters.'**
  String get examsNoMatch;

  /// No description provided for @examsNeedDob.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth in Profile to use Age fits me.'**
  String get examsNeedDob;

  /// No description provided for @examsNeedGoals.
  ///
  /// In en, this message translates to:
  /// **'Choose what you are preparing for to use My goals.'**
  String get examsNeedGoals;

  /// No description provided for @examsAgeFits.
  ///
  /// In en, this message translates to:
  /// **'Age fits'**
  String get examsAgeFits;

  /// No description provided for @examsAgeOver.
  ///
  /// In en, this message translates to:
  /// **'Over age'**
  String get examsAgeOver;

  /// No description provided for @examsAgeUnder.
  ///
  /// In en, this message translates to:
  /// **'Under age'**
  String get examsAgeUnder;

  /// No description provided for @appNextPlanned.
  ///
  /// In en, this message translates to:
  /// **'Form not submitted yet'**
  String get appNextPlanned;

  /// No description provided for @appNextPlannedBody.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off. Log in with your registration number: most websites keep a half-filled form.'**
  String get appNextPlannedBody;

  /// No description provided for @appNextPlannedNoLink.
  ///
  /// In en, this message translates to:
  /// **'ExamKit doesn\'t have this form\'s link. Open the official website from the notice and log in to continue.'**
  String get appNextPlannedNoLink;

  /// No description provided for @appClosedOn.
  ///
  /// In en, this message translates to:
  /// **'Applications closed on {date}'**
  String appClosedOn(String date);

  /// No description provided for @appContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue application'**
  String get appContinue;

  /// No description provided for @appMarkSubmitted.
  ///
  /// In en, this message translates to:
  /// **'I\'ve submitted it'**
  String get appMarkSubmitted;

  /// No description provided for @appNextApplied.
  ///
  /// In en, this message translates to:
  /// **'Form submitted'**
  String get appNextApplied;

  /// No description provided for @appNextAppliedBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your application number and confirmation page here, so you can find them on exam day.'**
  String get appNextAppliedBody;

  /// No description provided for @appAddConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Add confirmation page'**
  String get appAddConfirmation;

  /// No description provided for @appOpenWebsite.
  ///
  /// In en, this message translates to:
  /// **'Open the website'**
  String get appOpenWebsite;

  /// No description provided for @appNextAdmitCard.
  ///
  /// In en, this message translates to:
  /// **'Admit card is out'**
  String get appNextAdmitCard;

  /// No description provided for @appNextAdmitCardBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your admit card here and check the exam centre and reporting time.'**
  String get appNextAdmitCardBody;

  /// No description provided for @appAddAdmitCard.
  ///
  /// In en, this message translates to:
  /// **'Add admit card'**
  String get appAddAdmitCard;

  /// No description provided for @appNextAppeared.
  ///
  /// In en, this message translates to:
  /// **'Exam given'**
  String get appNextAppeared;

  /// No description provided for @appNextAppearedBody.
  ///
  /// In en, this message translates to:
  /// **'Next come the answer key and the result. You\'ll be reminded on their dates.'**
  String get appNextAppearedBody;

  /// No description provided for @appNextResult.
  ///
  /// In en, this message translates to:
  /// **'Result is out'**
  String get appNextResult;

  /// No description provided for @appNextResultBody.
  ///
  /// In en, this message translates to:
  /// **'Note your result below, for your own record.'**
  String get appNextResultBody;

  /// No description provided for @appAddDate.
  ///
  /// In en, this message translates to:
  /// **'Add a date'**
  String get appAddDate;

  /// No description provided for @appNoDates.
  ///
  /// In en, this message translates to:
  /// **'No dates yet. Add them from the notification and you\'ll be reminded before each one.'**
  String get appNoDates;

  /// No description provided for @profileActivity.
  ///
  /// In en, this message translates to:
  /// **'Your activity'**
  String get profileActivity;

  /// No description provided for @profileAppsNone.
  ///
  /// In en, this message translates to:
  /// **'Track the exams you apply for'**
  String get profileAppsNone;

  /// No description provided for @profileFilesSub.
  ///
  /// In en, this message translates to:
  /// **'Photos, signatures and PDFs you made'**
  String get profileFilesSub;

  /// No description provided for @profileVaultSub.
  ///
  /// In en, this message translates to:
  /// **'Your original documents, kept on this phone'**
  String get profileVaultSub;

  /// No description provided for @profileNoticesSub.
  ///
  /// In en, this message translates to:
  /// **'Official notices for the exams you follow'**
  String get profileNoticesSub;

  /// No description provided for @appDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last day to apply: today} =1{1 day left to apply} other{{days} days left to apply}}'**
  String appDaysLeft(int days);

  /// No description provided for @profileAppsSub.
  ///
  /// In en, this message translates to:
  /// **'{active} in progress · {done} finished'**
  String profileAppsSub(int active, int done);

  /// No description provided for @fTehsil.
  ///
  /// In en, this message translates to:
  /// **'Tehsil / taluk / mandal'**
  String get fTehsil;

  /// No description provided for @fPostOffice.
  ///
  /// In en, this message translates to:
  /// **'Post office'**
  String get fPostOffice;

  /// No description provided for @fPoliceStation.
  ///
  /// In en, this message translates to:
  /// **'Police station'**
  String get fPoliceStation;

  /// No description provided for @fAreaType.
  ///
  /// In en, this message translates to:
  /// **'Rural or urban area'**
  String get fAreaType;

  /// No description provided for @fSchool.
  ///
  /// In en, this message translates to:
  /// **'School name'**
  String get fSchool;

  /// No description provided for @fCollege.
  ///
  /// In en, this message translates to:
  /// **'College / institute'**
  String get fCollege;

  /// No description provided for @fSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject / specialisation'**
  String get fSubject;

  /// No description provided for @fPassingMonth.
  ///
  /// In en, this message translates to:
  /// **'Passing month'**
  String get fPassingMonth;

  /// No description provided for @fPassingYearDegree.
  ///
  /// In en, this message translates to:
  /// **'Passing year (expected, if still studying)'**
  String get fPassingYearDegree;

  /// No description provided for @optRural.
  ///
  /// In en, this message translates to:
  /// **'Rural'**
  String get optRural;

  /// No description provided for @optUrban.
  ///
  /// In en, this message translates to:
  /// **'Urban'**
  String get optUrban;

  /// No description provided for @docSignatureHindi.
  ///
  /// In en, this message translates to:
  /// **'Signature in Hindi'**
  String get docSignatureHindi;

  /// No description provided for @docSignatureHindiHint.
  ///
  /// In en, this message translates to:
  /// **'Only some state forms ask for it. Sign in Hindi on plain white paper with a black pen'**
  String get docSignatureHindiHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'hi',
    'mr',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
