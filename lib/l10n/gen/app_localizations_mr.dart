// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get navHome => 'होम';

  @override
  String get navExams => 'परीक्षा';

  @override
  String get navTools => 'साधने';

  @override
  String get navVault => 'वॉल्ट';

  @override
  String get navProfile => 'प्रोफाइल';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get save => 'सेव्ह करा';

  @override
  String get share => 'शेअर करा';

  @override
  String get saved => 'सेव्ह झाले';

  @override
  String get delete => 'हटवा';

  @override
  String get add => 'जोडा';

  @override
  String get replace => 'बदला';

  @override
  String get continueLabel => 'पुढे जा';

  @override
  String get ok => 'ठीक आहे';

  @override
  String get retake => 'पुन्हा घ्या';

  @override
  String get settings => 'सेटिंग्ज';

  @override
  String get takePhoto => 'फोटो काढा';

  @override
  String get chooseFromGallery => 'गॅलरीतून निवडा';

  @override
  String get camera => 'कॅमेरा';

  @override
  String get gallery => 'गॅलरी';

  @override
  String get doesNotMeetSpec => 'दिलेल्या नियमांनुसार नाही';

  @override
  String get checkFormat => 'फॉरमॅट';

  @override
  String get checkDimensions => 'आकार (पिक्सेल)';

  @override
  String get checkFileSize => 'फाइल साइज';

  @override
  String checkNeeds(String value, String required) {
    return '$value (हवे $required)';
  }

  @override
  String get notJpg => 'JPG नाही';

  @override
  String get notAnImage => 'ही फाइल योग्य इमेज नाही.';

  @override
  String specUnreachable(int maxKb) {
    return 'सर्वात कमी क्वालिटीवरही इमेज $maxKb KB पेक्षा मोठी आहे.';
  }

  @override
  String get paddedNote =>
      'इमेज किमान साइजपेक्षा लहान होती, म्हणून चित्र न बदलता फाइल साइज किमान मर्यादेपर्यंत वाढवला.';

  @override
  String get chooseAPdf => 'PDF निवडा';

  @override
  String get chooseAnotherPdf => 'दुसरी PDF निवडा';

  @override
  String get couldNotOpenPdf => 'ही PDF उघडता आली नाही.';

  @override
  String pageN(int n) {
    return 'पान $n';
  }

  @override
  String pageProgress(int done, int total) {
    return 'पान $done / $total';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पाने',
      one: '1 पान',
    );
    return '$_temp0';
  }

  @override
  String get dragToReorder => 'क्रम बदलण्यासाठी ओढा';

  @override
  String get language => 'भाषा';

  @override
  String get phoneLanguage => 'फोनची भाषा';

  @override
  String get homeDataBanner =>
      'तुमचा डेटा फक्त या फोनमध्ये आहे. ॲप काढल्यास किंवा फोन हरवल्यास तो जाईल. सुरक्षित ठेवण्यासाठी बॅकअप फाइल सेव्ह करा.';

  @override
  String get backUp => 'बॅकअप घ्या';

  @override
  String get homePrepareTitle => 'परीक्षा फॉर्म तयार करा';

  @override
  String get homePrepareSubtitle =>
      'फोटो, सही आणि इतर फाइल्स अचूक साइजमध्ये, आणि तुमची माहिती कॉपी करण्यासाठी तयार';

  @override
  String get homeComplete => 'पूर्ण';

  @override
  String get homeUploadsReady => 'फोटो, सही, अंगठा, घोषणा';

  @override
  String get quickTools => 'झटपट साधने';

  @override
  String get couldNotLoadExams => 'परीक्षा लोड झाल्या नाहीत.';

  @override
  String get searchExams =>
      'परीक्षा, संस्था किंवा राज्य शोधा (उदा. SSC CGL, बिहार)';

  @override
  String get noExamFound =>
      'परीक्षा सापडली नाही. इतर साइजसाठी साधने → फोटो रिसाइझ करा वापरा.';

  @override
  String uploadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अपलोड',
      one: '1 अपलोड',
    );
    return '$_temp0';
  }

  @override
  String get notVerified => 'अधिकृत अधिसूचनेशी अजून तपासलेले नाही';

  @override
  String get examNotFound => 'परीक्षा सापडली नाही';

  @override
  String get checkNotification => 'अधिकृत अधिसूचना नक्की पाहा';

  @override
  String get filesToUpload => 'अपलोड करायच्या फाइल्स';

  @override
  String addDocInVault(String doc) {
    return 'वॉल्टमध्ये तुमचा $doc जोडा';
  }

  @override
  String get generateKit => 'परीक्षा किट तयार करा';

  @override
  String get openOfficialSite => 'अधिकृत वेबसाइट उघडा';

  @override
  String get formFieldsTitle => 'फॉर्मची माहिती: कॉपी करण्यासाठी टॅप करा';

  @override
  String get formFieldsHelp =>
      'माहिती तुमच्या प्रोफाइलमधून घेतली आहे आणि या फॉर्मनुसार तयार आहे. फॉर्मला हवी तशी ती इंग्रजीत राहते.';

  @override
  String get notFilled => 'भरलेले नाही. प्रोफाइलमध्ये जोडा';

  @override
  String copiedField(String field) {
    return 'कॉपी झाले: $field';
  }

  @override
  String examKitTitle(String exam) {
    return '$exam किट';
  }

  @override
  String get examKit => 'परीक्षा किट';

  @override
  String get photoMayBeRejected => 'तुमचा फोटो नाकारला जाऊ शकतो';

  @override
  String get generating => 'तयार होत आहे…';

  @override
  String shareAllFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सर्व $count फाइल्स शेअर करा',
      one: '1 फाइल शेअर करा',
    );
    return '$_temp0';
  }

  @override
  String get generateAgain => 'पुन्हा तयार करा';

  @override
  String addDocFirst(String doc) {
    return 'आधी वॉल्टमध्ये तुमचा $doc जोडा';
  }

  @override
  String get openVault => 'वॉल्ट उघडा';

  @override
  String uploadFilesShareText(String exam) {
    return '$exam अपलोड फाइल्स';
  }

  @override
  String get vaultIntro =>
      'प्रत्येक मूळ कागदपत्र एकदाच जोडा. प्रत्येक परीक्षेची फाइल यांच्यापासून तयार होते, आणि ते कधीही बदलत नाहीत.';

  @override
  String docSaved(String doc) {
    return '$doc सेव्ह झाले';
  }

  @override
  String get photoLooksGood => 'फोटो योग्य आहे';

  @override
  String get checkYourPhoto => 'तुमचा फोटो तपासा';

  @override
  String get photoAllGood =>
      'चेहरा सापडला, सरळ आहे, डोळे उघडे आहेत, प्रकाश आणि पार्श्वभूमी योग्य आहे.';

  @override
  String get keepAnyway => 'तरीही ठेवा';

  @override
  String addedOn(String date) {
    return '$date रोजी जोडले';
  }

  @override
  String deleteDocTitle(String doc) {
    return '$doc हटवायचे?';
  }

  @override
  String get deleteDocBody => 'हे या फोनमधून काढले जाईल.';

  @override
  String get docPhoto => 'फोटो';

  @override
  String get docPhotoHint =>
      'अलीकडचा रंगीत फोटो, साधी फिकट पार्श्वभूमी, चेहरा स्पष्ट दिसावा';

  @override
  String get docSignature => 'सही';

  @override
  String get docSignatureHint =>
      'साध्या पांढऱ्या कागदावर काळ्या पेनने सही करा, चांगल्या प्रकाशात फोटो काढा';

  @override
  String get docLeftThumb => 'डाव्या अंगठ्याचा ठसा';

  @override
  String get docLeftThumbHint =>
      'पांढऱ्या कागदावर निळ्या किंवा काळ्या शाईने अंगठ्याचा ठसा';

  @override
  String get docDeclaration => 'हस्तलिखित घोषणापत्र';

  @override
  String get docDeclarationHint =>
      'घोषणेचा मजकूर पांढऱ्या कागदावर इंग्रजीत हाताने लिहा';

  @override
  String get ppNoFace =>
      'चेहरा सापडला नाही. चांगल्या प्रकाशात कॅमेऱ्याकडे पाहा.';

  @override
  String get ppManyFaces =>
      'एकापेक्षा जास्त चेहरे आहेत. फोटोत फक्त तुम्हीच असावे.';

  @override
  String get ppTooSmall =>
      'चेहरा खूप लहान आहे. जवळ या म्हणजे फोटोत चेहरा मोठा दिसेल.';

  @override
  String get ppTurned => 'कॅमेऱ्याकडे सरळ पाहा.';

  @override
  String get ppTilted => 'डोके सरळ ठेवा, कललेले नको.';

  @override
  String get ppEyesClosed => 'डोळे बंद दिसत आहेत. दोन्ही डोळे उघडे ठेवा.';

  @override
  String get ppTooDark =>
      'चेहरा खूप अंधारात आहे. खिडकी किंवा प्रखर प्रकाशाकडे तोंड करा.';

  @override
  String get ppTooBright => 'चेहऱ्यावर खूप प्रकाश आहे. थेट फ्लॅश वापरू नका.';

  @override
  String get ppBackground =>
      'पार्श्वभूमी साधी आणि फिकट असावी (पांढरी किंवा फिकट रंगाची भिंत).';

  @override
  String get myProfile => 'माझी प्रोफाइल';

  @override
  String percentComplete(int pct) {
    return '$pct% पूर्ण';
  }

  @override
  String get profileIntro =>
      'हे एकदाच भरा. परीक्षा फॉर्म इथूनच कॉपी होतात. फॉर्मप्रमाणे माहिती इंग्रजीत लिहा.';

  @override
  String filledOf(int filled, int total) {
    return '$total पैकी $filled भरले';
  }

  @override
  String sectionSaved(String section) {
    return '$section सेव्ह झाले';
  }

  @override
  String get tapToChoose => 'निवडण्यासाठी टॅप करा';

  @override
  String get secPersonal => 'वैयक्तिक';

  @override
  String get secFamily => 'कुटुंब';

  @override
  String get secContact => 'संपर्क';

  @override
  String get secAddress => 'पत्ता';

  @override
  String get secCategory => 'प्रवर्ग आणि आरक्षण';

  @override
  String get secIdentity => 'ओळख';

  @override
  String get secClass10 => 'इयत्ता 10वी';

  @override
  String get secClass12 => 'इयत्ता 12वी';

  @override
  String get secGraduation => 'पदवी';

  @override
  String get secPhysical => 'शारीरिक';

  @override
  String get fFullName => 'पूर्ण नाव (10वीच्या प्रमाणपत्राप्रमाणे)';

  @override
  String get fFirstName => 'पहिले नाव';

  @override
  String get fMiddleName => 'मधले नाव';

  @override
  String get fLastName => 'आडनाव';

  @override
  String get fNameHindi => 'हिंदीत नाव (देवनागरी)';

  @override
  String get fDob => 'जन्मतारीख';

  @override
  String get fGender => 'लिंग';

  @override
  String get fMaritalStatus => 'वैवाहिक स्थिती';

  @override
  String get fNationality => 'राष्ट्रीयत्व';

  @override
  String get fFatherName => 'वडिलांचे नाव';

  @override
  String get fMotherName => 'आईचे नाव';

  @override
  String get fGuardianName => 'पालकाचे नाव (असल्यास)';

  @override
  String get fMobile => 'मोबाईल नंबर';

  @override
  String get fAltMobile => 'दुसरा मोबाईल नंबर';

  @override
  String get fEmail => 'ईमेल';

  @override
  String get fAddrLine1 => 'घर / रस्ता';

  @override
  String get fAddrLine2 => 'परिसर / गाव';

  @override
  String get fCity => 'शहर / गाव';

  @override
  String get fDistrict => 'जिल्हा';

  @override
  String get fState => 'राज्य';

  @override
  String get fPin => 'पिन कोड';

  @override
  String get fCategory => 'प्रवर्ग';

  @override
  String get fPwd => 'दिव्यांग (PwD)';

  @override
  String get fPwdType => 'दिव्यांगत्वाचा प्रकार आणि टक्केवारी';

  @override
  String get fExServiceman => 'माजी सैनिक';

  @override
  String get fDomicileState => 'अधिवास राज्य';

  @override
  String get fAadhaarLast4 => 'आधार (फक्त शेवटचे 4 अंक)';

  @override
  String get fAadhaarHint => 'फक्त शेवटचे 4 अंक सेव्ह होतात';

  @override
  String get fBoard => 'बोर्ड';

  @override
  String get fRollNo => 'बैठक क्रमांक';

  @override
  String get fPassingYear => 'उत्तीर्ण वर्ष';

  @override
  String get fPercent => 'टक्केवारी / CGPA';

  @override
  String get fStream => 'शाखा / विषय';

  @override
  String get fDegree => 'पदवी';

  @override
  String get fUniversity => 'विद्यापीठ';

  @override
  String get fHeight => 'उंची (सेमी)';

  @override
  String get fIdMark1 => 'ओळख खूण 1';

  @override
  String get fIdMark2 => 'ओळख खूण 2';

  @override
  String get optMale => 'पुरुष';

  @override
  String get optFemale => 'स्त्री';

  @override
  String get optTransgender => 'तृतीयपंथी';

  @override
  String get optUnmarried => 'अविवाहित';

  @override
  String get optMarried => 'विवाहित';

  @override
  String get optDivorced => 'घटस्फोटित';

  @override
  String get optWidowed => 'विधवा / विधुर';

  @override
  String get optYes => 'होय';

  @override
  String get optNo => 'नाही';

  @override
  String get optGeneral => 'खुला (UR)';

  @override
  String get toolResize => 'फोटोचा साइज बदला';

  @override
  String get toolResizeSub => 'px किंवा cm मध्ये कोणताही साइज, KB मर्यादेत';

  @override
  String get toolImagesToPdf => 'फोटोपासून PDF';

  @override
  String get toolImagesToPdfSub => 'पाने स्कॅन करा किंवा फोटो निवडा';

  @override
  String get toolIdCopy => 'ओळखपत्राची प्रत';

  @override
  String get toolIdCopySub => 'पुढची आणि मागची बाजू एका A4 वर';

  @override
  String get toolMerge => 'PDF जोडा';

  @override
  String get toolMergeSub => 'फाइल्स कोणत्याही क्रमाने जोडा';

  @override
  String get toolOrganise => 'PDF ची पाने संपादित करा';

  @override
  String get toolOrganiseSub => 'काढा, क्रम बदला, फिरवा';

  @override
  String get toolCompress => 'PDF लहान करा';

  @override
  String get toolCompressSub => '200 KB सारख्या साइजपर्यंत लहान करा';

  @override
  String get toolPdfToImages => 'PDF पासून इमेज';

  @override
  String get toolPdfToImagesSub => 'प्रत्येक पान JPG मध्ये सेव्ह करा';

  @override
  String get pickPhotoToResize => 'साइज बदलण्यासाठी फोटो निवडा';

  @override
  String get pickPhoto => 'फोटो निवडा';

  @override
  String get changePhoto => 'फोटो बदला';

  @override
  String get pixels => 'पिक्सेल';

  @override
  String get centimetres => 'सेंटीमीटर';

  @override
  String get widthCm => 'रुंदी (cm)';

  @override
  String get widthPx => 'रुंदी (px)';

  @override
  String get heightCm => 'उंची (cm)';

  @override
  String get heightPx => 'उंची (px)';

  @override
  String get keepProportions => 'प्रमाण कायम ठेवण्यासाठी एक रिकामे ठेवा.';

  @override
  String get minKb => 'किमान KB';

  @override
  String get maxKb => 'कमाल KB';

  @override
  String get thisIsA => 'हा आहे';

  @override
  String get kindAnyPhoto => 'कोणताही फोटो (सफाईशिवाय)';

  @override
  String get kindPassport => 'पासपोर्ट फोटो';

  @override
  String get kindSignature => 'सही / अंगठा (कागद पांढरा करा)';

  @override
  String get resizeButton => 'साइज बदला';

  @override
  String get resizedPhoto => 'नव्या साइजचा फोटो';

  @override
  String originalInfo(int w, int h) {
    return 'मूळ: $w×$h px';
  }

  @override
  String get errMaxKb => 'किमानपेक्षा मोठा कमाल KB टाका';

  @override
  String get errCmNeeded => 'रुंदी आणि उंची cm मध्ये टाका';

  @override
  String get scanDocuments => 'कागदपत्रे स्कॅन करा';

  @override
  String get scannerUnavailable => 'या फोनवर डॉक्युमेंट स्कॅनर उपलब्ध नाही.';

  @override
  String get addPagesHint => 'कॅमेऱ्याने किंवा गॅलरीतून पाने जोडा';

  @override
  String get fileName => 'फाइलचे नाव';

  @override
  String get pageSize => 'पानाचा आकार';

  @override
  String get pageSizeFit => 'इमेजइतका';

  @override
  String get createPdf => 'PDF तयार करा';

  @override
  String get pdfReady => 'PDF तयार आहे';

  @override
  String get idCopyIntro =>
      'कार्ड गडद पृष्ठभागावर ठेवून फोटो काढा, कार्डने फ्रेमचा बहुतेक भाग भरावा. PDF मध्ये दोन्ही बाजू खऱ्या आकारात एका A4 वर छापल्या जातील.';

  @override
  String get tapToAddFront => 'पुढची बाजू जोडण्यासाठी टॅप करा';

  @override
  String get tapToAddBack => 'मागची बाजू जोडण्यासाठी टॅप करा';

  @override
  String get createA4Copy => 'A4 प्रत तयार करा';

  @override
  String get idCopyReady => 'ओळखपत्राची प्रत प्रिंटसाठी तयार';

  @override
  String get addPdfs => 'PDF जोडा';

  @override
  String get mergeHint => 'जोडण्यासाठी दोन किंवा जास्त PDF घ्या';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फाइल्स',
      one: '1 फाइल',
    );
    return '$_temp0';
  }

  @override
  String get mergeButton => 'एका PDF मध्ये जोडा';

  @override
  String get mergedPdf => 'जोडलेली PDF';

  @override
  String get couldNotOpenFile => 'एक फाइल उघडता आली नाही.';

  @override
  String get openAPdf => 'PDF उघडा';

  @override
  String get openAnotherPdf => 'दुसरी PDF उघडा';

  @override
  String get organiseHint =>
      'पाने काढण्यासाठी, क्रम बदलण्यासाठी किंवा फिरवण्यासाठी PDF उघडा';

  @override
  String pagesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पाने ठेवली',
      one: '1 पान ठेवले',
    );
    return '$_temp0';
  }

  @override
  String pagesRemoved(int count) {
    return '$count काढली';
  }

  @override
  String get rotate => 'फिरवा';

  @override
  String get removePage => 'पान काढा';

  @override
  String get saveNewPdf => 'नवी PDF सेव्ह करा';

  @override
  String get editedPdf => 'संपादित PDF';

  @override
  String get compressing => 'लहान केले जात आहे…';

  @override
  String get enterTarget => 'लक्ष्य साइज टाका';

  @override
  String couldNotReachTarget(String target, String size) {
    return '$target पेक्षा कमी करता आले नाही. हा सर्वात लहान शक्य साइज आहे ($size). आणखी लहान करण्यासाठी पाने काढा.';
  }

  @override
  String get alreadySmall =>
      'ही PDF आधीच लहान आहे; आणखी लहान झाली नाही. मूळ फाइल वापरा.';

  @override
  String get compressHint => 'लहान करण्यासाठी PDF निवडा';

  @override
  String get targetSize => 'लक्ष्य साइज';

  @override
  String get level => 'स्तर';

  @override
  String get under => 'यापेक्षा कमी';

  @override
  String get compression => 'कॉम्प्रेशन';

  @override
  String get compressNote =>
      'पाने इमेज म्हणून सेव्ह होतात, त्यामुळे मजकूर निवडता येणार नाही. स्कॅन, प्रमाणपत्रे आणि गुणपत्रकांसाठी योग्य.';

  @override
  String get compressButton => 'लहान करा';

  @override
  String get compressedPdf => 'लहान केलेली PDF';

  @override
  String tryingLevel(String level) {
    return 'प्रयत्न: $level…';
  }

  @override
  String get levelLight => 'हलके';

  @override
  String get levelMedium => 'मध्यम';

  @override
  String get levelStrong => 'जास्त';

  @override
  String get levelSmallest => 'सर्वात लहान';

  @override
  String get pdfToImagesHint => 'पाने JPG इमेजमध्ये सेव्ह करण्यासाठी PDF निवडा';

  @override
  String get qualitySmall => 'लहान';

  @override
  String get qualityNormal => 'सामान्य';

  @override
  String get qualitySharp => 'स्पष्ट';

  @override
  String get convertToJpg => 'JPG मध्ये बदला';

  @override
  String shareAllImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सर्व $count इमेज शेअर करा',
      one: '1 इमेज शेअर करा',
    );
    return '$_temp0';
  }

  @override
  String get onlyPhotosAndPdfs => 'ExamKit मध्ये फक्त फोटो आणि PDF उघडतात';

  @override
  String makePdfOfPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फोटोंची PDF बनवा',
      one: '1 फोटोची PDF बनवा',
    );
    return '$_temp0';
  }

  @override
  String get saveToVault => 'वॉल्टमध्ये सेव्ह करा';

  @override
  String get removeOrReorderPages => 'पाने काढा किंवा क्रम बदला';

  @override
  String get savePagesAsImages => 'पाने इमेज म्हणून सेव्ह करा';

  @override
  String get mergeWithOthers => 'इतर PDF सोबत जोडा';

  @override
  String mergeNPdfs(int count) {
    return '$count PDF जोडा';
  }

  @override
  String get whatToDo => 'तुम्हाला काय करायचे आहे?';

  @override
  String get saveThisPhotoAs => 'हा फोटो या रूपात सेव्ह करा';

  @override
  String savedToVault(String doc) {
    return '$doc वॉल्टमध्ये सेव्ह झाले';
  }

  @override
  String get appLockOn => 'ॲप लॉक सुरू आहे';

  @override
  String get setBackupPassphrase => 'बॅकअप पासफ्रेज सेट करा';

  @override
  String get backupPassphrase => 'बॅकअप पासफ्रेज';

  @override
  String get passphraseWarning =>
      'रिस्टोर करण्यासाठी याची गरज लागेल. विसरल्यास बॅकअप कोणीही उघडू शकणार नाही, आम्हीसुद्धा नाही.';

  @override
  String get passphrase => 'पासफ्रेज';

  @override
  String get repeatPassphrase => 'पासफ्रेज पुन्हा लिहा';

  @override
  String get useAtLeast8 => 'किमान 8 अक्षरे वापरा';

  @override
  String get passphrasesDontMatch => 'दोन्ही पासफ्रेज जुळत नाहीत';

  @override
  String get backupReady => 'बॅकअप फाइल तयार आहे';

  @override
  String get backupKeepNote =>
      'हे या फोनशिवाय दुसरीकडे ठेवा: Google Drive, स्वतःला ईमेल, किंवा पेन ड्राइव्ह. हे तुमच्या पासफ्रेजने सुरक्षित आहे.';

  @override
  String get backupFailed => 'बॅकअप झाला नाही.';

  @override
  String get replaceDataTitle => 'या फोनवरील डेटा बदलायचा?';

  @override
  String replaceDataBody(int count) {
    return 'तुमची प्रोफाइल आणि वॉल्टमधील $count कागदपत्रे या बॅकअपमधील कागदपत्रांनी बदलली जातील.';
  }

  @override
  String get restore => 'रिस्टोर करा';

  @override
  String get restored => 'रिस्टोर झाले';

  @override
  String get deleteAllTitle => 'माझा सर्व डेटा हटवायचा?';

  @override
  String get deleteAllBody =>
      'तुमची प्रोफाइल, वॉल्टमधील कागदपत्रे, तयार फाइल्स आणि ॲप लॉक या फोनमधून काढले जातील. हे परत आणता येणार नाही.';

  @override
  String get deleteEverything => 'सर्व काही हटवा';

  @override
  String get allDataDeleted => 'सर्व डेटा हटवला';

  @override
  String get secSecurity => 'सुरक्षा';

  @override
  String get appLock => 'ॲप लॉक';

  @override
  String get appLockSub =>
      'ॲप उघडताना PIN विचारा. अलीकडील ॲप्समध्ये ॲप लपवा आणि स्क्रीनशॉट थांबवा.';

  @override
  String get unlockFingerprint => 'फिंगरप्रिंटने उघडा';

  @override
  String get dataEncrypted => 'तुमचा डेटा एन्क्रिप्टेड आहे';

  @override
  String get dataEncryptedSub =>
      'प्रोफाइल आणि वॉल्ट या फोनवर एन्क्रिप्ट करून ठेवले जातात, ज्याची चावी फक्त याच फोनमध्ये आहे.';

  @override
  String get secBackup => 'बॅकअप';

  @override
  String get saveBackupFile => 'बॅकअप फाइल सेव्ह करा';

  @override
  String get saveBackupFileSub =>
      'तुम्ही निवडलेल्या पासफ्रेजने सुरक्षित. कोणत्याही फोनवर रिस्टोर करा.';

  @override
  String get restoreBackup => 'बॅकअप फाइलमधून रिस्टोर करा';

  @override
  String get checkExamUpdates => 'परीक्षा अपडेट तपासा';

  @override
  String get checkExamUpdatesSub =>
      'सर्व परीक्षांचे नवीन अपलोड साइज डाउनलोड करा';

  @override
  String get secPrivacy => 'गोपनीयता';

  @override
  String get deleteAllData => 'माझा सर्व डेटा हटवा';

  @override
  String get wrongPassphrase => 'पासफ्रेज चुकीचा आहे, किंवा फाइल बदलली आहे.';

  @override
  String get notABackup => 'ही ExamKit ची बॅकअप फाइल नाही.';

  @override
  String get updNotConfigured => 'या आवृत्तीत परीक्षा अपडेट सुरू नाहीत.';

  @override
  String get updUnreachable => 'अपडेट सर्व्हरशी जोडता आले नाही.';

  @override
  String updUpToDate(int count) {
    return 'परीक्षा साइज अद्ययावत आहेत ($count परीक्षा).';
  }

  @override
  String updUpdated(int count) {
    return 'अपडेट झाले: $count परीक्षा.';
  }

  @override
  String get updFailed => 'अपडेट झाले नाही. सध्याचे परीक्षा साइज कायम राहतील.';

  @override
  String get account => 'खाते';

  @override
  String get accountsOff =>
      'ॲपच्या या आवृत्तीत साइन-इन सुरू नाही. बाकी सर्व खात्याशिवाय चालते.';

  @override
  String get signInTitle => 'Google ने साइन इन करा';

  @override
  String get signInWhy =>
      'ऐच्छिक. साइन इन केल्यावर तुम्ही प्रोफाइल आणि वॉल्टचा क्लाउडवर बॅकअप घेऊ शकता आणि नव्या फोनवर परत आणू शकता. बाकी सर्व खात्याशिवाय चालते.';

  @override
  String get loginTooMany =>
      'खूप प्रयत्न झाले. थोड्या वेळाने पुन्हा प्रयत्न करा.';

  @override
  String get noInternet => 'कनेक्ट होता आले नाही. तुमचे इंटरनेट कनेक्शन तपासा.';

  @override
  String get somethingWrong => 'काहीतरी चुकले. पुन्हा प्रयत्न करा.';

  @override
  String signedInAs(String name) {
    return '$name ने साइन इन केले आहे';
  }

  @override
  String get cloudBackup => 'क्लाउड बॅकअप';

  @override
  String get cloudBackupExplain =>
      'अपलोडपूर्वी तुमचा डेटा याच फोनवर तुमच्या पासफ्रेजने एन्क्रिप्ट होतो. तो दुसरे कोणी वाचू शकत नाही, आम्हीसुद्धा नाही. त्यानंतर, ॲपमधून बाहेर पडल्यावर बदलांचा बॅकअप आपोआप होतो.';

  @override
  String get turnOnCloudBackup => 'क्लाउड बॅकअप सुरू करा';

  @override
  String lastBackup(String time) {
    return 'मागील बॅकअप: $time';
  }

  @override
  String get notBackedUpYet => 'अजून बॅकअप झालेला नाही';

  @override
  String get backUpNow => 'आत्ता बॅकअप घ्या';

  @override
  String get backedUp => 'बॅकअप झाला';

  @override
  String get nothingToBackUp =>
      'अजून बॅकअपसाठी काही नाही. आधी प्रोफाइल भरा किंवा कागदपत्रे जोडा.';

  @override
  String get cloudFoundTitle => 'बॅकअप सापडला';

  @override
  String cloudFoundBody(String date) {
    return '$date चा क्लाउड बॅकअप आहे. तो या फोनवर रिस्टोर करायचा? या फोनवरील प्रोफाइल आणि वॉल्ट बदलले जातील.';
  }

  @override
  String get notNow => 'आत्ता नको';

  @override
  String get restoreFromCloud => 'क्लाउड बॅकअपमधून रिस्टोर करा';

  @override
  String get stopCloudBackup => 'या फोनवरून बॅकअप थांबवा';

  @override
  String get deleteCloudCopy => 'क्लाउड बॅकअप हटवा';

  @override
  String get deleteCloudCopyBody =>
      'क्लाउडमधील एन्क्रिप्टेड प्रत हटवली जाईल. या फोनवरील डेटा तसाच राहील.';

  @override
  String get cloudCopyDeleted => 'क्लाउड बॅकअप हटवला';

  @override
  String get signOut => 'साइन आउट करा';

  @override
  String get signOutBody =>
      'तुमचा डेटा या फोनवर राहील. पुन्हा साइन इन करेपर्यंत क्लाउड बॅकअप बंद राहील.';

  @override
  String get deleteAccount => 'खाते हटवा';

  @override
  String get deleteAccountBody =>
      'तुमचा क्लाउड बॅकअप आणि खाते हटवले जाईल. या फोनवरील डेटा तसाच राहील.';

  @override
  String get accountDeleted => 'खाते हटवले';

  @override
  String get cloudNotFound => 'या नंबरचा क्लाउड बॅकअप सापडला नाही.';

  @override
  String get cloudNeedsLogin =>
      'सुरक्षेसाठी, साइन आउट करून पुन्हा साइन इन करा, मग खाते हटवा.';

  @override
  String get accountCardSignedOut => 'क्लाउडवर बॅकअप घ्या';

  @override
  String get accountCardSignedOutSub =>
      'Google ने साइन इन करा, म्हणजे फोन हरवला तरी डेटा हरवणार नाही';

  @override
  String get toolMyFiles => 'माझ्या फाइल्स';

  @override
  String get toolMyFilesSub =>
      'तुम्ही तयार केलेल्या सर्व फाइल्स, पुन्हा शेअरसाठी तयार';

  @override
  String get toolAge => 'वयोमर्यादा पात्रता';

  @override
  String get toolAgeSub => 'सवलतीसह वयोमर्यादा तपासा';

  @override
  String get toolPhotoSheet => 'A4 वर फोटो प्रिंट करा';

  @override
  String get toolPhotoSheetSub => 'हव्या तितक्या प्रती, खऱ्या आकारात';

  @override
  String get noFilesYet =>
      'तुम्ही तयार केलेल्या फाइल्स इथे दिसतील: परीक्षा किट, PDF आणि रिसाइझ केलेले फोटो.';

  @override
  String filesKeptNote(int days) {
    return 'फाइल्स या फोनवर $days दिवस राहतात. जास्त काळ ठेवण्यासाठी सेव्ह करा.';
  }

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'काल';

  @override
  String get deleteFileTitle => 'ही फाइल हटवायची?';

  @override
  String get fileDeleted => 'फाइल हटवली';

  @override
  String get open => 'उघडा';

  @override
  String get openProfile => 'प्रोफाइल उघडा';

  @override
  String get ageNoDob => 'आधी प्रोफाइलमध्ये तुमची जन्मतारीख जोडा.';

  @override
  String get cutoffDate => 'वय या तारखेला मोजले जाईल';

  @override
  String get minAgeLabel => 'किमान वय';

  @override
  String get maxAgeLabel => 'कमाल वयोमर्यादा';

  @override
  String get maxAgeHelp =>
      'अधिसूचनेप्रमाणे: \"20–30 वर्षे\" साठी 30 टाका. वरील तारखेला तुमचे वय 30 पूर्ण झालेले नसावे.';

  @override
  String ageOnDate(String date, int years, int months, int days) {
    return '$date रोजी तुमचे वय $years वर्षे, $months महिने, $days दिवस आहे.';
  }

  @override
  String get ageEligible => 'तुम्ही वयोमर्यादेत आहात';

  @override
  String get ageTooYoung => 'तुमचे वय किमान वयापेक्षा कमी आहे';

  @override
  String get ageTooOld => 'तुमचे वय कमाल वयोमर्यादेपेक्षा जास्त आहे';

  @override
  String bornFrom(String date) {
    return '$date किंवा त्यानंतर जन्म';
  }

  @override
  String bornUntil(String date) {
    return '$date किंवा त्यापूर्वी जन्म';
  }

  @override
  String relaxationApplied(int years) {
    return 'तुमच्या प्रवर्ग किंवा दिव्यांगत्वासाठी $years वर्षांची सवलत समाविष्ट';
  }

  @override
  String get exServicemanNote =>
      'माजी सैनिकांना सेवाकालानुसार अतिरिक्त सवलत मिळते. अधिसूचना पाहा.';

  @override
  String get ageDisclaimer =>
      'वयोमर्यादा आणि तारखा दरवर्षी बदलतात. अर्ज करण्यापूर्वी अधिकृत अधिसूचनेतून खात्री करा.';

  @override
  String get checkAgeButton => 'तपासा';

  @override
  String get photoSheetIntro =>
      'खऱ्या प्रिंट आकारात सारख्या फोटोंचे पान तयार करते. 100% स्केलवर प्रिंट करा, \"पानात बसवा\" वर नाही.';

  @override
  String get vaultPhoto => 'वॉल्टमधील फोटो';

  @override
  String get photoSizeLabel => 'फोटोचा आकार';

  @override
  String get sizePassport => 'पासपोर्ट (35×45 mm)';

  @override
  String get sizeStamp => 'स्टॅम्प (25×35 mm)';

  @override
  String get sizeSquare => '2×2 इंच (51×51 mm)';

  @override
  String get paper => 'कागद';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperPhoto => '4×6 इंच फोटो प्रिंट';

  @override
  String get addNameDate => 'फोटोखाली नाव आणि तारीख छापा';

  @override
  String get createSheet => 'प्रिंट शीट तयार करा';

  @override
  String get sheetReady => 'प्रिंट शीट तयार आहे';

  @override
  String get ageFemale => 'महिला उमेदवार';

  @override
  String ageDomicile(String state) {
    return '$state चे अधिवासी';
  }

  @override
  String get ageDomicileHelp =>
      'वयोमर्यादेतील सवलत फक्त राज्याच्या अधिवासींना मिळते; इतरांना सर्वसाधारण मर्यादा लागू होते.';

  @override
  String get examsAll => 'सर्व';

  @override
  String get examsNational => 'अखिल भारतीय';

  @override
  String get noUploadsToMake =>
      'ExamKit अद्याप या परीक्षेच्या अपलोड फाइल्स बनवू शकत नाही. वरील सूचना पाहा.';

  @override
  String get docGroupExamUploads => 'परीक्षा फॉर्मसाठी';

  @override
  String get docGroupIdentity => 'ओळखपत्र';

  @override
  String get docGroupEducation => 'शिक्षण';

  @override
  String get docGroupCategory => 'प्रवर्ग आणि अधिवास';

  @override
  String get docGroupOther => 'इतर';

  @override
  String docsAddedCount(int added, int total) {
    return '$total पैकी $added जोडले';
  }

  @override
  String get docAadhaar => 'आधार कार्ड';

  @override
  String get docAadhaarHint =>
      'दोन्ही बाजू. काही फॉर्म पुढची आणि मागची बाजू एकत्र मागतात.';

  @override
  String get docPan => 'पॅन कार्ड';

  @override
  String get docPanHint => 'पुढची बाजू';

  @override
  String get docVoterId => 'मतदार ओळखपत्र';

  @override
  String get docVoterIdHint => 'दोन्ही बाजू';

  @override
  String get docDrivingLicence => 'वाहन चालक परवाना';

  @override
  String get docDrivingLicenceHint => 'चालक पदांसाठी आवश्यक';

  @override
  String get docClass10 => '10वीची गुणपत्रिका / प्रमाणपत्र';

  @override
  String get docClass10Hint => 'बहुतेक परीक्षा जन्मतारीख फक्त यावरूनच घेतात';

  @override
  String get docClass12 => '12वीची गुणपत्रिका / प्रमाणपत्र';

  @override
  String get docClass12Hint => 'गुणपत्रिका आणि उत्तीर्ण प्रमाणपत्र';

  @override
  String get docGraduation => 'पदवी प्रमाणपत्र / गुणपत्रिका';

  @override
  String get docGraduationHint =>
      'पदवी किंवा तात्पुरते प्रमाणपत्र, आणि गुणपत्रिका';

  @override
  String get docPostGraduation => 'पदव्युत्तर पदवी / गुणपत्रिका';

  @override
  String get docPostGraduationHint => 'असल्यास';

  @override
  String get docCaste => 'जात प्रमाणपत्र';

  @override
  String get docCasteHint =>
      'SC, ST किंवा OBC. बिहारमध्ये: EBC (अनुसूची-I) किंवा BC (अनुसूची-II).';

  @override
  String get docNclCentral => 'OBC-NCL प्रमाणपत्र (केंद्राचा नमुना)';

  @override
  String get docNclCentralHint =>
      'UPSC, SSC, बँक, रेल्वे आणि NTA परीक्षांसाठी: भारत सरकारचा नमुना';

  @override
  String get docNclState => 'नॉन-क्रिमीलेयर प्रमाणपत्र (राज्याचा नमुना)';

  @override
  String get docNclStateHint =>
      'राज्य परीक्षांसाठी, उदा. बिहारमधील BC/EBC नॉन-क्रिमीलेयर';

  @override
  String get docEwsCentral => 'EWS प्रमाणपत्र (केंद्राचा नमुना)';

  @override
  String get docEwsCentralHint =>
      'केंद्रीय परीक्षांसाठी भारत सरकारच्या नमुन्यातील उत्पन्न व मालमत्ता प्रमाणपत्र';

  @override
  String get docEwsState => 'EWS प्रमाणपत्र (राज्याचा नमुना)';

  @override
  String get docEwsStateHint =>
      'राज्य परीक्षांसाठी, तुमच्या राज्याच्या नमुन्यात';

  @override
  String get docIncome => 'उत्पन्न प्रमाणपत्र';

  @override
  String get docIncomeHint => 'तुमच्या तहसील कार्यालयाने दिलेले';

  @override
  String get docDomicile => 'अधिवास प्रमाणपत्र';

  @override
  String get docDomicileHint =>
      'राज्यातील आरक्षण आणि वयोमर्यादा सवलतीसाठी आवश्यक';

  @override
  String get docDisability => 'दिव्यांगत्व प्रमाणपत्र (UDID)';

  @override
  String get docDisabilityHint => 'PwBD आरक्षण आणि वयोमर्यादा सवलतीसाठी';

  @override
  String get docOther => 'इतर कागदपत्र';

  @override
  String get docOtherHint =>
      'माजी सैनिक, NCC, खेळ किंवा इतर कोणतेही प्रमाणपत्र';

  @override
  String get docRenewYearly =>
      'सहसा चालू आर्थिक वर्षात दिलेले असावे. जाहिरात तपासा.';

  @override
  String get docScanPages => 'पाने स्कॅन करून एक PDF बनवा';

  @override
  String get docChoosePdf => 'PDF निवडा';

  @override
  String get docView => 'पहा';

  @override
  String get docMakeSmaller => 'लहान करा';

  @override
  String get saveThisFileAs => 'ही फाइल या रूपात सेव्ह करा';

  @override
  String docIssuedOn(String date) {
    return '$date रोजी दिलेले';
  }

  @override
  String get docSetIssueDate => 'दिल्याची तारीख टाका';

  @override
  String get docIssueDatePrompt => 'प्रमाणपत्रावर छापलेली तारीख';

  @override
  String docIssuedBeforeFy(String date) {
    return '$date पूर्वी दिलेले आहे, त्यामुळे नवीन जाहिरातींसाठी जुने ठरू शकते. जाहिरात तपासा.';
  }

  @override
  String get docNoIssueDate =>
      'जुने झाल्यावर सूचना मिळण्यासाठी दिल्याची तारीख टाका.';

  @override
  String docsOutdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जुनी असू शकतात',
      one: '1 जुने असू शकते',
    );
    return '$_temp0';
  }

  @override
  String docFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फाइल्स',
      one: '1 फाइल',
    );
    return '$_temp0';
  }

  @override
  String docFileN(int n) {
    return 'फाइल $n';
  }

  @override
  String get docAddAnother => 'आणखी एक फाइल जोडा';

  @override
  String get docCombinePdf => 'सर्व एका PDF मध्ये जोडा';

  @override
  String get docMoveUp => 'वर हलवा';

  @override
  String get docMoveDown => 'खाली हलवा';

  @override
  String get docDragToReorder => 'क्रम बदलण्यासाठी ओढा';

  @override
  String get editPage => 'पान संपादित करा';

  @override
  String get done => 'झाले';

  @override
  String get dragCornersHint => 'कोपरे ओढून कागदपत्राच्या कडांवर ठेवा';

  @override
  String get edgesNotFound =>
      'कडा सापडल्या नाहीत. कोपरे स्वतः ओढून कागदपत्रावर ठेवा.';

  @override
  String get autoDetectEdges => 'कडा आपोआप शोधा';

  @override
  String get wholePhoto => 'संपूर्ण फोटो';

  @override
  String get cropTab => 'क्रॉप';

  @override
  String get filterTab => 'फिल्टर';

  @override
  String get filterOriginal => 'मूळ';

  @override
  String get filterEnhanced => 'स्पष्ट रंगीत';

  @override
  String get filterGrayscale => 'ग्रे';

  @override
  String get filterBlackWhite => 'कृष्णधवल';

  @override
  String get scanWithCamera => 'कॅमेऱ्याने स्कॅन करा';

  @override
  String get scanWithCameraHint =>
      'कडा शोधते, प्रत्येक पान सरळ आणि स्वच्छ करते';

  @override
  String get choosePhotos => 'फोटो निवडा';

  @override
  String get addPages => 'पाने जोडा';

  @override
  String get tapPageToEdit =>
      'क्रॉप, फिरवणे किंवा रूप बदलण्यासाठी पानावर टॅप करा. क्रम बदलण्यासाठी ⋮⋮ ओढा.';

  @override
  String get edgesFoundAdjust =>
      'कडा सापडल्या आणि क्रॉप केले. बदलण्यासाठी पानावर टॅप करा.';

  @override
  String get editPages => 'पाने बदला';

  @override
  String get startNewPdf => 'नवीन PDF';

  @override
  String get pdfSettings => 'PDF सेटिंग्ज';

  @override
  String get makeAnotherCopy => 'आणखी एक प्रत तयार करा';

  @override
  String get gotIt => 'समजले';

  @override
  String get undo => 'पूर्ववत करा';

  @override
  String get allow => 'परवानगी द्या';

  @override
  String get reload => 'पुन्हा लोड करा';

  @override
  String get openInBrowser => 'ब्राउझरमध्ये उघडा';

  @override
  String get copyLink => 'लिंक कॉपी करा';

  @override
  String get copyPanel => 'माहिती कॉपी करा';

  @override
  String get copyPanelHelp =>
      'मूल्यावर टॅप करून कॉपी करा, मग फॉर्ममध्ये पेस्ट करा.';

  @override
  String get toolFillTitle => 'फॉर्म भरा';

  @override
  String get toolFillSubtitle => 'अधिकृत पोर्टल उघडा आणि प्रोफाइलमधून भरा';

  @override
  String get fillInExamKit => 'ExamKit मध्ये फॉर्म भरा';

  @override
  String get fillThisPage => 'हे पान भरा';

  @override
  String get fillNotOfficial => 'अधिकृत साइट नाही';

  @override
  String get fillOnlyOfficial =>
      'तुमची माहिती सुरक्षित ठेवण्यासाठी ExamKit फक्त अधिकृत सरकारी आणि परीक्षा संस्थेच्या साइटवर फॉर्म भरते.';

  @override
  String get fillNoFields => 'या पानावर फॉर्म नाही. आधी अर्जाचा फॉर्म उघडा.';

  @override
  String get fillProfileEmpty =>
      'तुमची प्रोफाइल रिकामी आहे. आधी प्रोफाइलमध्ये माहिती भरा.';

  @override
  String get fillNothingToDo =>
      'इथे भरण्यासारखे नवीन काही नाही. आधीच भरलेली जागा तशीच ठेवली.';

  @override
  String get fillFailed =>
      'हे पान वाचता आले नाही. त्याऐवजी \'माहिती कॉपी करा\' वापरा.';

  @override
  String fillDone(int n) {
    return '$n जागा भरल्या';
  }

  @override
  String get fillCheckBeforeSubmit =>
      'भरलेल्या जागा हिरव्या रंगात दिसतात. सबमिट करण्याआधी प्रत्येक तपासा. ExamKit कधीही स्वतः सबमिट करत नाही.';

  @override
  String get fillChooseYourself => 'हे स्वतः निवडा:';

  @override
  String get fillOverwrite => 'पुन्हा भरा, जुनी मूल्ये बदलून';

  @override
  String get fillPickFile => 'अपलोडसाठी फाइल निवडा';

  @override
  String get fillFromKit => 'या परीक्षेच्या किटमधून';

  @override
  String get fillNoKitYet =>
      'या परीक्षेचे किट अजून तयार नाही. परीक्षेच्या पानावरून तयार करा.';

  @override
  String get fillOtherFile => 'इतर';

  @override
  String get fillChooseFromPhone => 'फोनमधून निवडा';

  @override
  String get fillCameraTitle => 'कॅमेरा सुरू करायचा?';

  @override
  String fillCameraBody(String site) {
    return '$site कॅमेरा वापरू इच्छिते, उदा. थेट फोटो घेण्यासाठी.';
  }

  @override
  String get fillIntroTitle => 'फॉर्म भरणे कसे काम करते';

  @override
  String get fillIntro1 => 'नेहमीप्रमाणे लॉग इन करून अर्जाचा फॉर्म उघडा.';

  @override
  String get fillIntro2 =>
      '\'हे पान भरा\' वर टॅप करा. तुमची प्रोफाइल माहिती योग्य जागी भरली जाईल.';

  @override
  String get fillIntro3 =>
      'प्रत्येक मूल्य तपासा. कॅप्चा, OTP, घोषणा आणि सबमिट बटण नेहमी तुम्हीच कराल.';

  @override
  String get fillIntro4 =>
      'हे फक्त अधिकृत साइटवर काम करते. तुमची माहिती फोनबाहेर जात नाही.';

  @override
  String get portalsNational => 'राष्ट्रीय परीक्षा';

  @override
  String get portalsState => 'राज्य परीक्षा';

  @override
  String get portalSearch => 'पोर्टल शोधा';

  @override
  String get portalOpenOther => 'दुसरी अधिकृत साइट उघडा';

  @override
  String get portalUrlHint => 'https://….gov.in';

  @override
  String get portalOpen => 'उघडा';

  @override
  String get remindersChannel => 'प्रमाणपत्राची मुदत';

  @override
  String get remindersChannelSub =>
      'उत्पन्न, EWS किंवा NCL प्रमाणपत्राची मुदत संपण्याआधी आठवण';

  @override
  String reminderSoonTitle(String doc, String date) {
    return '$doc $date पर्यंत वैध आहे';
  }

  @override
  String get reminderSoonBody =>
      'आताच नवीनसाठी अर्ज करा, म्हणजे पुढच्या फॉर्मपर्यंत तयार असेल.';

  @override
  String reminderExpiredTitle(String doc) {
    return '$doc ची मुदत संपली';
  }

  @override
  String reminderExpiredBody(String date) {
    return 'ते $date पर्यंत वैध होते. अर्ज करण्याआधी नवीन काढा.';
  }

  @override
  String get remindersSetting => 'आठवणी';

  @override
  String get remindersSettingSub =>
      'ट्रॅक केलेल्या अर्जांच्या तारखा, आणि वॉल्टमधील प्रमाणपत्रांची मुदत संपण्याआधी';

  @override
  String docsExpireSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लवकरच संपतील',
      one: '1 लवकरच संपेल',
    );
    return '$_temp0';
  }

  @override
  String docExpiredOn(String date) {
    return '$date रोजी मुदत संपली';
  }

  @override
  String docDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिवस बाकी',
      one: '1 दिवस बाकी',
      zero: 'आज शेवटचा दिवस',
    );
    return '$_temp0';
  }

  @override
  String docValidTill(String date) {
    return '$date पर्यंत वैध';
  }

  @override
  String get docSetValidUntil => 'वैधतेची तारीख टाका';

  @override
  String get docClearValidUntil => 'वैधतेची तारीख काढा';

  @override
  String get docValidUntilPrompt => 'कधीपर्यंत वैध (प्रमाणपत्रावर छापलेले)';

  @override
  String get homeCertsLapsing => 'नूतनीकरण करायची प्रमाणपत्रे';

  @override
  String get ocrTitle => 'कागदपत्रावरून भरा';

  @override
  String get ocrProfileCard => 'आधार किंवा गुणपत्रिकेवरून भरा';

  @override
  String get ocrProfileCardSub =>
      'फोटो घ्या; जतन होण्याआधी प्रत्येक माहिती तपासा';

  @override
  String get ocrReadIntoProfile => 'माहिती प्रोफाइलमध्ये भरा';

  @override
  String get ocrChooseDoc => 'कोणते कागदपत्र?';

  @override
  String get ocrReadsAadhaar => 'नाव, जन्मतारीख, लिंग, पत्ता, शेवटचे 4 अंक';

  @override
  String get ocrReadsMarksheet =>
      'मंडळ, बैठक क्रमांक, वर्ष, गुण, पालकांची नावे';

  @override
  String get ocrPhotoTips =>
      'चांगल्या उजेडात सपाट ठेवा, संपूर्ण पान फ्रेममध्ये असू द्या आणि चमक नको.';

  @override
  String get ocrFromVault => 'वॉल्टमधून';

  @override
  String get ocrNewPhotoOrPdf => 'फोटो घ्या किंवा फाइल निवडा';

  @override
  String get ocrNewPhotoOrPdfSub =>
      'कॅमेरा, गॅलरी, स्कॅनर किंवा PDF (DigiLocker ची PDF सर्वोत्तम)';

  @override
  String get ocrReading => 'तुमच्या फोनवर कागदपत्र वाचत आहे…';

  @override
  String get ocrPrivacy =>
      'तुमच्या फोनवरच वाचले जाते; काहीही अपलोड होत नाही. आधारचे फक्त शेवटचे 4 अंक ठेवले जातात.';

  @override
  String get ocrCheckEach =>
      'प्रत्येक मूल्य कागदपत्राशी जुळवा. चुकीचे वाचलेले दुरुस्त करा; नको ते अनटिक करा.';

  @override
  String get ocrAlreadyInProfile => 'प्रोफाइलमध्ये आधीच आहे';

  @override
  String ocrReplaces(String value) {
    return 'याच्या जागी: $value';
  }

  @override
  String ocrAddToProfile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count माहिती जोडा',
      one: '1 माहिती जोडा',
      zero: 'जतन करा',
    );
    return '$_temp0';
  }

  @override
  String ocrSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'प्रोफाइलमध्ये $count माहिती जोडल्या',
      one: 'प्रोफाइलमध्ये 1 माहिती जोडली',
      zero: 'जतन झाले',
    );
    return '$_temp0';
  }

  @override
  String ocrAlsoSaveToVault(String doc) {
    return 'हे $doc वॉल्टमध्येही ठेवा';
  }

  @override
  String get ocrNothingFound =>
      'कोणतीही माहिती वाचता आली नाही. चांगल्या उजेडात स्पष्ट फोटो किंवा DigiLocker ची PDF वापरून पाहा.';

  @override
  String get ocrTryAgain => 'दुसरा फोटो वापरून पाहा';

  @override
  String get ocrShowText => 'वाचलेला मजकूर दाखवा';

  @override
  String get ocrFailed => 'ही फाइल वाचता आली नाही. त्याऐवजी फोटो वापरून पाहा.';

  @override
  String get ocrLockedPdf =>
      'ही PDF लॉक आहे. तिचा पासवर्ड टाका किंवा फोटो वापरा.';

  @override
  String get ocrPdfPassword => 'PDF पासवर्ड';

  @override
  String get ocrPdfPasswordHint =>
      'ई-आधारसाठी: नावाची पहिली 4 अक्षरे इंग्रजी कॅपिटलमध्ये, मग जन्मवर्ष (उदा. RAHU2001).';

  @override
  String get myApplications => 'माझे अर्ज';

  @override
  String get trackAnExam => 'परीक्षा ट्रॅक करा';

  @override
  String get trackerEmpty =>
      'प्रत्येक अर्ज एका ठिकाणी ठेवा: अर्ज क्रमांक, शुल्क, शेवटची तारीख, प्रवेशपत्र आणि परीक्षेची तारीख, आठवणींसह. सुरू करण्यासाठी \'परीक्षा ट्रॅक करा\' दाबा.';

  @override
  String get feePaid => 'शुल्क भरले';

  @override
  String get feeNotPaid => 'शुल्क बाकी';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिवसांत',
      one: 'उद्या',
      zero: 'आज',
    );
    return '$_temp0';
  }

  @override
  String appNoShort(String no) {
    return 'अर्ज क्र. $no';
  }

  @override
  String trackOtherExam(String name) {
    return '\"$name\" ट्रॅक करा (यादीत नाही)';
  }

  @override
  String get deleteApplication => 'अर्ज हटवा';

  @override
  String deleteApplicationBody(String name) {
    return '$name आणि त्याच्या फाइल या फोनमधून हटवायच्या? पोर्टलवरील अर्जावर परिणाम होणार नाही.';
  }

  @override
  String get applicationNotFound => 'हा अर्ज हटवला आहे.';

  @override
  String get copy => 'कॉपी करा';

  @override
  String get openExamPage => 'परीक्षा पान उघडा';

  @override
  String get applicationYear => 'वर्ष';

  @override
  String get openPortal => 'पोर्टल उघडा';

  @override
  String get applicationStatus => 'स्थिती';

  @override
  String get applicationNumbers => 'क्रमांक';

  @override
  String get applicationNo => 'अर्ज क्रमांक';

  @override
  String get registrationNo => 'नोंदणी / OTR क्रमांक';

  @override
  String get registrationNoHelp =>
      'वन टाइम रजिस्ट्रेशन ID, पोर्टल वापरत असल्यास (UPSC, SSC, राज्य PSC)';

  @override
  String get passwordHint => 'पासवर्ड संकेत';

  @override
  String get passwordHintHelp =>
      'फक्त आठवण्यासाठी संकेत, खरा पासवर्ड कधीही नाही';

  @override
  String get fee => 'शुल्क';

  @override
  String get feeAmount => 'रक्कम (₹)';

  @override
  String get transactionId => 'व्यवहार / संदर्भ ID';

  @override
  String get importantDates => 'महत्त्वाच्या तारखा';

  @override
  String get importantDatesHelp =>
      'जाहिरातीतील तारखा टाका. प्रत्येक तारखेआधी आठवण दिली जाईल.';

  @override
  String get addDate => 'तारीख टाका';

  @override
  String get resultNote => 'निकाल (पात्र, गुण, रँक…)';

  @override
  String get applicationFiles => 'फाइल';

  @override
  String get addApplicationFile => 'पुष्टी पान, पावती किंवा प्रवेशपत्र जोडा';

  @override
  String get notes => 'नोंदी';

  @override
  String get trackerPrivacy =>
      'या फोनवर एनक्रिप्ट करून जतन, आणि बॅकअप घेत असल्यास त्यातही.';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अर्ज',
      one: '1 अर्ज',
    );
    return '$_temp0';
  }

  @override
  String get openMyApplication => 'माझा अर्ज उघडा';

  @override
  String get trackThisApplication => 'हा अर्ज ट्रॅक करा';

  @override
  String get comingUp => 'येणाऱ्या तारखा';

  @override
  String get seeAll => 'सर्व पाहा';

  @override
  String get saveToTracker => 'माझ्या अर्जांमध्ये जतन करा';

  @override
  String get kdLastDate => 'अर्जाची शेवटची तारीख';

  @override
  String get kdFeeLastDate => 'शुल्काची शेवटची तारीख';

  @override
  String get kdCorrectionFrom => 'दुरुस्ती खिडकी सुरू';

  @override
  String get kdCorrectionTill => 'दुरुस्ती खिडकी बंद';

  @override
  String get kdAdmitCard => 'प्रवेशपत्र जारी';

  @override
  String get kdExamDate => 'परीक्षेची तारीख';

  @override
  String get kdAnswerKey => 'उत्तरतालिका';

  @override
  String get kdResult => 'निकाल';

  @override
  String get stPlanned => 'अर्ज करायचा आहे';

  @override
  String get stApplied => 'अर्ज केला';

  @override
  String get stAdmitCard => 'प्रवेशपत्र आले';

  @override
  String get stAppeared => 'परीक्षा दिली';

  @override
  String get stResult => 'निकाल आला';

  @override
  String get fkConfirmation => 'पुष्टी पान';

  @override
  String get fkFeeReceipt => 'शुल्क पावती';

  @override
  String get fkAdmitCard => 'प्रवेशपत्र';

  @override
  String get fkOther => 'इतर फाइल';

  @override
  String reminderAppTitle(String exam, String what) {
    return '$exam: $what';
  }

  @override
  String reminderAppEarly(String date) {
    return '3 दिवसांत, $date रोजी. शेवटच्या दिवसाची वाट पाहू नका; पोर्टल मंद होतात.';
  }

  @override
  String reminderAppToday(String date) {
    return 'आज, $date.';
  }

  @override
  String get reminderExamEve =>
      'उद्या आहे. प्रवेशपत्र, मूळ फोटो ओळखपत्र आणि फोटो तयार ठेवा, आणि रिपोर्टिंग वेळ तपासा.';

  @override
  String get reminderExamDay =>
      'आज आहे. प्रवेशपत्र आणि मूळ फोटो ओळखपत्र सोबत ठेवा, आणि गेट बंद होण्याआधी पोहोचा. शुभेच्छा!';

  @override
  String get remindersAppChannel => 'अर्जाच्या तारखा';

  @override
  String get remindersAppChannelSub =>
      'तुम्ही ट्रॅक करत असलेल्या परीक्षांच्या शेवटच्या तारखा, प्रवेशपत्र, परीक्षा दिवस आणि निकाल';

  @override
  String get notices => 'परीक्षा सूचना';

  @override
  String get noticesFollowing => 'फॉलो केलेले';

  @override
  String get noticesAll => 'सर्व';

  @override
  String get noticesNone => 'अद्याप कोणतीही सूचना नाही.';

  @override
  String get noticesNoneFollowing =>
      'एखादी परीक्षा फॉलो करा किंवा अर्ज ट्रॅक करा, तिच्या सूचना इथे दिसतील.';

  @override
  String get noticeNew => 'नवीन';

  @override
  String get noticeTentative => 'संभाव्य';

  @override
  String get noticeTentativeHelp => 'तारखा बदलू शकतात. अधिकृत सूचना पाहा.';

  @override
  String get noticeSource => 'अधिकृत सूचना';

  @override
  String noticePublished(String date) {
    return 'प्रसिद्ध $date';
  }

  @override
  String get noticeReferenceOnly =>
      'फक्त माहितीसाठी: या तारखा तुमच्या अर्जात जोडल्या जात नाहीत.';

  @override
  String get followExam => 'फॉलो करा';

  @override
  String get followingExam => 'फॉलो करत आहात';

  @override
  String get followHelp => 'अधिकृत सूचनांमधून शेवटच्या तारखेचे रिमाइंडर मिळवा';

  @override
  String get followedViaApplication =>
      'तुम्ही हा अर्ज ट्रॅक करत असेपर्यंत फॉलो राहील';

  @override
  String get feedUpdated => 'सूचना अपडेट झाल्या';

  @override
  String get feedUpToDate => 'सूचना अद्ययावत आहेत';

  @override
  String get feedOffline =>
      'नवीन सूचना तपासता आल्या नाहीत. ऑनलाइन असताना पुन्हा प्रयत्न करा.';

  @override
  String get feedNotConfigured => 'ही आवृत्ती सोबत आलेल्या सूचनाच दाखवते.';

  @override
  String get officialDatesTitle => 'अधिकृत तारखा';

  @override
  String get officialDatesBody =>
      'अधिकृत सूचनेत अशा तारखा आहेत ज्या तुमच्या अर्जात नाहीत:';

  @override
  String officialDateYours(String date) {
    return 'तुमची: $date';
  }

  @override
  String get useOfficialDates => 'अधिकृत तारखा वापरा';

  @override
  String get officialDatesApplied => 'अधिकृत तारखा जोडल्या';

  @override
  String get homeNewNotices => 'नवीन परीक्षा सूचना';

  @override
  String get nkCalendar => 'वार्षिक दिनदर्शिका';

  @override
  String get nkNotification => 'अधिसूचना';

  @override
  String get nkDates => 'वेळापत्रक';

  @override
  String get nkCorrection => 'दुरुस्ती कालावधी';

  @override
  String get nkAdmitCard => 'प्रवेशपत्र';

  @override
  String get nkAnswerKey => 'उत्तरतालिका';

  @override
  String get nkResult => 'निकाल';

  @override
  String get nkOther => 'सूचना';

  @override
  String get fillAuto => 'आपोआप भरा';

  @override
  String get rememberTitle => 'पुढील फॉर्मसाठी लक्षात ठेवा';

  @override
  String get rememberHelp =>
      'हे तुम्ही स्वतः भरले. ExamKit इतर अधिकृत फॉर्ममध्ये हेच प्रश्न भरू शकते. हे तुमच्या प्रोफाइलसोबत एन्क्रिप्टेड राहतात.';

  @override
  String get rememberToProfile => 'तुमच्या प्रोफाइलमध्ये जोडले जाईल';

  @override
  String get rememberDiscard => 'सेव्ह करू नका';

  @override
  String rememberSaved(int n) {
    return '$n उत्तरे सेव्ह झाली';
  }

  @override
  String get fillAttachTitle => 'तुमच्या किटमधून जोडा:';

  @override
  String get fillAttach => 'फाइल जोडा';

  @override
  String fillAttached(int n) {
    return '$n फाइल जोडल्या. पानावरील प्रिव्ह्यू तपासा.';
  }

  @override
  String get savedAnswersTitle => 'सेव्ह केलेली फॉर्म उत्तरे';

  @override
  String savedAnswersSub(int n) {
    return 'प्रोफाइलबाहेरील प्रश्नांची $n उत्तरे';
  }

  @override
  String get savedAnswersHelp =>
      'अधिकृत पोर्टलवर तुम्ही भरलेली उत्तरे. ExamKit इतर फॉर्ममध्ये हेच प्रश्न भरते.';

  @override
  String get savedAnswersEmpty =>
      'अद्याप काही सेव्ह नाही. पोर्टलवर प्रोफाइलबाहेरील उत्तर भरल्यावर ExamKit ते लक्षात ठेवायचे का ते विचारेल.';

  @override
  String get savedAnswersDeleteAll => 'सर्व सेव्ह उत्तरे हटवा';

  @override
  String get editAnswer => 'उत्तर बदला';

  @override
  String get secPostGraduation => 'पदव्युत्तर';

  @override
  String get fReligion => 'धर्म';

  @override
  String get optHindu => 'हिंदू';

  @override
  String get optMuslim => 'मुस्लिम';

  @override
  String get optChristian => 'ख्रिश्चन';

  @override
  String get optSikh => 'शीख';

  @override
  String get optBuddhist => 'बौद्ध';

  @override
  String get optJain => 'जैन';

  @override
  String get optParsi => 'पारशी';

  @override
  String get optOther => 'इतर';

  @override
  String get jobsTitle => 'नवीन भरती';

  @override
  String get jobsOpenNow => 'आता सुरू';

  @override
  String get jobsUpcoming => 'येणाऱ्या';

  @override
  String get jobsEmpty =>
      'सध्या येथे काही नाही. नवीन सूचना पाहण्यासाठी खाली ओढा.';

  @override
  String get jobsOfficialOnly =>
      'प्रत्येक भरती संबंधित संस्थेच्या स्वतःच्या सूचनेतून घेतली आहे. अर्ज अधिकृत साइटवर उघडतो.';

  @override
  String get jobsMyState => 'माझे राज्य + अखिल भारतीय';

  @override
  String jobPosts(int n) {
    return '$n पदे';
  }

  @override
  String jobClosesIn(int n) {
    return 'सुरू · $n दिवस बाकी';
  }

  @override
  String get jobLastDayToday => 'सुरू · आज शेवटचा दिवस';

  @override
  String get jobOpen => 'सुरू';

  @override
  String jobOpensOn(String date) {
    return '$date पासून सुरू';
  }

  @override
  String jobLastDate(String date) {
    return 'शेवटची तारीख $date';
  }

  @override
  String get jobFee => 'शुल्क';

  @override
  String get jobApply => 'अर्ज करा';

  @override
  String get jobApplied => 'अर्ज केला';

  @override
  String get fitLikely => 'बहुधा पात्र';

  @override
  String get fitTooYoung => 'कटऑफ तारखेला वय कमी';

  @override
  String get fitTooOld => 'वयोमर्यादेपेक्षा जास्त';

  @override
  String get fitQualification => 'जास्त पात्रता हवी';

  @override
  String get fitNeedDob => 'वय तपासण्यासाठी जन्मतारीख भरा';

  @override
  String get fitHint => 'तुमच्या प्रोफाइलवरून अंदाज. अधिकृत सूचनेत खात्री करा.';

  @override
  String get applyChecklistTitle => 'फॉर्म उघडण्यापूर्वी';

  @override
  String get applyProfileReady =>
      'फॉर्ममध्ये सहसा विचारली जाणारी माहिती तुमच्या प्रोफाइलमध्ये आहे.';

  @override
  String applyProfileMissing(String fields) {
    return 'तुमच्या प्रोफाइलमध्ये रिकामे: $fields';
  }

  @override
  String get applyFillProfile => 'प्रोफाइल भरा';

  @override
  String get applyKitReady => 'या परीक्षेचे फोटो आणि सही किट तयार आहे.';

  @override
  String get applyKitMissing => 'या परीक्षेचे फोटो आणि सही किट अजून नाही.';

  @override
  String get applyMakeKit => 'किट बनवा';

  @override
  String get applyNoAutofill =>
      'ExamKit या वेबसाइटचा फॉर्म भरू शकत नाही. तुमची प्रोफाइल उघडी ठेवा आणि तपशील स्वतः भरा.';

  @override
  String get applyOtrNote =>
      'या सूचनेसाठी आधी वन टाइम रजिस्ट्रेशन (OTR) आवश्यक आहे. त्याच साइटवर नोंदणी करा, मग अर्ज करा.';

  @override
  String get applyOpenForm => 'फॉर्म उघडा';

  @override
  String get applyDidSubmit => 'तुम्ही फॉर्म सबमिट केला का?';

  @override
  String get applyDidSubmitBody =>
      'ExamKit हे अधिकृत तारखांसह माझे अर्ज मध्ये जोडून आठवण करून देईल.';

  @override
  String get applyYesSubmitted => 'हो, सबमिट केला';

  @override
  String get applyNotYet => 'अजून नाही';

  @override
  String get applyTrackedApplied =>
      'माझे अर्ज मध्ये \'अर्ज केला\' म्हणून जोडले';

  @override
  String get applyTrackedPlanned =>
      'माझे अर्ज मध्ये जोडले. शेवटच्या तारखेपूर्वी आठवण केली जाईल.';

  @override
  String homeJobsOpen(int n) {
    return 'आता सुरू भरती: $n';
  }

  @override
  String loginNotSetUp(String code) {
    return 'या ॲपसाठी साइन-इन अजून सेट केलेले नाही ($code). नंतर पुन्हा प्रयत्न करा.';
  }

  @override
  String get welcomeTitle => 'ExamKit मध्ये आपले स्वागत आहे';

  @override
  String get welcomeSubtitle =>
      'तुमची प्रोफाइल, कागदपत्रे आणि अर्ज सुरक्षित ठेवण्यासाठी Google खात्याने साइन इन करा.';

  @override
  String get welcomeSkipWarning =>
      'तुम्ही खात्याशिवायही सर्व काही वापरू शकता. पण मग तुमची प्रोफाइल, कागदपत्रे आणि अर्ज फक्त याच फोनमध्ये राहतील: ॲप अनइन्स्टॉल केल्यास, त्याचा डेटा साफ केल्यास, किंवा फोन हरवल्यास किंवा बदलल्यास ते कायमचे जातील.';

  @override
  String get welcomeSkip => 'आत्ता वगळा';

  @override
  String get goalsTitle => 'तुम्ही कशाची तयारी करत आहात?';

  @override
  String get goalsHint =>
      'एक किंवा अधिक निवडा. यांच्या भरती आणि अधिकृत सूचना आधी दिसतील; हे कधीही बदलता येईल.';

  @override
  String get goalsPickOne => 'किमान एक निवडा';

  @override
  String goalsContinue(int n) {
    return 'पुढे जा ($n निवडले)';
  }

  @override
  String get goalsEdit => 'माझी उद्दिष्टे बदला';

  @override
  String get goalsAsk =>
      'तुम्ही कशाची तयारी करत आहात ते सांगा, म्हणजे जुळणाऱ्या भरती आधी दिसतील';

  @override
  String get goalsMine => 'माझी परीक्षा उद्दिष्टे';

  @override
  String get jobsMyGoals => 'माझी उद्दिष्टे';

  @override
  String get goalGroupEntrance => 'प्रवेश परीक्षा';

  @override
  String get goalGroupGovernment => 'सरकारी नोकऱ्या';

  @override
  String get goalJee => 'JEE (इंजिनिअरिंग)';

  @override
  String get goalNeet => 'NEET UG (वैद्यकीय)';

  @override
  String get goalNeetPg => 'NEET PG';

  @override
  String get goalCuet => 'CUET (UG)';

  @override
  String get goalClat => 'CLAT (कायदा)';

  @override
  String get goalCat => 'CAT (MBA)';

  @override
  String get goalGate => 'GATE';

  @override
  String get goalUpsc => 'UPSC नागरी सेवा';

  @override
  String get goalStatePsc => 'राज्य लोकसेवा आयोग / PCS';

  @override
  String get goalSsc => 'SSC (CGL, CHSL, GD)';

  @override
  String get goalRailways => 'रेल्वे (RRB)';

  @override
  String get goalBanking => 'बँकिंग (IBPS, SBI, RBI)';

  @override
  String get goalPolice => 'पोलीस (कॉन्स्टेबल, SI)';

  @override
  String get goalDefence => 'संरक्षण (NDA, CDS, अग्निवीर)';

  @override
  String get goalTeaching => 'शिक्षक (TET, CTET)';

  @override
  String get goalJudiciary => 'न्यायव्यवस्था (PCS-J)';

  @override
  String get goalAgriculture => 'कृषी (ICAR, ASRB)';

  @override
  String get goalStateJobs => 'इतर राज्य सरकारी नोकऱ्या';

  @override
  String homeHello(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get homeHelloAnon => 'नमस्कार!';

  @override
  String get homeHeroSub =>
      'प्रत्येक फॉर्मसाठी तुमची माहिती आणि कागदपत्रे तयार ठेवा.';

  @override
  String get homeForYou => 'तुमच्यासाठी';

  @override
  String get toolsGroupForms => 'फॉर्म आणि फाइल्स';

  @override
  String get toolsGroupPhotos => 'फोटो, सही आणि ID';

  @override
  String get toolsGroupPdf => 'PDF साधने';

  @override
  String get profileDetails => 'तुमची माहिती';

  @override
  String get profileMore => 'अधिक';

  @override
  String get vaultCertificates => 'प्रमाणपत्रे आणि ओळखपत्रे';

  @override
  String get signInGoogle => 'Google सह पुढे जा';

  @override
  String get signInGoogleNote =>
      'आम्ही फक्त तुमचे नाव आणि ईमेल पत्ता पाहतो. आम्ही कधीही काही पोस्ट करत नाही किंवा तुमचे मेल वाचत नाही.';

  @override
  String get backupSetupTitle => 'तुमचा डेटा सुरक्षित ठेवा';

  @override
  String get backupSetupSub =>
      'बॅकअप पासफ्रेज सेट करा. मग ExamKit तुमची प्रोफाइल, कागदपत्रे आणि अर्जांचा बॅकअप आपोआप घेईल, अपलोडपूर्वी याच फोनवर एन्क्रिप्ट करून.';

  @override
  String backupSetupRestoreSub(String date) {
    return 'तुमच्या खात्यात $date चा बॅकअप आहे. सर्व काही या फोनवर परत आणण्यासाठी त्याचा पासफ्रेज टाका.';
  }

  @override
  String get backupSkipTitle => 'बॅकअप वगळायचा?';

  @override
  String get backupSkipBody =>
      'बॅकअपशिवाय, ॲप काढल्यास किंवा फोन हरवल्यास तुमची प्रोफाइल, कागदपत्रे आणि अर्ज पुसले जातील. तुम्ही तो नंतर प्रोफाइल, मग खाते मधून सुरू करू शकता.';

  @override
  String get backupSkipConfirm => 'तरीही वगळा';

  @override
  String get homeNotBackedUp =>
      'तुम्ही साइन इन आहात, पण तुमच्या डेटाचा अजून बॅकअप नाही. ॲप काढल्यास किंवा फोन हरवल्यास तो जाईल.';

  @override
  String get sizeStampSmall => 'लहान स्टॅम्प (20×25 mm)';

  @override
  String get photoHowMany => 'किती फोटो';

  @override
  String photoCountOf(int count, int max) {
    return '$max पैकी $count';
  }

  @override
  String get createPhoto => 'फोटो तयार करा';

  @override
  String get photoReady => 'फोटो तयार आहे';

  @override
  String get toolConvert => 'फोटोचा फॉरमॅट बदला';

  @override
  String get toolConvertSub => 'JPG, PNG, WebP, PDF आणि इतर';

  @override
  String convertSource(String format, String size) {
    return 'सध्या: $format, $size';
  }

  @override
  String get convertTo => 'कशात बदलायचे';

  @override
  String convertQuality(int q) {
    return 'गुणवत्ता: $q%';
  }

  @override
  String get convertNoTransparency =>
      'या फॉरमॅटमध्ये पारदर्शक भाग नसतात: ते पांढरे होतील.';

  @override
  String get convertButton => 'बदला';

  @override
  String get convertReady => 'बदललेली फाइल तयार आहे';

  @override
  String get toolSignature => 'ई-सही';

  @override
  String get toolSignatureSub => 'बोटाने सही करा, स्वच्छ सही मिळवा';

  @override
  String get sigHint => 'चौकटीत सही करा. जास्त जागेसाठी फोन आडवा करा.';

  @override
  String get sigUndo => 'मागील काढा';

  @override
  String get sigClear => 'सर्व पुसा';

  @override
  String get sigInk => 'शाई';

  @override
  String get sigInkBlack => 'काळी';

  @override
  String get sigInkBlue => 'निळी';

  @override
  String get sigTransparent => 'पारदर्शक पार्श्वभूमी (PNG)';

  @override
  String get sigEmpty => 'आधी चौकटीत सही करा.';

  @override
  String get sigMake => 'सहीची फाइल तयार करा';

  @override
  String get sigReady => 'सही तयार आहे';

  @override
  String get sigSaveVault => 'वॉल्टमध्ये माझी सही म्हणून ठेवा';

  @override
  String get sigResize => 'फॉर्मसाठी आकार बदला';

  @override
  String get sigNote =>
      'अनेक परीक्षा कागदावर केलेल्या सहीचा फोटो मागतात. सूचना तपासा; त्यांच्यासाठी वॉल्टमधील स्कॅन केलेली सही वापरा.';

  @override
  String get docReadingDates => 'प्रमाणपत्रावरील तारखा वाचत आहे…';

  @override
  String get docDatesFound => 'प्रमाणपत्रावरून वाचलेल्या तारखा';

  @override
  String docFoundValidPrinted(String date) {
    return '$date पर्यंत वैध (त्यावर छापलेले)';
  }

  @override
  String get docDatesCheck => 'प्रमाणपत्राशी ताडून पाहा.';

  @override
  String get docDatesOk => 'बरोबर';

  @override
  String get docDatesChange => 'तारीख बदला';

  @override
  String get docIssueNotRead =>
      'दिल्याची तारीख वाचता आली नाही. प्रमाणपत्रावर छापलेली तारीख निवडा.';

  @override
  String docValidTillEstimate(String date) {
    return '$date पर्यंत वैध (अंदाज)';
  }

  @override
  String get docValidityEstimateNote =>
      'वैधता छापलेली नाही, म्हणून दिल्याच्या आर्थिक वर्षापर्यंत धरली आहे. प्रत्येक परीक्षेची सूचना कोणत्या तारखेनंतरचे प्रमाणपत्र चालेल ते सांगते: ती तपासा.';

  @override
  String get docReadDates => 'प्रमाणपत्रावरून तारखा वाचा';

  @override
  String get toolPhotoMaker => 'पासपोर्ट आणि स्टॅम्प फोटो मेकर';

  @override
  String get toolPhotoMakerSub => 'क्रॉप, पांढरी पार्श्वभूमी, एडिट, सही जोडा';

  @override
  String get makerTabCrop => 'क्रॉप';

  @override
  String get makerTabAdjust => 'सुधारा';

  @override
  String get makerTabBackground => 'पार्श्वभूमी';

  @override
  String get makerTabExtras => 'अधिक';

  @override
  String get makerCropHint => 'चेहरा चौकटीत आणण्यासाठी फोटो ओढा आणि पिंच करा.';

  @override
  String get makerRotate => 'फिरवा';

  @override
  String get makerFlip => 'उलटा करा';

  @override
  String get makerStraighten => 'सरळ करा';

  @override
  String get makerReset => 'रीसेट';

  @override
  String get adjExposure => 'एक्सपोजर';

  @override
  String get adjBrilliance => 'ब्रिलियन्स';

  @override
  String get adjBrightness => 'प्रकाश';

  @override
  String get adjContrast => 'कॉन्ट्रास्ट';

  @override
  String get adjHighlights => 'हायलाइट्स';

  @override
  String get adjShadows => 'सावल्या';

  @override
  String get adjSaturation => 'रंग गडदपणा';

  @override
  String get adjWarmth => 'उबदारपणा';

  @override
  String get bgOriginal => 'जसे आहे';

  @override
  String get bgWhite => 'पांढरा';

  @override
  String get bgOffWhite => 'फिकट पांढरा';

  @override
  String get bgLightBlue => 'फिकट निळा';

  @override
  String get bgLightGrey => 'फिकट राखाडी';

  @override
  String get bgFinding => 'फोटोमध्ये तुम्हाला शोधत आहे…';

  @override
  String get bgNeedsDownload =>
      'बॅकग्राउंड टूल एकदा Google Play services मधून डाउनलोड होते. इंटरनेट सुरू करा, एक मिनिट थांबा आणि पुन्हा प्रयत्न करा.';

  @override
  String get bgNoPerson =>
      'या फोटोमध्ये व्यक्ती सापडली नाही. चेहरा आणि खांदे असलेला फोटो वापरा.';

  @override
  String get bgHint =>
      'हे तुमच्या फोनवरच होते. केसांच्या कडा तपासा. बहुतेक सूचना साधी पांढरी किंवा फिकट पार्श्वभूमी मागतात.';

  @override
  String get borderLabel => 'बॉर्डर';

  @override
  String get borderNone => 'नाही';

  @override
  String get borderBlack => 'काळी रेषा';

  @override
  String get borderGrey => 'राखाडी रेषा';

  @override
  String get makerNameLabel => 'नाव';

  @override
  String get makerDateLabel => 'तारीख';

  @override
  String get makerSignature => 'फोटोखाली माझी सही जोडा';

  @override
  String get makerSigVault => 'वॉल्टमधील सही';

  @override
  String get makerSigPick => 'इमेज निवडा';

  @override
  String get makerSigNone =>
      'वॉल्टमध्ये अजून सही नाही. इमेज निवडा, किंवा ई-सही वापरून तयार करा.';

  @override
  String get makerUseVault => 'वॉल्टमध्ये माझा फोटो म्हणून ठेवा';

  @override
  String get makerPrint => 'A4 वर प्रिंट करा';

  @override
  String get printFromMade => 'ExamKit मध्ये बनवलेले';

  @override
  String get printNoneMade => 'अजून फोटो बनवलेला नाही. आधी फोटो मेकर वापरा.';

  @override
  String get printReadyMade =>
      'आधीच आकारात बनवलेला: न कापता जसा आहे तसा प्रिंट होईल.';

  @override
  String get unlockApp => 'ExamKit उघडा';

  @override
  String get enterPin => 'तुमचा PIN टाका';

  @override
  String get wrongPin => 'चुकीचा PIN';

  @override
  String tooManyTries(int seconds) {
    return 'खूप प्रयत्न झाले. $seconds सेकंद थांबा';
  }

  @override
  String get setPin => 'PIN सेट करा';

  @override
  String get choosePin => '4 अंकी PIN निवडा';

  @override
  String get enterPinAgain => 'PIN पुन्हा टाका';

  @override
  String get pinsDidNotMatch => 'PIN जुळले नाहीत. पुन्हा सुरू करा.';

  @override
  String get toolSignPdf => 'PDF वर सही करा';

  @override
  String get toolSignPdfSub => 'फॉर्म किंवा घोषणापत्रावर तुमची सही लावा';

  @override
  String get signPdfHint =>
      'PDF उघडा, मग ज्या पानांवर गरज आहे तिथे सही लावा. सर्व काही तुमच्या फोनमध्येच राहते.';

  @override
  String get signPdfNoSignature =>
      'अजून सही नाही. एक काढा, किंवा तुमच्या सहीचा फोटो वापरा.';

  @override
  String get signPdfUsingVault =>
      'व्हॉल्टमध्ये सेव्ह केलेली सही वापरली जात आहे';

  @override
  String get signPdfUsingPicked => 'तुम्ही निवडलेली सही वापरली जात आहे';

  @override
  String get signPdfDraw => 'सही काढा';

  @override
  String get signPdfPickImage => 'फोटो वापरा';

  @override
  String signPdfPageOf(int n, int total) {
    return 'पान $n / $total';
  }

  @override
  String get signPdfPlaceHere => 'या पानावर सही करा';

  @override
  String get signPdfRemove => 'या पानावरून काढा';

  @override
  String get signPdfDragHint =>
      'सही ओढून योग्य जागी ठेवा. आकार बदलण्यासाठी स्लायडर वापरा.';

  @override
  String get signPdfSize => 'आकार';

  @override
  String signPdfSignedPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पानांवर सही',
      one: '1 पानावर सही',
      zero: 'अजून कोणत्याही पानावर सही नाही',
    );
    return '$_temp0';
  }

  @override
  String get signPdfSave => 'सही केलेली PDF सेव्ह करा';

  @override
  String get signPdfNothingPlaced => 'आधी किमान एका पानावर सही लावा.';

  @override
  String get signedPdf => 'सही केलेली PDF';

  @override
  String get signPdfNote =>
      'सही केलेली पाने चित्र म्हणून सेव्ह होतात; बाकी पाने जशी होती तशीच राहतात.';

  @override
  String get toolMaskAadhaar => 'मास्क्ड आधार';

  @override
  String get toolMaskAadhaarSub => 'शेअर करण्यापूर्वी पहिले 8 अंक लपवा';

  @override
  String get maskHint =>
      'आधारचा फोटो किंवा ई-आधार PDF निवडा. पहिले 8 अंक तुमच्या फोनवरच लपवले जातात; काहीही अपलोड होत नाही.';

  @override
  String get maskPickPhoto => 'आधारचा फोटो';

  @override
  String get maskPickPdf => 'ई-आधार PDF';

  @override
  String get maskFromVault => 'व्हॉल्टमधून';

  @override
  String get maskFinding => 'आधार क्रमांक शोधत आहे…';

  @override
  String get maskFoundNone =>
      'आधार क्रमांक सापडला नाही. चित्रावर बोट ओढून स्वतः झाका.';

  @override
  String maskFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जागा लपवल्या.',
      one: '1 जागा लपवली.',
    );
    return '$_temp0 क्रमांक प्रत्येक ठिकाणी झाकला आहे का ते तपासा.';
  }

  @override
  String get maskEditHint =>
      'काळा बॉक्स जोडण्यासाठी चित्रावर बोट ओढा. काढण्यासाठी बॉक्सवर टॅप करा.';

  @override
  String get maskQrNote =>
      'QR कोड लपवलेला नाही. जुन्या आधार कार्डमध्ये त्यात पूर्ण क्रमांक असतो, म्हणून शंका असल्यास तोही झाका.';

  @override
  String get maskMake => 'मास्क्ड प्रत बनवा';

  @override
  String get sharedFileUnreadable =>
      'ही फाइल उघडता आली नाही. आधी ती फोनमध्ये सेव्ह करा, मग पुन्हा प्रयत्न करा.';

  @override
  String get fileDownloading =>
      'फाइल आणत आहे… Google Drive मधील फाइल्स आधी डाउनलोड होतात.';

  @override
  String get docChooseFile => 'फाइल निवडा (PDF किंवा फोटो)';

  @override
  String get imageChooseFile => 'फाइल निवडा (Drive किंवा फोन)';

  @override
  String jobAdvtNo(String no) {
    return 'जाहिरात क्र. $no';
  }

  @override
  String get jobPay => 'वेतन';

  @override
  String get jobTypePermanent => 'कायम';

  @override
  String get jobTypeContract => 'कंत्राटी';

  @override
  String get jobTypeApprentice => 'शिकाऊ उमेदवारी';

  @override
  String noticeUpdatedOn(String date) {
    return '$date रोजी बदलले';
  }

  @override
  String get noticeUpdatedBy =>
      'नंतरच्या सूचनेने बदलले. दाखवलेल्या तारखांमध्ये बदल समाविष्ट आहे.';

  @override
  String noticeUpdates(String title) {
    return 'आधीच्या सूचनेत बदल: $title';
  }

  @override
  String get notAPdf => 'ही फाइल PDF नाही.';

  @override
  String get onPhone => 'फोनवर';

  @override
  String get statComplete => 'पूर्ण';

  @override
  String get statInProgress => 'सुरू आहे';

  @override
  String statFields(int filled, int total) {
    return '$filled/$total माहिती';
  }

  @override
  String get statReady => 'तयार';

  @override
  String statLeft(int n) {
    return '$n बाकी';
  }

  @override
  String get statAdded => 'जोडले';

  @override
  String get officialSourcesOnly => 'फक्त अधिकृत स्रोत';

  @override
  String homeMatchedTo(String goals) {
    return '$goals साठी';
  }

  @override
  String get examsHeaderSub => 'अधिकृत परीक्षा तारखा, आणि फोटो व सहीचे आकार.';

  @override
  String get toolsHeaderSub => 'फोटो, सही आणि PDF, प्रत्येक फॉर्मसाठी तयार.';

  @override
  String get searchTools => 'साधने शोधा';

  @override
  String get toolsAll => 'सर्व साधने';

  @override
  String get noToolFound => 'तुमच्या शोधाशी जुळणारे साधन नाही.';

  @override
  String get mostUsed => 'सर्वाधिक वापर';

  @override
  String vaultReadyOf(int ready, int total) {
    return '$total पैकी $ready तयार';
  }

  @override
  String get profileTapToEdit => 'बदलण्यासाठी टॅप करा';

  @override
  String get profileComplete => 'प्रोफाइल पूर्ण';

  @override
  String fieldsOf(int filled, int total) {
    return '$total पैकी $filled';
  }

  @override
  String get languageSheetSub => '6 भाषांमध्ये, इंटरनेटशिवाय';

  @override
  String get languageNote =>
      'मेन्यू आणि माहिती लगेच बदलते. तुमची सेव्ह केलेली प्रोफाइल इंग्रजीतच राहते, जसे सरकारी फॉर्मला लागते.';

  @override
  String get onPhoneTitle => 'तुमच्या फोनवर एन्क्रिप्ट होऊन राहते';

  @override
  String get onPhoneBody =>
      'तुमची प्रोफाइल आणि कागदपत्रे याच फोनवर एन्क्रिप्ट होऊन राहतात. बॅकअप सुरू केल्याशिवाय काहीही अपलोड होत नाही.';

  @override
  String get featBackupTitle => 'एन्क्रिप्टेड क्लाउड बॅकअप';

  @override
  String get featBackupSub => 'हवे असल्यास. नवीन फोनवर सर्व परत मिळवा.';

  @override
  String get featToolsTitle => 'फोटो, सही आणि PDF साधने';

  @override
  String get featToolsSub =>
      'अचूक KB मर्यादेपर्यंत आकार बदला आणि लहान करा, इंटरनेटशिवाय.';

  @override
  String get featRemindersTitle => 'शेवटच्या तारखेची आठवण';

  @override
  String get featRemindersSub =>
      'तुम्ही अर्ज केलेल्या परीक्षांच्या शेवटच्या तारखा.';

  @override
  String get showPassphrase => 'पासफ्रेज दाखवा किंवा लपवा';

  @override
  String filesSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेव्ह फाइल्स',
      one: '1 सेव्ह फाइल',
    );
    return '$_temp0 · $size';
  }

  @override
  String get searchFiles => 'सेव्ह फाइल्स शोधा';

  @override
  String get filterPhotos => 'फोटो';

  @override
  String get filterPdfs => 'PDF';

  @override
  String get fileDeleteNote => 'तुमच्या वॉल्टमधील मूळ कागदपत्र बदलणार नाही.';

  @override
  String get preview => 'पहा';

  @override
  String get sheetPreview => 'शीटचे पूर्वावलोकन';

  @override
  String get convertPickHint =>
      'फोनमधून कोणतीही इमेज निवडा आणि इंटरनेटशिवाय बदला.';

  @override
  String get viewPdf => 'PDF पहा';

  @override
  String get viewPhoto => 'फोटो पहा';

  @override
  String get fileUseActions => 'ही फाइल एडिट करा किंवा वापरा';

  @override
  String get fillUndoKeptDropdowns =>
      'पूर्ववत केले. ड्रॉप-डाउनमधील निवडी तशाच आहेत: गरज असल्यास स्वतः बदला.';

  @override
  String get examsFilterState => 'राज्य';

  @override
  String get examsFilterCategory => 'प्रकार';

  @override
  String get examsAllCategories => 'सर्व प्रकार';

  @override
  String get examsFilterMyGoals => 'माझी उद्दिष्टे';

  @override
  String get examsFilterAgeFits => 'माझ्या वयात बसणाऱ्या';

  @override
  String get examsFilterSizes => 'फोटो व सही साइज';

  @override
  String get examsStateHint =>
      'त्या राज्याच्या परीक्षा आणि अखिल भारतीय परीक्षा दिसतील.';

  @override
  String examsShowing(int shown, int total) {
    return '$total पैकी $shown परीक्षा';
  }

  @override
  String get examsClearFilters => 'फिल्टर काढा';

  @override
  String get examsHowTo => 'कसे शोधावे';

  @override
  String get examsTipTitle => '3 टप्प्यांत तुमची परीक्षा शोधा';

  @override
  String get examsTipStep1 =>
      'शोध बॉक्समध्ये परीक्षेचे किंवा संस्थेचे नाव लिहा, उदा. SSC CGL, BPSC किंवा teacher.';

  @override
  String get examsTipStep2 =>
      'तुमचे राज्य आणि प्रकार निवडा, किंवा फक्त तुम्ही तयारी करत असलेल्या परीक्षा पाहण्यासाठी माझी उद्दिष्टे दाबा.';

  @override
  String get examsTipStep3 =>
      'ज्या परीक्षांसाठी तुमचे वय कमी किंवा जास्त आहे त्या लपवण्यासाठी माझ्या वयात बसणाऱ्या दाबा. यासाठी प्रोफाइलमधील जन्मतारीख वापरली जाते.';

  @override
  String get examsTipOpen =>
      'मग परीक्षा उघडून तिच्या तारखा, वयोमर्यादा आणि फोटो व सहीचे साइज पाहा.';

  @override
  String get examsNoMatch =>
      'तुमच्या शोधाशी व फिल्टरशी जुळणारी परीक्षा नाही. छोटा शब्द लिहा किंवा फिल्टर काढा.';

  @override
  String get examsNeedDob =>
      'माझ्या वयात बसणाऱ्या वापरण्यासाठी प्रोफाइलमध्ये तुमची जन्मतारीख भरा.';

  @override
  String get examsNeedGoals =>
      'माझी उद्दिष्टे वापरण्यासाठी तुम्ही कशाची तयारी करत आहात ते निवडा.';

  @override
  String get examsAgeFits => 'वय बसते';

  @override
  String get examsAgeOver => 'वय जास्त';

  @override
  String get examsAgeUnder => 'वय कमी';

  @override
  String get appNextPlanned => 'फॉर्म अजून सबमिट झाला नाही';

  @override
  String get appNextPlannedBody =>
      'जिथे थांबलात तिथून पुढे सुरू ठेवा. नोंदणी क्रमांकाने लॉग इन करा: बहुतेक वेबसाइट अर्धवट भरलेला फॉर्म जपून ठेवतात.';

  @override
  String get appNextPlannedNoLink =>
      'ExamKit कडे या फॉर्मची लिंक नाही. सूचनेतून अधिकृत वेबसाइट उघडा आणि लॉग इन करून पुढे सुरू ठेवा.';

  @override
  String appClosedOn(String date) {
    return 'अर्ज $date रोजी बंद झाले';
  }

  @override
  String get appContinue => 'अर्ज पुढे सुरू ठेवा';

  @override
  String get appMarkSubmitted => 'मी सबमिट केला';

  @override
  String get appNextApplied => 'फॉर्म सबमिट झाला';

  @override
  String get appNextAppliedBody =>
      'तुमचा अर्ज क्रमांक आणि पुष्टी पान इथे ठेवा, म्हणजे परीक्षेच्या दिवशी सहज सापडतील.';

  @override
  String get appAddConfirmation => 'पुष्टी पान जोडा';

  @override
  String get appOpenWebsite => 'वेबसाइट उघडा';

  @override
  String get appNextAdmitCard => 'प्रवेशपत्र आले';

  @override
  String get appNextAdmitCardBody =>
      'तुमचे प्रवेशपत्र इथे ठेवा आणि परीक्षा केंद्र व हजर होण्याची वेळ तपासा.';

  @override
  String get appAddAdmitCard => 'प्रवेशपत्र जोडा';

  @override
  String get appNextAppeared => 'परीक्षा दिली';

  @override
  String get appNextAppearedBody =>
      'पुढे उत्तरतालिका आणि निकाल येतील. त्या तारखांना तुम्हाला आठवण करून दिली जाईल.';

  @override
  String get appNextResult => 'निकाल लागला';

  @override
  String get appNextResultBody => 'तुमच्या नोंदीसाठी निकाल खाली लिहून ठेवा.';

  @override
  String get appAddDate => 'तारीख जोडा';

  @override
  String get appNoDates =>
      'अजून तारखा नाहीत. अधिसूचनेतून तारखा जोडा, प्रत्येक तारखेआधी आठवण करून दिली जाईल.';

  @override
  String get profileActivity => 'तुमची हालचाल';

  @override
  String get profileAppsNone =>
      'ज्या परीक्षांसाठी अर्ज करता त्यांचा मागोवा घ्या';

  @override
  String get profileFilesSub => 'तुम्ही बनवलेले फोटो, सह्या आणि PDF';

  @override
  String get profileVaultSub => 'तुमची मूळ कागदपत्रे, याच फोनवर';

  @override
  String get profileNoticesSub =>
      'तुम्ही फॉलो करत असलेल्या परीक्षांच्या अधिकृत सूचना';

  @override
  String appDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'अर्जासाठी $days दिवस बाकी',
      one: 'अर्जासाठी 1 दिवस बाकी',
      zero: 'अर्जाचा शेवटचा दिवस: आज',
    );
    return '$_temp0';
  }

  @override
  String profileAppsSub(int active, int done) {
    return '$active सुरू · $done पूर्ण';
  }

  @override
  String get fTehsil => 'तहसील / तालुका / मंडळ';

  @override
  String get fPostOffice => 'पोस्ट ऑफिस';

  @override
  String get fPoliceStation => 'पोलीस ठाणे';

  @override
  String get fAreaType => 'ग्रामीण की शहरी भाग';

  @override
  String get fSchool => 'शाळेचे नाव';

  @override
  String get fCollege => 'महाविद्यालय / संस्था';

  @override
  String get fSubject => 'विषय / विशेषीकरण';

  @override
  String get fPassingMonth => 'उत्तीर्ण महिना';

  @override
  String get fPassingYearDegree =>
      'उत्तीर्ण वर्ष (शिक्षण सुरू असल्यास अपेक्षित)';

  @override
  String get optRural => 'ग्रामीण';

  @override
  String get optUrban => 'शहरी';

  @override
  String get docSignatureHindi => 'हिंदीत स्वाक्षरी';

  @override
  String get docSignatureHindiHint =>
      'फक्त काही राज्यांचे फॉर्म मागतात. साध्या पांढऱ्या कागदावर काळ्या पेनने हिंदीत सही करा';
}
