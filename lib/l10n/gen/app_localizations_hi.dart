// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get navHome => 'होम';

  @override
  String get navExams => 'परीक्षाएँ';

  @override
  String get navTools => 'टूल्स';

  @override
  String get navVault => 'वॉल्ट';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सेव करें';

  @override
  String get share => 'शेयर करें';

  @override
  String get saved => 'सेव हो गया';

  @override
  String get delete => 'हटाएँ';

  @override
  String get add => 'जोड़ें';

  @override
  String get replace => 'बदलें';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get ok => 'ठीक है';

  @override
  String get retake => 'फिर से लें';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get takePhoto => 'फ़ोटो लें';

  @override
  String get chooseFromGallery => 'गैलरी से चुनें';

  @override
  String get camera => 'कैमरा';

  @override
  String get gallery => 'गैलरी';

  @override
  String get doesNotMeetSpec => 'तय नियमों के अनुसार नहीं';

  @override
  String get checkFormat => 'फ़ॉर्मेट';

  @override
  String get checkDimensions => 'आकार (पिक्सेल)';

  @override
  String get checkFileSize => 'फ़ाइल साइज़';

  @override
  String checkNeeds(String value, String required) {
    return '$value (चाहिए $required)';
  }

  @override
  String get notJpg => 'JPG नहीं है';

  @override
  String get notAnImage => 'यह फ़ाइल सही इमेज नहीं है।';

  @override
  String specUnreachable(int maxKb) {
    return 'सबसे कम क्वालिटी पर भी इमेज $maxKb KB से बड़ी है।';
  }

  @override
  String get paddedNote =>
      'इमेज न्यूनतम साइज़ से छोटी थी, इसलिए तस्वीर बदले बिना फ़ाइल साइज़ न्यूनतम तक बढ़ाया गया।';

  @override
  String get chooseAPdf => 'PDF चुनें';

  @override
  String get chooseAnotherPdf => 'दूसरी PDF चुनें';

  @override
  String get couldNotOpenPdf => 'यह PDF नहीं खुल पाई।';

  @override
  String pageN(int n) {
    return 'पेज $n';
  }

  @override
  String pageProgress(int done, int total) {
    return 'पेज $done / $total';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेज',
      one: '1 पेज',
    );
    return '$_temp0';
  }

  @override
  String get dragToReorder => 'क्रम बदलने के लिए खींचें';

  @override
  String get language => 'भाषा';

  @override
  String get phoneLanguage => 'फ़ोन की भाषा';

  @override
  String get homeDataBanner =>
      'आपका डेटा सिर्फ़ इस फ़ोन में है। ऐप हटाने या फ़ोन खोने पर यह चला जाएगा। सुरक्षित रखने के लिए बैकअप फ़ाइल सेव करें।';

  @override
  String get backUp => 'बैकअप लें';

  @override
  String get homePrepareTitle => 'परीक्षा फ़ॉर्म तैयार करें';

  @override
  String get homePrepareSubtitle =>
      'फ़ोटो, हस्ताक्षर और बाकी फ़ाइलें बिल्कुल सही साइज़ में, और आपकी जानकारी कॉपी के लिए तैयार';

  @override
  String get homeComplete => 'पूरा';

  @override
  String get homeUploadsReady => 'फ़ोटो, हस्ताक्षर, अँगूठा, घोषणा';

  @override
  String get quickTools => 'झटपट टूल्स';

  @override
  String get couldNotLoadExams => 'परीक्षाएँ लोड नहीं हो पाईं।';

  @override
  String get searchExams =>
      'परीक्षा, संस्था या राज्य खोजें (जैसे SSC CGL, बिहार)';

  @override
  String get noExamFound =>
      'कोई परीक्षा नहीं मिली। किसी और साइज़ के लिए टूल्स → फ़ोटो रीसाइज़ करें इस्तेमाल करें।';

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
  String get notVerified => 'अभी आधिकारिक अधिसूचना से जाँचा नहीं गया';

  @override
  String get examNotFound => 'परीक्षा नहीं मिली';

  @override
  String get checkNotification => 'आधिकारिक अधिसूचना ज़रूर देखें';

  @override
  String get filesToUpload => 'अपलोड करने वाली फ़ाइलें';

  @override
  String addDocInVault(String doc) {
    return 'वॉल्ट में अपना $doc जोड़ें';
  }

  @override
  String get generateKit => 'परीक्षा किट बनाएँ';

  @override
  String get openOfficialSite => 'आधिकारिक वेबसाइट खोलें';

  @override
  String get formFieldsTitle => 'फ़ॉर्म की जानकारी: कॉपी करने के लिए टैप करें';

  @override
  String get formFieldsHelp =>
      'जानकारी आपकी प्रोफ़ाइल से ली गई है और इस फ़ॉर्म के हिसाब से तैयार है। फ़ॉर्म की ज़रूरत के अनुसार यह अंग्रेज़ी में रहती है।';

  @override
  String get notFilled => 'भरा नहीं है। प्रोफ़ाइल में जोड़ें';

  @override
  String copiedField(String field) {
    return 'कॉपी हुआ: $field';
  }

  @override
  String examKitTitle(String exam) {
    return '$exam किट';
  }

  @override
  String get examKit => 'परीक्षा किट';

  @override
  String get photoMayBeRejected => 'आपकी फ़ोटो रिजेक्ट हो सकती है';

  @override
  String get generating => 'बन रहा है…';

  @override
  String shareAllFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सभी $count फ़ाइलें शेयर करें',
      one: '1 फ़ाइल शेयर करें',
    );
    return '$_temp0';
  }

  @override
  String get generateAgain => 'फिर से बनाएँ';

  @override
  String addDocFirst(String doc) {
    return 'पहले वॉल्ट में अपना $doc जोड़ें';
  }

  @override
  String get openVault => 'वॉल्ट खोलें';

  @override
  String uploadFilesShareText(String exam) {
    return '$exam अपलोड फ़ाइलें';
  }

  @override
  String get vaultIntro =>
      'हर मूल दस्तावेज़ एक बार जोड़ें। हर परीक्षा की फ़ाइल इन्हीं से बनती है, और ये कभी नहीं बदलते।';

  @override
  String docSaved(String doc) {
    return '$doc सेव हो गया';
  }

  @override
  String get photoLooksGood => 'फ़ोटो सही है';

  @override
  String get checkYourPhoto => 'अपनी फ़ोटो जाँचें';

  @override
  String get photoAllGood =>
      'चेहरा मिला, सीधा है, आँखें खुली हैं, रोशनी और बैकग्राउंड ठीक है।';

  @override
  String get keepAnyway => 'फिर भी रखें';

  @override
  String addedOn(String date) {
    return '$date को जोड़ा';
  }

  @override
  String deleteDocTitle(String doc) {
    return '$doc हटाएँ?';
  }

  @override
  String get deleteDocBody => 'यह इस फ़ोन से हट जाएगा।';

  @override
  String get docPhoto => 'फ़ोटो';

  @override
  String get docPhotoHint =>
      'हाल की रंगीन फ़ोटो, सादा हल्का बैकग्राउंड, चेहरा साफ़ दिखे';

  @override
  String get docSignature => 'हस्ताक्षर';

  @override
  String get docSignatureHint =>
      'सादे सफ़ेद कागज़ पर काले पेन से साइन करें, अच्छी रोशनी में फ़ोटो लें';

  @override
  String get docLeftThumb => 'बाएँ अंगूठे का निशान';

  @override
  String get docLeftThumbHint =>
      'सफ़ेद कागज़ पर नीली या काली स्याही से अंगूठे का निशान';

  @override
  String get docDeclaration => 'हाथ से लिखा घोषणा-पत्र';

  @override
  String get docDeclarationHint =>
      'घोषणा का पाठ सफ़ेद कागज़ पर अंग्रेज़ी में हाथ से लिखें';

  @override
  String get ppNoFace => 'चेहरा नहीं मिला। अच्छी रोशनी में कैमरे की ओर देखें।';

  @override
  String get ppManyFaces => 'एक से ज़्यादा चेहरे हैं। फ़ोटो में सिर्फ़ आप हों।';

  @override
  String get ppTooSmall =>
      'चेहरा बहुत छोटा है। पास आएँ ताकि फ़ोटो में चेहरा बड़ा दिखे।';

  @override
  String get ppTurned => 'कैमरे की ओर सीधे देखें।';

  @override
  String get ppTilted => 'सिर सीधा रखें, झुका हुआ नहीं।';

  @override
  String get ppEyesClosed => 'आँखें बंद लग रही हैं। दोनों आँखें खुली रखें।';

  @override
  String get ppTooDark =>
      'चेहरा बहुत अँधेरे में है। खिड़की या तेज़ रोशनी की ओर मुँह करें।';

  @override
  String get ppTooBright =>
      'चेहरे पर बहुत ज़्यादा रोशनी है। सीधा फ़्लैश न लगाएँ।';

  @override
  String get ppBackground =>
      'बैकग्राउंड सादा और हल्का हो (सफ़ेद या हल्के रंग की दीवार)।';

  @override
  String get myProfile => 'मेरी प्रोफ़ाइल';

  @override
  String percentComplete(int pct) {
    return '$pct% पूरा';
  }

  @override
  String get profileIntro =>
      'इसे एक बार भरें। परीक्षा फ़ॉर्म यहीं से कॉपी होते हैं। फ़ॉर्म की तरह जानकारी अंग्रेज़ी में लिखें।';

  @override
  String filledOf(int filled, int total) {
    return '$total में से $filled भरे';
  }

  @override
  String sectionSaved(String section) {
    return '$section सेव हो गया';
  }

  @override
  String get tapToChoose => 'चुनने के लिए टैप करें';

  @override
  String get secPersonal => 'व्यक्तिगत';

  @override
  String get secFamily => 'परिवार';

  @override
  String get secContact => 'संपर्क';

  @override
  String get secAddress => 'पता';

  @override
  String get secCategory => 'वर्ग और आरक्षण';

  @override
  String get secIdentity => 'पहचान';

  @override
  String get secClass10 => 'कक्षा 10';

  @override
  String get secClass12 => 'कक्षा 12';

  @override
  String get secGraduation => 'स्नातक';

  @override
  String get secPhysical => 'शारीरिक';

  @override
  String get fFullName => 'पूरा नाम (10वीं के प्रमाणपत्र के अनुसार)';

  @override
  String get fFirstName => 'पहला नाम';

  @override
  String get fMiddleName => 'बीच का नाम';

  @override
  String get fLastName => 'उपनाम / सरनेम';

  @override
  String get fNameHindi => 'हिंदी में नाम (देवनागरी)';

  @override
  String get fDob => 'जन्म तिथि';

  @override
  String get fGender => 'लिंग';

  @override
  String get fMaritalStatus => 'वैवाहिक स्थिति';

  @override
  String get fNationality => 'राष्ट्रीयता';

  @override
  String get fFatherName => 'पिता का नाम';

  @override
  String get fMotherName => 'माता का नाम';

  @override
  String get fGuardianName => 'अभिभावक का नाम (यदि हो)';

  @override
  String get fMobile => 'मोबाइल नंबर';

  @override
  String get fAltMobile => 'दूसरा मोबाइल नंबर';

  @override
  String get fEmail => 'ईमेल';

  @override
  String get fAddrLine1 => 'मकान / गली';

  @override
  String get fAddrLine2 => 'मोहल्ला / गाँव';

  @override
  String get fCity => 'शहर / कस्बा';

  @override
  String get fDistrict => 'ज़िला';

  @override
  String get fState => 'राज्य';

  @override
  String get fPin => 'पिन कोड';

  @override
  String get fCategory => 'वर्ग';

  @override
  String get fPwd => 'दिव्यांग (PwD)';

  @override
  String get fPwdType => 'दिव्यांगता का प्रकार और प्रतिशत';

  @override
  String get fExServiceman => 'पूर्व सैनिक';

  @override
  String get fDomicileState => 'मूल निवास राज्य';

  @override
  String get fAadhaarLast4 => 'आधार (सिर्फ़ आखिरी 4 अंक)';

  @override
  String get fAadhaarHint => 'सिर्फ़ आखिरी 4 अंक सेव होते हैं';

  @override
  String get fBoard => 'बोर्ड';

  @override
  String get fRollNo => 'रोल नंबर';

  @override
  String get fPassingYear => 'पास होने का वर्ष';

  @override
  String get fPercent => 'प्रतिशत / CGPA';

  @override
  String get fStream => 'स्ट्रीम / विषय';

  @override
  String get fDegree => 'डिग्री';

  @override
  String get fUniversity => 'विश्वविद्यालय';

  @override
  String get fHeight => 'लंबाई (सेमी)';

  @override
  String get fIdMark1 => 'पहचान चिह्न 1';

  @override
  String get fIdMark2 => 'पहचान चिह्न 2';

  @override
  String get optMale => 'पुरुष';

  @override
  String get optFemale => 'महिला';

  @override
  String get optTransgender => 'ट्रांसजेंडर';

  @override
  String get optUnmarried => 'अविवाहित';

  @override
  String get optMarried => 'विवाहित';

  @override
  String get optDivorced => 'तलाकशुदा';

  @override
  String get optWidowed => 'विधवा / विधुर';

  @override
  String get optYes => 'हाँ';

  @override
  String get optNo => 'नहीं';

  @override
  String get optGeneral => 'सामान्य (UR)';

  @override
  String get toolResize => 'फ़ोटो का साइज़ बदलें';

  @override
  String get toolResizeSub => 'px या cm में कोई भी साइज़, KB सीमा के अंदर';

  @override
  String get toolImagesToPdf => 'फ़ोटो से PDF';

  @override
  String get toolImagesToPdfSub => 'पेज स्कैन करें या फ़ोटो चुनें';

  @override
  String get toolIdCopy => 'पहचान पत्र की कॉपी';

  @override
  String get toolIdCopySub => 'आगे और पीछे एक A4 पर';

  @override
  String get toolMerge => 'PDF जोड़ें';

  @override
  String get toolMergeSub => 'फ़ाइलें किसी भी क्रम में जोड़ें';

  @override
  String get toolOrganise => 'PDF के पेज बदलें';

  @override
  String get toolOrganiseSub => 'हटाएँ, क्रम बदलें, घुमाएँ';

  @override
  String get toolCompress => 'PDF छोटी करें';

  @override
  String get toolCompressSub => '200 KB जैसे साइज़ तक छोटा करें';

  @override
  String get toolPdfToImages => 'PDF से इमेज';

  @override
  String get toolPdfToImagesSub => 'हर पेज JPG में सेव करें';

  @override
  String get pickPhotoToResize => 'साइज़ बदलने के लिए फ़ोटो चुनें';

  @override
  String get pickPhoto => 'फ़ोटो चुनें';

  @override
  String get changePhoto => 'फ़ोटो बदलें';

  @override
  String get pixels => 'पिक्सेल';

  @override
  String get centimetres => 'सेंटीमीटर';

  @override
  String get widthCm => 'चौड़ाई (cm)';

  @override
  String get widthPx => 'चौड़ाई (px)';

  @override
  String get heightCm => 'ऊँचाई (cm)';

  @override
  String get heightPx => 'ऊँचाई (px)';

  @override
  String get keepProportions => 'अनुपात बनाए रखने के लिए एक खाली छोड़ें।';

  @override
  String get minKb => 'न्यूनतम KB';

  @override
  String get maxKb => 'अधिकतम KB';

  @override
  String get thisIsA => 'यह है';

  @override
  String get kindAnyPhoto => 'कोई भी फ़ोटो (बिना सफ़ाई)';

  @override
  String get kindPassport => 'पासपोर्ट फ़ोटो';

  @override
  String get kindSignature => 'हस्ताक्षर / अंगूठा (कागज़ सफ़ेद करें)';

  @override
  String get resizeButton => 'साइज़ बदलें';

  @override
  String get resizedPhoto => 'नए साइज़ की फ़ोटो';

  @override
  String originalInfo(int w, int h) {
    return 'मूल: $w×$h px';
  }

  @override
  String get errMaxKb => 'न्यूनतम से बड़ा अधिकतम KB डालें';

  @override
  String get errCmNeeded => 'चौड़ाई और ऊँचाई cm में डालें';

  @override
  String get scanDocuments => 'दस्तावेज़ स्कैन करें';

  @override
  String get scannerUnavailable =>
      'इस फ़ोन पर डॉक्यूमेंट स्कैनर उपलब्ध नहीं है।';

  @override
  String get addPagesHint => 'कैमरे से या गैलरी से पेज जोड़ें';

  @override
  String get fileName => 'फ़ाइल का नाम';

  @override
  String get pageSize => 'पेज साइज़';

  @override
  String get pageSizeFit => 'इमेज के बराबर';

  @override
  String get createPdf => 'PDF बनाएँ';

  @override
  String get pdfReady => 'PDF तैयार है';

  @override
  String get idCopyIntro =>
      'कार्ड को गहरे रंग की सतह पर रखकर फ़ोटो लें, कार्ड फ़्रेम में ज़्यादातर जगह भरे। PDF में दोनों तरफ़ असली साइज़ में एक A4 पर छपेंगी।';

  @override
  String get tapToAddFront => 'आगे का हिस्सा जोड़ने के लिए टैप करें';

  @override
  String get tapToAddBack => 'पीछे का हिस्सा जोड़ने के लिए टैप करें';

  @override
  String get createA4Copy => 'A4 कॉपी बनाएँ';

  @override
  String get idCopyReady => 'पहचान पत्र की कॉपी प्रिंट के लिए तैयार';

  @override
  String get addPdfs => 'PDF जोड़ें';

  @override
  String get mergeHint => 'जोड़ने के लिए दो या ज़्यादा PDF लें';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें',
      one: '1 फ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String get mergeButton => 'एक PDF में जोड़ें';

  @override
  String get mergedPdf => 'जोड़ी गई PDF';

  @override
  String get couldNotOpenFile => 'एक फ़ाइल नहीं खुल पाई।';

  @override
  String get openAPdf => 'PDF खोलें';

  @override
  String get openAnotherPdf => 'दूसरी PDF खोलें';

  @override
  String get organiseHint => 'पेज हटाने, क्रम बदलने या घुमाने के लिए PDF खोलें';

  @override
  String pagesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेज रखे',
      one: '1 पेज रखा',
    );
    return '$_temp0';
  }

  @override
  String pagesRemoved(int count) {
    return '$count हटाए';
  }

  @override
  String get rotate => 'घुमाएँ';

  @override
  String get removePage => 'पेज हटाएँ';

  @override
  String get saveNewPdf => 'नई PDF सेव करें';

  @override
  String get editedPdf => 'बदली गई PDF';

  @override
  String get compressing => 'छोटा किया जा रहा है…';

  @override
  String get enterTarget => 'लक्ष्य साइज़ डालें';

  @override
  String couldNotReachTarget(String target, String size) {
    return '$target से कम नहीं हो पाया। यह सबसे छोटा संभव साइज़ है ($size)। और छोटा करने के लिए पेज हटाएँ।';
  }

  @override
  String get alreadySmall =>
      'यह PDF पहले से छोटी है; और छोटी नहीं हुई। मूल फ़ाइल इस्तेमाल करें।';

  @override
  String get compressHint => 'छोटा करने के लिए PDF चुनें';

  @override
  String get targetSize => 'लक्ष्य साइज़';

  @override
  String get level => 'स्तर';

  @override
  String get under => 'इससे कम';

  @override
  String get compression => 'कम्प्रेशन';

  @override
  String get compressNote =>
      'पेज इमेज के रूप में सेव होते हैं, इसलिए टेक्स्ट सेलेक्ट नहीं होगा। स्कैन, प्रमाणपत्र और मार्कशीट के लिए ठीक है।';

  @override
  String get compressButton => 'छोटा करें';

  @override
  String get compressedPdf => 'छोटी की गई PDF';

  @override
  String tryingLevel(String level) {
    return 'कोशिश: $level…';
  }

  @override
  String get levelLight => 'हल्का';

  @override
  String get levelMedium => 'मध्यम';

  @override
  String get levelStrong => 'ज़्यादा';

  @override
  String get levelSmallest => 'सबसे छोटा';

  @override
  String get pdfToImagesHint => 'पेज JPG इमेज में सेव करने के लिए PDF चुनें';

  @override
  String get qualitySmall => 'छोटा';

  @override
  String get qualityNormal => 'सामान्य';

  @override
  String get qualitySharp => 'साफ़';

  @override
  String get convertToJpg => 'JPG में बदलें';

  @override
  String shareAllImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सभी $count इमेज शेयर करें',
      one: '1 इमेज शेयर करें',
    );
    return '$_temp0';
  }

  @override
  String get onlyPhotosAndPdfs => 'ExamKit में सिर्फ़ फ़ोटो और PDF खुलती हैं';

  @override
  String makePdfOfPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोटो की PDF बनाएँ',
      one: '1 फ़ोटो की PDF बनाएँ',
    );
    return '$_temp0';
  }

  @override
  String get saveToVault => 'वॉल्ट में सेव करें';

  @override
  String get removeOrReorderPages => 'पेज हटाएँ या क्रम बदलें';

  @override
  String get savePagesAsImages => 'पेज इमेज के रूप में सेव करें';

  @override
  String get mergeWithOthers => 'दूसरी PDF के साथ जोड़ें';

  @override
  String mergeNPdfs(int count) {
    return '$count PDF जोड़ें';
  }

  @override
  String get whatToDo => 'आप क्या करना चाहते हैं?';

  @override
  String get saveThisPhotoAs => 'इस फ़ोटो को इस रूप में सेव करें';

  @override
  String savedToVault(String doc) {
    return '$doc वॉल्ट में सेव हुआ';
  }

  @override
  String get appLockOn => 'ऐप लॉक चालू है';

  @override
  String get setBackupPassphrase => 'बैकअप पासफ़्रेज़ सेट करें';

  @override
  String get backupPassphrase => 'बैकअप पासफ़्रेज़';

  @override
  String get passphraseWarning =>
      'रीस्टोर करने के लिए इसकी ज़रूरत होगी। भूल जाने पर बैकअप कोई नहीं खोल पाएगा, हम भी नहीं।';

  @override
  String get passphrase => 'पासफ़्रेज़';

  @override
  String get repeatPassphrase => 'पासफ़्रेज़ दोबारा लिखें';

  @override
  String get useAtLeast8 => 'कम से कम 8 अक्षर रखें';

  @override
  String get passphrasesDontMatch => 'दोनों पासफ़्रेज़ मेल नहीं खाते';

  @override
  String get backupReady => 'बैकअप फ़ाइल तैयार है';

  @override
  String get backupKeepNote =>
      'इसे इस फ़ोन के अलावा कहीं और रखें: Google Drive, ख़ुद को ईमेल, या पेन ड्राइव। यह आपके पासफ़्रेज़ से सुरक्षित है।';

  @override
  String get backupFailed => 'बैकअप नहीं हो पाया।';

  @override
  String get replaceDataTitle => 'इस फ़ोन का डेटा बदलें?';

  @override
  String replaceDataBody(int count) {
    return 'आपकी प्रोफ़ाइल और वॉल्ट के $count दस्तावेज़ इस बैकअप वालों से बदल जाएँगे।';
  }

  @override
  String get restore => 'रीस्टोर करें';

  @override
  String get restored => 'रीस्टोर हो गया';

  @override
  String get deleteAllTitle => 'मेरा सारा डेटा हटाएँ?';

  @override
  String get deleteAllBody =>
      'आपकी प्रोफ़ाइल, वॉल्ट के दस्तावेज़, बनी हुई फ़ाइलें और ऐप लॉक इस फ़ोन से हट जाएँगे। इसे वापस नहीं लाया जा सकता।';

  @override
  String get deleteEverything => 'सब कुछ हटाएँ';

  @override
  String get allDataDeleted => 'सारा डेटा हट गया';

  @override
  String get secSecurity => 'सुरक्षा';

  @override
  String get appLock => 'ऐप लॉक';

  @override
  String get appLockSub =>
      'ऐप खुलने पर PIN माँगे। हाल के ऐप्स में ऐप छिपाए और स्क्रीनशॉट रोके।';

  @override
  String get unlockFingerprint => 'फ़िंगरप्रिंट से खोलें';

  @override
  String get dataEncrypted => 'आपका डेटा एन्क्रिप्टेड है';

  @override
  String get dataEncryptedSub =>
      'प्रोफ़ाइल और वॉल्ट इस फ़ोन पर एन्क्रिप्ट होकर रहते हैं, जिसकी चाबी सिर्फ़ इसी फ़ोन में है।';

  @override
  String get secBackup => 'बैकअप';

  @override
  String get saveBackupFile => 'बैकअप फ़ाइल सेव करें';

  @override
  String get saveBackupFileSub =>
      'आपके चुने पासफ़्रेज़ से सुरक्षित। किसी भी फ़ोन पर रीस्टोर करें।';

  @override
  String get restoreBackup => 'बैकअप फ़ाइल से रीस्टोर करें';

  @override
  String get checkExamUpdates => 'परीक्षा अपडेट देखें';

  @override
  String get checkExamUpdatesSub =>
      'सभी परीक्षाओं के नए अपलोड साइज़ डाउनलोड करें';

  @override
  String get secPrivacy => 'गोपनीयता';

  @override
  String get deleteAllData => 'मेरा सारा डेटा हटाएँ';

  @override
  String get wrongPassphrase => 'पासफ़्रेज़ गलत है, या फ़ाइल बदली गई है।';

  @override
  String get notABackup => 'यह ExamKit की बैकअप फ़ाइल नहीं है।';

  @override
  String get updNotConfigured => 'इस वर्ज़न में परीक्षा अपडेट चालू नहीं हैं।';

  @override
  String get updUnreachable => 'अपडेट सर्वर से जुड़ नहीं पाए।';

  @override
  String updUpToDate(int count) {
    return 'परीक्षा साइज़ अपडेटेड हैं ($count परीक्षाएँ)।';
  }

  @override
  String updUpdated(int count) {
    return 'अपडेट हुआ: $count परीक्षाएँ।';
  }

  @override
  String get updFailed => 'अपडेट नहीं हुआ। अभी के परीक्षा साइज़ ही रहेंगे।';

  @override
  String get account => 'खाता';

  @override
  String get accountsOff =>
      'ऐप के इस वर्ज़न में साइन-इन चालू नहीं है। बाकी सब बिना खाते के चलता है।';

  @override
  String get signInTitle => 'Google से साइन इन करें';

  @override
  String get signInWhy =>
      'वैकल्पिक। साइन इन करने पर आप अपनी प्रोफ़ाइल और वॉल्ट का क्लाउड पर बैकअप ले सकते हैं और नए फ़ोन पर वापस ला सकते हैं। बाकी सब बिना खाते के चलता है।';

  @override
  String get loginTooMany =>
      'बहुत ज़्यादा कोशिशें हुईं। कुछ देर बाद फिर कोशिश करें।';

  @override
  String get noInternet => 'कनेक्ट नहीं हो पाया। अपना इंटरनेट कनेक्शन देखें।';

  @override
  String get somethingWrong => 'कुछ गड़बड़ हुई। फिर से कोशिश करें।';

  @override
  String signedInAs(String name) {
    return '$name से साइन इन है';
  }

  @override
  String get cloudBackup => 'क्लाउड बैकअप';

  @override
  String get cloudBackupExplain =>
      'अपलोड से पहले आपका डेटा इसी फ़ोन पर आपके पासफ़्रेज़ से एन्क्रिप्ट होता है। इसे कोई और नहीं पढ़ सकता, हम भी नहीं। इसके बाद, ऐप से बाहर जाने पर बदलावों का बैकअप अपने-आप होता है।';

  @override
  String get turnOnCloudBackup => 'क्लाउड बैकअप चालू करें';

  @override
  String lastBackup(String time) {
    return 'पिछला बैकअप: $time';
  }

  @override
  String get notBackedUpYet => 'अभी तक बैकअप नहीं हुआ';

  @override
  String get backUpNow => 'अभी बैकअप लें';

  @override
  String get backedUp => 'बैकअप हो गया';

  @override
  String get nothingToBackUp =>
      'अभी बैकअप के लिए कुछ नहीं है। पहले प्रोफ़ाइल भरें या दस्तावेज़ जोड़ें।';

  @override
  String get cloudFoundTitle => 'बैकअप मिला';

  @override
  String cloudFoundBody(String date) {
    return '$date का क्लाउड बैकअप मौजूद है। इसे इस फ़ोन पर रीस्टोर करें? इस फ़ोन की प्रोफ़ाइल और वॉल्ट बदल जाएँगे।';
  }

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get restoreFromCloud => 'क्लाउड बैकअप से रीस्टोर करें';

  @override
  String get stopCloudBackup => 'इस फ़ोन से बैकअप बंद करें';

  @override
  String get deleteCloudCopy => 'क्लाउड बैकअप हटाएँ';

  @override
  String get deleteCloudCopyBody =>
      'क्लाउड में रखी एन्क्रिप्टेड कॉपी हट जाएगी। इस फ़ोन का डेटा वैसा ही रहेगा।';

  @override
  String get cloudCopyDeleted => 'क्लाउड बैकअप हट गया';

  @override
  String get signOut => 'साइन आउट करें';

  @override
  String get signOutBody =>
      'आपका डेटा इस फ़ोन पर रहेगा। दोबारा साइन इन करने तक क्लाउड बैकअप बंद रहेगा।';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get deleteAccountBody =>
      'आपका क्लाउड बैकअप और खाता हट जाएँगे। इस फ़ोन का डेटा वैसा ही रहेगा।';

  @override
  String get accountDeleted => 'खाता हट गया';

  @override
  String get cloudNotFound => 'इस नंबर का कोई क्लाउड बैकअप नहीं मिला।';

  @override
  String get cloudNeedsLogin =>
      'सुरक्षा के लिए, साइन आउट करके फिर साइन इन करें, फिर खाता हटाएँ।';

  @override
  String get accountCardSignedOut => 'क्लाउड पर बैकअप लें';

  @override
  String get accountCardSignedOutSub =>
      'Google से साइन इन करें, ताकि फ़ोन खोने पर डेटा न खोए';

  @override
  String get toolMyFiles => 'मेरी फ़ाइलें';

  @override
  String get toolMyFilesSub => 'आपकी बनाई हर फ़ाइल, फिर से शेयर के लिए तैयार';

  @override
  String get toolAge => 'आयु पात्रता';

  @override
  String get toolAgeSub => 'छूट के साथ आयु सीमा जाँचें';

  @override
  String get toolPhotoSheet => 'A4 पर फ़ोटो प्रिंट करें';

  @override
  String get toolPhotoSheetSub => 'जितनी कॉपी चाहिए, असली साइज़ में';

  @override
  String get noFilesYet =>
      'आपकी बनाई फ़ाइलें यहाँ दिखेंगी: परीक्षा किट, PDF और रीसाइज़ की गई फ़ोटो।';

  @override
  String filesKeptNote(int days) {
    return 'फ़ाइलें इस फ़ोन पर $days दिन रहती हैं। ज़्यादा समय रखने के लिए सेव करें।';
  }

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String get deleteFileTitle => 'यह फ़ाइल हटाएँ?';

  @override
  String get fileDeleted => 'फ़ाइल हट गई';

  @override
  String get open => 'खोलें';

  @override
  String get openProfile => 'प्रोफ़ाइल खोलें';

  @override
  String get ageNoDob => 'पहले प्रोफ़ाइल में अपनी जन्म तिथि जोड़ें।';

  @override
  String get cutoffDate => 'आयु इस तारीख को गिनी जाएगी';

  @override
  String get minAgeLabel => 'न्यूनतम आयु';

  @override
  String get maxAgeLabel => 'अधिकतम आयु सीमा';

  @override
  String get maxAgeHelp =>
      'अधिसूचना की तरह: \"20–30 वर्ष\" के लिए 30 डालें। ऊपर की तारीख को आपकी आयु 30 पूरी नहीं होनी चाहिए।';

  @override
  String ageOnDate(String date, int years, int months, int days) {
    return '$date को आपकी आयु $years वर्ष, $months महीने, $days दिन है।';
  }

  @override
  String get ageEligible => 'आप आयु सीमा के भीतर हैं';

  @override
  String get ageTooYoung => 'आप न्यूनतम आयु से कम हैं';

  @override
  String get ageTooOld => 'आप अधिकतम आयु सीमा से ऊपर हैं';

  @override
  String bornFrom(String date) {
    return '$date या उसके बाद जन्म';
  }

  @override
  String bornUntil(String date) {
    return '$date या उससे पहले जन्म';
  }

  @override
  String relaxationApplied(int years) {
    return 'आपके वर्ग या दिव्यांगता के लिए $years वर्ष की छूट शामिल है';
  }

  @override
  String get exServicemanNote =>
      'पूर्व सैनिकों को सेवा अवधि के अनुसार अतिरिक्त छूट मिलती है। अधिसूचना देखें।';

  @override
  String get ageDisclaimer =>
      'आयु सीमा और तारीखें हर बार बदलती हैं। आवेदन से पहले आधिकारिक अधिसूचना से पुष्टि करें।';

  @override
  String get checkAgeButton => 'जाँचें';

  @override
  String get photoSheetIntro =>
      'असली प्रिंट साइज़ में एक जैसी फ़ोटो का पेज बनाता है। 100% स्केल पर प्रिंट करें, \"पेज में फ़िट\" पर नहीं।';

  @override
  String get vaultPhoto => 'वॉल्ट की फ़ोटो';

  @override
  String get photoSizeLabel => 'फ़ोटो साइज़';

  @override
  String get sizePassport => 'पासपोर्ट (35×45 mm)';

  @override
  String get sizeStamp => 'स्टैम्प (25×35 mm)';

  @override
  String get sizeSquare => '2×2 इंच (51×51 mm)';

  @override
  String get paper => 'कागज़';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperPhoto => '4×6 इंच फ़ोटो प्रिंट';

  @override
  String get addNameDate => 'फ़ोटो के नीचे नाम और तारीख छापें';

  @override
  String get createSheet => 'प्रिंट शीट बनाएँ';

  @override
  String get sheetReady => 'प्रिंट शीट तैयार है';

  @override
  String get ageFemale => 'महिला अभ्यर्थी';

  @override
  String ageDomicile(String state) {
    return '$state का मूल निवासी';
  }

  @override
  String get ageDomicileHelp =>
      'आयु में छूट केवल राज्य के मूल निवासियों को मिलती है; बाकी पर सामान्य सीमा लागू होती है।';

  @override
  String get examsAll => 'सभी';

  @override
  String get examsNational => 'अखिल भारतीय';

  @override
  String get noUploadsToMake =>
      'ExamKit अभी इस परीक्षा की अपलोड फ़ाइलें नहीं बना सकता। ऊपर दिए नोट्स देखें।';

  @override
  String get docGroupExamUploads => 'परीक्षा फ़ॉर्म के लिए';

  @override
  String get docGroupIdentity => 'पहचान पत्र';

  @override
  String get docGroupEducation => 'शिक्षा';

  @override
  String get docGroupCategory => 'वर्ग और निवास';

  @override
  String get docGroupOther => 'अन्य';

  @override
  String docsAddedCount(int added, int total) {
    return '$total में से $added जोड़े गए';
  }

  @override
  String get docAadhaar => 'आधार कार्ड';

  @override
  String get docAadhaarHint =>
      'दोनों तरफ़। कुछ फ़ॉर्म आगे और पीछे दोनों एक साथ माँगते हैं।';

  @override
  String get docPan => 'पैन कार्ड';

  @override
  String get docPanHint => 'आगे की तरफ़';

  @override
  String get docVoterId => 'वोटर आईडी कार्ड';

  @override
  String get docVoterIdHint => 'दोनों तरफ़';

  @override
  String get docDrivingLicence => 'ड्राइविंग लाइसेंस';

  @override
  String get docDrivingLicenceHint => 'ड्राइवर पदों के लिए ज़रूरी';

  @override
  String get docClass10 => '10वीं की मार्कशीट / प्रमाण-पत्र';

  @override
  String get docClass10Hint =>
      'ज़्यादातर परीक्षाएँ जन्मतिथि सिर्फ़ इसी से मानती हैं';

  @override
  String get docClass12 => '12वीं की मार्कशीट / प्रमाण-पत्र';

  @override
  String get docClass12Hint => 'मार्कशीट और उत्तीर्ण प्रमाण-पत्र';

  @override
  String get docGraduation => 'स्नातक डिग्री / मार्कशीट';

  @override
  String get docGraduationHint =>
      'डिग्री या प्रोविज़नल प्रमाण-पत्र, और मार्कशीट';

  @override
  String get docPostGraduation => 'स्नातकोत्तर डिग्री / मार्कशीट';

  @override
  String get docPostGraduationHint => 'अगर है तो';

  @override
  String get docCaste => 'जाति प्रमाण-पत्र';

  @override
  String get docCasteHint =>
      'SC, ST या OBC। बिहार में: अति पिछड़ा वर्ग (अनुसूची-I) या पिछड़ा वर्ग (अनुसूची-II)।';

  @override
  String get docNclCentral => 'OBC-NCL प्रमाण-पत्र (केंद्र का प्रारूप)';

  @override
  String get docNclCentralHint =>
      'UPSC, SSC, बैंक, रेलवे और NTA परीक्षाओं के लिए: भारत सरकार का प्रारूप';

  @override
  String get docNclState => 'नॉन-क्रीमी लेयर प्रमाण-पत्र (राज्य का प्रारूप)';

  @override
  String get docNclStateHint =>
      'राज्य परीक्षाओं के लिए, जैसे बिहार में BC/EBC का नॉन-क्रीमी लेयर';

  @override
  String get docEwsCentral => 'EWS प्रमाण-पत्र (केंद्र का प्रारूप)';

  @override
  String get docEwsCentralHint =>
      'केंद्रीय परीक्षाओं के लिए भारत सरकार के प्रारूप में आय एवं संपत्ति प्रमाण-पत्र';

  @override
  String get docEwsState => 'EWS प्रमाण-पत्र (राज्य का प्रारूप)';

  @override
  String get docEwsStateHint =>
      'राज्य परीक्षाओं के लिए, आपके राज्य के प्रारूप में';

  @override
  String get docIncome => 'आय प्रमाण-पत्र';

  @override
  String get docIncomeHint => 'आपके तहसील, अंचल या प्रखंड कार्यालय से जारी';

  @override
  String get docDomicile => 'निवास / अधिवास प्रमाण-पत्र';

  @override
  String get docDomicileHint => 'राज्य के आरक्षण और आयु छूट के लिए ज़रूरी';

  @override
  String get docDisability => 'दिव्यांगता प्रमाण-पत्र (UDID)';

  @override
  String get docDisabilityHint => 'PwBD आरक्षण और आयु छूट के लिए';

  @override
  String get docOther => 'अन्य दस्तावेज़';

  @override
  String get docOtherHint =>
      'भूतपूर्व सैनिक, NCC, खेल, पर्वतीय क्षेत्र या कोई अन्य प्रमाण-पत्र';

  @override
  String get docRenewYearly =>
      'आमतौर पर चालू वित्तीय वर्ष में जारी होना चाहिए। अधिसूचना देखें।';

  @override
  String get docScanPages => 'पेज स्कैन करके एक PDF बनाएँ';

  @override
  String get docChoosePdf => 'PDF चुनें';

  @override
  String get docView => 'देखें';

  @override
  String get docMakeSmaller => 'छोटा करें';

  @override
  String get saveThisFileAs => 'इस फ़ाइल को इस रूप में सेव करें';

  @override
  String docIssuedOn(String date) {
    return '$date को जारी';
  }

  @override
  String get docSetIssueDate => 'जारी होने की तारीख़ डालें';

  @override
  String get docIssueDatePrompt => 'प्रमाण-पत्र पर छपी तारीख़';

  @override
  String docIssuedBeforeFy(String date) {
    return '$date से पहले जारी हुआ है, इसलिए नई अधिसूचनाओं के लिए पुराना हो सकता है। अधिसूचना देखें।';
  }

  @override
  String get docNoIssueDate =>
      'पुराना होने पर चेतावनी पाने के लिए जारी होने की तारीख़ डालें।';

  @override
  String docsOutdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पुराने हो सकते हैं',
      one: '1 पुराना हो सकता है',
    );
    return '$_temp0';
  }

  @override
  String docFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें',
      one: '1 फ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String docFileN(int n) {
    return 'फ़ाइल $n';
  }

  @override
  String get docAddAnother => 'एक और फ़ाइल जोड़ें';

  @override
  String get docCombinePdf => 'सबको एक PDF में जोड़ें';

  @override
  String get docMoveUp => 'ऊपर ले जाएँ';

  @override
  String get docMoveDown => 'नीचे ले जाएँ';

  @override
  String get docDragToReorder => 'क्रम बदलने के लिए खींचें';

  @override
  String get editPage => 'पेज एडिट करें';

  @override
  String get done => 'हो गया';

  @override
  String get dragCornersHint => 'कोनों को खींचकर दस्तावेज़ के किनारों पर रखें';

  @override
  String get edgesNotFound =>
      'किनारे नहीं मिले। कोनों को खुद खींचकर दस्तावेज़ पर रखें।';

  @override
  String get autoDetectEdges => 'किनारे अपने आप ढूँढें';

  @override
  String get wholePhoto => 'पूरी फ़ोटो';

  @override
  String get cropTab => 'क्रॉप';

  @override
  String get filterTab => 'फ़िल्टर';

  @override
  String get filterOriginal => 'मूल';

  @override
  String get filterEnhanced => 'साफ़ रंगीन';

  @override
  String get filterGrayscale => 'ग्रे';

  @override
  String get filterBlackWhite => 'ब्लैक एंड व्हाइट';

  @override
  String get scanWithCamera => 'कैमरे से स्कैन करें';

  @override
  String get scanWithCameraHint =>
      'किनारे ढूँढता है, हर पेज सीधा और साफ़ करता है';

  @override
  String get choosePhotos => 'फ़ोटो चुनें';

  @override
  String get addPages => 'पेज जोड़ें';

  @override
  String get tapPageToEdit =>
      'क्रॉप, घुमाने या रूप बदलने के लिए पेज पर टैप करें। क्रम बदलने के लिए ⋮⋮ खींचें।';

  @override
  String get edgesFoundAdjust =>
      'किनारे मिले और क्रॉप हो गए। बदलने के लिए पेज पर टैप करें।';

  @override
  String get editPages => 'पेज बदलें';

  @override
  String get startNewPdf => 'नई PDF';

  @override
  String get pdfSettings => 'PDF सेटिंग्स';

  @override
  String get makeAnotherCopy => 'एक और कॉपी बनाएँ';

  @override
  String get gotIt => 'समझ गया';

  @override
  String get undo => 'पहले जैसा करें';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get reload => 'फिर से लोड करें';

  @override
  String get openInBrowser => 'ब्राउज़र में खोलें';

  @override
  String get copyLink => 'लिंक कॉपी करें';

  @override
  String get copyPanel => 'जानकारी कॉपी करें';

  @override
  String get copyPanelHelp =>
      'किसी वैल्यू पर टैप करके कॉपी करें, फिर फ़ॉर्म में पेस्ट करें।';

  @override
  String get toolFillTitle => 'फ़ॉर्म भरें';

  @override
  String get toolFillSubtitle => 'आधिकारिक पोर्टल खोलें और प्रोफ़ाइल से भरें';

  @override
  String get fillInExamKit => 'ExamKit में फ़ॉर्म भरें';

  @override
  String get fillThisPage => 'यह पेज भरें';

  @override
  String get fillNotOfficial => 'आधिकारिक साइट नहीं';

  @override
  String get fillOnlyOfficial =>
      'आपकी जानकारी सुरक्षित रखने के लिए ExamKit केवल आधिकारिक सरकारी और परीक्षा संस्था की साइटों पर फ़ॉर्म भरता है।';

  @override
  String get fillNoFields =>
      'इस पेज पर कोई फ़ॉर्म नहीं है। पहले आवेदन फ़ॉर्म खोलें।';

  @override
  String get fillProfileEmpty =>
      'आपकी प्रोफ़ाइल खाली है। पहले प्रोफ़ाइल में जानकारी भरें।';

  @override
  String get fillNothingToDo =>
      'यहाँ भरने को कुछ नया नहीं है। पहले से भरे खाने वैसे ही छोड़े गए।';

  @override
  String get fillFailed =>
      'यह पेज पढ़ा नहीं जा सका। इसकी जगह \'जानकारी कॉपी करें\' इस्तेमाल करें।';

  @override
  String fillDone(int n) {
    return '$n खाने भरे गए';
  }

  @override
  String get fillCheckBeforeSubmit =>
      'भरे गए खाने हरे रंग में दिखते हैं। सबमिट करने से पहले हर एक जाँचें। ExamKit कभी खुद सबमिट नहीं करता।';

  @override
  String get fillChooseYourself => 'इन्हें खुद चुनें:';

  @override
  String get fillOverwrite => 'फिर से भरें, पुरानी वैल्यू बदलकर';

  @override
  String get fillPickFile => 'अपलोड के लिए फ़ाइल चुनें';

  @override
  String get fillFromKit => 'इस परीक्षा की किट से';

  @override
  String get fillNoKitYet =>
      'इस परीक्षा की किट अभी नहीं बनी। परीक्षा पेज से बनाएँ।';

  @override
  String get fillOtherFile => 'अन्य';

  @override
  String get fillChooseFromPhone => 'फ़ोन से चुनें';

  @override
  String get fillCameraTitle => 'कैमरा चालू करें?';

  @override
  String fillCameraBody(String site) {
    return '$site कैमरा इस्तेमाल करना चाहता है, जैसे लाइव फ़ोटो लेने के लिए।';
  }

  @override
  String get fillIntroTitle => 'फ़ॉर्म भरना कैसे काम करता है';

  @override
  String get fillIntro1 => 'हमेशा की तरह लॉग इन करें और आवेदन फ़ॉर्म खोलें।';

  @override
  String get fillIntro2 =>
      '\'यह पेज भरें\' पर टैप करें। आपकी प्रोफ़ाइल की जानकारी सही खानों में भर जाएगी।';

  @override
  String get fillIntro3 =>
      'हर वैल्यू जाँचें। कैप्चा, OTP, घोषणा और सबमिट बटन हमेशा आप ही करेंगे।';

  @override
  String get fillIntro4 =>
      'यह केवल आधिकारिक साइटों पर काम करता है। आपकी जानकारी फ़ोन से बाहर नहीं जाती।';

  @override
  String get portalsNational => 'राष्ट्रीय परीक्षाएँ';

  @override
  String get portalsState => 'राज्य परीक्षाएँ';

  @override
  String get portalSearch => 'पोर्टल खोजें';

  @override
  String get portalOpenOther => 'दूसरी आधिकारिक साइट खोलें';

  @override
  String get portalUrlHint => 'https://….gov.in';

  @override
  String get portalOpen => 'खोलें';

  @override
  String get remindersChannel => 'प्रमाण-पत्र की समय-सीमा';

  @override
  String get remindersChannelSub =>
      'आय, EWS या NCL प्रमाण-पत्र की अवधि ख़त्म होने से पहले याद दिलाना';

  @override
  String reminderSoonTitle(String doc, String date) {
    return '$doc $date तक मान्य है';
  }

  @override
  String get reminderSoonBody =>
      'अभी नए के लिए आवेदन करें ताकि अगले फ़ॉर्म तक तैयार रहे।';

  @override
  String reminderExpiredTitle(String doc) {
    return '$doc की अवधि ख़त्म हो गई';
  }

  @override
  String reminderExpiredBody(String date) {
    return 'यह $date तक मान्य था। आवेदन से पहले नया बनवाएँ।';
  }

  @override
  String get remindersSetting => 'रिमाइंडर';

  @override
  String get remindersSettingSub =>
      'ट्रैक किए आवेदनों की तारीख़ें, और वॉल्ट के प्रमाण-पत्रों की अवधि ख़त्म होने से पहले';

  @override
  String docsExpireSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जल्द ख़त्म',
      one: '1 जल्द ख़त्म',
    );
    return '$_temp0';
  }

  @override
  String docExpiredOn(String date) {
    return '$date को अवधि ख़त्म';
  }

  @override
  String docDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन बाक़ी',
      one: '1 दिन बाक़ी',
      zero: 'आज आख़िरी दिन',
    );
    return '$_temp0';
  }

  @override
  String docValidTill(String date) {
    return '$date तक मान्य';
  }

  @override
  String get docSetValidUntil => 'मान्य रहने की तारीख़ डालें';

  @override
  String get docClearValidUntil => 'मान्य रहने की तारीख़ हटाएँ';

  @override
  String get docValidUntilPrompt => 'कब तक मान्य (प्रमाण-पत्र पर छपा)';

  @override
  String get homeCertsLapsing => 'नवीनीकरण वाले प्रमाण-पत्र';

  @override
  String get ocrTitle => 'दस्तावेज़ से भरें';

  @override
  String get ocrProfileCard => 'आधार या मार्कशीट से भरें';

  @override
  String get ocrProfileCardSub =>
      'फ़ोटो लें; सेव होने से पहले हर जानकारी जाँचें';

  @override
  String get ocrReadIntoProfile => 'जानकारी प्रोफ़ाइल में भरें';

  @override
  String get ocrChooseDoc => 'कौन-सा दस्तावेज़?';

  @override
  String get ocrReadsAadhaar => 'नाम, जन्म तिथि, लिंग, पता, आख़िरी 4 अंक';

  @override
  String get ocrReadsMarksheet =>
      'बोर्ड, रोल नंबर, वर्ष, अंक, माता-पिता के नाम';

  @override
  String get ocrPhotoTips =>
      'अच्छी रोशनी में सीधा रखें, पूरा पेज फ़्रेम में हो और चमक न हो।';

  @override
  String get ocrFromVault => 'वॉल्ट से';

  @override
  String get ocrNewPhotoOrPdf => 'फ़ोटो लें या फ़ाइल चुनें';

  @override
  String get ocrNewPhotoOrPdfSub =>
      'कैमरा, गैलरी, स्कैनर या PDF (DigiLocker की PDF सबसे अच्छी)';

  @override
  String get ocrReading => 'आपके फ़ोन पर दस्तावेज़ पढ़ा जा रहा है…';

  @override
  String get ocrPrivacy =>
      'आपके फ़ोन पर ही पढ़ा जाता है; कुछ भी अपलोड नहीं होता। आधार के केवल आख़िरी 4 अंक रखे जाते हैं।';

  @override
  String get ocrCheckEach =>
      'हर वैल्यू दस्तावेज़ से मिलाएँ। ग़लत पढ़ी गई चीज़ ठीक करें; जो नहीं चाहिए उसका निशान हटाएँ।';

  @override
  String get ocrAlreadyInProfile => 'प्रोफ़ाइल में पहले से है';

  @override
  String ocrReplaces(String value) {
    return 'इसकी जगह लेगा: $value';
  }

  @override
  String ocrAddToProfile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जानकारियाँ जोड़ें',
      one: '1 जानकारी जोड़ें',
      zero: 'सेव करें',
    );
    return '$_temp0';
  }

  @override
  String ocrSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'प्रोफ़ाइल में $count जानकारियाँ जुड़ीं',
      one: 'प्रोफ़ाइल में 1 जानकारी जुड़ी',
      zero: 'सेव हो गया',
    );
    return '$_temp0';
  }

  @override
  String ocrAlsoSaveToVault(String doc) {
    return 'यह $doc वॉल्ट में भी रखें';
  }

  @override
  String get ocrNothingFound =>
      'कोई जानकारी पढ़ी नहीं जा सकी। अच्छी रोशनी में साफ़ फ़ोटो या DigiLocker की PDF आज़माएँ।';

  @override
  String get ocrTryAgain => 'दूसरी फ़ोटो आज़माएँ';

  @override
  String get ocrShowText => 'पढ़ा गया टेक्स्ट दिखाएँ';

  @override
  String get ocrFailed => 'यह फ़ाइल पढ़ी नहीं जा सकी। इसकी जगह फ़ोटो आज़माएँ।';

  @override
  String get ocrLockedPdf =>
      'यह PDF लॉक है। इसका पासवर्ड डालें या फ़ोटो इस्तेमाल करें।';

  @override
  String get ocrPdfPassword => 'PDF पासवर्ड';

  @override
  String get ocrPdfPasswordHint =>
      'ई-आधार के लिए: नाम के पहले 4 अक्षर अंग्रेज़ी कैपिटल में, फिर जन्म वर्ष (जैसे RAHU2001)।';

  @override
  String get myApplications => 'मेरे आवेदन';

  @override
  String get trackAnExam => 'परीक्षा ट्रैक करें';

  @override
  String get trackerEmpty =>
      'हर आवेदन एक जगह रखें: आवेदन संख्या, फ़ीस, अंतिम तिथि, एडमिट कार्ड और परीक्षा तिथि, रिमाइंडर के साथ। शुरू करने के लिए \'परीक्षा ट्रैक करें\' दबाएँ।';

  @override
  String get feePaid => 'फ़ीस जमा';

  @override
  String get feeNotPaid => 'फ़ीस बाक़ी';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन में',
      one: 'कल',
      zero: 'आज',
    );
    return '$_temp0';
  }

  @override
  String appNoShort(String no) {
    return 'आवेदन सं. $no';
  }

  @override
  String trackOtherExam(String name) {
    return '\"$name\" ट्रैक करें (सूची में नहीं)';
  }

  @override
  String get deleteApplication => 'आवेदन हटाएँ';

  @override
  String deleteApplicationBody(String name) {
    return '$name और उसकी फ़ाइलें इस फ़ोन से हटाएँ? पोर्टल पर आवेदन पर इसका असर नहीं होगा।';
  }

  @override
  String get applicationNotFound => 'यह आवेदन हटा दिया गया है।';

  @override
  String get copy => 'कॉपी करें';

  @override
  String get openExamPage => 'परीक्षा पेज खोलें';

  @override
  String get applicationYear => 'वर्ष';

  @override
  String get openPortal => 'पोर्टल खोलें';

  @override
  String get applicationStatus => 'स्थिति';

  @override
  String get applicationNumbers => 'नंबर';

  @override
  String get applicationNo => 'आवेदन संख्या';

  @override
  String get registrationNo => 'पंजीकरण / OTR संख्या';

  @override
  String get registrationNoHelp =>
      'वन टाइम रजिस्ट्रेशन ID, अगर पोर्टल में हो (UPSC, SSC, राज्य PSC)';

  @override
  String get passwordHint => 'पासवर्ड संकेत';

  @override
  String get passwordHintHelp =>
      'केवल याद रखने का संकेत, असली पासवर्ड कभी नहीं';

  @override
  String get fee => 'फ़ीस';

  @override
  String get feeAmount => 'राशि (₹)';

  @override
  String get transactionId => 'ट्रांज़ैक्शन / रेफ़रेंस ID';

  @override
  String get importantDates => 'ज़रूरी तारीख़ें';

  @override
  String get importantDatesHelp =>
      'अधिसूचना से तारीख़ें डालें। हर तारीख़ से पहले याद दिलाया जाएगा।';

  @override
  String get addDate => 'तारीख़ डालें';

  @override
  String get resultNote => 'परिणाम (पास, अंक, रैंक…)';

  @override
  String get applicationFiles => 'फ़ाइलें';

  @override
  String get addApplicationFile =>
      'कन्फ़र्मेशन पेज, रसीद या एडमिट कार्ड जोड़ें';

  @override
  String get notes => 'नोट्स';

  @override
  String get trackerPrivacy =>
      'इस फ़ोन पर एन्क्रिप्ट करके सेव, और बैकअप लेते हों तो उसमें भी।';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आवेदन',
      one: '1 आवेदन',
    );
    return '$_temp0';
  }

  @override
  String get openMyApplication => 'मेरा आवेदन खोलें';

  @override
  String get trackThisApplication => 'यह आवेदन ट्रैक करें';

  @override
  String get comingUp => 'आने वाली तारीख़ें';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get saveToTracker => 'मेरे आवेदनों में सेव करें';

  @override
  String get kdLastDate => 'आवेदन की अंतिम तिथि';

  @override
  String get kdFeeLastDate => 'फ़ीस की अंतिम तिथि';

  @override
  String get kdCorrectionFrom => 'सुधार विंडो खुलती है';

  @override
  String get kdCorrectionTill => 'सुधार विंडो बंद होती है';

  @override
  String get kdAdmitCard => 'एडमिट कार्ड जारी';

  @override
  String get kdExamDate => 'परीक्षा तिथि';

  @override
  String get kdAnswerKey => 'उत्तर कुंजी';

  @override
  String get kdResult => 'परिणाम';

  @override
  String get stPlanned => 'आवेदन करना है';

  @override
  String get stApplied => 'आवेदन किया';

  @override
  String get stAdmitCard => 'एडमिट कार्ड आया';

  @override
  String get stAppeared => 'परीक्षा दी';

  @override
  String get stResult => 'परिणाम आया';

  @override
  String get fkConfirmation => 'कन्फ़र्मेशन पेज';

  @override
  String get fkFeeReceipt => 'फ़ीस रसीद';

  @override
  String get fkAdmitCard => 'एडमिट कार्ड';

  @override
  String get fkOther => 'अन्य फ़ाइल';

  @override
  String reminderAppTitle(String exam, String what) {
    return '$exam: $what';
  }

  @override
  String reminderAppEarly(String date) {
    return '3 दिन में, $date को। आख़िरी दिन का इंतज़ार न करें; पोर्टल धीमे हो जाते हैं।';
  }

  @override
  String reminderAppToday(String date) {
    return 'आज, $date।';
  }

  @override
  String get reminderExamEve =>
      'कल है। एडमिट कार्ड, मूल फ़ोटो ID और फ़ोटो तैयार रखें, और रिपोर्टिंग समय देख लें।';

  @override
  String get reminderExamDay =>
      'आज है। एडमिट कार्ड और मूल फ़ोटो ID साथ रखें, और गेट बंद होने से पहले पहुँचें। शुभकामनाएँ!';

  @override
  String get remindersAppChannel => 'आवेदन की तारीख़ें';

  @override
  String get remindersAppChannelSub =>
      'आपकी ट्रैक की गई परीक्षाओं की अंतिम तिथि, एडमिट कार्ड, परीक्षा दिन और परिणाम';

  @override
  String get notices => 'परीक्षा सूचनाएँ';

  @override
  String get noticesFollowing => 'फ़ॉलो किए गए';

  @override
  String get noticesAll => 'सभी';

  @override
  String get noticesNone => 'अभी कोई सूचना नहीं।';

  @override
  String get noticesNoneFollowing =>
      'किसी परीक्षा को फ़ॉलो करें या आवेदन ट्रैक करें, उसकी सूचनाएँ यहाँ दिखेंगी।';

  @override
  String get noticeNew => 'नई';

  @override
  String get noticeTentative => 'संभावित';

  @override
  String get noticeTentativeHelp =>
      'तारीख़ें बदल सकती हैं। आधिकारिक सूचना देखें।';

  @override
  String get noticeSource => 'आधिकारिक सूचना';

  @override
  String noticePublished(String date) {
    return 'प्रकाशित $date';
  }

  @override
  String get noticeReferenceOnly =>
      'केवल जानकारी के लिए: ये तारीख़ें आपके आवेदन में नहीं जोड़ी जातीं।';

  @override
  String get followExam => 'फ़ॉलो करें';

  @override
  String get followingExam => 'फ़ॉलो कर रहे हैं';

  @override
  String get followHelp => 'आधिकारिक सूचनाओं से अंतिम तिथि के रिमाइंडर पाएँ';

  @override
  String get followedViaApplication =>
      'जब तक आप यह आवेदन ट्रैक कर रहे हैं, फ़ॉलो रहेगा';

  @override
  String get feedUpdated => 'सूचनाएँ अपडेट हुईं';

  @override
  String get feedUpToDate => 'सूचनाएँ नवीनतम हैं';

  @override
  String get feedOffline =>
      'नई सूचनाएँ जाँच नहीं सकीं। ऑनलाइन होने पर फिर कोशिश करें।';

  @override
  String get feedNotConfigured => 'यह संस्करण साथ आई सूचनाएँ ही दिखाता है।';

  @override
  String get officialDatesTitle => 'आधिकारिक तारीख़ें';

  @override
  String get officialDatesBody =>
      'आधिकारिक सूचना में ऐसी तारीख़ें हैं जो आपके आवेदन में नहीं हैं:';

  @override
  String officialDateYours(String date) {
    return 'आपकी: $date';
  }

  @override
  String get useOfficialDates => 'आधिकारिक तारीख़ें लें';

  @override
  String get officialDatesApplied => 'आधिकारिक तारीख़ें जोड़ी गईं';

  @override
  String get homeNewNotices => 'नई परीक्षा सूचनाएँ';

  @override
  String get nkCalendar => 'वार्षिक कैलेंडर';

  @override
  String get nkNotification => 'अधिसूचना';

  @override
  String get nkDates => 'समय-सारिणी';

  @override
  String get nkCorrection => 'सुधार अवधि';

  @override
  String get nkAdmitCard => 'प्रवेश पत्र';

  @override
  String get nkAnswerKey => 'उत्तर कुंजी';

  @override
  String get nkResult => 'परिणाम';

  @override
  String get nkOther => 'सूचना';

  @override
  String get fillAuto => 'अपने-आप भरें';

  @override
  String get rememberTitle => 'अगले फ़ॉर्म के लिए याद रखें';

  @override
  String get rememberHelp =>
      'ये आपने खुद भरे हैं। ExamKit दूसरे आधिकारिक फ़ॉर्म में यही सवाल भर सकता है। ये आपकी प्रोफ़ाइल के साथ एन्क्रिप्टेड रहते हैं।';

  @override
  String get rememberToProfile => 'आपकी प्रोफ़ाइल में जुड़ेगा';

  @override
  String get rememberDiscard => 'सेव न करें';

  @override
  String rememberSaved(int n) {
    return '$n जवाब सेव हुए';
  }

  @override
  String get fillAttachTitle => 'अपनी किट से लगाएँ:';

  @override
  String get fillAttach => 'फ़ाइलें लगाएँ';

  @override
  String fillAttached(int n) {
    return '$n फ़ाइलें लगाई गईं। पेज पर प्रीव्यू जाँचें।';
  }

  @override
  String get savedAnswersTitle => 'सेव किए फ़ॉर्म जवाब';

  @override
  String savedAnswersSub(int n) {
    return 'प्रोफ़ाइल से बाहर के सवालों के $n जवाब';
  }

  @override
  String get savedAnswersHelp =>
      'आधिकारिक पोर्टल पर आपके भरे जवाब। ExamKit दूसरे फ़ॉर्म में यही सवाल भरता है।';

  @override
  String get savedAnswersEmpty =>
      'अभी कुछ सेव नहीं। पोर्टल पर प्रोफ़ाइल से बाहर का जवाब भरने पर ExamKit उसे याद रखने को पूछेगा।';

  @override
  String get savedAnswersDeleteAll => 'सभी सेव जवाब हटाएँ';

  @override
  String get editAnswer => 'जवाब बदलें';

  @override
  String get secPostGraduation => 'स्नातकोत्तर';

  @override
  String get fReligion => 'धर्म';

  @override
  String get optHindu => 'हिंदू';

  @override
  String get optMuslim => 'मुस्लिम';

  @override
  String get optChristian => 'ईसाई';

  @override
  String get optSikh => 'सिख';

  @override
  String get optBuddhist => 'बौद्ध';

  @override
  String get optJain => 'जैन';

  @override
  String get optParsi => 'पारसी';

  @override
  String get optOther => 'अन्य';

  @override
  String get jobsTitle => 'नई भर्तियाँ';

  @override
  String get jobsOpenNow => 'अभी खुली';

  @override
  String get jobsUpcoming => 'आने वाली';

  @override
  String get jobsEmpty =>
      'अभी यहाँ कुछ नहीं है। नई सूचनाएँ देखने के लिए नीचे खींचें।';

  @override
  String get jobsOfficialOnly =>
      'हर भर्ती भर्ती करने वाली संस्था की अपनी सूचना से ली गई है। आवेदन आधिकारिक साइट पर खुलता है।';

  @override
  String get jobsMyState => 'मेरा राज्य + अखिल भारतीय';

  @override
  String jobPosts(int n) {
    return '$n पद';
  }

  @override
  String jobClosesIn(int n) {
    return 'खुली · $n दिन बाकी';
  }

  @override
  String get jobLastDayToday => 'खुली · आज आखिरी दिन';

  @override
  String get jobOpen => 'खुली';

  @override
  String jobOpensOn(String date) {
    return '$date से खुलेगी';
  }

  @override
  String jobLastDate(String date) {
    return 'अंतिम तिथि $date';
  }

  @override
  String get jobFee => 'शुल्क';

  @override
  String get jobApply => 'आवेदन करें';

  @override
  String get jobApplied => 'आवेदन किया';

  @override
  String get fitLikely => 'संभवतः पात्र';

  @override
  String get fitTooYoung => 'कटऑफ तिथि पर आयु कम';

  @override
  String get fitTooOld => 'आयु सीमा से अधिक';

  @override
  String get fitQualification => 'ऊँची योग्यता चाहिए';

  @override
  String get fitNeedDob => 'आयु जाँचने के लिए जन्म तिथि जोड़ें';

  @override
  String get fitHint =>
      'आपकी प्रोफ़ाइल से अनुमान। आधिकारिक सूचना में पुष्टि करें।';

  @override
  String get applyChecklistTitle => 'फ़ॉर्म खोलने से पहले';

  @override
  String get applyProfileReady =>
      'फ़ॉर्म में आमतौर पर माँगी जाने वाली जानकारी आपकी प्रोफ़ाइल में है।';

  @override
  String applyProfileMissing(String fields) {
    return 'आपकी प्रोफ़ाइल में खाली: $fields';
  }

  @override
  String get applyFillProfile => 'प्रोफ़ाइल भरें';

  @override
  String get applyKitReady => 'इस परीक्षा की फ़ोटो और हस्ताक्षर किट तैयार है।';

  @override
  String get applyKitMissing =>
      'इस परीक्षा की फ़ोटो और हस्ताक्षर किट अभी नहीं बनी है।';

  @override
  String get applyMakeKit => 'किट बनाएँ';

  @override
  String get applyNoAutofill =>
      'ExamKit इस वेबसाइट का फ़ॉर्म नहीं भर सकता। अपनी प्रोफ़ाइल खुली रखें और विवरण ख़ुद भरें।';

  @override
  String get applyOtrNote =>
      'इस सूचना के लिए पहले वन टाइम रजिस्ट्रेशन (OTR) ज़रूरी है। उसी साइट पर रजिस्टर करें, फिर आवेदन करें।';

  @override
  String get applyOpenForm => 'फ़ॉर्म खोलें';

  @override
  String get applyDidSubmit => 'क्या आपने फ़ॉर्म जमा किया?';

  @override
  String get applyDidSubmitBody =>
      'ExamKit इसे आधिकारिक तिथियों के साथ मेरे आवेदन में जोड़कर याद दिलाएगा।';

  @override
  String get applyYesSubmitted => 'हाँ, जमा किया';

  @override
  String get applyNotYet => 'अभी नहीं';

  @override
  String get applyTrackedApplied =>
      'मेरे आवेदन में \'आवेदन किया\' के रूप में जोड़ा';

  @override
  String get applyTrackedPlanned =>
      'मेरे आवेदन में जोड़ा। अंतिम तिथि से पहले याद दिलाया जाएगा।';

  @override
  String homeJobsOpen(int n) {
    return 'अभी खुली भर्तियाँ: $n';
  }

  @override
  String loginNotSetUp(String code) {
    return 'इस ऐप के लिए साइन-इन अभी सेट नहीं है ($code)। बाद में फिर कोशिश करें।';
  }

  @override
  String get welcomeTitle => 'ExamKit में आपका स्वागत है';

  @override
  String get welcomeSubtitle =>
      'अपनी प्रोफ़ाइल, दस्तावेज़ और आवेदन सुरक्षित रखने के लिए Google खाते से साइन इन करें।';

  @override
  String get welcomeSkipWarning =>
      'आप बिना खाते के भी सब कुछ इस्तेमाल कर सकते हैं। लेकिन तब आपकी प्रोफ़ाइल, दस्तावेज़ और आवेदन सिर्फ़ इसी फ़ोन में रहेंगे: ऐप अनइंस्टॉल करने, उसका डेटा साफ़ करने, या फ़ोन खोने या बदलने पर वे हमेशा के लिए मिट जाएँगे।';

  @override
  String get welcomeSkip => 'अभी छोड़ें';

  @override
  String get goalsTitle => 'आप किसकी तैयारी कर रहे हैं?';

  @override
  String get goalsHint =>
      'एक या ज़्यादा चुनें। इनकी भर्तियाँ और आधिकारिक सूचनाएँ पहले दिखेंगी; इसे कभी भी बदल सकते हैं।';

  @override
  String get goalsPickOne => 'कम से कम एक चुनें';

  @override
  String goalsContinue(int n) {
    return 'आगे बढ़ें ($n चुने)';
  }

  @override
  String get goalsEdit => 'मेरे लक्ष्य बदलें';

  @override
  String get goalsAsk =>
      'आप किसकी तैयारी कर रहे हैं बताएँ, ताकि मिलती भर्तियाँ पहले दिखें';

  @override
  String get goalsMine => 'मेरे परीक्षा लक्ष्य';

  @override
  String get jobsMyGoals => 'मेरे लक्ष्य';

  @override
  String get goalGroupEntrance => 'प्रवेश परीक्षाएँ';

  @override
  String get goalGroupGovernment => 'सरकारी नौकरियाँ';

  @override
  String get goalJee => 'JEE (इंजीनियरिंग)';

  @override
  String get goalNeet => 'NEET UG (मेडिकल)';

  @override
  String get goalNeetPg => 'NEET PG';

  @override
  String get goalCuet => 'CUET (UG)';

  @override
  String get goalClat => 'CLAT (लॉ)';

  @override
  String get goalCat => 'CAT (MBA)';

  @override
  String get goalGate => 'GATE';

  @override
  String get goalUpsc => 'UPSC सिविल सेवा';

  @override
  String get goalStatePsc => 'राज्य लोक सेवा आयोग / PCS';

  @override
  String get goalSsc => 'SSC (CGL, CHSL, GD)';

  @override
  String get goalRailways => 'रेलवे (RRB)';

  @override
  String get goalBanking => 'बैंकिंग (IBPS, SBI, RBI)';

  @override
  String get goalPolice => 'पुलिस (कांस्टेबल, SI)';

  @override
  String get goalDefence => 'रक्षा (NDA, CDS, अग्निवीर)';

  @override
  String get goalTeaching => 'शिक्षक (TET, CTET)';

  @override
  String get goalJudiciary => 'न्यायपालिका (PCS-J)';

  @override
  String get goalAgriculture => 'कृषि (ICAR, ASRB)';

  @override
  String get goalStateJobs => 'अन्य राज्य सरकारी नौकरियाँ';

  @override
  String homeHello(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get homeHelloAnon => 'नमस्ते!';

  @override
  String get homeHeroSub =>
      'हर फ़ॉर्म के लिए अपनी जानकारी और दस्तावेज़ तैयार रखें।';

  @override
  String get homeForYou => 'आपके लिए';

  @override
  String get toolsGroupForms => 'फ़ॉर्म और फ़ाइलें';

  @override
  String get toolsGroupPhotos => 'फ़ोटो, हस्ताक्षर और ID';

  @override
  String get toolsGroupPdf => 'PDF टूल्स';

  @override
  String get profileDetails => 'आपकी जानकारी';

  @override
  String get profileMore => 'और';

  @override
  String get vaultCertificates => 'प्रमाणपत्र और पहचान पत्र';

  @override
  String get signInGoogle => 'Google के साथ आगे बढ़ें';

  @override
  String get signInGoogleNote =>
      'हम सिर्फ़ आपका नाम और ईमेल पता देखते हैं। हम कभी कुछ पोस्ट नहीं करते और आपके मेल नहीं पढ़ते।';

  @override
  String get backupSetupTitle => 'अपना डेटा सुरक्षित रखें';

  @override
  String get backupSetupSub =>
      'बैकअप पासफ़्रेज़ सेट करें। फिर ExamKit आपकी प्रोफ़ाइल, दस्तावेज़ और आवेदनों का बैकअप अपने-आप लेगा, अपलोड से पहले इसी फ़ोन पर एन्क्रिप्ट करके।';

  @override
  String backupSetupRestoreSub(String date) {
    return 'आपके खाते में $date का बैकअप है। सब कुछ इस फ़ोन पर वापस लाने के लिए उसका पासफ़्रेज़ डालें।';
  }

  @override
  String get backupSkipTitle => 'बैकअप छोड़ें?';

  @override
  String get backupSkipBody =>
      'बैकअप के बिना, ऐप हटाने या फ़ोन खोने पर आपकी प्रोफ़ाइल, दस्तावेज़ और आवेदन मिट जाएँगे। आप इसे बाद में प्रोफ़ाइल, फिर खाता से चालू कर सकते हैं।';

  @override
  String get backupSkipConfirm => 'फिर भी छोड़ें';

  @override
  String get homeNotBackedUp =>
      'आप साइन इन हैं, पर आपके डेटा का अभी बैकअप नहीं है। ऐप हटाने या फ़ोन खोने पर यह मिट जाएगा।';

  @override
  String get sizeStampSmall => 'छोटा स्टैम्प (20×25 mm)';

  @override
  String get photoHowMany => 'कितनी फ़ोटो';

  @override
  String photoCountOf(int count, int max) {
    return '$max में से $count';
  }

  @override
  String get createPhoto => 'फ़ोटो बनाएँ';

  @override
  String get photoReady => 'फ़ोटो तैयार है';

  @override
  String get toolConvert => 'फ़ोटो का फ़ॉर्मेट बदलें';

  @override
  String get toolConvertSub => 'JPG, PNG, WebP, PDF और भी';

  @override
  String convertSource(String format, String size) {
    return 'अभी: $format, $size';
  }

  @override
  String get convertTo => 'किसमें बदलें';

  @override
  String convertQuality(int q) {
    return 'क्वालिटी: $q%';
  }

  @override
  String get convertNoTransparency =>
      'इस फ़ॉर्मेट में पारदर्शी हिस्से नहीं होते: वे सफ़ेद हो जाएँगे।';

  @override
  String get convertButton => 'बदलें';

  @override
  String get convertReady => 'बदली हुई फ़ाइल तैयार है';

  @override
  String get toolSignature => 'ई-हस्ताक्षर';

  @override
  String get toolSignatureSub => 'उँगली से साइन करें, साफ़ हस्ताक्षर पाएँ';

  @override
  String get sigHint =>
      'बॉक्स के अंदर साइन करें। ज़्यादा जगह के लिए फ़ोन को आड़ा करें।';

  @override
  String get sigUndo => 'पिछला हटाएँ';

  @override
  String get sigClear => 'सब मिटाएँ';

  @override
  String get sigInk => 'स्याही';

  @override
  String get sigInkBlack => 'काली';

  @override
  String get sigInkBlue => 'नीली';

  @override
  String get sigTransparent => 'पारदर्शी बैकग्राउंड (PNG)';

  @override
  String get sigEmpty => 'पहले बॉक्स में साइन करें।';

  @override
  String get sigMake => 'हस्ताक्षर फ़ाइल बनाएँ';

  @override
  String get sigReady => 'हस्ताक्षर तैयार है';

  @override
  String get sigSaveVault => 'वॉल्ट में मेरे हस्ताक्षर के रूप में रखें';

  @override
  String get sigResize => 'फ़ॉर्म के लिए साइज़ बदलें';

  @override
  String get sigNote =>
      'कई परीक्षाएँ काग़ज़ पर किए हस्ताक्षर की फ़ोटो माँगती हैं। नोटिस देखें; उनके लिए वॉल्ट का स्कैन किया हस्ताक्षर इस्तेमाल करें।';

  @override
  String get docReadingDates => 'प्रमाण-पत्र पर लिखी तारीख़ें पढ़ी जा रही हैं…';

  @override
  String get docDatesFound => 'प्रमाण-पत्र से पढ़ी गई तारीख़ें';

  @override
  String docFoundValidPrinted(String date) {
    return '$date तक मान्य (उस पर छपा है)';
  }

  @override
  String get docDatesCheck => 'इन्हें प्रमाण-पत्र से मिला लें।';

  @override
  String get docDatesOk => 'सही है';

  @override
  String get docDatesChange => 'तारीख़ बदलें';

  @override
  String get docIssueNotRead =>
      'जारी होने की तारीख़ नहीं पढ़ी जा सकी। प्रमाण-पत्र पर छपी तारीख़ चुनें।';

  @override
  String docValidTillEstimate(String date) {
    return '$date तक मान्य (अनुमान)';
  }

  @override
  String get docValidityEstimateNote =>
      'कोई वैधता नहीं छपी है, इसलिए जारी होने वाले वित्तीय वर्ष तक मानी गई है। हर परीक्षा का नोटिस बताता है कि किस तारीख़ के बाद जारी प्रमाण-पत्र चलेगा: उसे देखें।';

  @override
  String get docReadDates => 'प्रमाण-पत्र से तारीख़ें पढ़ें';

  @override
  String get toolPhotoMaker => 'पासपोर्ट और स्टैम्प फ़ोटो मेकर';

  @override
  String get toolPhotoMakerSub =>
      'क्रॉप, सफ़ेद बैकग्राउंड, एडिट, हस्ताक्षर जोड़ें';

  @override
  String get makerTabCrop => 'क्रॉप';

  @override
  String get makerTabAdjust => 'सुधारें';

  @override
  String get makerTabBackground => 'बैकग्राउंड';

  @override
  String get makerTabExtras => 'और';

  @override
  String get makerCropHint =>
      'चेहरा फ़्रेम में लाने के लिए फ़ोटो को खींचें और पिंच करें।';

  @override
  String get makerRotate => 'घुमाएँ';

  @override
  String get makerFlip => 'उलटें';

  @override
  String get makerStraighten => 'सीधा करें';

  @override
  String get makerReset => 'रीसेट';

  @override
  String get adjExposure => 'एक्सपोज़र';

  @override
  String get adjBrilliance => 'ब्रिलियंस';

  @override
  String get adjBrightness => 'चमक';

  @override
  String get adjContrast => 'कंट्रास्ट';

  @override
  String get adjHighlights => 'हाइलाइट्स';

  @override
  String get adjShadows => 'छाया';

  @override
  String get adjSaturation => 'रंग गहराई';

  @override
  String get adjWarmth => 'गर्माहट';

  @override
  String get bgOriginal => 'जैसा है';

  @override
  String get bgWhite => 'सफ़ेद';

  @override
  String get bgOffWhite => 'हल्का सफ़ेद';

  @override
  String get bgLightBlue => 'हल्का नीला';

  @override
  String get bgLightGrey => 'हल्का स्लेटी';

  @override
  String get bgFinding => 'फ़ोटो में आपको ढूँढा जा रहा है…';

  @override
  String get bgNeedsDownload =>
      'बैकग्राउंड टूल एक बार Google Play services से डाउनलोड होता है। इंटरनेट चालू करें, एक मिनट रुकें और फिर कोशिश करें।';

  @override
  String get bgNoPerson =>
      'इस फ़ोटो में कोई व्यक्ति नहीं मिला। चेहरे और कंधों वाली फ़ोटो लें।';

  @override
  String get bgHint =>
      'यह आपके फ़ोन पर ही होता है। बालों के किनारे जाँच लें। ज़्यादातर नोटिस सादा सफ़ेद या हल्का बैकग्राउंड माँगते हैं।';

  @override
  String get borderLabel => 'बॉर्डर';

  @override
  String get borderNone => 'कोई नहीं';

  @override
  String get borderBlack => 'काली रेखा';

  @override
  String get borderGrey => 'स्लेटी रेखा';

  @override
  String get makerNameLabel => 'नाम';

  @override
  String get makerDateLabel => 'तारीख़';

  @override
  String get makerSignature => 'फ़ोटो के नीचे मेरे हस्ताक्षर जोड़ें';

  @override
  String get makerSigVault => 'वॉल्ट का हस्ताक्षर';

  @override
  String get makerSigPick => 'इमेज चुनें';

  @override
  String get makerSigNone =>
      'वॉल्ट में अभी हस्ताक्षर नहीं है। इमेज चुनें, या ई-हस्ताक्षर से बनाएँ।';

  @override
  String get makerUseVault => 'वॉल्ट में मेरी फ़ोटो के रूप में रखें';

  @override
  String get makerPrint => 'A4 पर प्रिंट करें';

  @override
  String get printFromMade => 'ExamKit में बनी';

  @override
  String get printNoneMade =>
      'अभी कोई फ़ोटो नहीं बनी। पहले फ़ोटो मेकर इस्तेमाल करें।';

  @override
  String get printReadyMade =>
      'पहले से साइज़ में बनी है: बिना काटे वैसी ही प्रिंट होगी।';

  @override
  String get unlockApp => 'ExamKit खोलें';

  @override
  String get enterPin => 'अपना PIN डालें';

  @override
  String get wrongPin => 'गलत PIN';

  @override
  String tooManyTries(int seconds) {
    return 'बहुत ज़्यादा कोशिशें। $seconds सेकंड रुकें';
  }

  @override
  String get setPin => 'PIN सेट करें';

  @override
  String get choosePin => '4 अंकों का PIN चुनें';

  @override
  String get enterPinAgain => 'PIN दोबारा डालें';

  @override
  String get pinsDidNotMatch => 'PIN मेल नहीं खाए। फिर से शुरू करें।';

  @override
  String get toolSignPdf => 'PDF पर साइन करें';

  @override
  String get toolSignPdfSub => 'फ़ॉर्म या घोषणा पत्र पर अपना हस्ताक्षर लगाएँ';

  @override
  String get signPdfHint =>
      'PDF खोलें, फिर जिन पेजों पर ज़रूरत हो वहाँ हस्ताक्षर लगाएँ। सब कुछ आपके फ़ोन में ही रहता है।';

  @override
  String get signPdfNoSignature =>
      'अभी कोई हस्ताक्षर नहीं है। एक बनाएँ, या अपने हस्ताक्षर की फ़ोटो लें।';

  @override
  String get signPdfUsingVault => 'वॉल्ट में सेव हस्ताक्षर इस्तेमाल हो रहा है';

  @override
  String get signPdfUsingPicked => 'आपका चुना हुआ हस्ताक्षर इस्तेमाल हो रहा है';

  @override
  String get signPdfDraw => 'हस्ताक्षर बनाएँ';

  @override
  String get signPdfPickImage => 'फ़ोटो लें';

  @override
  String signPdfPageOf(int n, int total) {
    return 'पेज $n / $total';
  }

  @override
  String get signPdfPlaceHere => 'इस पेज पर साइन करें';

  @override
  String get signPdfRemove => 'इस पेज से हटाएँ';

  @override
  String get signPdfDragHint =>
      'हस्ताक्षर को खींचकर सही जगह रखें। साइज़ बदलने के लिए स्लाइडर इस्तेमाल करें।';

  @override
  String get signPdfSize => 'साइज़';

  @override
  String signPdfSignedPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेजों पर साइन',
      one: '1 पेज पर साइन',
      zero: 'अभी किसी पेज पर साइन नहीं',
    );
    return '$_temp0';
  }

  @override
  String get signPdfSave => 'साइन की हुई PDF सेव करें';

  @override
  String get signPdfNothingPlaced => 'पहले कम से कम एक पेज पर हस्ताक्षर लगाएँ।';

  @override
  String get signedPdf => 'साइन की हुई PDF';

  @override
  String get signPdfNote =>
      'साइन किए गए पेज तस्वीर के रूप में सेव होते हैं; बाकी पेज जैसे थे वैसे रहते हैं।';

  @override
  String get toolMaskAadhaar => 'मास्क्ड आधार';

  @override
  String get toolMaskAadhaarSub => 'शेयर करने से पहले पहले 8 अंक छिपाएँ';

  @override
  String get maskHint =>
      'आधार की फ़ोटो या ई-आधार PDF चुनें। पहले 8 अंक आपके फ़ोन पर ही छिपाए जाते हैं; कुछ भी अपलोड नहीं होता।';

  @override
  String get maskPickPhoto => 'आधार की फ़ोटो';

  @override
  String get maskPickPdf => 'ई-आधार PDF';

  @override
  String get maskFromVault => 'वॉल्ट से';

  @override
  String get maskFinding => 'आधार नंबर ढूँढा जा रहा है…';

  @override
  String get maskFoundNone =>
      'कोई आधार नंबर नहीं मिला। तस्वीर पर उँगली खींचकर खुद ढकें।';

  @override
  String maskFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जगहें छिपाई गईं।',
      one: '1 जगह छिपाई गई।',
    );
    return '$_temp0 जाँच लें कि नंबर हर जगह ढका है।';
  }

  @override
  String get maskEditHint =>
      'काला बॉक्स जोड़ने के लिए तस्वीर पर उँगली खींचें। हटाने के लिए बॉक्स पर टैप करें।';

  @override
  String get maskQrNote =>
      'QR कोड नहीं छिपाया गया है। पुराने आधार कार्ड में इसमें पूरा नंबर होता है, इसलिए शक हो तो इसे भी ढकें।';

  @override
  String get maskMake => 'मास्क्ड कॉपी बनाएँ';

  @override
  String get sharedFileUnreadable =>
      'यह फ़ाइल नहीं खुल पाई। पहले इसे फ़ोन में सेव करें, फिर कोशिश करें।';

  @override
  String get fileDownloading =>
      'फ़ाइल लाई जा रही है… Google Drive की फ़ाइलें पहले डाउनलोड होती हैं।';

  @override
  String get docChooseFile => 'फ़ाइल चुनें (PDF या फ़ोटो)';

  @override
  String get imageChooseFile => 'फ़ाइल चुनें (Drive या फ़ोन)';

  @override
  String jobAdvtNo(String no) {
    return 'विज्ञापन सं. $no';
  }

  @override
  String get jobPay => 'वेतन';

  @override
  String get jobTypePermanent => 'स्थायी';

  @override
  String get jobTypeContract => 'संविदा';

  @override
  String get jobTypeApprentice => 'अप्रेंटिसशिप';

  @override
  String noticeUpdatedOn(String date) {
    return '$date को बदला गया';
  }

  @override
  String get noticeUpdatedBy =>
      'बाद की सूचना से बदला गया। दिखाई गई तारीख़ों में बदलाव शामिल है।';

  @override
  String noticeUpdates(String title) {
    return 'पिछली सूचना में बदलाव: $title';
  }

  @override
  String get notAPdf => 'यह फ़ाइल PDF नहीं है।';

  @override
  String get onPhone => 'फ़ोन पर';

  @override
  String get statComplete => 'पूरा';

  @override
  String get statInProgress => 'जारी है';

  @override
  String statFields(int filled, int total) {
    return '$filled/$total फ़ील्ड';
  }

  @override
  String get statReady => 'तैयार';

  @override
  String statLeft(int n) {
    return '$n बाकी';
  }

  @override
  String get statAdded => 'जोड़े गए';

  @override
  String get officialSourcesOnly => 'सिर्फ़ आधिकारिक स्रोत';

  @override
  String homeMatchedTo(String goals) {
    return '$goals के लिए';
  }

  @override
  String get examsHeaderSub =>
      'आधिकारिक परीक्षा तिथियाँ, और फ़ोटो व हस्ताक्षर के साइज़।';

  @override
  String get toolsHeaderSub =>
      'फ़ोटो, हस्ताक्षर और PDF, हर फ़ॉर्म के लिए तैयार।';

  @override
  String get searchTools => 'टूल खोजें';

  @override
  String get toolsAll => 'सभी टूल';

  @override
  String get noToolFound => 'आपकी खोज से कोई टूल नहीं मिला।';

  @override
  String get mostUsed => 'सबसे ज़्यादा इस्तेमाल';

  @override
  String vaultReadyOf(int ready, int total) {
    return '$total में से $ready तैयार';
  }

  @override
  String get profileTapToEdit => 'बदलने के लिए टैप करें';

  @override
  String get profileComplete => 'प्रोफ़ाइल पूरी';

  @override
  String fieldsOf(int filled, int total) {
    return '$total में से $filled';
  }

  @override
  String get languageSheetSub => '6 भाषाओं में, बिना इंटरनेट के';

  @override
  String get languageNote =>
      'मेन्यू और जानकारी तुरंत बदल जाती है। आपकी सेव प्रोफ़ाइल अंग्रेज़ी में ही रहती है, जैसा सरकारी फ़ॉर्म में चाहिए।';

  @override
  String get onPhoneTitle => 'आपके फ़ोन पर एन्क्रिप्ट होकर रहता है';

  @override
  String get onPhoneBody =>
      'आपकी प्रोफ़ाइल और दस्तावेज़ इसी फ़ोन पर एन्क्रिप्ट होकर रहते हैं। बैकअप चालू किए बिना कुछ भी अपलोड नहीं होता।';

  @override
  String get featBackupTitle => 'एन्क्रिप्टेड क्लाउड बैकअप';

  @override
  String get featBackupSub => 'चाहें तो। नए फ़ोन पर सब कुछ वापस पाएँ।';

  @override
  String get featToolsTitle => 'फ़ोटो, हस्ताक्षर और PDF टूल';

  @override
  String get featToolsSub =>
      'ठीक KB सीमा तक साइज़ बदलें और छोटा करें, बिना इंटरनेट के।';

  @override
  String get featRemindersTitle => 'अंतिम तिथि के रिमाइंडर';

  @override
  String get featRemindersSub =>
      'जिन परीक्षाओं में आवेदन करें, उनकी अंतिम तिथियाँ।';

  @override
  String get showPassphrase => 'पासफ़्रेज़ दिखाएँ या छिपाएँ';

  @override
  String filesSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेव फ़ाइलें',
      one: '1 सेव फ़ाइल',
    );
    return '$_temp0 · $size';
  }

  @override
  String get searchFiles => 'सेव फ़ाइलें खोजें';

  @override
  String get filterPhotos => 'फ़ोटो';

  @override
  String get filterPdfs => 'PDF';

  @override
  String get fileDeleteNote => 'आपके वॉल्ट में मूल दस्तावेज़ नहीं बदलेगा।';

  @override
  String get preview => 'देखें';

  @override
  String get sheetPreview => 'शीट का प्रीव्यू';

  @override
  String get convertPickHint =>
      'फ़ोन से कोई भी इमेज चुनें और बिना इंटरनेट बदलें।';

  @override
  String get viewPdf => 'PDF देखें';

  @override
  String get viewPhoto => 'फ़ोटो देखें';

  @override
  String get fileUseActions => 'इस फ़ाइल को एडिट करें या इस्तेमाल करें';

  @override
  String get fillUndoKeptDropdowns =>
      'पहले जैसा कर दिया। ड्रॉप-डाउन में चुने विकल्प वैसे ही हैं: ज़रूरत हो तो खुद बदलें।';

  @override
  String get examsFilterState => 'राज्य';

  @override
  String get examsFilterCategory => 'श्रेणी';

  @override
  String get examsAllCategories => 'सभी श्रेणियाँ';

  @override
  String get examsFilterMyGoals => 'मेरे लक्ष्य';

  @override
  String get examsFilterAgeFits => 'मेरी उम्र के हिसाब से';

  @override
  String get examsFilterSizes => 'फ़ोटो व हस्ताक्षर साइज़';

  @override
  String get examsStateHint =>
      'उस राज्य की परीक्षाएँ और अखिल भारतीय परीक्षाएँ दिखेंगी।';

  @override
  String examsShowing(int shown, int total) {
    return '$total में से $shown परीक्षाएँ';
  }

  @override
  String get examsClearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get examsHowTo => 'कैसे खोजें';

  @override
  String get examsTipTitle => '3 आसान चरणों में अपनी परीक्षा खोजें';

  @override
  String get examsTipStep1 =>
      'खोज बॉक्स में परीक्षा या संस्था का नाम लिखें, जैसे SSC CGL, BPSC या teacher।';

  @override
  String get examsTipStep2 =>
      'अपना राज्य और श्रेणी चुनें, या सिर्फ़ अपनी तैयारी वाली परीक्षाएँ देखने के लिए मेरे लक्ष्य दबाएँ।';

  @override
  String get examsTipStep3 =>
      'जिन परीक्षाओं के लिए आपकी उम्र कम या ज़्यादा है, उन्हें छिपाने के लिए मेरी उम्र के हिसाब से दबाएँ। इसमें आपकी प्रोफ़ाइल की जन्मतिथि इस्तेमाल होती है।';

  @override
  String get examsTipOpen =>
      'फिर किसी परीक्षा को खोलकर उसकी तारीखें, आयु सीमा और फ़ोटो व हस्ताक्षर के साइज़ देखें।';

  @override
  String get examsNoMatch =>
      'आपकी खोज और फ़िल्टर से कोई परीक्षा नहीं मिली। छोटा शब्द लिखें या फ़िल्टर हटाएँ।';

  @override
  String get examsNeedDob =>
      'मेरी उम्र के हिसाब से इस्तेमाल करने के लिए प्रोफ़ाइल में अपनी जन्मतिथि भरें।';

  @override
  String get examsNeedGoals =>
      'मेरे लक्ष्य इस्तेमाल करने के लिए चुनें कि आप किसकी तैयारी कर रहे हैं।';

  @override
  String get examsAgeFits => 'उम्र सही';

  @override
  String get examsAgeOver => 'उम्र ज़्यादा';

  @override
  String get examsAgeUnder => 'उम्र कम';

  @override
  String get appNextPlanned => 'फ़ॉर्म अभी जमा नहीं हुआ';

  @override
  String get appNextPlannedBody =>
      'जहाँ छोड़ा था वहीं से जारी रखें। अपने पंजीकरण नंबर से लॉग इन करें: ज़्यादातर वेबसाइटें आधा भरा फ़ॉर्म सँभालकर रखती हैं।';

  @override
  String get appNextPlannedNoLink =>
      'ExamKit के पास इस फ़ॉर्म का लिंक नहीं है। नोटिस से आधिकारिक वेबसाइट खोलें और लॉग इन करके जारी रखें।';

  @override
  String appClosedOn(String date) {
    return 'आवेदन $date को बंद हो गए';
  }

  @override
  String get appContinue => 'आवेदन जारी रखें';

  @override
  String get appMarkSubmitted => 'मैंने जमा कर दिया';

  @override
  String get appNextApplied => 'फ़ॉर्म जमा हो गया';

  @override
  String get appNextAppliedBody =>
      'अपना आवेदन नंबर और पुष्टि पेज यहाँ रखें, ताकि परीक्षा के दिन आसानी से मिल जाएँ।';

  @override
  String get appAddConfirmation => 'पुष्टि पेज जोड़ें';

  @override
  String get appOpenWebsite => 'वेबसाइट खोलें';

  @override
  String get appNextAdmitCard => 'प्रवेश पत्र आ गया';

  @override
  String get appNextAdmitCardBody =>
      'अपना प्रवेश पत्र यहाँ रखें और परीक्षा केंद्र व रिपोर्टिंग समय देख लें।';

  @override
  String get appAddAdmitCard => 'प्रवेश पत्र जोड़ें';

  @override
  String get appNextAppeared => 'परीक्षा दे दी';

  @override
  String get appNextAppearedBody =>
      'आगे उत्तर कुंजी और परिणाम आएँगे। उनकी तारीखों पर आपको याद दिलाया जाएगा।';

  @override
  String get appNextResult => 'परिणाम आ गया';

  @override
  String get appNextResultBody => 'अपने रिकॉर्ड के लिए परिणाम नीचे लिख लें।';

  @override
  String get appAddDate => 'तारीख जोड़ें';

  @override
  String get appNoDates =>
      'अभी कोई तारीख नहीं। अधिसूचना से तारीखें जोड़ें, हर तारीख से पहले याद दिलाया जाएगा।';

  @override
  String get profileActivity => 'आपकी गतिविधि';

  @override
  String get profileAppsNone =>
      'जिन परीक्षाओं के लिए आवेदन करें, उन्हें ट्रैक करें';

  @override
  String get profileFilesSub => 'आपके बनाए फ़ोटो, हस्ताक्षर और PDF';

  @override
  String get profileVaultSub => 'आपके मूल दस्तावेज़, इसी फ़ोन पर';

  @override
  String get profileNoticesSub =>
      'आपकी फ़ॉलो की गई परीक्षाओं के आधिकारिक नोटिस';

  @override
  String appDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'आवेदन के लिए $days दिन बचे',
      one: 'आवेदन के लिए 1 दिन बचा',
      zero: 'आवेदन का आख़िरी दिन: आज',
    );
    return '$_temp0';
  }

  @override
  String profileAppsSub(int active, int done) {
    return '$active चल रहे · $done पूरे';
  }

  @override
  String get fTehsil => 'तहसील / तालुका / मंडल';

  @override
  String get fPostOffice => 'डाकघर';

  @override
  String get fPoliceStation => 'थाना';

  @override
  String get fAreaType => 'ग्रामीण या शहरी क्षेत्र';

  @override
  String get fSchool => 'स्कूल का नाम';

  @override
  String get fCollege => 'कॉलेज / संस्थान';

  @override
  String get fSubject => 'विषय / विशेषज्ञता';

  @override
  String get fPassingMonth => 'उत्तीर्ण होने का महीना';

  @override
  String get fPassingYearDegree =>
      'उत्तीर्ण होने का वर्ष (पढ़ाई जारी हो तो अपेक्षित)';

  @override
  String get optRural => 'ग्रामीण';

  @override
  String get optUrban => 'शहरी';

  @override
  String get docSignatureHindi => 'हिंदी में हस्ताक्षर';

  @override
  String get docSignatureHindiHint =>
      'कुछ राज्यों के फ़ॉर्म ही माँगते हैं। सादे सफ़ेद कागज़ पर काले पेन से हिंदी में हस्ताक्षर करें';
}
