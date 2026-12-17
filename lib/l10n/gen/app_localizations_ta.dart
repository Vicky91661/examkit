// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navExams => 'தேர்வுகள்';

  @override
  String get navTools => 'கருவிகள்';

  @override
  String get navVault => 'வால்ட்';

  @override
  String get navProfile => 'சுயவிவரம்';

  @override
  String get cancel => 'ரத்து';

  @override
  String get save => 'சேமி';

  @override
  String get share => 'பகிர்';

  @override
  String get saved => 'சேமிக்கப்பட்டது';

  @override
  String get delete => 'நீக்கு';

  @override
  String get add => 'சேர்';

  @override
  String get replace => 'மாற்று';

  @override
  String get continueLabel => 'தொடர்';

  @override
  String get ok => 'சரி';

  @override
  String get retake => 'மீண்டும் எடு';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get takePhoto => 'புகைப்படம் எடு';

  @override
  String get chooseFromGallery => 'கேலரியிலிருந்து தேர்வு செய்';

  @override
  String get camera => 'கேமரா';

  @override
  String get gallery => 'கேலரி';

  @override
  String get doesNotMeetSpec => 'விதிகளுக்கு ஏற்ப இல்லை';

  @override
  String get checkFormat => 'வடிவம்';

  @override
  String get checkDimensions => 'அளவு (பிக்சல்)';

  @override
  String get checkFileSize => 'கோப்பு அளவு';

  @override
  String checkNeeds(String value, String required) {
    return '$value (தேவை $required)';
  }

  @override
  String get notJpg => 'JPG அல்ல';

  @override
  String get notAnImage => 'இந்தக் கோப்பு ஆதரிக்கப்படும் படம் அல்ல.';

  @override
  String specUnreachable(int maxKb) {
    return 'மிகக் குறைந்த தரத்திலும் படம் $maxKb KB-ஐ விட பெரியது.';
  }

  @override
  String get paddedNote =>
      'படம் குறைந்தபட்ச அளவை விடச் சிறியதாக இருந்ததால், படத்தை மாற்றாமல் கோப்பு அளவு குறைந்தபட்சத்திற்கு உயர்த்தப்பட்டது.';

  @override
  String get chooseAPdf => 'PDF தேர்வு செய்';

  @override
  String get chooseAnotherPdf => 'வேறு PDF தேர்வு செய்';

  @override
  String get couldNotOpenPdf => 'இந்த PDF-ஐத் திறக்க முடியவில்லை.';

  @override
  String pageN(int n) {
    return 'பக்கம் $n';
  }

  @override
  String pageProgress(int done, int total) {
    return 'பக்கம் $done / $total';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பக்கங்கள்',
      one: '1 பக்கம்',
    );
    return '$_temp0';
  }

  @override
  String get dragToReorder => 'வரிசையை மாற்ற இழுக்கவும்';

  @override
  String get language => 'மொழி';

  @override
  String get phoneLanguage => 'தொலைபேசி மொழி';

  @override
  String get homeDataBanner =>
      'உங்கள் தரவு இந்தத் தொலைபேசியில் மட்டுமே உள்ளது. ஆப்பை நீக்கினால் அல்லது தொலைபேசி தொலைந்தால் அது போய்விடும். பாதுகாப்பாக வைக்க பேக்கப் கோப்பைச் சேமிக்கவும்.';

  @override
  String get backUp => 'பேக்கப் எடு';

  @override
  String get homePrepareTitle => 'தேர்வுப் படிவத்தைத் தயார் செய்';

  @override
  String get homePrepareSubtitle =>
      'புகைப்படம், கையொப்பம் மற்றும் பிற கோப்புகள் சரியான அளவில், உங்கள் விவரங்கள் நகலெடுக்கத் தயாராக';

  @override
  String get homeComplete => 'நிறைவு';

  @override
  String get homeUploadsReady => 'புகைப்படம், கையொப்பம், கைரேகை, உறுதிமொழி';

  @override
  String get quickTools => 'விரைவு கருவிகள்';

  @override
  String get couldNotLoadExams => 'தேர்வுகளை ஏற்ற முடியவில்லை.';

  @override
  String get searchExams =>
      'தேர்வு, அமைப்பு அல்லது மாநிலத்தைத் தேடு (எ.கா. SSC CGL, பீகார்)';

  @override
  String get noExamFound =>
      'தேர்வு கிடைக்கவில்லை. வேறு அளவுக்கு கருவிகள் → புகைப்பட அளவை மாற்று பயன்படுத்தவும்.';

  @override
  String uploadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவேற்றங்கள்',
      one: '1 பதிவேற்றம்',
    );
    return '$_temp0';
  }

  @override
  String get notVerified =>
      'அதிகாரப்பூர்வ அறிவிப்புடன் இன்னும் சரிபார்க்கப்படவில்லை';

  @override
  String get examNotFound => 'தேர்வு கிடைக்கவில்லை';

  @override
  String get checkNotification => 'அதிகாரப்பூர்வ அறிவிப்பைச் சரிபார்க்கவும்';

  @override
  String get filesToUpload => 'பதிவேற்ற வேண்டிய கோப்புகள்';

  @override
  String addDocInVault(String doc) {
    return 'வால்ட்டில் உங்கள் $doc சேர்க்கவும்';
  }

  @override
  String get generateKit => 'தேர்வு கிட் உருவாக்கு';

  @override
  String get openOfficialSite => 'அதிகாரப்பூர்வ இணையதளத்தைத் திற';

  @override
  String get formFieldsTitle => 'படிவ விவரங்கள்: நகலெடுக்கத் தட்டவும்';

  @override
  String get formFieldsHelp =>
      'மதிப்புகள் உங்கள் சுயவிவரத்திலிருந்து, இந்தப் படிவத்திற்கு ஏற்ப அமைக்கப்பட்டவை. படிவத்திற்குத் தேவையானபடி ஆங்கிலத்திலேயே இருக்கும்.';

  @override
  String get notFilled => 'நிரப்பப்படவில்லை. சுயவிவரத்தில் சேர்க்கவும்';

  @override
  String copiedField(String field) {
    return 'நகலெடுக்கப்பட்டது: $field';
  }

  @override
  String examKitTitle(String exam) {
    return '$exam கிட்';
  }

  @override
  String get examKit => 'தேர்வு கிட்';

  @override
  String get photoMayBeRejected => 'உங்கள் புகைப்படம் நிராகரிக்கப்படலாம்';

  @override
  String get generating => 'உருவாக்கப்படுகிறது…';

  @override
  String shareAllFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'அனைத்து $count கோப்புகளையும் பகிர்',
      one: '1 கோப்பைப் பகிர்',
    );
    return '$_temp0';
  }

  @override
  String get generateAgain => 'மீண்டும் உருவாக்கு';

  @override
  String addDocFirst(String doc) {
    return 'முதலில் வால்ட்டில் உங்கள் $doc சேர்க்கவும்';
  }

  @override
  String get openVault => 'வால்ட்டைத் திற';

  @override
  String uploadFilesShareText(String exam) {
    return '$exam பதிவேற்றக் கோப்புகள்';
  }

  @override
  String get vaultIntro =>
      'ஒவ்வொரு மூல ஆவணத்தையும் ஒருமுறை சேர்க்கவும். ஒவ்வொரு தேர்வுக் கோப்பும் இவற்றிலிருந்தே உருவாகும்; இவை ஒருபோதும் மாறாது.';

  @override
  String docSaved(String doc) {
    return '$doc சேமிக்கப்பட்டது';
  }

  @override
  String get photoLooksGood => 'புகைப்படம் சரியாக உள்ளது';

  @override
  String get checkYourPhoto => 'உங்கள் புகைப்படத்தைச் சரிபார்க்கவும்';

  @override
  String get photoAllGood =>
      'முகம் கண்டறியப்பட்டது, நேராக உள்ளது, கண்கள் திறந்துள்ளன, ஒளியும் பின்னணியும் சரி.';

  @override
  String get keepAnyway => 'இருந்தாலும் வை';

  @override
  String addedOn(String date) {
    return '$date அன்று சேர்க்கப்பட்டது';
  }

  @override
  String deleteDocTitle(String doc) {
    return '$doc நீக்கவா?';
  }

  @override
  String get deleteDocBody => 'இது இந்தத் தொலைபேசியிலிருந்து நீக்கப்படும்.';

  @override
  String get docPhoto => 'புகைப்படம்';

  @override
  String get docPhotoHint =>
      'சமீபத்திய வண்ணப் புகைப்படம், வெற்று வெளிர் பின்னணி, முகம் தெளிவாகத் தெரிய வேண்டும்';

  @override
  String get docSignature => 'கையொப்பம்';

  @override
  String get docSignatureHint =>
      'வெள்ளைத் தாளில் கருப்புப் பேனாவால் கையொப்பமிட்டு, நல்ல ஒளியில் புகைப்படம் எடுக்கவும்';

  @override
  String get docLeftThumb => 'இடது கைப் பெருவிரல் ரேகை';

  @override
  String get docLeftThumbHint =>
      'வெள்ளைத் தாளில் நீல அல்லது கருப்பு மையில் பெருவிரல் ரேகை';

  @override
  String get docDeclaration => 'கையால் எழுதிய உறுதிமொழி';

  @override
  String get docDeclarationHint =>
      'உறுதிமொழி வாசகத்தை வெள்ளைத் தாளில் ஆங்கிலத்தில் கையால் எழுதவும்';

  @override
  String get ppNoFace =>
      'முகம் கண்டறியப்படவில்லை. நல்ல ஒளியில் கேமராவைப் பாருங்கள்.';

  @override
  String get ppManyFaces =>
      'ஒன்றுக்கு மேற்பட்ட முகங்கள் உள்ளன. புகைப்படத்தில் நீங்கள் மட்டுமே இருக்க வேண்டும்.';

  @override
  String get ppTooSmall =>
      'முகம் மிகச் சிறியதாக உள்ளது. அருகில் வாருங்கள், முகம் புகைப்படத்தில் பெரிதாகத் தெரியும்.';

  @override
  String get ppTurned => 'கேமராவை நேராகப் பாருங்கள்.';

  @override
  String get ppTilted => 'தலையை நேராக வைத்திருங்கள், சாய்க்க வேண்டாம்.';

  @override
  String get ppEyesClosed =>
      'கண்கள் மூடியிருப்பது போல் தெரிகிறது. இரு கண்களையும் திறந்து வையுங்கள்.';

  @override
  String get ppTooDark =>
      'முகம் மிக இருட்டாக உள்ளது. ஜன்னல் அல்லது பிரகாசமான ஒளியை நோக்கி இருங்கள்.';

  @override
  String get ppTooBright =>
      'முகம் மிகப் பிரகாசமாக உள்ளது. நேரடி ஃபிளாஷைத் தவிர்க்கவும்.';

  @override
  String get ppBackground =>
      'பின்னணி வெற்றாகவும் வெளிராகவும் இருக்க வேண்டும் (வெள்ளை அல்லது வெளிர் நிறச் சுவர்).';

  @override
  String get myProfile => 'என் சுயவிவரம்';

  @override
  String percentComplete(int pct) {
    return '$pct% நிறைவு';
  }

  @override
  String get profileIntro =>
      'இதை ஒருமுறை நிரப்புங்கள். தேர்வுப் படிவங்கள் இங்கிருந்தே நகலெடுக்கப்படும். படிவங்களுக்கு ஏற்ப ஆங்கிலத்தில் எழுதுங்கள்.';

  @override
  String filledOf(int filled, int total) {
    return '$total இல் $filled நிரப்பப்பட்டன';
  }

  @override
  String sectionSaved(String section) {
    return '$section சேமிக்கப்பட்டது';
  }

  @override
  String get tapToChoose => 'தேர்வு செய்யத் தட்டவும்';

  @override
  String get secPersonal => 'தனிப்பட்டவை';

  @override
  String get secFamily => 'குடும்பம்';

  @override
  String get secContact => 'தொடர்பு';

  @override
  String get secAddress => 'முகவரி';

  @override
  String get secCategory => 'பிரிவு மற்றும் இடஒதுக்கீடு';

  @override
  String get secIdentity => 'அடையாளம்';

  @override
  String get secClass10 => '10ஆம் வகுப்பு';

  @override
  String get secClass12 => '12ஆம் வகுப்பு';

  @override
  String get secGraduation => 'பட்டப்படிப்பு';

  @override
  String get secPhysical => 'உடல் விவரங்கள்';

  @override
  String get fFullName => 'முழுப் பெயர் (10ஆம் வகுப்புச் சான்றிதழில் உள்ளபடி)';

  @override
  String get fFirstName => 'முதல் பெயர்';

  @override
  String get fMiddleName => 'நடுப் பெயர்';

  @override
  String get fLastName => 'குடும்பப் பெயர்';

  @override
  String get fNameHindi => 'இந்தியில் பெயர் (தேவநாகரி)';

  @override
  String get fDob => 'பிறந்த தேதி';

  @override
  String get fGender => 'பாலினம்';

  @override
  String get fMaritalStatus => 'திருமண நிலை';

  @override
  String get fNationality => 'குடியுரிமை';

  @override
  String get fFatherName => 'தந்தையின் பெயர்';

  @override
  String get fMotherName => 'தாயின் பெயர்';

  @override
  String get fGuardianName => 'பாதுகாவலர் பெயர் (இருந்தால்)';

  @override
  String get fMobile => 'கைபேசி எண்';

  @override
  String get fAltMobile => 'மாற்று கைபேசி எண்';

  @override
  String get fEmail => 'மின்னஞ்சல்';

  @override
  String get fAddrLine1 => 'வீடு / தெரு';

  @override
  String get fAddrLine2 => 'பகுதி / கிராமம்';

  @override
  String get fCity => 'நகரம்';

  @override
  String get fDistrict => 'மாவட்டம்';

  @override
  String get fState => 'மாநிலம்';

  @override
  String get fPin => 'அஞ்சல் குறியீடு';

  @override
  String get fCategory => 'பிரிவு';

  @override
  String get fPwd => 'மாற்றுத்திறனாளி (PwD)';

  @override
  String get fPwdType => 'மாற்றுத்திறன் வகை மற்றும் சதவீதம்';

  @override
  String get fExServiceman => 'முன்னாள் படைவீரர்';

  @override
  String get fDomicileState => 'இருப்பிட மாநிலம்';

  @override
  String get fAadhaarLast4 => 'ஆதார் (கடைசி 4 இலக்கங்கள் மட்டும்)';

  @override
  String get fAadhaarHint => 'கடைசி 4 இலக்கங்கள் மட்டுமே சேமிக்கப்படும்';

  @override
  String get fBoard => 'வாரியம்';

  @override
  String get fRollNo => 'பதிவு எண்';

  @override
  String get fPassingYear => 'தேர்ச்சி ஆண்டு';

  @override
  String get fPercent => 'சதவீதம் / CGPA';

  @override
  String get fStream => 'பிரிவு / பாடங்கள்';

  @override
  String get fDegree => 'பட்டம்';

  @override
  String get fUniversity => 'பல்கலைக்கழகம்';

  @override
  String get fHeight => 'உயரம் (செ.மீ)';

  @override
  String get fIdMark1 => 'அடையாளக் குறி 1';

  @override
  String get fIdMark2 => 'அடையாளக் குறி 2';

  @override
  String get optMale => 'ஆண்';

  @override
  String get optFemale => 'பெண்';

  @override
  String get optTransgender => 'திருநங்கை / திருநம்பி';

  @override
  String get optUnmarried => 'திருமணமாகாதவர்';

  @override
  String get optMarried => 'திருமணமானவர்';

  @override
  String get optDivorced => 'விவாகரத்தானவர்';

  @override
  String get optWidowed => 'கைம்பெண் / மனைவியை இழந்தவர்';

  @override
  String get optYes => 'ஆம்';

  @override
  String get optNo => 'இல்லை';

  @override
  String get optGeneral => 'பொது (UR)';

  @override
  String get toolResize => 'புகைப்பட அளவை மாற்று';

  @override
  String get toolResizeSub => 'px அல்லது cm-இல் எந்த அளவும், KB வரம்புக்குள்';

  @override
  String get toolImagesToPdf => 'புகைப்படங்களிலிருந்து PDF';

  @override
  String get toolImagesToPdfSub =>
      'பக்கங்களை ஸ்கேன் செய் அல்லது புகைப்படங்களைத் தேர்வு செய்';

  @override
  String get toolIdCopy => 'அடையாள அட்டை நகல்';

  @override
  String get toolIdCopySub => 'முன்பக்கமும் பின்பக்கமும் ஒரே A4-இல்';

  @override
  String get toolMerge => 'PDF-களை இணை';

  @override
  String get toolMergeSub => 'எந்த வரிசையிலும் கோப்புகளை இணை';

  @override
  String get toolOrganise => 'PDF பக்கங்களைத் திருத்து';

  @override
  String get toolOrganiseSub => 'நீக்கு, வரிசை மாற்று, சுழற்று';

  @override
  String get toolCompress => 'PDF அளவைக் குறை';

  @override
  String get toolCompressSub => '200 KB போன்ற அளவுக்குக் குறை';

  @override
  String get toolPdfToImages => 'PDF-இலிருந்து படங்கள்';

  @override
  String get toolPdfToImagesSub => 'ஒவ்வொரு பக்கத்தையும் JPG-ஆகச் சேமி';

  @override
  String get pickPhotoToResize => 'அளவை மாற்ற ஒரு புகைப்படத்தைத் தேர்வு செய்';

  @override
  String get pickPhoto => 'புகைப்படம் தேர்வு செய்';

  @override
  String get changePhoto => 'புகைப்படத்தை மாற்று';

  @override
  String get pixels => 'பிக்சல்கள்';

  @override
  String get centimetres => 'சென்டிமீட்டர்';

  @override
  String get widthCm => 'அகலம் (cm)';

  @override
  String get widthPx => 'அகலம் (px)';

  @override
  String get heightCm => 'உயரம் (cm)';

  @override
  String get heightPx => 'உயரம் (px)';

  @override
  String get keepProportions =>
      'விகிதத்தைப் பாதுகாக்க ஒன்றைக் காலியாக விடுங்கள்.';

  @override
  String get minKb => 'குறைந்தபட்சம் KB';

  @override
  String get maxKb => 'அதிகபட்சம் KB';

  @override
  String get thisIsA => 'இது';

  @override
  String get kindAnyPhoto => 'எந்தப் புகைப்படமும் (சுத்தம் இல்லாமல்)';

  @override
  String get kindPassport => 'பாஸ்போர்ட் புகைப்படம்';

  @override
  String get kindSignature => 'கையொப்பம் / பெருவிரல் (தாளை வெண்மையாக்கு)';

  @override
  String get resizeButton => 'அளவை மாற்று';

  @override
  String get resizedPhoto => 'அளவு மாற்றிய புகைப்படம்';

  @override
  String originalInfo(int w, int h) {
    return 'மூலம்: $w×$h px';
  }

  @override
  String get errMaxKb => 'குறைந்தபட்சத்தை விடப் பெரிய அதிகபட்ச KB உள்ளிடவும்';

  @override
  String get errCmNeeded => 'அகலம் மற்றும் உயரத்தை cm-இல் உள்ளிடவும்';

  @override
  String get scanDocuments => 'ஆவணங்களை ஸ்கேன் செய்';

  @override
  String get scannerUnavailable => 'இந்தத் தொலைபேசியில் ஆவண ஸ்கேனர் இல்லை.';

  @override
  String get addPagesHint =>
      'கேமரா அல்லது கேலரியிலிருந்து பக்கங்களைச் சேர்க்கவும்';

  @override
  String get fileName => 'கோப்புப் பெயர்';

  @override
  String get pageSize => 'பக்க அளவு';

  @override
  String get pageSizeFit => 'படத்தின் அளவுக்கு';

  @override
  String get createPdf => 'PDF உருவாக்கு';

  @override
  String get pdfReady => 'PDF தயார்';

  @override
  String get idCopyIntro =>
      'அட்டையை அடர் நிறப் பரப்பில் வைத்து, சட்டகத்தின் பெரும்பகுதியை நிரப்பும்படி புகைப்படம் எடுக்கவும். PDF-இல் இரு பக்கங்களும் உண்மையான அளவில் ஒரே A4-இல் அச்சாகும்.';

  @override
  String get tapToAddFront => 'முன்பக்கம் சேர்க்கத் தட்டவும்';

  @override
  String get tapToAddBack => 'பின்பக்கம் சேர்க்கத் தட்டவும்';

  @override
  String get createA4Copy => 'A4 நகல் உருவாக்கு';

  @override
  String get idCopyReady => 'அடையாள அட்டை நகல் அச்சிடத் தயார்';

  @override
  String get addPdfs => 'PDF-களைச் சேர்';

  @override
  String get mergeHint =>
      'இணைக்க இரண்டு அல்லது அதற்கு மேற்பட்ட PDF-களைச் சேர்க்கவும்';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '1 கோப்பு',
    );
    return '$_temp0';
  }

  @override
  String get mergeButton => 'ஒரே PDF ஆக இணை';

  @override
  String get mergedPdf => 'இணைக்கப்பட்ட PDF';

  @override
  String get couldNotOpenFile => 'ஒரு கோப்பைத் திறக்க முடியவில்லை.';

  @override
  String get openAPdf => 'PDF திற';

  @override
  String get openAnotherPdf => 'வேறு PDF திற';

  @override
  String get organiseHint =>
      'பக்கங்களை நீக்க, வரிசை மாற்ற அல்லது சுழற்ற PDF-ஐத் திறக்கவும்';

  @override
  String pagesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பக்கங்கள் வைக்கப்பட்டன',
      one: '1 பக்கம் வைக்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String pagesRemoved(int count) {
    return '$count நீக்கப்பட்டன';
  }

  @override
  String get rotate => 'சுழற்று';

  @override
  String get removePage => 'பக்கத்தை நீக்கு';

  @override
  String get saveNewPdf => 'புதிய PDF சேமி';

  @override
  String get editedPdf => 'திருத்திய PDF';

  @override
  String get compressing => 'அளவு குறைக்கப்படுகிறது…';

  @override
  String get enterTarget => 'இலக்கு அளவை உள்ளிடவும்';

  @override
  String couldNotReachTarget(String target, String size) {
    return '$target-க்குக் கீழ் குறைக்க முடியவில்லை. இதுவே மிகச் சிறிய அளவு ($size). மேலும் குறைக்கப் பக்கங்களை நீக்கவும்.';
  }

  @override
  String get alreadySmall =>
      'இந்த PDF ஏற்கனவே சிறியது; மேலும் குறையவில்லை. மூலக் கோப்பைப் பயன்படுத்தவும்.';

  @override
  String get compressHint => 'அளவைக் குறைக்க ஒரு PDF-ஐத் தேர்வு செய்';

  @override
  String get targetSize => 'இலக்கு அளவு';

  @override
  String get level => 'நிலை';

  @override
  String get under => 'இதற்குக் கீழ்';

  @override
  String get compression => 'சுருக்கம்';

  @override
  String get compressNote =>
      'பக்கங்கள் படங்களாகச் சேமிக்கப்படும், அதனால் உரையைத் தேர்ந்தெடுக்க முடியாது. ஸ்கேன், சான்றிதழ்கள், மதிப்பெண் சான்றுகளுக்குச் சரி.';

  @override
  String get compressButton => 'அளவைக் குறை';

  @override
  String get compressedPdf => 'அளவு குறைத்த PDF';

  @override
  String tryingLevel(String level) {
    return 'முயற்சி: $level…';
  }

  @override
  String get levelLight => 'லேசானது';

  @override
  String get levelMedium => 'நடுத்தரம்';

  @override
  String get levelStrong => 'அதிகம்';

  @override
  String get levelSmallest => 'மிகச் சிறியது';

  @override
  String get pdfToImagesHint =>
      'பக்கங்களை JPG படங்களாகச் சேமிக்க PDF-ஐத் தேர்வு செய்';

  @override
  String get qualitySmall => 'சிறியது';

  @override
  String get qualityNormal => 'இயல்பு';

  @override
  String get qualitySharp => 'தெளிவு';

  @override
  String get convertToJpg => 'JPG ஆக மாற்று';

  @override
  String shareAllImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'அனைத்து $count படங்களையும் பகிர்',
      one: '1 படத்தைப் பகிர்',
    );
    return '$_temp0';
  }

  @override
  String get onlyPhotosAndPdfs =>
      'ExamKit-இல் புகைப்படங்களும் PDF-களும் மட்டுமே திறக்கும்';

  @override
  String makePdfOfPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count புகைப்படங்களின் PDF உருவாக்கு',
      one: '1 புகைப்படத்தின் PDF உருவாக்கு',
    );
    return '$_temp0';
  }

  @override
  String get saveToVault => 'வால்ட்டில் சேமி';

  @override
  String get removeOrReorderPages => 'பக்கங்களை நீக்கு அல்லது வரிசை மாற்று';

  @override
  String get savePagesAsImages => 'பக்கங்களைப் படங்களாகச் சேமி';

  @override
  String get mergeWithOthers => 'பிற PDF-களுடன் இணை';

  @override
  String mergeNPdfs(int count) {
    return '$count PDF-களை இணை';
  }

  @override
  String get whatToDo => 'என்ன செய்ய விரும்புகிறீர்கள்?';

  @override
  String get saveThisPhotoAs => 'இந்தப் புகைப்படத்தை இவ்வாறு சேமி';

  @override
  String savedToVault(String doc) {
    return '$doc வால்ட்டில் சேமிக்கப்பட்டது';
  }

  @override
  String get appLockOn => 'ஆப் பூட்டு இயக்கத்தில் உள்ளது';

  @override
  String get setBackupPassphrase => 'பேக்கப் கடவுச்சொற்றொடரை அமை';

  @override
  String get backupPassphrase => 'பேக்கப் கடவுச்சொற்றொடர்';

  @override
  String get passphraseWarning =>
      'மீட்டெடுக்க இது தேவைப்படும். மறந்துவிட்டால் பேக்கப்பை யாராலும் திறக்க முடியாது, எங்களாலும் கூட.';

  @override
  String get passphrase => 'கடவுச்சொற்றொடர்';

  @override
  String get repeatPassphrase => 'கடவுச்சொற்றொடரை மீண்டும் உள்ளிடவும்';

  @override
  String get useAtLeast8 => 'குறைந்தது 8 எழுத்துகள் பயன்படுத்தவும்';

  @override
  String get passphrasesDontMatch =>
      'இரண்டு கடவுச்சொற்றொடர்களும் பொருந்தவில்லை';

  @override
  String get backupReady => 'பேக்கப் கோப்பு தயார்';

  @override
  String get backupKeepNote =>
      'இதை இந்தத் தொலைபேசி அல்லாத வேறு இடத்தில் வையுங்கள்: Google Drive, உங்களுக்கே மின்னஞ்சல், அல்லது பென் டிரைவ். இது உங்கள் கடவுச்சொற்றொடரால் பாதுகாக்கப்பட்டது.';

  @override
  String get backupFailed => 'பேக்கப் தோல்வியடைந்தது.';

  @override
  String get replaceDataTitle => 'இந்தத் தொலைபேசியின் தரவை மாற்றவா?';

  @override
  String replaceDataBody(int count) {
    return 'உங்கள் சுயவிவரமும் வால்ட்டின் $count ஆவணங்களும் இந்தப் பேக்கப்பில் உள்ளவற்றால் மாற்றப்படும்.';
  }

  @override
  String get restore => 'மீட்டெடு';

  @override
  String get restored => 'மீட்டெடுக்கப்பட்டது';

  @override
  String get deleteAllTitle => 'என் எல்லாத் தரவையும் நீக்கவா?';

  @override
  String get deleteAllBody =>
      'உங்கள் சுயவிவரம், வால்ட் ஆவணங்கள், உருவாக்கிய கோப்புகள் மற்றும் ஆப் பூட்டு இந்தத் தொலைபேசியிலிருந்து நீக்கப்படும். இதைத் திரும்பப் பெற முடியாது.';

  @override
  String get deleteEverything => 'அனைத்தையும் நீக்கு';

  @override
  String get allDataDeleted => 'எல்லாத் தரவும் நீக்கப்பட்டது';

  @override
  String get secSecurity => 'பாதுகாப்பு';

  @override
  String get appLock => 'ஆப் பூட்டு';

  @override
  String get appLockSub =>
      'ஆப் திறக்கும்போது PIN கேட்கும். சமீபத்திய ஆப்களில் மறைக்கும், ஸ்கிரீன்ஷாட்டைத் தடுக்கும்.';

  @override
  String get unlockFingerprint => 'கைரேகையால் திற';

  @override
  String get dataEncrypted => 'உங்கள் தரவு குறியாக்கம் செய்யப்பட்டது';

  @override
  String get dataEncryptedSub =>
      'சுயவிவரமும் வால்ட்டும் இந்தத் தொலைபேசியில் மட்டுமே உள்ள சாவியால் குறியாக்கம் செய்து சேமிக்கப்படுகின்றன.';

  @override
  String get secBackup => 'பேக்கப்';

  @override
  String get saveBackupFile => 'பேக்கப் கோப்பைச் சேமி';

  @override
  String get saveBackupFileSub =>
      'நீங்கள் தேர்ந்தெடுக்கும் கடவுச்சொற்றொடரால் பாதுகாக்கப்பட்டது. எந்தத் தொலைபேசியிலும் மீட்டெடுக்கலாம்.';

  @override
  String get restoreBackup => 'பேக்கப் கோப்பிலிருந்து மீட்டெடு';

  @override
  String get checkExamUpdates => 'தேர்வு புதுப்பிப்புகளைச் சரிபார்';

  @override
  String get checkExamUpdatesSub =>
      'எல்லாத் தேர்வுகளுக்குமான புதிய பதிவேற்ற அளவுகளைப் பதிவிறக்கு';

  @override
  String get secPrivacy => 'தனியுரிமை';

  @override
  String get deleteAllData => 'என் எல்லாத் தரவையும் நீக்கு';

  @override
  String get wrongPassphrase =>
      'கடவுச்சொற்றொடர் தவறு, அல்லது கோப்பு மாற்றப்பட்டுள்ளது.';

  @override
  String get notABackup => 'இது ExamKit பேக்கப் கோப்பு அல்ல.';

  @override
  String get updNotConfigured =>
      'இந்தப் பதிப்பில் தேர்வுப் புதுப்பிப்புகள் அமைக்கப்படவில்லை.';

  @override
  String get updUnreachable => 'புதுப்பிப்புச் சேவையகத்தை அணுக முடியவில்லை.';

  @override
  String updUpToDate(int count) {
    return 'தேர்வு அளவுகள் புதுப்பித்த நிலையில் உள்ளன ($count தேர்வுகள்).';
  }

  @override
  String updUpdated(int count) {
    return 'புதுப்பிக்கப்பட்டது: $count தேர்வுகள்.';
  }

  @override
  String get updFailed =>
      'புதுப்பிப்பு தோல்வி. தற்போதைய தேர்வு அளவுகளே தொடரும்.';

  @override
  String get account => 'கணக்கு';

  @override
  String get accountsOff =>
      'இந்தப் பதிப்பில் உள்நுழைவு அமைக்கப்படவில்லை. மற்ற அனைத்தும் கணக்கு இல்லாமல் செயல்படும்.';

  @override
  String get signInTitle => 'Google மூலம் உள்நுழையவும்';

  @override
  String get signInWhy =>
      'விருப்பத்தேர்வு. உள்நுழைந்தால் உங்கள் சுயவிவரத்தையும் வால்ட்டையும் கிளவுடில் பேக்கப் எடுத்து, புதிய தொலைபேசியில் மீட்டெடுக்கலாம். மற்ற அனைத்தும் கணக்கு இல்லாமல் செயல்படும்.';

  @override
  String get loginTooMany =>
      'பல முறை முயற்சித்தீர்கள். சிறிது நேரம் கழித்து முயலவும்.';

  @override
  String get noInternet => 'இணைக்க முடியவில்லை. இணைய இணைப்பைச் சரிபார்க்கவும்.';

  @override
  String get somethingWrong => 'ஏதோ தவறு நடந்தது. மீண்டும் முயலவும்.';

  @override
  String signedInAs(String name) {
    return '$name மூலம் உள்நுழைந்துள்ளீர்கள்';
  }

  @override
  String get cloudBackup => 'கிளவுட் பேக்கப்';

  @override
  String get cloudBackupExplain =>
      'பதிவேற்றும் முன் உங்கள் தரவு இந்தத் தொலைபேசியிலேயே உங்கள் கடவுச்சொற்றொடரால் குறியாக்கம் செய்யப்படும். வேறு யாரும் படிக்க முடியாது, நாங்களும் கூட. அதன் பிறகு, ஆப்பை விட்டு வெளியேறும்போது மாற்றங்கள் தானாகப் பேக்கப் ஆகும்.';

  @override
  String get turnOnCloudBackup => 'கிளவுட் பேக்கப்பை இயக்கு';

  @override
  String lastBackup(String time) {
    return 'கடைசி பேக்கப்: $time';
  }

  @override
  String get notBackedUpYet => 'இன்னும் பேக்கப் எடுக்கப்படவில்லை';

  @override
  String get backUpNow => 'இப்போது பேக்கப் எடு';

  @override
  String get backedUp => 'பேக்கப் எடுக்கப்பட்டது';

  @override
  String get nothingToBackUp =>
      'பேக்கப் எடுக்க இன்னும் எதுவும் இல்லை. முதலில் சுயவிவரத்தை நிரப்புங்கள் அல்லது ஆவணங்களைச் சேர்க்கவும்.';

  @override
  String get cloudFoundTitle => 'பேக்கப் கிடைத்தது';

  @override
  String cloudFoundBody(String date) {
    return '$date அன்றைய கிளவுட் பேக்கப் உள்ளது. இதை இந்தத் தொலைபேசியில் மீட்டெடுக்கவா? இந்தத் தொலைபேசியின் சுயவிவரமும் வால்ட்டும் மாற்றப்படும்.';
  }

  @override
  String get notNow => 'இப்போது வேண்டாம்';

  @override
  String get restoreFromCloud => 'கிளவுட் பேக்கப்பிலிருந்து மீட்டெடு';

  @override
  String get stopCloudBackup => 'இந்தத் தொலைபேசியிலிருந்து பேக்கப்பை நிறுத்து';

  @override
  String get deleteCloudCopy => 'கிளவுட் பேக்கப்பை நீக்கு';

  @override
  String get deleteCloudCopyBody =>
      'கிளவுடில் உள்ள குறியாக்கப்பட்ட நகல் நீக்கப்படும். இந்தத் தொலைபேசியின் தரவு மாறாது.';

  @override
  String get cloudCopyDeleted => 'கிளவுட் பேக்கப் நீக்கப்பட்டது';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String get signOutBody =>
      'உங்கள் தரவு இந்தத் தொலைபேசியில் இருக்கும். மீண்டும் உள்நுழையும் வரை கிளவுட் பேக்கப் நிற்கும்.';

  @override
  String get deleteAccount => 'கணக்கை நீக்கு';

  @override
  String get deleteAccountBody =>
      'உங்கள் கிளவுட் பேக்கப்பும் கணக்கும் நீக்கப்படும். இந்தத் தொலைபேசியின் தரவு மாறாது.';

  @override
  String get accountDeleted => 'கணக்கு நீக்கப்பட்டது';

  @override
  String get cloudNotFound => 'இந்த எண்ணுக்கு கிளவுட் பேக்கப் எதுவும் இல்லை.';

  @override
  String get cloudNeedsLogin =>
      'பாதுகாப்பிற்காக, வெளியேறி மீண்டும் உள்நுழைந்த பின் கணக்கை நீக்கவும்.';

  @override
  String get accountCardSignedOut => 'கிளவுடில் பேக்கப் எடு';

  @override
  String get accountCardSignedOutSub =>
      'Google மூலம் உள்நுழையுங்கள்; தொலைபேசி தொலைந்தாலும் தரவு தொலையாது';

  @override
  String get toolMyFiles => 'என் கோப்புகள்';

  @override
  String get toolMyFilesSub =>
      'நீங்கள் உருவாக்கிய அனைத்தும், மீண்டும் பகிரத் தயார்';

  @override
  String get toolAge => 'வயதுத் தகுதி';

  @override
  String get toolAgeSub => 'தளர்வுடன் வயது வரம்பைச் சரிபார்';

  @override
  String get toolPhotoSheet => 'A4 இல் புகைப்படங்களை அச்சிடு';

  @override
  String get toolPhotoSheetSub => 'தேவையான அளவு நகல்கள், உண்மை அளவில்';

  @override
  String get noFilesYet =>
      'நீங்கள் உருவாக்கும் கோப்புகள் இங்கே தெரியும்: தேர்வு கிட்கள், PDF-கள், அளவு மாற்றிய புகைப்படங்கள்.';

  @override
  String filesKeptNote(int days) {
    return 'கோப்புகள் இந்தத் தொலைபேசியில் $days நாட்கள் இருக்கும். நீண்ட காலம் வைக்கச் சேமிக்கவும்.';
  }

  @override
  String get today => 'இன்று';

  @override
  String get yesterday => 'நேற்று';

  @override
  String get deleteFileTitle => 'இந்தக் கோப்பை நீக்கவா?';

  @override
  String get fileDeleted => 'கோப்பு நீக்கப்பட்டது';

  @override
  String get open => 'திற';

  @override
  String get openProfile => 'சுயவிவரத்தைத் திற';

  @override
  String get ageNoDob =>
      'முதலில் சுயவிவரத்தில் உங்கள் பிறந்த தேதியைச் சேர்க்கவும்.';

  @override
  String get cutoffDate => 'வயது கணக்கிடப்படும் தேதி';

  @override
  String get minAgeLabel => 'குறைந்தபட்ச வயது';

  @override
  String get maxAgeLabel => 'அதிகபட்ச வயது வரம்பு';

  @override
  String get maxAgeHelp =>
      'அறிவிப்பில் உள்ளபடி: \"20–30 ஆண்டுகள்\" என்றால் 30 உள்ளிடவும். மேலே உள்ள தேதியில் உங்களுக்கு 30 வயது நிறைவடைந்திருக்கக் கூடாது.';

  @override
  String ageOnDate(String date, int years, int months, int days) {
    return '$date அன்று உங்கள் வயது $years ஆண்டுகள், $months மாதங்கள், $days நாட்கள்.';
  }

  @override
  String get ageEligible => 'நீங்கள் வயது வரம்புக்குள் இருக்கிறீர்கள்';

  @override
  String get ageTooYoung =>
      'நீங்கள் குறைந்தபட்ச வயதுக்குக் கீழ் இருக்கிறீர்கள்';

  @override
  String get ageTooOld => 'நீங்கள் அதிகபட்ச வயது வரம்பைத் தாண்டிவிட்டீர்கள்';

  @override
  String bornFrom(String date) {
    return '$date அன்று அல்லது அதன் பிறகு பிறந்தவர்';
  }

  @override
  String bornUntil(String date) {
    return '$date அன்று அல்லது அதற்கு முன் பிறந்தவர்';
  }

  @override
  String relaxationApplied(int years) {
    return 'உங்கள் பிரிவு அல்லது மாற்றுத்திறனுக்கான $years ஆண்டு தளர்வு சேர்க்கப்பட்டுள்ளது';
  }

  @override
  String get exServicemanNote =>
      'முன்னாள் படைவீரர்களுக்குப் பணிக்காலத்தைப் பொறுத்து கூடுதல் தளர்வு உண்டு. அறிவிப்பைப் பார்க்கவும்.';

  @override
  String get ageDisclaimer =>
      'வயது வரம்புகளும் தேதிகளும் ஒவ்வொரு முறையும் மாறும். விண்ணப்பிக்கும் முன் அதிகாரப்பூர்வ அறிவிப்பில் உறுதி செய்யவும்.';

  @override
  String get checkAgeButton => 'சரிபார்';

  @override
  String get photoSheetIntro =>
      'உண்மையான அச்சு அளவில் ஒரே மாதிரியான புகைப்படங்களின் பக்கத்தை உருவாக்கும். \"பக்கத்திற்குப் பொருத்து\" அல்ல, 100% அளவில் அச்சிடவும்.';

  @override
  String get vaultPhoto => 'வால்ட் புகைப்படம்';

  @override
  String get photoSizeLabel => 'புகைப்பட அளவு';

  @override
  String get sizePassport => 'பாஸ்போர்ட் (35×45 mm)';

  @override
  String get sizeStamp => 'ஸ்டாம்ப் (25×35 mm)';

  @override
  String get sizeSquare => '2×2 அங்குலம் (51×51 mm)';

  @override
  String get paper => 'தாள்';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperPhoto => '4×6 அங்குல புகைப்பட அச்சு';

  @override
  String get addNameDate => 'புகைப்படத்தின் கீழ் பெயரும் தேதியும் அச்சிடு';

  @override
  String get createSheet => 'அச்சுத் தாளை உருவாக்கு';

  @override
  String get sheetReady => 'அச்சுத் தாள் தயார்';

  @override
  String get ageFemale => 'பெண் விண்ணப்பதாரர்';

  @override
  String ageDomicile(String state) {
    return '$state மாநில வசிப்பிடம்';
  }

  @override
  String get ageDomicileHelp =>
      'வயது தளர்வு மாநில வசிப்பிடம் உள்ளவர்களுக்கு மட்டும்; மற்றவர்களுக்குப் பொது வரம்பு பொருந்தும்.';

  @override
  String get examsAll => 'அனைத்தும்';

  @override
  String get examsNational => 'அகில இந்தியா';

  @override
  String get noUploadsToMake =>
      'ExamKit இந்தத் தேர்வுக்கான பதிவேற்றக் கோப்புகளை இன்னும் உருவாக்க முடியாது. மேலே உள்ள குறிப்புகளைப் பார்க்கவும்.';

  @override
  String get docGroupExamUploads => 'தேர்வுப் படிவங்களுக்கு';

  @override
  String get docGroupIdentity => 'அடையாளச் சான்று';

  @override
  String get docGroupEducation => 'கல்வி';

  @override
  String get docGroupCategory => 'பிரிவு மற்றும் இருப்பிடம்';

  @override
  String get docGroupOther => 'மற்றவை';

  @override
  String docsAddedCount(int added, int total) {
    return '$total-இல் $added சேர்க்கப்பட்டது';
  }

  @override
  String get docAadhaar => 'ஆதார் அட்டை';

  @override
  String get docAadhaarHint =>
      'இரு பக்கங்களும். சில படிவங்கள் முன்பக்கத்தையும் பின்பக்கத்தையும் சேர்த்துக் கேட்கும்.';

  @override
  String get docPan => 'பான் அட்டை';

  @override
  String get docPanHint => 'முன்பக்கம்';

  @override
  String get docVoterId => 'வாக்காளர் அடையாள அட்டை';

  @override
  String get docVoterIdHint => 'இரு பக்கங்களும்';

  @override
  String get docDrivingLicence => 'ஓட்டுநர் உரிமம்';

  @override
  String get docDrivingLicenceHint => 'ஓட்டுநர் பணியிடங்களுக்குத் தேவை';

  @override
  String get docClass10 => '10ஆம் வகுப்பு மதிப்பெண் சான்றிதழ்';

  @override
  String get docClass10Hint =>
      'பெரும்பாலான தேர்வுகள் பிறந்த தேதியை இதிலிருந்து மட்டுமே எடுக்கும்';

  @override
  String get docClass12 => '12ஆம் வகுப்பு மதிப்பெண் சான்றிதழ்';

  @override
  String get docClass12Hint =>
      'மதிப்பெண் சான்றிதழ் மற்றும் தேர்ச்சிச் சான்றிதழ்';

  @override
  String get docGraduation => 'இளநிலைப் பட்டம் / மதிப்பெண் சான்றிதழ்கள்';

  @override
  String get docGraduationHint =>
      'பட்டம் அல்லது தற்காலிகச் சான்றிதழ், மற்றும் மதிப்பெண் சான்றிதழ்கள்';

  @override
  String get docPostGraduation => 'முதுநிலைப் பட்டம் / மதிப்பெண் சான்றிதழ்கள்';

  @override
  String get docPostGraduationHint => 'இருந்தால்';

  @override
  String get docCaste => 'சாதிச் சான்றிதழ்';

  @override
  String get docCasteHint =>
      'SC, ST அல்லது OBC. பீகாரில்: EBC (அட்டவணை-I) அல்லது BC (அட்டவணை-II).';

  @override
  String get docNclCentral => 'OBC-NCL சான்றிதழ் (மத்திய வடிவம்)';

  @override
  String get docNclCentralHint =>
      'UPSC, SSC, வங்கி, ரயில்வே, NTA தேர்வுகளுக்கு: இந்திய அரசு வடிவம்';

  @override
  String get docNclState => 'கிரீமி லேயர் அல்லாத சான்றிதழ் (மாநில வடிவம்)';

  @override
  String get docNclStateHint =>
      'மாநிலத் தேர்வுகளுக்கு, எ.கா. பீகாரில் BC/EBC கிரீமி லேயர் அல்லாதது';

  @override
  String get docEwsCentral => 'EWS சான்றிதழ் (மத்திய வடிவம்)';

  @override
  String get docEwsCentralHint =>
      'மத்தியத் தேர்வுகளுக்கு, இந்திய அரசு வடிவத்தில் வருமானம் மற்றும் சொத்துச் சான்றிதழ்';

  @override
  String get docEwsState => 'EWS சான்றிதழ் (மாநில வடிவம்)';

  @override
  String get docEwsStateHint =>
      'மாநிலத் தேர்வுகளுக்கு, உங்கள் மாநில வடிவத்தில்';

  @override
  String get docIncome => 'வருமானச் சான்றிதழ்';

  @override
  String get docIncomeHint => 'உங்கள் வட்டாட்சியர் அலுவலகம் வழங்கியது';

  @override
  String get docDomicile => 'இருப்பிடச் சான்றிதழ்';

  @override
  String get docDomicileHint =>
      'மாநில இடஒதுக்கீடு மற்றும் வயது தளர்வுக்குத் தேவை';

  @override
  String get docDisability => 'மாற்றுத்திறன் சான்றிதழ் (UDID)';

  @override
  String get docDisabilityHint => 'PwBD இடஒதுக்கீடு மற்றும் வயது தளர்வுக்கு';

  @override
  String get docOther => 'பிற ஆவணம்';

  @override
  String get docOtherHint =>
      'முன்னாள் படைவீரர், NCC, விளையாட்டு அல்லது வேறு ஏதேனும் சான்றிதழ்';

  @override
  String get docRenewYearly =>
      'பொதுவாக நடப்பு நிதியாண்டில் வழங்கப்பட்டிருக்க வேண்டும். அறிவிப்பைப் பார்க்கவும்.';

  @override
  String get docScanPages => 'பக்கங்களை ஸ்கேன் செய்து ஒரே PDF ஆக்கு';

  @override
  String get docChoosePdf => 'PDF-ஐத் தேர்வு செய்';

  @override
  String get docView => 'பார்';

  @override
  String get docMakeSmaller => 'அளவைக் குறை';

  @override
  String get saveThisFileAs => 'இந்தக் கோப்பை இவ்வாறு சேமி';

  @override
  String docIssuedOn(String date) {
    return '$date அன்று வழங்கப்பட்டது';
  }

  @override
  String get docSetIssueDate => 'வழங்கிய தேதியை அமை';

  @override
  String get docIssueDatePrompt => 'சான்றிதழில் அச்சிடப்பட்ட தேதி';

  @override
  String docIssuedBeforeFy(String date) {
    return '$date-க்கு முன் வழங்கப்பட்டது, எனவே புதிய அறிவிப்புகளுக்குப் பழையதாக இருக்கலாம். அறிவிப்பைப் பார்க்கவும்.';
  }

  @override
  String get docNoIssueDate =>
      'பழையதானால் எச்சரிக்கை பெற, வழங்கிய தேதியைச் சேர்க்கவும்.';

  @override
  String docsOutdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பழையதாக இருக்கலாம்',
      one: '1 பழையதாக இருக்கலாம்',
    );
    return '$_temp0';
  }

  @override
  String docFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '1 கோப்பு',
    );
    return '$_temp0';
  }

  @override
  String docFileN(int n) {
    return 'கோப்பு $n';
  }

  @override
  String get docAddAnother => 'மேலும் ஒரு கோப்பைச் சேர்';

  @override
  String get docCombinePdf => 'அனைத்தையும் ஒரே PDF ஆக இணை';

  @override
  String get docMoveUp => 'மேலே நகர்த்து';

  @override
  String get docMoveDown => 'கீழே நகர்த்து';

  @override
  String get docDragToReorder => 'வரிசையை மாற்ற இழுக்கவும்';

  @override
  String get editPage => 'பக்கத்தைத் திருத்து';

  @override
  String get done => 'முடிந்தது';

  @override
  String get dragCornersHint => 'மூலைகளை இழுத்து ஆவணத்தின் ஓரங்களில் வைக்கவும்';

  @override
  String get edgesNotFound =>
      'ஓரங்கள் கிடைக்கவில்லை. மூலைகளை நீங்களே இழுத்து ஆவணத்தின் மேல் வைக்கவும்.';

  @override
  String get autoDetectEdges => 'ஓரங்களைத் தானாகக் கண்டறி';

  @override
  String get wholePhoto => 'முழுப் புகைப்படம்';

  @override
  String get cropTab => 'செதுக்கு';

  @override
  String get filterTab => 'வடிகட்டி';

  @override
  String get filterOriginal => 'அசல்';

  @override
  String get filterEnhanced => 'தெளிவான வண்ணம்';

  @override
  String get filterGrayscale => 'சாம்பல்';

  @override
  String get filterBlackWhite => 'கருப்பு வெள்ளை';

  @override
  String get scanWithCamera => 'கேமராவால் ஸ்கேன் செய்';

  @override
  String get scanWithCameraHint =>
      'ஓரங்களைக் கண்டறிந்து ஒவ்வொரு பக்கத்தையும் நேராக்கித் தெளிவாக்கும்';

  @override
  String get choosePhotos => 'புகைப்படங்களைத் தேர்வு செய்';

  @override
  String get addPages => 'பக்கங்களைச் சேர்';

  @override
  String get tapPageToEdit =>
      'செதுக்க, சுழற்ற அல்லது தோற்றத்தை மாற்ற பக்கத்தைத் தட்டவும். வரிசையை மாற்ற ⋮⋮ இழுக்கவும்.';

  @override
  String get edgesFoundAdjust =>
      'ஓரங்கள் கண்டறியப்பட்டுச் செதுக்கப்பட்டன. மாற்ற பக்கத்தைத் தட்டவும்.';

  @override
  String get editPages => 'பக்கங்களைத் திருத்து';

  @override
  String get startNewPdf => 'புதிய PDF';

  @override
  String get pdfSettings => 'PDF அமைப்புகள்';

  @override
  String get makeAnotherCopy => 'இன்னொரு நகல் உருவாக்கு';

  @override
  String get gotIt => 'புரிந்தது';

  @override
  String get undo => 'செயல்தவிர்';

  @override
  String get allow => 'அனுமதி';

  @override
  String get reload => 'மீண்டும் ஏற்று';

  @override
  String get openInBrowser => 'உலாவியில் திற';

  @override
  String get copyLink => 'இணைப்பை நகலெடு';

  @override
  String get copyPanel => 'விவரங்களை நகலெடு';

  @override
  String get copyPanelHelp =>
      'ஒரு மதிப்பைத் தட்டி நகலெடுத்து, படிவத்தில் ஒட்டவும்.';

  @override
  String get toolFillTitle => 'படிவம் நிரப்பு';

  @override
  String get toolFillSubtitle =>
      'அதிகாரப்பூர்வ தளத்தைத் திறந்து சுயவிவரத்திலிருந்து நிரப்பு';

  @override
  String get fillInExamKit => 'ExamKit-இல் படிவத்தை நிரப்பு';

  @override
  String get fillThisPage => 'இந்தப் பக்கத்தை நிரப்பு';

  @override
  String get fillNotOfficial => 'அதிகாரப்பூர்வ தளம் அல்ல';

  @override
  String get fillOnlyOfficial =>
      'உங்கள் விவரங்களைப் பாதுகாக்க, ExamKit அதிகாரப்பூர்வ அரசு மற்றும் தேர்வு அமைப்பு தளங்களில் மட்டுமே படிவங்களை நிரப்பும்.';

  @override
  String get fillNoFields =>
      'இந்தப் பக்கத்தில் படிவம் இல்லை. முதலில் விண்ணப்பப் படிவத்தைத் திறக்கவும்.';

  @override
  String get fillProfileEmpty =>
      'உங்கள் சுயவிவரம் காலியாக உள்ளது. முதலில் சுயவிவரத்தில் விவரங்களைச் சேர்க்கவும்.';

  @override
  String get fillNothingToDo =>
      'இங்கே புதிதாக நிரப்ப எதுவுமில்லை. ஏற்கெனவே நிரப்பிய புலங்கள் அப்படியே விடப்பட்டன.';

  @override
  String get fillFailed =>
      'இந்தப் பக்கத்தைப் படிக்க முடியவில்லை. பதிலாக \'விவரங்களை நகலெடு\' பயன்படுத்தவும்.';

  @override
  String fillDone(int n) {
    return '$n புலங்கள் நிரப்பப்பட்டன';
  }

  @override
  String get fillCheckBeforeSubmit =>
      'நிரப்பிய புலங்கள் பச்சை நிறத்தில் காட்டப்படும். சமர்ப்பிக்கும் முன் ஒவ்வொன்றையும் சரிபார்க்கவும். ExamKit ஒருபோதும் தானாகச் சமர்ப்பிக்காது.';

  @override
  String get fillChooseYourself => 'இவற்றை நீங்களே தேர்ந்தெடுக்கவும்:';

  @override
  String get fillOverwrite => 'மதிப்புகளை மாற்றி மீண்டும் நிரப்பு';

  @override
  String get fillPickFile => 'பதிவேற்ற கோப்பைத் தேர்ந்தெடு';

  @override
  String get fillFromKit => 'இந்தத் தேர்வின் கிட்டிலிருந்து';

  @override
  String get fillNoKitYet =>
      'இந்தத் தேர்வுக்கு இன்னும் கிட் உருவாக்கப்படவில்லை. தேர்வுப் பக்கத்திலிருந்து உருவாக்கவும்.';

  @override
  String get fillOtherFile => 'மற்றவை';

  @override
  String get fillChooseFromPhone => 'தொலைபேசியிலிருந்து தேர்ந்தெடு';

  @override
  String get fillCameraTitle => 'கேமராவை அனுமதிக்கவா?';

  @override
  String fillCameraBody(String site) {
    return '$site கேமராவைப் பயன்படுத்த விரும்புகிறது, எ.கா. நேரடிப் புகைப்படம் எடுக்க.';
  }

  @override
  String get fillIntroTitle => 'படிவம் நிரப்புதல் எப்படி வேலை செய்கிறது';

  @override
  String get fillIntro1 =>
      'வழக்கம்போல் உள்நுழைந்து விண்ணப்பப் படிவத்தைத் திறக்கவும்.';

  @override
  String get fillIntro2 =>
      '\'இந்தப் பக்கத்தை நிரப்பு\' என்பதைத் தட்டவும். உங்கள் சுயவிவர விவரங்கள் பொருந்தும் பெட்டிகளில் நிரம்பும்.';

  @override
  String get fillIntro3 =>
      'ஒவ்வொரு மதிப்பையும் சரிபார்க்கவும். கேப்ட்சா, OTP, உறுதிமொழி, சமர்ப்பி பொத்தான் எப்போதும் உங்களிடமே.';

  @override
  String get fillIntro4 =>
      'இது அதிகாரப்பூர்வ தளங்களில் மட்டுமே வேலை செய்யும். உங்கள் விவரங்கள் தொலைபேசியை விட்டு வெளியேறாது.';

  @override
  String get portalsNational => 'தேசியத் தேர்வுகள்';

  @override
  String get portalsState => 'மாநிலத் தேர்வுகள்';

  @override
  String get portalSearch => 'தளங்களைத் தேடு';

  @override
  String get portalOpenOther => 'வேறு அதிகாரப்பூர்வ தளத்தைத் திற';

  @override
  String get portalUrlHint => 'https://….gov.in';

  @override
  String get portalOpen => 'திற';

  @override
  String get remindersChannel => 'சான்றிதழ் காலாவதி';

  @override
  String get remindersChannelSub =>
      'வருமானம், EWS அல்லது NCL சான்றிதழ் காலாவதியாகும் முன் நினைவூட்டல்';

  @override
  String reminderSoonTitle(String doc, String date) {
    return '$doc $date வரை செல்லுபடியாகும்';
  }

  @override
  String get reminderSoonBody =>
      'அடுத்த படிவத்துக்குத் தயாராக இருக்க இப்போதே புதியதற்கு விண்ணப்பிக்கவும்.';

  @override
  String reminderExpiredTitle(String doc) {
    return '$doc காலாவதியானது';
  }

  @override
  String reminderExpiredBody(String date) {
    return 'இது $date வரை செல்லுபடியானது. விண்ணப்பிக்கும் முன் புதியதைப் பெறவும்.';
  }

  @override
  String get remindersSetting => 'நினைவூட்டல்கள்';

  @override
  String get remindersSettingSub =>
      'கண்காணிக்கும் விண்ணப்பத் தேதிகள், பெட்டகச் சான்றிதழ்கள் காலாவதியாகும் முன்';

  @override
  String docsExpireSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count விரைவில் காலாவதி',
      one: '1 விரைவில் காலாவதி',
    );
    return '$_temp0';
  }

  @override
  String docExpiredOn(String date) {
    return '$date அன்று காலாவதியானது';
  }

  @override
  String docDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாட்கள் உள்ளன',
      one: '1 நாள் உள்ளது',
      zero: 'இன்றே கடைசி நாள்',
    );
    return '$_temp0';
  }

  @override
  String docValidTill(String date) {
    return '$date வரை செல்லும்';
  }

  @override
  String get docSetValidUntil => 'செல்லுபடி தேதியை அமை';

  @override
  String get docClearValidUntil => 'செல்லுபடி தேதியை நீக்கு';

  @override
  String get docValidUntilPrompt => 'செல்லுபடி தேதி (சான்றிதழில் உள்ளபடி)';

  @override
  String get homeCertsLapsing => 'புதுப்பிக்க வேண்டிய சான்றிதழ்கள்';

  @override
  String get ocrTitle => 'ஆவணத்திலிருந்து நிரப்பு';

  @override
  String get ocrProfileCard => 'ஆதார் அல்லது மதிப்பெண் சான்றிலிருந்து நிரப்பு';

  @override
  String get ocrProfileCardSub =>
      'புகைப்படம் எடுங்கள்; சேமிக்கும் முன் ஒவ்வொரு விவரத்தையும் சரிபார்க்கவும்';

  @override
  String get ocrReadIntoProfile => 'விவரங்களைச் சுயவிவரத்தில் சேர்';

  @override
  String get ocrChooseDoc => 'எந்த ஆவணம்?';

  @override
  String get ocrReadsAadhaar =>
      'பெயர், பிறந்த தேதி, பாலினம், முகவரி, கடைசி 4 இலக்கங்கள்';

  @override
  String get ocrReadsMarksheet =>
      'வாரியம், பதிவு எண், ஆண்டு, மதிப்பெண், பெற்றோர் பெயர்கள்';

  @override
  String get ocrPhotoTips =>
      'நல்ல வெளிச்சத்தில் தட்டையாக வைத்து, முழுப் பக்கமும் சட்டகத்தில் இருக்கட்டும், பளபளப்பு வேண்டாம்.';

  @override
  String get ocrFromVault => 'பெட்டகத்திலிருந்து';

  @override
  String get ocrNewPhotoOrPdf => 'புகைப்படம் எடு அல்லது கோப்பைத் தேர்ந்தெடு';

  @override
  String get ocrNewPhotoOrPdfSub =>
      'கேமரா, கேலரி, ஸ்கேனர் அல்லது PDF (DigiLocker PDF சிறந்தது)';

  @override
  String get ocrReading => 'உங்கள் தொலைபேசியில் ஆவணம் படிக்கப்படுகிறது…';

  @override
  String get ocrPrivacy =>
      'உங்கள் தொலைபேசியிலேயே படிக்கப்படும்; எதுவும் பதிவேற்றப்படாது. ஆதாரின் கடைசி 4 இலக்கங்கள் மட்டுமே வைக்கப்படும்.';

  @override
  String get ocrCheckEach =>
      'ஒவ்வொரு மதிப்பையும் ஆவணத்துடன் ஒப்பிடுங்கள். தவறாகப் படித்ததைத் திருத்துங்கள்; வேண்டாததைத் தேர்வு நீக்குங்கள்.';

  @override
  String get ocrAlreadyInProfile => 'ஏற்கெனவே சுயவிவரத்தில் உள்ளது';

  @override
  String ocrReplaces(String value) {
    return 'இதை மாற்றும்: $value';
  }

  @override
  String ocrAddToProfile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count விவரங்கள் சேர்',
      one: '1 விவரம் சேர்',
      zero: 'சேமி',
    );
    return '$_temp0';
  }

  @override
  String ocrSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'சுயவிவரத்தில் $count விவரங்கள் சேர்க்கப்பட்டன',
      one: 'சுயவிவரத்தில் 1 விவரம் சேர்க்கப்பட்டது',
      zero: 'சேமிக்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String ocrAlsoSaveToVault(String doc) {
    return 'இந்த $doc-ஐப் பெட்டகத்திலும் வை';
  }

  @override
  String get ocrNothingFound =>
      'எந்த விவரமும் படிக்க முடியவில்லை. நல்ல வெளிச்சத்தில் தெளிவான புகைப்படம் அல்லது DigiLocker PDF முயலவும்.';

  @override
  String get ocrTryAgain => 'வேறு புகைப்படம் முயல்';

  @override
  String get ocrShowText => 'படிக்கப்பட்ட உரையைக் காட்டு';

  @override
  String get ocrFailed =>
      'இந்தக் கோப்பைப் படிக்க முடியவில்லை. பதிலாகப் புகைப்படம் முயலவும்.';

  @override
  String get ocrLockedPdf =>
      'இந்த PDF பூட்டப்பட்டுள்ளது. கடவுச்சொல்லை உள்ளிடவும் அல்லது புகைப்படம் பயன்படுத்தவும்.';

  @override
  String get ocrPdfPassword => 'PDF கடவுச்சொல்';

  @override
  String get ocrPdfPasswordHint =>
      'இ-ஆதாருக்கு: பெயரின் முதல் 4 எழுத்துகள் ஆங்கிலப் பெரிய எழுத்தில், பிறகு பிறந்த ஆண்டு (எ.கா. RAHU2001).';

  @override
  String get myApplications => 'என் விண்ணப்பங்கள்';

  @override
  String get trackAnExam => 'தேர்வைக் கண்காணி';

  @override
  String get trackerEmpty =>
      'ஒவ்வொரு விண்ணப்பத்தையும் ஒரே இடத்தில் வை: விண்ணப்ப எண், கட்டணம், கடைசி தேதி, நுழைவுச் சீட்டு, தேர்வு தேதி, நினைவூட்டல்களுடன். தொடங்க \'தேர்வைக் கண்காணி\' அழுத்தவும்.';

  @override
  String get feePaid => 'கட்டணம் செலுத்தப்பட்டது';

  @override
  String get feeNotPaid => 'கட்டணம் நிலுவை';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாட்களில்',
      one: 'நாளை',
      zero: 'இன்று',
    );
    return '$_temp0';
  }

  @override
  String appNoShort(String no) {
    return 'விண்ணப்ப எண் $no';
  }

  @override
  String trackOtherExam(String name) {
    return '\"$name\"-ஐக் கண்காணி (பட்டியலில் இல்லை)';
  }

  @override
  String get deleteApplication => 'விண்ணப்பத்தை நீக்கு';

  @override
  String deleteApplicationBody(String name) {
    return '$name மற்றும் அதன் கோப்புகளை இந்தத் தொலைபேசியிலிருந்து நீக்கவா? இது தளத்திலுள்ள விண்ணப்பத்தைப் பாதிக்காது.';
  }

  @override
  String get applicationNotFound => 'இந்த விண்ணப்பம் நீக்கப்பட்டது.';

  @override
  String get copy => 'நகலெடு';

  @override
  String get openExamPage => 'தேர்வுப் பக்கத்தைத் திற';

  @override
  String get applicationYear => 'ஆண்டு';

  @override
  String get openPortal => 'தளத்தைத் திற';

  @override
  String get applicationStatus => 'நிலை';

  @override
  String get applicationNumbers => 'எண்கள்';

  @override
  String get applicationNo => 'விண்ணப்ப எண்';

  @override
  String get registrationNo => 'பதிவு / OTR எண்';

  @override
  String get registrationNoHelp =>
      'ஒருமுறைப் பதிவு ID, தளம் பயன்படுத்தினால் (UPSC, SSC, மாநில PSC)';

  @override
  String get passwordHint => 'கடவுச்சொல் குறிப்பு';

  @override
  String get passwordHintHelp =>
      'நினைவில் கொள்ள ஒரு குறிப்பு மட்டும், கடவுச்சொல்லையே ஒருபோதும் அல்ல';

  @override
  String get fee => 'கட்டணம்';

  @override
  String get feeAmount => 'தொகை (₹)';

  @override
  String get transactionId => 'பரிவர்த்தனை / குறிப்பு ID';

  @override
  String get importantDates => 'முக்கியத் தேதிகள்';

  @override
  String get importantDatesHelp =>
      'அறிவிப்பிலிருந்து தேதிகளைச் சேர்க்கவும். ஒவ்வொன்றுக்கும் முன் நினைவூட்டப்படும்.';

  @override
  String get addDate => 'தேதி சேர்';

  @override
  String get resultNote => 'முடிவு (தேர்ச்சி, மதிப்பெண், தரவரிசை…)';

  @override
  String get applicationFiles => 'கோப்புகள்';

  @override
  String get addApplicationFile =>
      'உறுதிப்படுத்தல் பக்கம், ரசீது அல்லது நுழைவுச் சீட்டைச் சேர்';

  @override
  String get notes => 'குறிப்புகள்';

  @override
  String get trackerPrivacy =>
      'இந்தத் தொலைபேசியில் மறையாக்கம் செய்து சேமிக்கப்படும்; காப்புப்பிரதி இருந்தால் அதிலும்.';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count விண்ணப்பங்கள்',
      one: '1 விண்ணப்பம்',
    );
    return '$_temp0';
  }

  @override
  String get openMyApplication => 'என் விண்ணப்பத்தைத் திற';

  @override
  String get trackThisApplication => 'இந்த விண்ணப்பத்தைக் கண்காணி';

  @override
  String get comingUp => 'வரவிருப்பவை';

  @override
  String get seeAll => 'அனைத்தும் காண்';

  @override
  String get saveToTracker => 'என் விண்ணப்பங்களில் சேமி';

  @override
  String get kdLastDate => 'விண்ணப்பிக்கக் கடைசி தேதி';

  @override
  String get kdFeeLastDate => 'கட்டணத்துக்குக் கடைசி தேதி';

  @override
  String get kdCorrectionFrom => 'திருத்தச் சாளரம் திறப்பு';

  @override
  String get kdCorrectionTill => 'திருத்தச் சாளரம் மூடல்';

  @override
  String get kdAdmitCard => 'நுழைவுச் சீட்டு வெளியீடு';

  @override
  String get kdExamDate => 'தேர்வு தேதி';

  @override
  String get kdAnswerKey => 'விடைக் குறிப்பு';

  @override
  String get kdResult => 'முடிவு';

  @override
  String get stPlanned => 'விண்ணப்பிக்கத் திட்டம்';

  @override
  String get stApplied => 'விண்ணப்பித்தது';

  @override
  String get stAdmitCard => 'நுழைவுச் சீட்டு வந்தது';

  @override
  String get stAppeared => 'தேர்வு எழுதியது';

  @override
  String get stResult => 'முடிவு வந்தது';

  @override
  String get fkConfirmation => 'உறுதிப்படுத்தல் பக்கம்';

  @override
  String get fkFeeReceipt => 'கட்டண ரசீது';

  @override
  String get fkAdmitCard => 'நுழைவுச் சீட்டு';

  @override
  String get fkOther => 'பிற கோப்பு';

  @override
  String reminderAppTitle(String exam, String what) {
    return '$exam: $what';
  }

  @override
  String reminderAppEarly(String date) {
    return '3 நாட்களில், $date அன்று. கடைசி நாளுக்குக் காத்திருக்காதீர்கள்; தளங்கள் மெதுவாகும்.';
  }

  @override
  String reminderAppToday(String date) {
    return 'இன்று, $date.';
  }

  @override
  String get reminderExamEve =>
      'நாளை. நுழைவுச் சீட்டு, அசல் புகைப்பட அடையாள அட்டை, புகைப்படங்களைத் தயாராக வைத்து, வருகை நேரத்தைச் சரிபார்க்கவும்.';

  @override
  String get reminderExamDay =>
      'இன்று. நுழைவுச் சீட்டு, அசல் புகைப்பட அடையாள அட்டையை எடுத்துச் சென்று, வாயில் மூடும் முன் சென்றடையவும். வாழ்த்துகள்!';

  @override
  String get remindersAppChannel => 'விண்ணப்பத் தேதிகள்';

  @override
  String get remindersAppChannelSub =>
      'நீங்கள் கண்காணிக்கும் தேர்வுகளின் கடைசி தேதிகள், நுழைவுச் சீட்டு, தேர்வு நாள், முடிவுகள்';

  @override
  String get notices => 'தேர்வு அறிவிப்புகள்';

  @override
  String get noticesFollowing => 'பின்தொடர்பவை';

  @override
  String get noticesAll => 'அனைத்தும்';

  @override
  String get noticesNone => 'இன்னும் அறிவிப்புகள் இல்லை.';

  @override
  String get noticesNoneFollowing =>
      'ஒரு தேர்வைப் பின்தொடருங்கள் அல்லது விண்ணப்பத்தைக் கண்காணியுங்கள்; அதன் அறிவிப்புகள் இங்கே தெரியும்.';

  @override
  String get noticeNew => 'புதியது';

  @override
  String get noticeTentative => 'தற்காலிகம்';

  @override
  String get noticeTentativeHelp =>
      'தேதிகள் மாறலாம். அதிகாரப்பூர்வ அறிவிப்பைப் பாருங்கள்.';

  @override
  String get noticeSource => 'அதிகாரப்பூர்வ அறிவிப்பு';

  @override
  String noticePublished(String date) {
    return 'வெளியீடு $date';
  }

  @override
  String get noticeReferenceOnly =>
      'தகவலுக்கு மட்டும்: இந்தத் தேதிகள் உங்கள் விண்ணப்பத்தில் சேர்க்கப்படாது.';

  @override
  String get followExam => 'பின்தொடர்';

  @override
  String get followingExam => 'பின்தொடர்கிறீர்கள்';

  @override
  String get followHelp =>
      'அதிகாரப்பூர்வ அறிவிப்புகளிலிருந்து கடைசி தேதி நினைவூட்டல்கள் பெறுங்கள்';

  @override
  String get followedViaApplication =>
      'இந்த விண்ணப்பத்தைக் கண்காணிக்கும் வரை பின்தொடரப்படும்';

  @override
  String get feedUpdated => 'அறிவிப்புகள் புதுப்பிக்கப்பட்டன';

  @override
  String get feedUpToDate => 'அறிவிப்புகள் புதியவை';

  @override
  String get feedOffline =>
      'புதிய அறிவிப்புகளைச் சரிபார்க்க முடியவில்லை. இணையத்தில் இருக்கும்போது மீண்டும் முயலுங்கள்.';

  @override
  String get feedNotConfigured =>
      'இந்தப் பதிப்பு உடன் வந்த அறிவிப்புகளை மட்டுமே காட்டும்.';

  @override
  String get officialDatesTitle => 'அதிகாரப்பூர்வ தேதிகள்';

  @override
  String get officialDatesBody =>
      'அதிகாரப்பூர்வ அறிவிப்பில் உங்கள் விண்ணப்பத்தில் இல்லாத தேதிகள் உள்ளன:';

  @override
  String officialDateYours(String date) {
    return 'உங்களுடையது: $date';
  }

  @override
  String get useOfficialDates => 'அதிகாரப்பூர்வ தேதிகளைப் பயன்படுத்து';

  @override
  String get officialDatesApplied => 'அதிகாரப்பூர்வ தேதிகள் சேர்க்கப்பட்டன';

  @override
  String get homeNewNotices => 'புதிய தேர்வு அறிவிப்புகள்';

  @override
  String get nkCalendar => 'ஆண்டு அட்டவணை';

  @override
  String get nkNotification => 'அறிவிக்கை';

  @override
  String get nkDates => 'அட்டவணை';

  @override
  String get nkCorrection => 'திருத்தக் காலம்';

  @override
  String get nkAdmitCard => 'நுழைவுச் சீட்டு';

  @override
  String get nkAnswerKey => 'விடைக் குறிப்பு';

  @override
  String get nkResult => 'முடிவு';

  @override
  String get nkOther => 'அறிவிப்பு';

  @override
  String get fillAuto => 'தானாக நிரப்பு';

  @override
  String get rememberTitle => 'அடுத்த படிவங்களுக்கு நினைவில் வை';

  @override
  String get rememberHelp =>
      'இவற்றை நீங்களே நிரப்பினீர்கள். பிற அதிகாரப்பூர்வ படிவங்களில் இதே கேள்விகளை ExamKit நிரப்பும். இவை உங்கள் சுயவிவரத்துடன் குறியாக்கம் செய்யப்பட்டு இருக்கும்.';

  @override
  String get rememberToProfile => 'உங்கள் சுயவிவரத்தில் சேரும்';

  @override
  String get rememberDiscard => 'சேமிக்காதே';

  @override
  String rememberSaved(int n) {
    return '$n பதில்கள் சேமிக்கப்பட்டன';
  }

  @override
  String get fillAttachTitle => 'உங்கள் கிட்டிலிருந்து இணை:';

  @override
  String get fillAttach => 'கோப்புகளை இணை';

  @override
  String fillAttached(int n) {
    return '$n கோப்புகள் இணைக்கப்பட்டன. பக்கத்தில் முன்னோட்டத்தைச் சரிபாருங்கள்.';
  }

  @override
  String get savedAnswersTitle => 'சேமித்த படிவப் பதில்கள்';

  @override
  String savedAnswersSub(int n) {
    return 'சுயவிவரத்தில் இல்லாத கேள்விகளுக்கு $n பதில்கள்';
  }

  @override
  String get savedAnswersHelp =>
      'அதிகாரப்பூர்வ தளங்களில் நீங்கள் நிரப்பிய பதில்கள். பிற படிவங்களில் இதே கேள்விகளை ExamKit நிரப்பும்.';

  @override
  String get savedAnswersEmpty =>
      'இன்னும் எதுவும் சேமிக்கப்படவில்லை. சுயவிவரத்தில் இல்லாத பதிலைத் தளத்தில் நிரப்பினால், அதை நினைவில் வைக்க ExamKit கேட்கும்.';

  @override
  String get savedAnswersDeleteAll => 'சேமித்த எல்லாப் பதில்களையும் நீக்கு';

  @override
  String get editAnswer => 'பதிலைத் திருத்து';

  @override
  String get secPostGraduation => 'முதுநிலைப் படிப்பு';

  @override
  String get fReligion => 'மதம்';

  @override
  String get optHindu => 'இந்து';

  @override
  String get optMuslim => 'முஸ்லிம்';

  @override
  String get optChristian => 'கிறிஸ்தவர்';

  @override
  String get optSikh => 'சீக்கியர்';

  @override
  String get optBuddhist => 'பௌத்தர்';

  @override
  String get optJain => 'சமணர்';

  @override
  String get optParsi => 'பார்சி';

  @override
  String get optOther => 'மற்றவை';

  @override
  String get jobsTitle => 'புதிய வேலைவாய்ப்புகள்';

  @override
  String get jobsOpenNow => 'இப்போது திறந்துள்ளது';

  @override
  String get jobsUpcoming => 'வரவிருக்கும்';

  @override
  String get jobsEmpty =>
      'இப்போது இங்கு எதுவும் இல்லை. புதிய அறிவிப்புகளைப் பார்க்க கீழே இழுக்கவும்.';

  @override
  String get jobsOfficialOnly =>
      'ஒவ்வொரு வேலையும் ஆட்சேர்ப்பு அமைப்பின் சொந்த அறிவிப்பிலிருந்து எடுக்கப்பட்டது. விண்ணப்பம் அதிகாரப்பூர்வ தளத்தில் திறக்கும்.';

  @override
  String get jobsMyState => 'என் மாநிலம் + அகில இந்தியா';

  @override
  String jobPosts(int n) {
    return '$n பணியிடங்கள்';
  }

  @override
  String jobClosesIn(int n) {
    return 'திறந்துள்ளது · $n நாட்கள் உள்ளன';
  }

  @override
  String get jobLastDayToday => 'திறந்துள்ளது · இன்று கடைசி நாள்';

  @override
  String get jobOpen => 'திறந்துள்ளது';

  @override
  String jobOpensOn(String date) {
    return '$date அன்று திறக்கும்';
  }

  @override
  String jobLastDate(String date) {
    return 'கடைசி தேதி $date';
  }

  @override
  String get jobFee => 'கட்டணம்';

  @override
  String get jobApply => 'விண்ணப்பி';

  @override
  String get jobApplied => 'விண்ணப்பித்தது';

  @override
  String get fitLikely => 'தகுதி இருக்கலாம்';

  @override
  String get fitTooYoung => 'கணக்கீட்டு தேதியில் வயது குறைவு';

  @override
  String get fitTooOld => 'வயது வரம்பை மீறியது';

  @override
  String get fitQualification => 'உயர் கல்வித் தகுதி தேவை';

  @override
  String get fitNeedDob => 'வயதைச் சரிபார்க்க பிறந்த தேதியைச் சேர்க்கவும்';

  @override
  String get fitHint =>
      'உங்கள் சுயவிவரத்திலிருந்து ஒரு குறிப்பு. அதிகாரப்பூர்வ அறிவிப்பில் உறுதிசெய்யவும்.';

  @override
  String get applyChecklistTitle => 'படிவத்தைத் திறக்கும் முன்';

  @override
  String get applyProfileReady =>
      'படிவங்கள் வழக்கமாகக் கேட்பவை உங்கள் சுயவிவரத்தில் உள்ளன.';

  @override
  String applyProfileMissing(String fields) {
    return 'உங்கள் சுயவிவரத்தில் காலியாக உள்ளவை: $fields';
  }

  @override
  String get applyFillProfile => 'சுயவிவரத்தை நிரப்பு';

  @override
  String get applyKitReady =>
      'இந்தத் தேர்வுக்கான புகைப்படம், கையொப்பக் கிட் தயார்.';

  @override
  String get applyKitMissing =>
      'இந்தத் தேர்வுக்கான புகைப்படம், கையொப்பக் கிட் இன்னும் இல்லை.';

  @override
  String get applyMakeKit => 'கிட் உருவாக்கு';

  @override
  String get applyNoAutofill =>
      'ExamKit இந்த இணையதளத்தின் படிவத்தை நிரப்ப முடியாது. உங்கள் சுயவிவரத்தைத் திறந்து வைத்து, விவரங்களை நீங்களே உள்ளிடுங்கள்.';

  @override
  String get applyOtrNote =>
      'இந்த அறிவிப்புக்கு முதலில் ஒருமுறைப் பதிவு (OTR) தேவை. அதே தளத்தில் பதிவு செய்து, பின் விண்ணப்பிக்கவும்.';

  @override
  String get applyOpenForm => 'படிவத்தைத் திற';

  @override
  String get applyDidSubmit => 'படிவத்தைச் சமர்ப்பித்தீர்களா?';

  @override
  String get applyDidSubmitBody =>
      'ExamKit இதை அதிகாரப்பூர்வ தேதிகளுடன் என் விண்ணப்பங்களில் சேர்த்து நினைவூட்டும்.';

  @override
  String get applyYesSubmitted => 'ஆம், சமர்ப்பித்தேன்';

  @override
  String get applyNotYet => 'இன்னும் இல்லை';

  @override
  String get applyTrackedApplied =>
      'என் விண்ணப்பங்களில் \'விண்ணப்பித்தது\' எனச் சேர்க்கப்பட்டது';

  @override
  String get applyTrackedPlanned =>
      'என் விண்ணப்பங்களில் சேர்க்கப்பட்டது. கடைசி தேதிக்கு முன் நினைவூட்டப்படும்.';

  @override
  String homeJobsOpen(int n) {
    return 'இப்போது திறந்துள்ள வேலைகள்: $n';
  }

  @override
  String loginNotSetUp(String code) {
    return 'இந்தச் செயலிக்கு உள்நுழைவு இன்னும் அமைக்கப்படவில்லை ($code). பிறகு முயற்சிக்கவும்.';
  }

  @override
  String get welcomeTitle => 'ExamKit-க்கு வரவேற்கிறோம்';

  @override
  String get welcomeSubtitle =>
      'உங்கள் சுயவிவரம், ஆவணங்கள் மற்றும் விண்ணப்பங்களைப் பாதுகாக்க Google கணக்குடன் உள்நுழையவும்.';

  @override
  String get welcomeSkipWarning =>
      'கணக்கு இல்லாமலும் அனைத்தையும் பயன்படுத்தலாம். ஆனால் அப்போது உங்கள் சுயவிவரம், ஆவணங்கள், விண்ணப்பங்கள் இந்தத் தொலைபேசியில் மட்டுமே இருக்கும்: செயலியை நீக்கினால், அதன் தரவை அழித்தால், அல்லது தொலைபேசியை இழந்தால் அல்லது மாற்றினால் அவை நிரந்தரமாக அழிந்துவிடும்.';

  @override
  String get welcomeSkip => 'இப்போது தவிர்';

  @override
  String get goalsTitle => 'நீங்கள் எதற்குத் தயாராகிறீர்கள்?';

  @override
  String get goalsHint =>
      'ஒன்று அல்லது அதற்கு மேல் தேர்வு செய்யவும். இவற்றுக்கான வேலைகளும் அதிகாரப்பூர்வ அறிவிப்புகளும் முதலில் காட்டப்படும்; எப்போது வேண்டுமானாலும் மாற்றலாம்.';

  @override
  String get goalsPickOne => 'குறைந்தது ஒன்றைத் தேர்வு செய்யவும்';

  @override
  String goalsContinue(int n) {
    return 'தொடர் ($n தேர்வு)';
  }

  @override
  String get goalsEdit => 'என் இலக்குகளை மாற்று';

  @override
  String get goalsAsk =>
      'பொருந்தும் வேலைகளை முதலில் பார்க்க, நீங்கள் எதற்குத் தயாராகிறீர்கள் என்று சொல்லுங்கள்';

  @override
  String get goalsMine => 'என் தேர்வு இலக்குகள்';

  @override
  String get jobsMyGoals => 'என் இலக்குகள்';

  @override
  String get goalGroupEntrance => 'நுழைவுத் தேர்வுகள்';

  @override
  String get goalGroupGovernment => 'அரசு வேலைகள்';

  @override
  String get goalJee => 'JEE (பொறியியல்)';

  @override
  String get goalNeet => 'NEET UG (மருத்துவம்)';

  @override
  String get goalNeetPg => 'NEET PG';

  @override
  String get goalCuet => 'CUET (UG)';

  @override
  String get goalClat => 'CLAT (சட்டம்)';

  @override
  String get goalCat => 'CAT (MBA)';

  @override
  String get goalGate => 'GATE';

  @override
  String get goalUpsc => 'UPSC குடிமைப் பணிகள்';

  @override
  String get goalStatePsc => 'மாநில PSC / PCS';

  @override
  String get goalSsc => 'SSC (CGL, CHSL, GD)';

  @override
  String get goalRailways => 'ரயில்வே (RRB)';

  @override
  String get goalBanking => 'வங்கி (IBPS, SBI, RBI)';

  @override
  String get goalPolice => 'காவல்துறை (காவலர், SI)';

  @override
  String get goalDefence => 'பாதுகாப்புப் படை (NDA, CDS, அக்னிவீர்)';

  @override
  String get goalTeaching => 'ஆசிரியர் (TET, CTET)';

  @override
  String get goalJudiciary => 'நீதித்துறை (PCS-J)';

  @override
  String get goalAgriculture => 'வேளாண்மை (ICAR, ASRB)';

  @override
  String get goalStateJobs => 'பிற மாநில அரசு வேலைகள்';

  @override
  String homeHello(String name) {
    return 'வணக்கம், $name';
  }

  @override
  String get homeHelloAnon => 'வணக்கம்!';

  @override
  String get homeHeroSub =>
      'ஒவ்வொரு படிவத்துக்கும் உங்கள் விவரங்களையும் ஆவணங்களையும் தயாராக வைத்திருங்கள்.';

  @override
  String get homeForYou => 'உங்களுக்காக';

  @override
  String get toolsGroupForms => 'படிவங்கள் மற்றும் கோப்புகள்';

  @override
  String get toolsGroupPhotos => 'புகைப்படம், கையொப்பம் மற்றும் ID';

  @override
  String get toolsGroupPdf => 'PDF கருவிகள்';

  @override
  String get profileDetails => 'உங்கள் விவரங்கள்';

  @override
  String get profileMore => 'மேலும்';

  @override
  String get vaultCertificates => 'சான்றிதழ்கள் மற்றும் அடையாளச் சான்றுகள்';

  @override
  String get signInGoogle => 'Google மூலம் தொடரவும்';

  @override
  String get signInGoogleNote =>
      'உங்கள் பெயரையும் மின்னஞ்சல் முகவரியையும் மட்டுமே பார்க்கிறோம். எதையும் பதிவிடுவதில்லை, உங்கள் மின்னஞ்சல்களைப் படிப்பதில்லை.';

  @override
  String get backupSetupTitle => 'உங்கள் தரவைப் பாதுகாப்பாக வையுங்கள்';

  @override
  String get backupSetupSub =>
      'பேக்கப் கடவுச்சொற்றொடரை அமையுங்கள். பிறகு ExamKit உங்கள் சுயவிவரம், ஆவணங்கள், விண்ணப்பங்களைத் தானாகவே பேக்கப் எடுக்கும்; பதிவேற்றும் முன் இந்தத் தொலைபேசியிலேயே மறையாக்கப்படும்.';

  @override
  String backupSetupRestoreSub(String date) {
    return 'உங்கள் கணக்கில் $date அன்றைய பேக்கப் உள்ளது. அனைத்தையும் இந்தத் தொலைபேசிக்குத் திரும்பக் கொண்டுவர அதன் கடவுச்சொற்றொடரை உள்ளிடவும்.';
  }

  @override
  String get backupSkipTitle => 'பேக்கப்பைத் தவிர்க்கவா?';

  @override
  String get backupSkipBody =>
      'பேக்கப் இல்லாமல், செயலியை நீக்கினால் அல்லது தொலைபேசி தொலைந்தால் உங்கள் சுயவிவரம், ஆவணங்கள், விண்ணப்பங்கள் அழிந்துவிடும். பிறகு சுயவிவரம், பின் கணக்கு என்பதில் இதை இயக்கலாம்.';

  @override
  String get backupSkipConfirm => 'இருந்தாலும் தவிர்';

  @override
  String get homeNotBackedUp =>
      'நீங்கள் உள்நுழைந்துள்ளீர்கள், ஆனால் உங்கள் தரவுக்கு இன்னும் பேக்கப் இல்லை. செயலியை நீக்கினால் அல்லது தொலைபேசி தொலைந்தால் அது போய்விடும்.';

  @override
  String get sizeStampSmall => 'சிறிய ஸ்டாம்ப் (20×25 mm)';

  @override
  String get photoHowMany => 'எத்தனை புகைப்படங்கள்';

  @override
  String photoCountOf(int count, int max) {
    return '$max இல் $count';
  }

  @override
  String get createPhoto => 'புகைப்படத்தை உருவாக்கு';

  @override
  String get photoReady => 'புகைப்படம் தயார்';

  @override
  String get toolConvert => 'புகைப்பட வடிவத்தை மாற்று';

  @override
  String get toolConvertSub => 'JPG, PNG, WebP, PDF மற்றும் பல';

  @override
  String convertSource(String format, String size) {
    return 'இப்போது: $format, $size';
  }

  @override
  String get convertTo => 'எதற்கு மாற்ற';

  @override
  String convertQuality(int q) {
    return 'தரம்: $q%';
  }

  @override
  String get convertNoTransparency =>
      'இந்த வடிவத்தில் ஒளிபுகும் பகுதிகள் இல்லை: அவை வெள்ளையாகும்.';

  @override
  String get convertButton => 'மாற்று';

  @override
  String get convertReady => 'மாற்றிய கோப்பு தயார்';

  @override
  String get toolSignature => 'மின் கையொப்பம்';

  @override
  String get toolSignatureSub =>
      'விரலால் கையொப்பமிட்டு, தெளிவான கையொப்பம் பெறுங்கள்';

  @override
  String get sigHint =>
      'பெட்டிக்குள் கையொப்பமிடுங்கள். அதிக இடத்திற்கு தொலைபேசியைப் பக்கவாட்டில் திருப்புங்கள்.';

  @override
  String get sigUndo => 'செயல்தவிர்';

  @override
  String get sigClear => 'அழி';

  @override
  String get sigInk => 'மை';

  @override
  String get sigInkBlack => 'கருப்பு';

  @override
  String get sigInkBlue => 'நீலம்';

  @override
  String get sigTransparent => 'ஒளிபுகும் பின்னணி (PNG)';

  @override
  String get sigEmpty => 'முதலில் பெட்டியில் கையொப்பமிடுங்கள்.';

  @override
  String get sigMake => 'கையொப்பக் கோப்பை உருவாக்கு';

  @override
  String get sigReady => 'கையொப்பம் தயார்';

  @override
  String get sigSaveVault => 'வால்ட்டில் என் கையொப்பமாக வை';

  @override
  String get sigResize => 'படிவத்துக்கு அளவை மாற்று';

  @override
  String get sigNote =>
      'பல தேர்வுகள் காகிதத்தில் இட்ட கையொப்பத்தின் புகைப்படத்தைக் கேட்கின்றன. அறிவிப்பைப் பாருங்கள்; அவற்றுக்கு வால்ட்டில் ஸ்கேன் செய்த கையொப்பத்தைப் பயன்படுத்துங்கள்.';

  @override
  String get docReadingDates => 'சான்றிதழில் உள்ள தேதிகளைப் படிக்கிறது…';

  @override
  String get docDatesFound => 'சான்றிதழிலிருந்து படித்த தேதிகள்';

  @override
  String docFoundValidPrinted(String date) {
    return '$date வரை செல்லும் (அதில் அச்சிடப்பட்டுள்ளது)';
  }

  @override
  String get docDatesCheck => 'சான்றிதழுடன் ஒப்பிட்டுச் சரிபாருங்கள்.';

  @override
  String get docDatesOk => 'சரி';

  @override
  String get docDatesChange => 'தேதியை மாற்று';

  @override
  String get docIssueNotRead =>
      'வழங்கிய தேதியைப் படிக்க முடியவில்லை. சான்றிதழில் அச்சிடப்பட்ட தேதியைத் தேர்ந்தெடுக்கவும்.';

  @override
  String docValidTillEstimate(String date) {
    return '$date வரை செல்லும் (மதிப்பீடு)';
  }

  @override
  String get docValidityEstimateNote =>
      'செல்லுபடி அச்சிடப்படவில்லை, எனவே வழங்கிய நிதியாண்டு வரை என மதிப்பிடப்பட்டது. எந்தத் தேதிக்குப் பின் வழங்கியது ஏற்கப்படும் என ஒவ்வொரு தேர்வு அறிவிப்பும் சொல்லும்: அதைப் பாருங்கள்.';

  @override
  String get docReadDates => 'சான்றிதழிலிருந்து தேதிகளைப் படி';

  @override
  String get toolPhotoMaker => 'பாஸ்போர்ட் & ஸ்டாம்ப் புகைப்பட மேக்கர்';

  @override
  String get toolPhotoMakerSub =>
      'செதுக்கு, வெள்ளைப் பின்னணி, திருத்து, கையொப்பம் சேர்';

  @override
  String get makerTabCrop => 'செதுக்கு';

  @override
  String get makerTabAdjust => 'சரிசெய்';

  @override
  String get makerTabBackground => 'பின்னணி';

  @override
  String get makerTabExtras => 'கூடுதல்';

  @override
  String get makerCropHint =>
      'முகத்தைச் சட்டத்துக்குள் வைக்க புகைப்படத்தை இழுத்து பிஞ்ச் செய்யுங்கள்.';

  @override
  String get makerRotate => 'சுழற்று';

  @override
  String get makerFlip => 'கண்ணாடி';

  @override
  String get makerStraighten => 'நேராக்கு';

  @override
  String get makerReset => 'மீட்டமை';

  @override
  String get adjExposure => 'வெளிப்பாடு';

  @override
  String get adjBrilliance => 'ஒளிர்வு';

  @override
  String get adjBrightness => 'பிரகாசம்';

  @override
  String get adjContrast => 'மாறுபாடு';

  @override
  String get adjHighlights => 'ஒளிப் பகுதிகள்';

  @override
  String get adjShadows => 'நிழல்கள்';

  @override
  String get adjSaturation => 'நிறச் செறிவு';

  @override
  String get adjWarmth => 'வெப்பம்';

  @override
  String get bgOriginal => 'அசல்';

  @override
  String get bgWhite => 'வெள்ளை';

  @override
  String get bgOffWhite => 'மங்கிய வெள்ளை';

  @override
  String get bgLightBlue => 'வெளிர் நீலம்';

  @override
  String get bgLightGrey => 'வெளிர் சாம்பல்';

  @override
  String get bgFinding => 'புகைப்படத்தில் உங்களைக் கண்டறிகிறது…';

  @override
  String get bgNeedsDownload =>
      'பின்னணிக் கருவி Google Play services மூலம் ஒருமுறை பதிவிறக்கமாகும். இணையத்தை இணைத்து, ஒரு நிமிடம் காத்திருந்து மீண்டும் முயலுங்கள்.';

  @override
  String get bgNoPerson =>
      'இந்தப் புகைப்படத்தில் ஆள் கண்டறியப்படவில்லை. முகமும் தோள்களும் உள்ள புகைப்படத்தைப் பயன்படுத்துங்கள்.';

  @override
  String get bgHint =>
      'இது உங்கள் தொலைபேசியிலேயே நடக்கிறது. முடியைச் சுற்றிய ஓரங்களைச் சரிபாருங்கள். பெரும்பாலான அறிவிப்புகள் வெள்ளை அல்லது வெளிர் பின்னணியைக் கேட்கின்றன.';

  @override
  String get borderLabel => 'கரை';

  @override
  String get borderNone => 'இல்லை';

  @override
  String get borderBlack => 'கருப்புக் கோடு';

  @override
  String get borderGrey => 'சாம்பல் கோடு';

  @override
  String get makerNameLabel => 'பெயர்';

  @override
  String get makerDateLabel => 'தேதி';

  @override
  String get makerSignature => 'புகைப்படத்தின் கீழ் என் கையொப்பத்தைச் சேர்';

  @override
  String get makerSigVault => 'வால்ட் கையொப்பம்';

  @override
  String get makerSigPick => 'படத்தைத் தேர்ந்தெடு';

  @override
  String get makerSigNone =>
      'வால்ட்டில் இன்னும் கையொப்பம் இல்லை. படத்தைத் தேர்ந்தெடுங்கள், அல்லது மின் கையொப்பத்தில் உருவாக்குங்கள்.';

  @override
  String get makerUseVault => 'வால்ட்டில் என் புகைப்படமாக வை';

  @override
  String get makerPrint => 'A4 இல் அச்சிடு';

  @override
  String get printFromMade => 'ExamKit இல் உருவாக்கியவை';

  @override
  String get printNoneMade =>
      'இன்னும் புகைப்படம் உருவாக்கவில்லை. முதலில் புகைப்பட மேக்கரைப் பயன்படுத்துங்கள்.';

  @override
  String get printReadyMade =>
      'ஏற்கெனவே அளவுக்கு உருவாக்கப்பட்டது: வெட்டாமல் அப்படியே அச்சிடப்படும்.';

  @override
  String get unlockApp => 'ExamKit-ஐத் திற';

  @override
  String get enterPin => 'உங்கள் PIN-ஐ உள்ளிடவும்';

  @override
  String get wrongPin => 'தவறான PIN';

  @override
  String tooManyTries(int seconds) {
    return 'பல முறை முயற்சித்தீர்கள். $seconds வினாடி காத்திருக்கவும்';
  }

  @override
  String get setPin => 'PIN அமை';

  @override
  String get choosePin => '4 இலக்க PIN தேர்வு செய்';

  @override
  String get enterPinAgain => 'PIN-ஐ மீண்டும் உள்ளிடவும்';

  @override
  String get pinsDidNotMatch => 'PIN-கள் பொருந்தவில்லை. மீண்டும் தொடங்கவும்.';

  @override
  String get toolSignPdf => 'PDF-இல் கையொப்பமிடு';

  @override
  String get toolSignPdfSub =>
      'படிவம் அல்லது உறுதிமொழியில் உங்கள் கையொப்பத்தை இடுங்கள்';

  @override
  String get signPdfHint =>
      'PDF-ஐத் திறந்து, தேவையான பக்கங்களில் கையொப்பமிடுங்கள். எல்லாம் உங்கள் ஃபோனிலேயே இருக்கும்.';

  @override
  String get signPdfNoSignature =>
      'இன்னும் கையொப்பம் இல்லை. ஒன்றை வரையுங்கள், அல்லது உங்கள் கையொப்பத்தின் புகைப்படத்தைப் பயன்படுத்துங்கள்.';

  @override
  String get signPdfUsingVault =>
      'பெட்டகத்தில் சேமித்த கையொப்பம் பயன்படுத்தப்படுகிறது';

  @override
  String get signPdfUsingPicked =>
      'நீங்கள் தேர்ந்தெடுத்த கையொப்பம் பயன்படுத்தப்படுகிறது';

  @override
  String get signPdfDraw => 'கையொப்பம் வரை';

  @override
  String get signPdfPickImage => 'புகைப்படம் பயன்படுத்து';

  @override
  String signPdfPageOf(int n, int total) {
    return 'பக்கம் $n / $total';
  }

  @override
  String get signPdfPlaceHere => 'இந்தப் பக்கத்தில் கையொப்பமிடு';

  @override
  String get signPdfRemove => 'இந்தப் பக்கத்திலிருந்து நீக்கு';

  @override
  String get signPdfDragHint =>
      'கையொப்பத்தை இழுத்து சரியான இடத்தில் வையுங்கள். அளவை மாற்ற ஸ்லைடரைப் பயன்படுத்துங்கள்.';

  @override
  String get signPdfSize => 'அளவு';

  @override
  String signPdfSignedPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பக்கங்களில் கையொப்பம்',
      one: '1 பக்கத்தில் கையொப்பம்',
      zero: 'இன்னும் எந்தப் பக்கத்திலும் கையொப்பம் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get signPdfSave => 'கையொப்பமிட்ட PDF-ஐச் சேமி';

  @override
  String get signPdfNothingPlaced =>
      'முதலில் குறைந்தது ஒரு பக்கத்திலாவது கையொப்பமிடுங்கள்.';

  @override
  String get signedPdf => 'கையொப்பமிட்ட PDF';

  @override
  String get signPdfNote =>
      'கையொப்பமிட்ட பக்கங்கள் படங்களாகச் சேமிக்கப்படும்; மற்ற பக்கங்கள் அப்படியே இருக்கும்.';

  @override
  String get toolMaskAadhaar => 'மறைக்கப்பட்ட ஆதார்';

  @override
  String get toolMaskAadhaarSub => 'பகிரும் முன் முதல் 8 இலக்கங்களை மறையுங்கள்';

  @override
  String get maskHint =>
      'ஆதார் புகைப்படம் அல்லது இ-ஆதார் PDF-ஐத் தேர்ந்தெடுங்கள். முதல் 8 இலக்கங்கள் உங்கள் ஃபோனிலேயே மறைக்கப்படும்; எதுவும் பதிவேற்றப்படாது.';

  @override
  String get maskPickPhoto => 'ஆதார் புகைப்படம்';

  @override
  String get maskPickPdf => 'இ-ஆதார் PDF';

  @override
  String get maskFromVault => 'பெட்டகத்திலிருந்து';

  @override
  String get maskFinding => 'ஆதார் எண்ணைக் கண்டறிகிறது…';

  @override
  String get maskFoundNone =>
      'ஆதார் எண் கிடைக்கவில்லை. படத்தின் மீது இழுத்து நீங்களே மறையுங்கள்.';

  @override
  String maskFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count இடங்கள் மறைக்கப்பட்டன.',
      one: '1 இடம் மறைக்கப்பட்டது.',
    );
    return '$_temp0 எண் எல்லா இடத்திலும் மறைந்துள்ளதா எனச் சரிபாருங்கள்.';
  }

  @override
  String get maskEditHint =>
      'கருப்புப் பெட்டி சேர்க்க படத்தின் மீது இழுங்கள். நீக்க பெட்டியைத் தட்டுங்கள்.';

  @override
  String get maskQrNote =>
      'QR குறியீடு மறைக்கப்படவில்லை. பழைய ஆதார் அட்டைகளில் அதில் முழு எண் இருக்கும், சந்தேகம் இருந்தால் அதையும் மறையுங்கள்.';

  @override
  String get maskMake => 'மறைக்கப்பட்ட நகலை உருவாக்கு';

  @override
  String get sharedFileUnreadable =>
      'இந்தக் கோப்பைத் திறக்க முடியவில்லை. முதலில் ஃபோனில் சேமித்து, மீண்டும் முயலுங்கள்.';

  @override
  String get fileDownloading =>
      'கோப்பைப் பெறுகிறது… Google Drive கோப்புகள் முதலில் பதிவிறக்கமாகும்.';

  @override
  String get docChooseFile => 'கோப்பைத் தேர்வு செய் (PDF அல்லது புகைப்படம்)';

  @override
  String get imageChooseFile => 'கோப்பைத் தேர்வு செய் (Drive அல்லது தொலைபேசி)';

  @override
  String jobAdvtNo(String no) {
    return 'விளம்பர எண் $no';
  }

  @override
  String get jobPay => 'ஊதியம்';

  @override
  String get jobTypePermanent => 'நிரந்தரம்';

  @override
  String get jobTypeContract => 'ஒப்பந்தம்';

  @override
  String get jobTypeApprentice => 'தொழிற்பயிற்சி';

  @override
  String noticeUpdatedOn(String date) {
    return '$date அன்று மாற்றப்பட்டது';
  }

  @override
  String get noticeUpdatedBy =>
      'பிந்தைய அறிவிப்பால் மாற்றப்பட்டது. காட்டப்படும் தேதிகளில் மாற்றம் சேர்க்கப்பட்டுள்ளது.';

  @override
  String noticeUpdates(String title) {
    return 'முந்தைய அறிவிப்பில் மாற்றம்: $title';
  }

  @override
  String get notAPdf => 'இந்தக் கோப்பு PDF அல்ல.';

  @override
  String get onPhone => 'போனில்';

  @override
  String get statComplete => 'முழுமை';

  @override
  String get statInProgress => 'நடைபெறுகிறது';

  @override
  String statFields(int filled, int total) {
    return '$filled/$total புலங்கள்';
  }

  @override
  String get statReady => 'தயார்';

  @override
  String statLeft(int n) {
    return '$n மீதம்';
  }

  @override
  String get statAdded => 'சேர்க்கப்பட்டவை';

  @override
  String get officialSourcesOnly => 'அதிகாரப்பூர்வ மூலங்கள் மட்டும்';

  @override
  String homeMatchedTo(String goals) {
    return '$goals க்கானவை';
  }

  @override
  String get examsHeaderSub =>
      'அதிகாரப்பூர்வ தேர்வு தேதிகள், புகைப்படம் மற்றும் கையொப்ப அளவுகள்.';

  @override
  String get toolsHeaderSub =>
      'புகைப்படம், கையொப்பம், PDF: எந்தப் படிவத்துக்கும் தயார்.';

  @override
  String get searchTools => 'கருவிகளைத் தேடு';

  @override
  String get toolsAll => 'அனைத்து கருவிகள்';

  @override
  String get noToolFound => 'உங்கள் தேடலுக்கு எந்தக் கருவியும் இல்லை.';

  @override
  String get mostUsed => 'அதிகம் பயன்படுவது';

  @override
  String vaultReadyOf(int ready, int total) {
    return '$total-இல் $ready தயார்';
  }

  @override
  String get profileTapToEdit => 'திருத்த தட்டவும்';

  @override
  String get profileComplete => 'சுயவிவரம் நிறைவு';

  @override
  String fieldsOf(int filled, int total) {
    return '$total-இல் $filled';
  }

  @override
  String get languageSheetSub => '6 மொழிகளில், இணையம் இல்லாமல்';

  @override
  String get languageNote =>
      'மெனுக்களும் வழிகாட்டிகளும் உடனே மாறும். உங்கள் சேமித்த சுயவிவரம் அரசுப் படிவங்களுக்குத் தேவைப்படுவது போல் ஆங்கிலத்திலேயே இருக்கும்.';

  @override
  String get onPhoneTitle => 'உங்கள் போனில் குறியாக்கப்பட்டு இருக்கும்';

  @override
  String get onPhoneBody =>
      'உங்கள் சுயவிவரமும் ஆவணங்களும் இந்த போனிலேயே குறியாக்கப்பட்டு இருக்கும். காப்புப்பிரதியை இயக்காவிட்டால் எதுவும் பதிவேற்றப்படாது.';

  @override
  String get featBackupTitle => 'குறியாக்கப்பட்ட கிளவுட் காப்புப்பிரதி';

  @override
  String get featBackupSub =>
      'விருப்பம். புதிய போனில் எல்லாவற்றையும் திரும்பப் பெறுங்கள்.';

  @override
  String get featToolsTitle => 'புகைப்படம், கையொப்பம், PDF கருவிகள்';

  @override
  String get featToolsSub =>
      'சரியான KB வரம்புக்கு அளவை மாற்றிச் சுருக்குங்கள், இணையம் இல்லாமல்.';

  @override
  String get featRemindersTitle => 'கடைசி தேதி நினைவூட்டல்கள்';

  @override
  String get featRemindersSub =>
      'நீங்கள் விண்ணப்பிக்கும் தேர்வுகளின் கடைசி தேதிகள்.';

  @override
  String get showPassphrase => 'கடவுச்சொற்றொடரைக் காட்டு அல்லது மறை';

  @override
  String filesSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count சேமித்த கோப்புகள்',
      one: '1 சேமித்த கோப்பு',
    );
    return '$_temp0 · $size';
  }

  @override
  String get searchFiles => 'சேமித்த கோப்புகளைத் தேடு';

  @override
  String get filterPhotos => 'புகைப்படங்கள்';

  @override
  String get filterPdfs => 'PDFகள்';

  @override
  String get fileDeleteNote => 'உங்கள் வால்ட்டில் உள்ள அசல் மாறாது.';

  @override
  String get preview => 'முன்னோட்டம்';

  @override
  String get sheetPreview => 'தாள் முன்னோட்டம்';

  @override
  String get convertPickHint =>
      'போனிலிருந்து எந்தப் படத்தையும் தேர்ந்தெடுத்து, இணையம் இல்லாமல் மாற்றுங்கள்.';

  @override
  String get viewPdf => 'PDF-ஐப் பார்';

  @override
  String get viewPhoto => 'புகைப்படத்தைப் பார்';

  @override
  String get fileUseActions => 'இந்தக் கோப்பைத் திருத்து அல்லது பயன்படுத்து';

  @override
  String get fillUndoKeptDropdowns =>
      'செயல்தவிர்க்கப்பட்டது. கீழ்தோன்றும் பட்டியல் தேர்வுகள் மாறவில்லை: தேவைப்பட்டால் நீங்களே மாற்றுங்கள்.';

  @override
  String get examsFilterState => 'மாநிலம்';

  @override
  String get examsFilterCategory => 'வகை';

  @override
  String get examsAllCategories => 'எல்லா வகைகளும்';

  @override
  String get examsFilterMyGoals => 'என் இலக்குகள்';

  @override
  String get examsFilterAgeFits => 'என் வயதுக்கு ஏற்றவை';

  @override
  String get examsFilterSizes => 'புகைப்பட & கையொப்ப அளவுகள்';

  @override
  String get examsStateHint =>
      'அந்த மாநிலத் தேர்வுகளும் அகில இந்தியத் தேர்வுகளும் தெரியும்.';

  @override
  String examsShowing(int shown, int total) {
    return '$total இல் $shown தேர்வுகள்';
  }

  @override
  String get examsClearFilters => 'வடிகட்டிகளை நீக்கு';

  @override
  String get examsHowTo => 'எப்படித் தேடுவது';

  @override
  String get examsTipTitle => '3 படிகளில் உங்கள் தேர்வைக் கண்டறியுங்கள்';

  @override
  String get examsTipStep1 =>
      'தேடல் பெட்டியில் தேர்வு அல்லது அமைப்பின் பெயரை உள்ளிடுங்கள், எ.கா. SSC CGL, BPSC அல்லது teacher.';

  @override
  String get examsTipStep2 =>
      'உங்கள் மாநிலத்தையும் வகையையும் தேர்ந்தெடுங்கள், அல்லது நீங்கள் தயாராகும் தேர்வுகளை மட்டும் காண என் இலக்குகள் என்பதைத் தட்டுங்கள்.';

  @override
  String get examsTipStep3 =>
      'உங்கள் வயது குறைவாகவோ அதிகமாகவோ உள்ள தேர்வுகளை மறைக்க என் வயதுக்கு ஏற்றவை என்பதைத் தட்டுங்கள். இது உங்கள் சுயவிவரத்தில் உள்ள பிறந்த தேதியைப் பயன்படுத்துகிறது.';

  @override
  String get examsTipOpen =>
      'பிறகு ஒரு தேர்வைத் திறந்து அதன் தேதிகள், வயது வரம்பு, புகைப்பட மற்றும் கையொப்ப அளவுகளைப் பாருங்கள்.';

  @override
  String get examsNoMatch =>
      'உங்கள் தேடலுக்கும் வடிகட்டிகளுக்கும் பொருந்தும் தேர்வு இல்லை. சிறிய சொல்லை முயலுங்கள், அல்லது வடிகட்டிகளை நீக்குங்கள்.';

  @override
  String get examsNeedDob =>
      'என் வயதுக்கு ஏற்றவை பயன்படுத்த சுயவிவரத்தில் உங்கள் பிறந்த தேதியைச் சேர்க்கவும்.';

  @override
  String get examsNeedGoals =>
      'என் இலக்குகள் பயன்படுத்த நீங்கள் எதற்குத் தயாராகிறீர்கள் என்பதைத் தேர்ந்தெடுங்கள்.';

  @override
  String get examsAgeFits => 'வயது பொருந்தும்';

  @override
  String get examsAgeOver => 'வயது அதிகம்';

  @override
  String get examsAgeUnder => 'வயது குறைவு';

  @override
  String get appNextPlanned => 'படிவம் இன்னும் சமர்ப்பிக்கப்படவில்லை';

  @override
  String get appNextPlannedBody =>
      'விட்ட இடத்திலிருந்து தொடருங்கள். பதிவு எண்ணுடன் உள்நுழையுங்கள்: பெரும்பாலான இணையதளங்கள் பாதி நிரப்பிய படிவத்தை வைத்திருக்கும்.';

  @override
  String get appNextPlannedNoLink =>
      'இந்தப் படிவத்தின் இணைப்பு ExamKit-இடம் இல்லை. அறிவிப்பிலிருந்து அதிகாரப்பூர்வ இணையதளத்தைத் திறந்து உள்நுழைந்து தொடருங்கள்.';

  @override
  String appClosedOn(String date) {
    return 'விண்ணப்பங்கள் $date அன்று முடிந்தன';
  }

  @override
  String get appContinue => 'விண்ணப்பத்தைத் தொடருங்கள்';

  @override
  String get appMarkSubmitted => 'சமர்ப்பித்துவிட்டேன்';

  @override
  String get appNextApplied => 'படிவம் சமர்ப்பிக்கப்பட்டது';

  @override
  String get appNextAppliedBody =>
      'விண்ணப்ப எண்ணையும் உறுதிப்படுத்தல் பக்கத்தையும் இங்கே வைத்திருங்கள், தேர்வு நாளில் எளிதாகக் கிடைக்கும்.';

  @override
  String get appAddConfirmation => 'உறுதிப்படுத்தல் பக்கத்தைச் சேர்';

  @override
  String get appOpenWebsite => 'இணையதளத்தைத் திற';

  @override
  String get appNextAdmitCard => 'அனுமதி அட்டை வெளியானது';

  @override
  String get appNextAdmitCardBody =>
      'அனுமதி அட்டையை இங்கே வைத்து, தேர்வு மையம் மற்றும் வருகை நேரத்தைச் சரிபாருங்கள்.';

  @override
  String get appAddAdmitCard => 'அனுமதி அட்டையைச் சேர்';

  @override
  String get appNextAppeared => 'தேர்வு எழுதப்பட்டது';

  @override
  String get appNextAppearedBody =>
      'அடுத்து விடைக்குறிப்பும் முடிவும் வரும். அந்தத் தேதிகளில் நினைவூட்டப்படும்.';

  @override
  String get appNextResult => 'முடிவு வெளியானது';

  @override
  String get appNextResultBody =>
      'உங்கள் பதிவுக்காக முடிவைக் கீழே குறித்துக்கொள்ளுங்கள்.';

  @override
  String get appAddDate => 'தேதியைச் சேர்';

  @override
  String get appNoDates =>
      'இன்னும் தேதிகள் இல்லை. அறிவிப்பிலிருந்து சேர்த்தால், ஒவ்வொன்றுக்கும் முன் நினைவூட்டப்படும்.';

  @override
  String get profileActivity => 'உங்கள் செயல்பாடு';

  @override
  String get profileAppsNone =>
      'நீங்கள் விண்ணப்பிக்கும் தேர்வுகளைக் கண்காணியுங்கள்';

  @override
  String get profileFilesSub =>
      'நீங்கள் உருவாக்கிய புகைப்படங்கள், கையொப்பங்கள், PDF-கள்';

  @override
  String get profileVaultSub => 'உங்கள் அசல் ஆவணங்கள், இந்த ஃபோனிலேயே';

  @override
  String get profileNoticesSub =>
      'நீங்கள் பின்தொடரும் தேர்வுகளின் அதிகாரப்பூர்வ அறிவிப்புகள்';

  @override
  String appDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'விண்ணப்பிக்க $days நாட்கள் உள்ளன',
      one: 'விண்ணப்பிக்க 1 நாள் உள்ளது',
      zero: 'விண்ணப்பிக்க கடைசி நாள்: இன்று',
    );
    return '$_temp0';
  }

  @override
  String profileAppsSub(int active, int done) {
    return '$active நடப்பில் · $done முடிந்தவை';
  }

  @override
  String get fTehsil => 'வட்டம் / தாலுகா / மண்டல்';

  @override
  String get fPostOffice => 'அஞ்சல் அலுவலகம்';

  @override
  String get fPoliceStation => 'காவல் நிலையம்';

  @override
  String get fAreaType => 'கிராமப்புறம் அல்லது நகர்ப்புறம்';

  @override
  String get fSchool => 'பள்ளியின் பெயர்';

  @override
  String get fCollege => 'கல்லூரி / நிறுவனம்';

  @override
  String get fSubject => 'பாடம் / சிறப்புப் பிரிவு';

  @override
  String get fPassingMonth => 'தேர்ச்சி மாதம்';

  @override
  String get fPassingYearDegree =>
      'தேர்ச்சி ஆண்டு (படித்துக்கொண்டிருந்தால் எதிர்பார்க்கும்)';

  @override
  String get optRural => 'கிராமப்புறம்';

  @override
  String get optUrban => 'நகர்ப்புறம்';

  @override
  String get docSignatureHindi => 'இந்தியில் கையொப்பம்';

  @override
  String get docSignatureHindiHint =>
      'சில மாநிலப் படிவங்கள் மட்டுமே கேட்கும். வெள்ளைத் தாளில் கருப்பு பேனாவால் இந்தியில் கையொப்பமிடுங்கள்';
}
