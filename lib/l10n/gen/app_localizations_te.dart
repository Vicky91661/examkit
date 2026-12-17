// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get navHome => 'హోమ్';

  @override
  String get navExams => 'పరీక్షలు';

  @override
  String get navTools => 'టూల్స్';

  @override
  String get navVault => 'వాల్ట్';

  @override
  String get navProfile => 'ప్రొఫైల్';

  @override
  String get cancel => 'రద్దు';

  @override
  String get save => 'సేవ్ చేయండి';

  @override
  String get share => 'షేర్ చేయండి';

  @override
  String get saved => 'సేవ్ అయింది';

  @override
  String get delete => 'తొలగించండి';

  @override
  String get add => 'జోడించండి';

  @override
  String get replace => 'మార్చండి';

  @override
  String get continueLabel => 'కొనసాగించండి';

  @override
  String get ok => 'సరే';

  @override
  String get retake => 'మళ్ళీ తీయండి';

  @override
  String get settings => 'సెట్టింగ్‌లు';

  @override
  String get takePhoto => 'ఫోటో తీయండి';

  @override
  String get chooseFromGallery => 'గ్యాలరీ నుండి ఎంచుకోండి';

  @override
  String get camera => 'కెమెరా';

  @override
  String get gallery => 'గ్యాలరీ';

  @override
  String get doesNotMeetSpec => 'నియమాలకు తగ్గట్టు లేదు';

  @override
  String get checkFormat => 'ఫార్మాట్';

  @override
  String get checkDimensions => 'పరిమాణం (పిక్సెల్)';

  @override
  String get checkFileSize => 'ఫైల్ సైజ్';

  @override
  String checkNeeds(String value, String required) {
    return '$value (కావాలి $required)';
  }

  @override
  String get notJpg => 'JPG కాదు';

  @override
  String get notAnImage => 'ఈ ఫైల్ సరైన ఇమేజ్ కాదు.';

  @override
  String specUnreachable(int maxKb) {
    return 'అతి తక్కువ క్వాలిటీలో కూడా ఇమేజ్ $maxKb KB కంటే పెద్దది.';
  }

  @override
  String get paddedNote =>
      'ఇమేజ్ కనీస సైజ్ కంటే చిన్నగా ఉంది, కాబట్టి చిత్రాన్ని మార్చకుండా ఫైల్ సైజ్‌ను కనీస స్థాయికి పెంచాం.';

  @override
  String get chooseAPdf => 'PDF ఎంచుకోండి';

  @override
  String get chooseAnotherPdf => 'మరో PDF ఎంచుకోండి';

  @override
  String get couldNotOpenPdf => 'ఈ PDF తెరవలేకపోయాం.';

  @override
  String pageN(int n) {
    return 'పేజీ $n';
  }

  @override
  String pageProgress(int done, int total) {
    return 'పేజీ $done / $total';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పేజీలు',
      one: '1 పేజీ',
    );
    return '$_temp0';
  }

  @override
  String get dragToReorder => 'క్రమం మార్చడానికి లాగండి';

  @override
  String get language => 'భాష';

  @override
  String get phoneLanguage => 'ఫోన్ భాష';

  @override
  String get homeDataBanner =>
      'మీ డేటా ఈ ఫోన్‌లో మాత్రమే ఉంది. యాప్‌ను తీసేసినా, ఫోన్ పోయినా అది పోతుంది. భద్రంగా ఉంచడానికి బ్యాకప్ ఫైల్ సేవ్ చేయండి.';

  @override
  String get backUp => 'బ్యాకప్ తీసుకోండి';

  @override
  String get homePrepareTitle => 'పరీక్ష ఫారం సిద్ధం చేయండి';

  @override
  String get homePrepareSubtitle =>
      'ఫోటో, సంతకం, ఇతర ఫైళ్ళు సరైన సైజ్‌లో, మీ వివరాలు కాపీ చేయడానికి సిద్ధంగా';

  @override
  String get homeComplete => 'పూర్తి';

  @override
  String get homeUploadsReady => 'ఫోటో, సంతకం, బొటనవేలు, డిక్లరేషన్';

  @override
  String get quickTools => 'త్వరిత టూల్స్';

  @override
  String get couldNotLoadExams => 'పరీక్షలను లోడ్ చేయలేకపోయాం.';

  @override
  String get searchExams =>
      'పరీక్ష, సంస్థ లేదా రాష్ట్రం వెతకండి (ఉదా. SSC CGL, బీహార్)';

  @override
  String get noExamFound =>
      'పరీక్ష దొరకలేదు. వేరే సైజ్ కోసం టూల్స్ → ఫోటో సైజ్ మార్చండి వాడండి.';

  @override
  String uploadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count అప్‌లోడ్‌లు',
      one: '1 అప్‌లోడ్',
    );
    return '$_temp0';
  }

  @override
  String get notVerified => 'అధికారిక నోటిఫికేషన్‌తో ఇంకా సరిచూడలేదు';

  @override
  String get examNotFound => 'పరీక్ష దొరకలేదు';

  @override
  String get checkNotification => 'అధికారిక నోటిఫికేషన్ తప్పక చూడండి';

  @override
  String get filesToUpload => 'అప్‌లోడ్ చేయాల్సిన ఫైళ్ళు';

  @override
  String addDocInVault(String doc) {
    return 'వాల్ట్‌లో మీ $doc జోడించండి';
  }

  @override
  String get generateKit => 'పరీక్ష కిట్ తయారు చేయండి';

  @override
  String get openOfficialSite => 'అధికారిక వెబ్‌సైట్ తెరవండి';

  @override
  String get formFieldsTitle => 'ఫారం వివరాలు: కాపీ చేయడానికి నొక్కండి';

  @override
  String get formFieldsHelp =>
      'విలువలు మీ ప్రొఫైల్ నుండి, ఈ ఫారంకు తగ్గట్టుగా సిద్ధం చేశాం. ఫారంకు కావలసినట్టు ఇవి ఇంగ్లీష్‌లోనే ఉంటాయి.';

  @override
  String get notFilled => 'నింపలేదు. ప్రొఫైల్‌లో జోడించండి';

  @override
  String copiedField(String field) {
    return 'కాపీ అయింది: $field';
  }

  @override
  String examKitTitle(String exam) {
    return '$exam కిట్';
  }

  @override
  String get examKit => 'పరీక్ష కిట్';

  @override
  String get photoMayBeRejected => 'మీ ఫోటో తిరస్కరించబడవచ్చు';

  @override
  String get generating => 'తయారవుతోంది…';

  @override
  String shareAllFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'అన్ని $count ఫైళ్ళు షేర్ చేయండి',
      one: '1 ఫైల్ షేర్ చేయండి',
    );
    return '$_temp0';
  }

  @override
  String get generateAgain => 'మళ్ళీ తయారు చేయండి';

  @override
  String addDocFirst(String doc) {
    return 'ముందుగా వాల్ట్‌లో మీ $doc జోడించండి';
  }

  @override
  String get openVault => 'వాల్ట్ తెరవండి';

  @override
  String uploadFilesShareText(String exam) {
    return '$exam అప్‌లోడ్ ఫైళ్ళు';
  }

  @override
  String get vaultIntro =>
      'ప్రతి మూల పత్రాన్ని ఒక్కసారి జోడించండి. ప్రతి పరీక్ష ఫైల్ వీటి నుండే తయారవుతుంది, ఇవి ఎప్పుడూ మారవు.';

  @override
  String docSaved(String doc) {
    return '$doc సేవ్ అయింది';
  }

  @override
  String get photoLooksGood => 'ఫోటో బాగుంది';

  @override
  String get checkYourPhoto => 'మీ ఫోటో సరిచూసుకోండి';

  @override
  String get photoAllGood =>
      'ముఖం దొరికింది, నిటారుగా ఉంది, కళ్ళు తెరిచి ఉన్నాయి, వెలుతురు, బ్యాక్‌గ్రౌండ్ బాగున్నాయి.';

  @override
  String get keepAnyway => 'అయినా ఉంచండి';

  @override
  String addedOn(String date) {
    return '$dateన జోడించారు';
  }

  @override
  String deleteDocTitle(String doc) {
    return '$doc తొలగించాలా?';
  }

  @override
  String get deleteDocBody => 'ఇది ఈ ఫోన్ నుండి తొలగించబడుతుంది.';

  @override
  String get docPhoto => 'ఫోటో';

  @override
  String get docPhotoHint =>
      'ఇటీవలి రంగుల ఫోటో, సాదా లేత బ్యాక్‌గ్రౌండ్, ముఖం స్పష్టంగా కనిపించాలి';

  @override
  String get docSignature => 'సంతకం';

  @override
  String get docSignatureHint =>
      'తెల్ల కాగితంపై నల్ల పెన్‌తో సంతకం చేసి, మంచి వెలుతురులో ఫోటో తీయండి';

  @override
  String get docLeftThumb => 'ఎడమ బొటనవేలి ముద్ర';

  @override
  String get docLeftThumbHint =>
      'తెల్ల కాగితంపై నీలం లేదా నలుపు సిరాతో బొటనవేలి ముద్ర';

  @override
  String get docDeclaration => 'చేతితో రాసిన డిక్లరేషన్';

  @override
  String get docDeclarationHint =>
      'డిక్లరేషన్ వాక్యాలను తెల్ల కాగితంపై ఇంగ్లీష్‌లో చేతితో రాయండి';

  @override
  String get ppNoFace => 'ముఖం దొరకలేదు. మంచి వెలుతురులో కెమెరా వైపు చూడండి.';

  @override
  String get ppManyFaces =>
      'ఒకటి కంటే ఎక్కువ ముఖాలు ఉన్నాయి. ఫోటోలో మీరు మాత్రమే ఉండాలి.';

  @override
  String get ppTooSmall =>
      'ముఖం చాలా చిన్నగా ఉంది. దగ్గరగా రండి, ఫోటోలో ముఖం పెద్దగా కనిపిస్తుంది.';

  @override
  String get ppTurned => 'కెమెరా వైపు నేరుగా చూడండి.';

  @override
  String get ppTilted => 'తల నిటారుగా ఉంచండి, వంచవద్దు.';

  @override
  String get ppEyesClosed =>
      'కళ్ళు మూసినట్టు ఉన్నాయి. రెండు కళ్ళూ తెరిచి ఉంచండి.';

  @override
  String get ppTooDark =>
      'ముఖం చాలా చీకటిగా ఉంది. కిటికీ లేదా వెలుగు వైపు తిరగండి.';

  @override
  String get ppTooBright =>
      'ముఖంపై వెలుతురు ఎక్కువగా ఉంది. నేరుగా ఫ్లాష్ వాడకండి.';

  @override
  String get ppBackground =>
      'బ్యాక్‌గ్రౌండ్ సాదాగా, లేతగా ఉండాలి (తెలుపు లేదా లేత రంగు గోడ).';

  @override
  String get myProfile => 'నా ప్రొఫైల్';

  @override
  String percentComplete(int pct) {
    return '$pct% పూర్తి';
  }

  @override
  String get profileIntro =>
      'దీన్ని ఒక్కసారి నింపండి. పరీక్ష ఫారాలు ఇక్కడి నుండే కాపీ అవుతాయి. ఫారాలకు తగ్గట్టు ఇంగ్లీష్‌లో రాయండి.';

  @override
  String filledOf(int filled, int total) {
    return '$totalలో $filled నింపారు';
  }

  @override
  String sectionSaved(String section) {
    return '$section సేవ్ అయింది';
  }

  @override
  String get tapToChoose => 'ఎంచుకోవడానికి నొక్కండి';

  @override
  String get secPersonal => 'వ్యక్తిగతం';

  @override
  String get secFamily => 'కుటుంబం';

  @override
  String get secContact => 'సంప్రదింపు';

  @override
  String get secAddress => 'చిరునామా';

  @override
  String get secCategory => 'కేటగిరీ & రిజర్వేషన్';

  @override
  String get secIdentity => 'గుర్తింపు';

  @override
  String get secClass10 => '10వ తరగతి';

  @override
  String get secClass12 => '12వ తరగతి';

  @override
  String get secGraduation => 'డిగ్రీ';

  @override
  String get secPhysical => 'శారీరక వివరాలు';

  @override
  String get fFullName => 'పూర్తి పేరు (10వ తరగతి సర్టిఫికెట్‌లో ఉన్నట్టు)';

  @override
  String get fFirstName => 'మొదటి పేరు';

  @override
  String get fMiddleName => 'మధ్య పేరు';

  @override
  String get fLastName => 'ఇంటి పేరు';

  @override
  String get fNameHindi => 'హిందీలో పేరు (దేవనాగరి)';

  @override
  String get fDob => 'పుట్టిన తేదీ';

  @override
  String get fGender => 'లింగం';

  @override
  String get fMaritalStatus => 'వైవాహిక స్థితి';

  @override
  String get fNationality => 'జాతీయత';

  @override
  String get fFatherName => 'తండ్రి పేరు';

  @override
  String get fMotherName => 'తల్లి పేరు';

  @override
  String get fGuardianName => 'సంరక్షకుడి పేరు (ఉంటే)';

  @override
  String get fMobile => 'మొబైల్ నంబర్';

  @override
  String get fAltMobile => 'ప్రత్యామ్నాయ మొబైల్';

  @override
  String get fEmail => 'ఈమెయిల్';

  @override
  String get fAddrLine1 => 'ఇల్లు / వీధి';

  @override
  String get fAddrLine2 => 'ప్రాంతం / గ్రామం';

  @override
  String get fCity => 'నగరం / పట్టణం';

  @override
  String get fDistrict => 'జిల్లా';

  @override
  String get fState => 'రాష్ట్రం';

  @override
  String get fPin => 'పిన్ కోడ్';

  @override
  String get fCategory => 'కేటగిరీ';

  @override
  String get fPwd => 'దివ్యాంగులు (PwD)';

  @override
  String get fPwdType => 'దివ్యాంగత రకం, శాతం';

  @override
  String get fExServiceman => 'మాజీ సైనికుడు';

  @override
  String get fDomicileState => 'స్థానిక రాష్ట్రం';

  @override
  String get fAadhaarLast4 => 'ఆధార్ (చివరి 4 అంకెలు మాత్రమే)';

  @override
  String get fAadhaarHint => 'చివరి 4 అంకెలు మాత్రమే సేవ్ అవుతాయి';

  @override
  String get fBoard => 'బోర్డు';

  @override
  String get fRollNo => 'రోల్ నంబర్';

  @override
  String get fPassingYear => 'ఉత్తీర్ణత సంవత్సరం';

  @override
  String get fPercent => 'శాతం / CGPA';

  @override
  String get fStream => 'స్ట్రీమ్ / సబ్జెక్టులు';

  @override
  String get fDegree => 'డిగ్రీ';

  @override
  String get fUniversity => 'విశ్వవిద్యాలయం';

  @override
  String get fHeight => 'ఎత్తు (సెం.మీ)';

  @override
  String get fIdMark1 => 'గుర్తింపు గుర్తు 1';

  @override
  String get fIdMark2 => 'గుర్తింపు గుర్తు 2';

  @override
  String get optMale => 'పురుషుడు';

  @override
  String get optFemale => 'స్త్రీ';

  @override
  String get optTransgender => 'ట్రాన్స్‌జెండర్';

  @override
  String get optUnmarried => 'అవివాహితులు';

  @override
  String get optMarried => 'వివాహితులు';

  @override
  String get optDivorced => 'విడాకులు పొందినవారు';

  @override
  String get optWidowed => 'వితంతువు / విధురుడు';

  @override
  String get optYes => 'అవును';

  @override
  String get optNo => 'కాదు';

  @override
  String get optGeneral => 'జనరల్ (UR)';

  @override
  String get toolResize => 'ఫోటో సైజ్ మార్చండి';

  @override
  String get toolResizeSub => 'px లేదా cmలో ఏ సైజ్ అయినా, KB పరిమితిలో';

  @override
  String get toolImagesToPdf => 'ఫోటోల నుండి PDF';

  @override
  String get toolImagesToPdfSub => 'పేజీలు స్కాన్ చేయండి లేదా ఫోటోలు ఎంచుకోండి';

  @override
  String get toolIdCopy => 'ఐడీ కార్డ్ కాపీ';

  @override
  String get toolIdCopySub => 'ముందు, వెనుక ఒకే A4పై';

  @override
  String get toolMerge => 'PDFలను కలపండి';

  @override
  String get toolMergeSub => 'ఏ క్రమంలోనైనా ఫైళ్ళు కలపండి';

  @override
  String get toolOrganise => 'PDF పేజీలు ఎడిట్ చేయండి';

  @override
  String get toolOrganiseSub => 'తొలగించండి, క్రమం మార్చండి, తిప్పండి';

  @override
  String get toolCompress => 'PDF సైజ్ తగ్గించండి';

  @override
  String get toolCompressSub => '200 KB లాంటి సైజ్‌కు తగ్గించండి';

  @override
  String get toolPdfToImages => 'PDF నుండి ఇమేజ్‌లు';

  @override
  String get toolPdfToImagesSub => 'ప్రతి పేజీని JPGగా సేవ్ చేయండి';

  @override
  String get pickPhotoToResize => 'సైజ్ మార్చడానికి ఫోటో ఎంచుకోండి';

  @override
  String get pickPhoto => 'ఫోటో ఎంచుకోండి';

  @override
  String get changePhoto => 'ఫోటో మార్చండి';

  @override
  String get pixels => 'పిక్సెల్స్';

  @override
  String get centimetres => 'సెంటీమీటర్లు';

  @override
  String get widthCm => 'వెడల్పు (cm)';

  @override
  String get widthPx => 'వెడల్పు (px)';

  @override
  String get heightCm => 'ఎత్తు (cm)';

  @override
  String get heightPx => 'ఎత్తు (px)';

  @override
  String get keepProportions => 'నిష్పత్తి ఉంచడానికి ఒకటి ఖాళీగా వదలండి.';

  @override
  String get minKb => 'కనీసం KB';

  @override
  String get maxKb => 'గరిష్టం KB';

  @override
  String get thisIsA => 'ఇది';

  @override
  String get kindAnyPhoto => 'ఏ ఫోటో అయినా (శుభ్రం చేయకుండా)';

  @override
  String get kindPassport => 'పాస్‌పోర్ట్ ఫోటో';

  @override
  String get kindSignature => 'సంతకం / బొటనవేలు (కాగితం తెల్లగా చేయండి)';

  @override
  String get resizeButton => 'సైజ్ మార్చండి';

  @override
  String get resizedPhoto => 'సైజ్ మార్చిన ఫోటో';

  @override
  String originalInfo(int w, int h) {
    return 'అసలు: $w×$h px';
  }

  @override
  String get errMaxKb => 'కనీసం కంటే పెద్ద గరిష్ట KB ఇవ్వండి';

  @override
  String get errCmNeeded => 'వెడల్పు, ఎత్తు cmలో ఇవ్వండి';

  @override
  String get scanDocuments => 'పత్రాలు స్కాన్ చేయండి';

  @override
  String get scannerUnavailable =>
      'ఈ ఫోన్‌లో డాక్యుమెంట్ స్కానర్ అందుబాటులో లేదు.';

  @override
  String get addPagesHint => 'కెమెరా లేదా గ్యాలరీ నుండి పేజీలు జోడించండి';

  @override
  String get fileName => 'ఫైల్ పేరు';

  @override
  String get pageSize => 'పేజీ సైజ్';

  @override
  String get pageSizeFit => 'ఇమేజ్ సైజ్‌కు';

  @override
  String get createPdf => 'PDF తయారు చేయండి';

  @override
  String get pdfReady => 'PDF సిద్ధం';

  @override
  String get idCopyIntro =>
      'కార్డును ముదురు రంగు ఉపరితలంపై ఉంచి, ఫ్రేమ్ ఎక్కువ భాగం నిండేలా ఫోటో తీయండి. PDFలో రెండు వైపులా అసలు సైజ్‌లో ఒకే A4పై ప్రింట్ అవుతాయి.';

  @override
  String get tapToAddFront => 'ముందు వైపు జోడించడానికి నొక్కండి';

  @override
  String get tapToAddBack => 'వెనుక వైపు జోడించడానికి నొక్కండి';

  @override
  String get createA4Copy => 'A4 కాపీ తయారు చేయండి';

  @override
  String get idCopyReady => 'ఐడీ కాపీ ప్రింట్‌కు సిద్ధం';

  @override
  String get addPdfs => 'PDFలు జోడించండి';

  @override
  String get mergeHint => 'కలపడానికి రెండు లేదా ఎక్కువ PDFలు జోడించండి';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైళ్ళు',
      one: '1 ఫైల్',
    );
    return '$_temp0';
  }

  @override
  String get mergeButton => 'ఒకే PDFగా కలపండి';

  @override
  String get mergedPdf => 'కలిపిన PDF';

  @override
  String get couldNotOpenFile => 'ఒక ఫైల్ తెరవలేకపోయాం.';

  @override
  String get openAPdf => 'PDF తెరవండి';

  @override
  String get openAnotherPdf => 'మరో PDF తెరవండి';

  @override
  String get organiseHint =>
      'పేజీలు తొలగించడానికి, క్రమం మార్చడానికి లేదా తిప్పడానికి PDF తెరవండి';

  @override
  String pagesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పేజీలు ఉంచారు',
      one: '1 పేజీ ఉంచారు',
    );
    return '$_temp0';
  }

  @override
  String pagesRemoved(int count) {
    return '$count తొలగించారు';
  }

  @override
  String get rotate => 'తిప్పండి';

  @override
  String get removePage => 'పేజీ తొలగించండి';

  @override
  String get saveNewPdf => 'కొత్త PDF సేవ్ చేయండి';

  @override
  String get editedPdf => 'ఎడిట్ చేసిన PDF';

  @override
  String get compressing => 'సైజ్ తగ్గిస్తున్నాం…';

  @override
  String get enterTarget => 'లక్ష్య సైజ్ ఇవ్వండి';

  @override
  String couldNotReachTarget(String target, String size) {
    return '$target కంటే తగ్గించలేకపోయాం. ఇదే సాధ్యమైనంత చిన్న సైజ్ ($size). ఇంకా తగ్గించడానికి పేజీలు తొలగించండి.';
  }

  @override
  String get alreadySmall =>
      'ఈ PDF ఇప్పటికే చిన్నది; ఇంకా తగ్గలేదు. అసలు ఫైల్ వాడండి.';

  @override
  String get compressHint => 'సైజ్ తగ్గించడానికి PDF ఎంచుకోండి';

  @override
  String get targetSize => 'లక్ష్య సైజ్';

  @override
  String get level => 'స్థాయి';

  @override
  String get under => 'దీనికంటే తక్కువ';

  @override
  String get compression => 'కంప్రెషన్';

  @override
  String get compressNote =>
      'పేజీలు ఇమేజ్‌లుగా సేవ్ అవుతాయి, కాబట్టి టెక్స్ట్ సెలెక్ట్ చేయలేరు. స్కాన్‌లు, సర్టిఫికెట్లు, మార్కుల జాబితాలకు సరిపోతుంది.';

  @override
  String get compressButton => 'సైజ్ తగ్గించండి';

  @override
  String get compressedPdf => 'సైజ్ తగ్గించిన PDF';

  @override
  String tryingLevel(String level) {
    return 'ప్రయత్నం: $level…';
  }

  @override
  String get levelLight => 'తేలిక';

  @override
  String get levelMedium => 'మధ్యస్థం';

  @override
  String get levelStrong => 'ఎక్కువ';

  @override
  String get levelSmallest => 'అతి చిన్నది';

  @override
  String get pdfToImagesHint =>
      'పేజీలను JPG ఇమేజ్‌లుగా సేవ్ చేయడానికి PDF ఎంచుకోండి';

  @override
  String get qualitySmall => 'చిన్నది';

  @override
  String get qualityNormal => 'సాధారణం';

  @override
  String get qualitySharp => 'స్పష్టం';

  @override
  String get convertToJpg => 'JPGగా మార్చండి';

  @override
  String shareAllImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'అన్ని $count ఇమేజ్‌లు షేర్ చేయండి',
      one: '1 ఇమేజ్ షేర్ చేయండి',
    );
    return '$_temp0';
  }

  @override
  String get onlyPhotosAndPdfs =>
      'ExamKitలో ఫోటోలు, PDFలు మాత్రమే తెరుచుకుంటాయి';

  @override
  String makePdfOfPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫోటోలతో PDF తయారు చేయండి',
      one: '1 ఫోటోతో PDF తయారు చేయండి',
    );
    return '$_temp0';
  }

  @override
  String get saveToVault => 'వాల్ట్‌లో సేవ్ చేయండి';

  @override
  String get removeOrReorderPages => 'పేజీలు తొలగించండి లేదా క్రమం మార్చండి';

  @override
  String get savePagesAsImages => 'పేజీలను ఇమేజ్‌లుగా సేవ్ చేయండి';

  @override
  String get mergeWithOthers => 'ఇతర PDFలతో కలపండి';

  @override
  String mergeNPdfs(int count) {
    return '$count PDFలు కలపండి';
  }

  @override
  String get whatToDo => 'మీరు ఏం చేయాలనుకుంటున్నారు?';

  @override
  String get saveThisPhotoAs => 'ఈ ఫోటోను ఇలా సేవ్ చేయండి';

  @override
  String savedToVault(String doc) {
    return '$doc వాల్ట్‌లో సేవ్ అయింది';
  }

  @override
  String get appLockOn => 'యాప్ లాక్ ఆన్‌లో ఉంది';

  @override
  String get setBackupPassphrase => 'బ్యాకప్ పాస్‌ఫ్రేజ్ సెట్ చేయండి';

  @override
  String get backupPassphrase => 'బ్యాకప్ పాస్‌ఫ్రేజ్';

  @override
  String get passphraseWarning =>
      'రీస్టోర్ చేయడానికి ఇది కావాలి. మర్చిపోతే బ్యాకప్‌ను ఎవరూ తెరవలేరు, మేము కూడా.';

  @override
  String get passphrase => 'పాస్‌ఫ్రేజ్';

  @override
  String get repeatPassphrase => 'పాస్‌ఫ్రేజ్ మళ్ళీ రాయండి';

  @override
  String get useAtLeast8 => 'కనీసం 8 అక్షరాలు వాడండి';

  @override
  String get passphrasesDontMatch => 'రెండు పాస్‌ఫ్రేజ్‌లు సరిపోలలేదు';

  @override
  String get backupReady => 'బ్యాకప్ ఫైల్ సిద్ధం';

  @override
  String get backupKeepNote =>
      'దీన్ని ఈ ఫోన్ కాకుండా వేరే చోట ఉంచండి: Google Drive, మీకే ఈమెయిల్, లేదా పెన్ డ్రైవ్. ఇది మీ పాస్‌ఫ్రేజ్‌తో భద్రంగా ఉంది.';

  @override
  String get backupFailed => 'బ్యాకప్ విఫలమైంది.';

  @override
  String get replaceDataTitle => 'ఈ ఫోన్‌లోని డేటాను మార్చాలా?';

  @override
  String replaceDataBody(int count) {
    return 'మీ ప్రొఫైల్, వాల్ట్‌లోని $count పత్రాలు ఈ బ్యాకప్‌లోని వాటితో మారతాయి.';
  }

  @override
  String get restore => 'రీస్టోర్ చేయండి';

  @override
  String get restored => 'రీస్టోర్ అయింది';

  @override
  String get deleteAllTitle => 'నా డేటా మొత్తం తొలగించాలా?';

  @override
  String get deleteAllBody =>
      'మీ ప్రొఫైల్, వాల్ట్ పత్రాలు, తయారు చేసిన ఫైళ్ళు, యాప్ లాక్ ఈ ఫోన్ నుండి తొలగించబడతాయి. దీన్ని వెనక్కి తేలేరు.';

  @override
  String get deleteEverything => 'అన్నీ తొలగించండి';

  @override
  String get allDataDeleted => 'డేటా మొత్తం తొలగించబడింది';

  @override
  String get secSecurity => 'భద్రత';

  @override
  String get appLock => 'యాప్ లాక్';

  @override
  String get appLockSub =>
      'యాప్ తెరిచినప్పుడు PIN అడుగుతుంది. ఇటీవలి యాప్‌లలో దాస్తుంది, స్క్రీన్‌షాట్‌లను ఆపుతుంది.';

  @override
  String get unlockFingerprint => 'వేలిముద్రతో తెరవండి';

  @override
  String get dataEncrypted => 'మీ డేటా ఎన్‌క్రిప్ట్ చేయబడింది';

  @override
  String get dataEncryptedSub =>
      'ప్రొఫైల్, వాల్ట్ ఈ ఫోన్‌లో మాత్రమే ఉండే కీతో ఎన్‌క్రిప్ట్ చేసి సేవ్ అవుతాయి.';

  @override
  String get secBackup => 'బ్యాకప్';

  @override
  String get saveBackupFile => 'బ్యాకప్ ఫైల్ సేవ్ చేయండి';

  @override
  String get saveBackupFileSub =>
      'మీరు ఎంచుకున్న పాస్‌ఫ్రేజ్‌తో భద్రం. ఏ ఫోన్‌లోనైనా రీస్టోర్ చేయవచ్చు.';

  @override
  String get restoreBackup => 'బ్యాకప్ ఫైల్ నుండి రీస్టోర్ చేయండి';

  @override
  String get checkExamUpdates => 'పరీక్ష అప్‌డేట్‌లు చూడండి';

  @override
  String get checkExamUpdatesSub =>
      'అన్ని పరీక్షల తాజా అప్‌లోడ్ సైజ్‌లు డౌన్‌లోడ్ చేయండి';

  @override
  String get secPrivacy => 'గోప్యత';

  @override
  String get deleteAllData => 'నా డేటా మొత్తం తొలగించండి';

  @override
  String get wrongPassphrase => 'పాస్‌ఫ్రేజ్ తప్పు, లేదా ఫైల్ మార్చబడింది.';

  @override
  String get notABackup => 'ఇది ExamKit బ్యాకప్ ఫైల్ కాదు.';

  @override
  String get updNotConfigured =>
      'ఈ వెర్షన్‌లో పరీక్ష అప్‌డేట్‌లు ఏర్పాటు చేయలేదు.';

  @override
  String get updUnreachable => 'అప్‌డేట్ సర్వర్‌ను చేరుకోలేకపోయాం.';

  @override
  String updUpToDate(int count) {
    return 'పరీక్ష సైజ్‌లు తాజాగా ఉన్నాయి ($count పరీక్షలు).';
  }

  @override
  String updUpdated(int count) {
    return 'అప్‌డేట్ అయింది: $count పరీక్షలు.';
  }

  @override
  String get updFailed => 'అప్‌డేట్ విఫలమైంది. ప్రస్తుత పరీక్ష సైజ్‌లే ఉంటాయి.';

  @override
  String get account => 'ఖాతా';

  @override
  String get accountsOff =>
      'ఈ వెర్షన్‌లో సైన్-ఇన్ ఏర్పాటు చేయలేదు. మిగతావన్నీ ఖాతా లేకుండానే పనిచేస్తాయి.';

  @override
  String get signInTitle => 'Googleతో సైన్ ఇన్ చేయండి';

  @override
  String get signInWhy =>
      'ఐచ్ఛికం. సైన్ ఇన్ చేస్తే మీ ప్రొఫైల్, వాల్ట్‌ను క్లౌడ్‌లో బ్యాకప్ చేసి కొత్త ఫోన్‌లో తిరిగి పొందవచ్చు. మిగతావన్నీ ఖాతా లేకుండానే పనిచేస్తాయి.';

  @override
  String get loginTooMany =>
      'చాలా సార్లు ప్రయత్నించారు. కొంతసేపటి తర్వాత ప్రయత్నించండి.';

  @override
  String get noInternet => 'కనెక్ట్ కాలేదు. మీ ఇంటర్నెట్ కనెక్షన్ చూడండి.';

  @override
  String get somethingWrong => 'ఏదో తప్పు జరిగింది. మళ్ళీ ప్రయత్నించండి.';

  @override
  String signedInAs(String name) {
    return '$nameతో సైన్ ఇన్ అయ్యారు';
  }

  @override
  String get cloudBackup => 'క్లౌడ్ బ్యాకప్';

  @override
  String get cloudBackupExplain =>
      'అప్‌లోడ్‌కు ముందు మీ డేటా ఈ ఫోన్‌లోనే మీ పాస్‌ఫ్రేజ్‌తో ఎన్‌క్రిప్ట్ అవుతుంది. దాన్ని వేరెవరూ చదవలేరు, మేము కూడా. ఆ తర్వాత, యాప్ నుండి బయటకు వెళ్ళినప్పుడు మార్పులు ఆటోమేటిక్‌గా బ్యాకప్ అవుతాయి.';

  @override
  String get turnOnCloudBackup => 'క్లౌడ్ బ్యాకప్ ఆన్ చేయండి';

  @override
  String lastBackup(String time) {
    return 'చివరి బ్యాకప్: $time';
  }

  @override
  String get notBackedUpYet => 'ఇంకా బ్యాకప్ కాలేదు';

  @override
  String get backUpNow => 'ఇప్పుడే బ్యాకప్ తీసుకోండి';

  @override
  String get backedUp => 'బ్యాకప్ అయింది';

  @override
  String get nothingToBackUp =>
      'బ్యాకప్ చేయడానికి ఇంకా ఏమీ లేదు. ముందు ప్రొఫైల్ నింపండి లేదా పత్రాలు జోడించండి.';

  @override
  String get cloudFoundTitle => 'బ్యాకప్ దొరికింది';

  @override
  String cloudFoundBody(String date) {
    return '$date నాటి క్లౌడ్ బ్యాకప్ ఉంది. దీన్ని ఈ ఫోన్‌లో రీస్టోర్ చేయాలా? ఈ ఫోన్‌లోని ప్రొఫైల్, వాల్ట్ మారతాయి.';
  }

  @override
  String get notNow => 'ఇప్పుడు వద్దు';

  @override
  String get restoreFromCloud => 'క్లౌడ్ బ్యాకప్ నుండి రీస్టోర్ చేయండి';

  @override
  String get stopCloudBackup => 'ఈ ఫోన్ నుండి బ్యాకప్ ఆపండి';

  @override
  String get deleteCloudCopy => 'క్లౌడ్ బ్యాకప్ తొలగించండి';

  @override
  String get deleteCloudCopyBody =>
      'క్లౌడ్‌లోని ఎన్‌క్రిప్ట్ చేసిన కాపీ తొలగించబడుతుంది. ఈ ఫోన్‌లోని డేటా అలాగే ఉంటుంది.';

  @override
  String get cloudCopyDeleted => 'క్లౌడ్ బ్యాకప్ తొలగించబడింది';

  @override
  String get signOut => 'సైన్ అవుట్ చేయండి';

  @override
  String get signOutBody =>
      'మీ డేటా ఈ ఫోన్‌లోనే ఉంటుంది. మళ్ళీ సైన్ ఇన్ అయ్యే వరకు క్లౌడ్ బ్యాకప్ ఆగుతుంది.';

  @override
  String get deleteAccount => 'ఖాతా తొలగించండి';

  @override
  String get deleteAccountBody =>
      'మీ క్లౌడ్ బ్యాకప్, ఖాతా తొలగించబడతాయి. ఈ ఫోన్‌లోని డేటా అలాగే ఉంటుంది.';

  @override
  String get accountDeleted => 'ఖాతా తొలగించబడింది';

  @override
  String get cloudNotFound => 'ఈ నంబర్‌కు క్లౌడ్ బ్యాకప్ ఏదీ లేదు.';

  @override
  String get cloudNeedsLogin =>
      'భద్రత కోసం, సైన్ అవుట్ చేసి మళ్ళీ సైన్ ఇన్ అయ్యాక ఖాతా తొలగించండి.';

  @override
  String get accountCardSignedOut => 'క్లౌడ్‌లో బ్యాకప్ చేయండి';

  @override
  String get accountCardSignedOutSub =>
      'Googleతో సైన్ ఇన్ చేయండి, ఫోన్ పోయినా డేటా పోదు';

  @override
  String get toolMyFiles => 'నా ఫైళ్ళు';

  @override
  String get toolMyFilesSub =>
      'మీరు తయారు చేసినవన్నీ, మళ్ళీ షేర్ చేయడానికి సిద్ధం';

  @override
  String get toolAge => 'వయో అర్హత';

  @override
  String get toolAgeSub => 'సడలింపుతో వయోపరిమితి చూడండి';

  @override
  String get toolPhotoSheet => 'A4పై ఫోటోలు ప్రింట్ చేయండి';

  @override
  String get toolPhotoSheetSub => 'కావలసినన్ని కాపీలు, అసలు సైజులో';

  @override
  String get noFilesYet =>
      'మీరు తయారు చేసే ఫైళ్ళు ఇక్కడ కనిపిస్తాయి: పరీక్ష కిట్లు, PDFలు, సైజ్ మార్చిన ఫోటోలు.';

  @override
  String filesKeptNote(int days) {
    return 'ఫైళ్ళు ఈ ఫోన్‌లో $days రోజులు ఉంటాయి. ఎక్కువ కాలం ఉంచడానికి సేవ్ చేయండి.';
  }

  @override
  String get today => 'ఈరోజు';

  @override
  String get yesterday => 'నిన్న';

  @override
  String get deleteFileTitle => 'ఈ ఫైల్ తొలగించాలా?';

  @override
  String get fileDeleted => 'ఫైల్ తొలగించబడింది';

  @override
  String get open => 'తెరవండి';

  @override
  String get openProfile => 'ప్రొఫైల్ తెరవండి';

  @override
  String get ageNoDob => 'ముందుగా ప్రొఫైల్‌లో మీ పుట్టిన తేదీ జోడించండి.';

  @override
  String get cutoffDate => 'వయసు లెక్కించే తేదీ';

  @override
  String get minAgeLabel => 'కనీస వయసు';

  @override
  String get maxAgeLabel => 'గరిష్ఠ వయోపరిమితి';

  @override
  String get maxAgeHelp =>
      'నోటిఫికేషన్‌లో ఉన్నట్టు: \"20–30 సంవత్సరాలు\" అయితే 30 ఇవ్వండి. పై తేదీ నాటికి మీకు 30 నిండి ఉండకూడదు.';

  @override
  String ageOnDate(String date, int years, int months, int days) {
    return '$date నాటికి మీ వయసు $years సంవత్సరాలు, $months నెలలు, $days రోజులు.';
  }

  @override
  String get ageEligible => 'మీరు వయోపరిమితిలో ఉన్నారు';

  @override
  String get ageTooYoung => 'మీ వయసు కనీస వయసు కంటే తక్కువ';

  @override
  String get ageTooOld => 'మీ వయసు గరిష్ఠ పరిమితి దాటింది';

  @override
  String bornFrom(String date) {
    return '$date లేదా ఆ తర్వాత పుట్టినవారు';
  }

  @override
  String bornUntil(String date) {
    return '$date లేదా ఆ ముందు పుట్టినవారు';
  }

  @override
  String relaxationApplied(int years) {
    return 'మీ కేటగిరీ లేదా దివ్యాంగతకు $years సంవత్సరాల సడలింపు కలిపాం';
  }

  @override
  String get exServicemanNote =>
      'మాజీ సైనికులకు సర్వీసు కాలాన్ని బట్టి అదనపు సడలింపు ఉంటుంది. నోటిఫికేషన్ చూడండి.';

  @override
  String get ageDisclaimer =>
      'వయోపరిమితులు, తేదీలు ప్రతిసారీ మారతాయి. దరఖాస్తుకు ముందు అధికారిక నోటిఫికేషన్‌తో నిర్ధారించుకోండి.';

  @override
  String get checkAgeButton => 'చూడండి';

  @override
  String get photoSheetIntro =>
      'అసలు ప్రింట్ సైజ్‌లో ఒకేలాంటి ఫోటోల పేజీ తయారు చేస్తుంది. \"పేజీకి సరిపెట్టు\" కాకుండా 100% స్కేల్‌లో ప్రింట్ చేయండి.';

  @override
  String get vaultPhoto => 'వాల్ట్ ఫోటో';

  @override
  String get photoSizeLabel => 'ఫోటో సైజ్';

  @override
  String get sizePassport => 'పాస్‌పోర్ట్ (35×45 mm)';

  @override
  String get sizeStamp => 'స్టాంప్ (25×35 mm)';

  @override
  String get sizeSquare => '2×2 అంగుళాలు (51×51 mm)';

  @override
  String get paper => 'కాగితం';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperPhoto => '4×6 అంగుళాల ఫోటో ప్రింట్';

  @override
  String get addNameDate => 'ఫోటో కింద పేరు, తేదీ ప్రింట్ చేయండి';

  @override
  String get createSheet => 'ప్రింట్ షీట్ తయారు చేయండి';

  @override
  String get sheetReady => 'ప్రింట్ షీట్ సిద్ధం';

  @override
  String get ageFemale => 'మహిళా అభ్యర్థి';

  @override
  String ageDomicile(String state) {
    return '$state స్థానికులు';
  }

  @override
  String get ageDomicileHelp =>
      'వయో సడలింపు రాష్ట్ర స్థానికులకు మాత్రమే; ఇతరులకు జనరల్ పరిమితి వర్తిస్తుంది.';

  @override
  String get examsAll => 'అన్నీ';

  @override
  String get examsNational => 'అఖిల భారత';

  @override
  String get noUploadsToMake =>
      'ExamKit ఇంకా ఈ పరీక్ష అప్‌లోడ్ ఫైళ్లను తయారు చేయలేదు. పైన ఉన్న నోట్స్ చూడండి.';

  @override
  String get docGroupExamUploads => 'పరీక్ష ఫారాల కోసం';

  @override
  String get docGroupIdentity => 'గుర్తింపు పత్రాలు';

  @override
  String get docGroupEducation => 'విద్య';

  @override
  String get docGroupCategory => 'కేటగిరీ మరియు నివాసం';

  @override
  String get docGroupOther => 'ఇతరాలు';

  @override
  String docsAddedCount(int added, int total) {
    return '$totalలో $added జోడించారు';
  }

  @override
  String get docAadhaar => 'ఆధార్ కార్డ్';

  @override
  String get docAadhaarHint =>
      'రెండు వైపులా. కొన్ని ఫారాలు ముందు, వెనుక రెండూ కలిపి అడుగుతాయి.';

  @override
  String get docPan => 'పాన్ కార్డ్';

  @override
  String get docPanHint => 'ముందు వైపు';

  @override
  String get docVoterId => 'ఓటర్ ఐడీ కార్డ్';

  @override
  String get docVoterIdHint => 'రెండు వైపులా';

  @override
  String get docDrivingLicence => 'డ్రైవింగ్ లైసెన్స్';

  @override
  String get docDrivingLicenceHint => 'డ్రైవర్ పోస్టులకు అవసరం';

  @override
  String get docClass10 => '10వ తరగతి మార్కుల జాబితా / సర్టిఫికెట్';

  @override
  String get docClass10Hint =>
      'చాలా పరీక్షలు పుట్టిన తేదీని దీని నుంచే తీసుకుంటాయి';

  @override
  String get docClass12 => '12వ తరగతి / ఇంటర్ మార్కుల జాబితా / సర్టిఫికెట్';

  @override
  String get docClass12Hint => 'మార్కుల జాబితా మరియు పాస్ సర్టిఫికెట్';

  @override
  String get docGraduation => 'డిగ్రీ సర్టిఫికెట్ / మార్కుల జాబితాలు';

  @override
  String get docGraduationHint =>
      'డిగ్రీ లేదా ప్రొవిజనల్ సర్టిఫికెట్, మరియు మార్కుల జాబితాలు';

  @override
  String get docPostGraduation => 'పీజీ డిగ్రీ / మార్కుల జాబితాలు';

  @override
  String get docPostGraduationHint => 'ఉంటే';

  @override
  String get docCaste => 'కుల ధృవీకరణ పత్రం';

  @override
  String get docCasteHint =>
      'SC, ST లేదా OBC. బిహార్‌లో: EBC (అనుబంధం-I) లేదా BC (అనుబంధం-II).';

  @override
  String get docNclCentral => 'OBC-NCL సర్టిఫికెట్ (కేంద్ర ఫార్మాట్)';

  @override
  String get docNclCentralHint =>
      'UPSC, SSC, బ్యాంకులు, రైల్వే, NTA పరీక్షలకు: భారత ప్రభుత్వ ఫార్మాట్';

  @override
  String get docNclState => 'నాన్-క్రీమీ లేయర్ సర్టిఫికెట్ (రాష్ట్ర ఫార్మాట్)';

  @override
  String get docNclStateHint =>
      'రాష్ట్ర పరీక్షలకు, ఉదా. బిహార్‌లో BC/EBC నాన్-క్రీమీ లేయర్';

  @override
  String get docEwsCentral => 'EWS సర్టిఫికెట్ (కేంద్ర ఫార్మాట్)';

  @override
  String get docEwsCentralHint =>
      'కేంద్ర పరీక్షలకు, భారత ప్రభుత్వ ఫార్మాట్‌లో ఆదాయ, ఆస్తుల సర్టిఫికెట్';

  @override
  String get docEwsState => 'EWS సర్టిఫికెట్ (రాష్ట్ర ఫార్మాట్)';

  @override
  String get docEwsStateHint => 'రాష్ట్ర పరీక్షలకు, మీ రాష్ట్ర ఫార్మాట్‌లో';

  @override
  String get docIncome => 'ఆదాయ ధృవీకరణ పత్రం';

  @override
  String get docIncomeHint => 'మీ తహసీల్ / మండల కార్యాలయం జారీ చేసినది';

  @override
  String get docDomicile => 'నివాస ధృవీకరణ పత్రం';

  @override
  String get docDomicileHint => 'రాష్ట్ర రిజర్వేషన్, వయో సడలింపు కోసం అవసరం';

  @override
  String get docDisability => 'వైకల్య ధృవీకరణ పత్రం (UDID)';

  @override
  String get docDisabilityHint => 'PwBD రిజర్వేషన్, వయో సడలింపు కోసం';

  @override
  String get docOther => 'ఇతర పత్రం';

  @override
  String get docOtherHint =>
      'మాజీ సైనికులు, NCC, క్రీడలు లేదా ఇతర ఏదైనా సర్టిఫికెట్';

  @override
  String get docRenewYearly =>
      'సాధారణంగా ప్రస్తుత ఆర్థిక సంవత్సరంలో జారీ అయి ఉండాలి. నోటిఫికేషన్ చూడండి.';

  @override
  String get docScanPages => 'పేజీలు స్కాన్ చేసి ఒకే PDF';

  @override
  String get docChoosePdf => 'PDF ఎంచుకోండి';

  @override
  String get docView => 'చూడండి';

  @override
  String get docMakeSmaller => 'చిన్నది చేయండి';

  @override
  String get saveThisFileAs => 'ఈ ఫైల్‌ను ఇలా సేవ్ చేయండి';

  @override
  String docIssuedOn(String date) {
    return '$dateన జారీ';
  }

  @override
  String get docSetIssueDate => 'జారీ తేదీ ఇవ్వండి';

  @override
  String get docIssueDatePrompt => 'సర్టిఫికెట్‌పై ముద్రించిన తేదీ';

  @override
  String docIssuedBeforeFy(String date) {
    return '$dateకి ముందు జారీ అయింది, కాబట్టి కొత్త నోటిఫికేషన్లకు పాతది కావచ్చు. నోటిఫికేషన్ చూడండి.';
  }

  @override
  String get docNoIssueDate =>
      'పాతది అయినప్పుడు హెచ్చరిక రావాలంటే జారీ తేదీ ఇవ్వండి.';

  @override
  String docsOutdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పాతవి కావచ్చు',
      one: '1 పాతది కావచ్చు',
    );
    return '$_temp0';
  }

  @override
  String docFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఫైళ్లు',
      one: '1 ఫైల్',
    );
    return '$_temp0';
  }

  @override
  String docFileN(int n) {
    return 'ఫైల్ $n';
  }

  @override
  String get docAddAnother => 'మరో ఫైల్ జోడించండి';

  @override
  String get docCombinePdf => 'అన్నింటినీ ఒకే PDFగా కలపండి';

  @override
  String get docMoveUp => 'పైకి జరపండి';

  @override
  String get docMoveDown => 'కిందికి జరపండి';

  @override
  String get docDragToReorder => 'క్రమం మార్చడానికి లాగండి';

  @override
  String get editPage => 'పేజీ సవరించండి';

  @override
  String get done => 'పూర్తయింది';

  @override
  String get dragCornersHint => 'మూలలను లాగి పత్రం అంచులపై ఉంచండి';

  @override
  String get edgesNotFound =>
      'అంచులు కనిపించలేదు. మూలలను మీరే లాగి పత్రంపై ఉంచండి.';

  @override
  String get autoDetectEdges => 'అంచులను ఆటోమేటిక్‌గా కనుగొనండి';

  @override
  String get wholePhoto => 'పూర్తి ఫోటో';

  @override
  String get cropTab => 'క్రాప్';

  @override
  String get filterTab => 'ఫిల్టర్';

  @override
  String get filterOriginal => 'అసలు';

  @override
  String get filterEnhanced => 'స్పష్టమైన రంగు';

  @override
  String get filterGrayscale => 'గ్రే';

  @override
  String get filterBlackWhite => 'నలుపు తెలుపు';

  @override
  String get scanWithCamera => 'కెమెరాతో స్కాన్ చేయండి';

  @override
  String get scanWithCameraHint =>
      'అంచులు కనుగొని ప్రతి పేజీని నిటారుగా, స్పష్టంగా చేస్తుంది';

  @override
  String get choosePhotos => 'ఫోటోలు ఎంచుకోండి';

  @override
  String get addPages => 'పేజీలు జోడించండి';

  @override
  String get tapPageToEdit =>
      'క్రాప్, తిప్పడం లేదా రూపం మార్చడానికి పేజీని తాకండి. క్రమం మార్చడానికి ⋮⋮ లాగండి.';

  @override
  String get edgesFoundAdjust =>
      'అంచులు కనుగొని క్రాప్ చేశాం. మార్చడానికి పేజీని తాకండి.';

  @override
  String get editPages => 'పేజీలు సవరించండి';

  @override
  String get startNewPdf => 'కొత్త PDF';

  @override
  String get pdfSettings => 'PDF సెట్టింగ్‌లు';

  @override
  String get makeAnotherCopy => 'మరో కాపీ తయారు చేయండి';

  @override
  String get gotIt => 'అర్థమైంది';

  @override
  String get undo => 'రద్దు చేయండి';

  @override
  String get allow => 'అనుమతించండి';

  @override
  String get reload => 'మళ్లీ లోడ్ చేయండి';

  @override
  String get openInBrowser => 'బ్రౌజర్‌లో తెరవండి';

  @override
  String get copyLink => 'లింక్ కాపీ చేయండి';

  @override
  String get copyPanel => 'వివరాలు కాపీ చేయండి';

  @override
  String get copyPanelHelp => 'విలువను తాకి కాపీ చేసి, ఫారంలో పేస్ట్ చేయండి.';

  @override
  String get toolFillTitle => 'ఫారం నింపండి';

  @override
  String get toolFillSubtitle =>
      'అధికారిక పోర్టల్ తెరిచి ప్రొఫైల్ నుండి నింపండి';

  @override
  String get fillInExamKit => 'ExamKit‌లో ఫారం నింపండి';

  @override
  String get fillThisPage => 'ఈ పేజీ నింపండి';

  @override
  String get fillNotOfficial => 'అధికారిక సైట్ కాదు';

  @override
  String get fillOnlyOfficial =>
      'మీ వివరాలు సురక్షితంగా ఉంచడానికి ExamKit అధికారిక ప్రభుత్వ, పరీక్ష సంస్థ సైట్‌లలో మాత్రమే ఫారాలు నింపుతుంది.';

  @override
  String get fillNoFields =>
      'ఈ పేజీలో ఫారం లేదు. ముందుగా దరఖాస్తు ఫారం తెరవండి.';

  @override
  String get fillProfileEmpty =>
      'మీ ప్రొఫైల్ ఖాళీగా ఉంది. ముందుగా ప్రొఫైల్‌లో వివరాలు ఇవ్వండి.';

  @override
  String get fillNothingToDo =>
      'ఇక్కడ కొత్తగా నింపడానికి ఏమీ లేదు. ఇప్పటికే నింపిన ఖాళీలు అలాగే ఉంచాం.';

  @override
  String get fillFailed =>
      'ఈ పేజీ చదవలేకపోయాం. బదులుగా \'వివరాలు కాపీ చేయండి\' వాడండి.';

  @override
  String fillDone(int n) {
    return '$n ఖాళీలు నింపాం';
  }

  @override
  String get fillCheckBeforeSubmit =>
      'నింపిన ఖాళీలు ఆకుపచ్చ రంగులో కనిపిస్తాయి. సమర్పించే ముందు ప్రతిదీ తనిఖీ చేయండి. ExamKit ఎప్పుడూ తనంతట తానుగా సమర్పించదు.';

  @override
  String get fillChooseYourself => 'వీటిని మీరే ఎంచుకోండి:';

  @override
  String get fillOverwrite => 'పాత విలువలు మార్చి మళ్లీ నింపండి';

  @override
  String get fillPickFile => 'అప్‌లోడ్ కోసం ఫైల్ ఎంచుకోండి';

  @override
  String get fillFromKit => 'ఈ పరీక్ష కిట్ నుండి';

  @override
  String get fillNoKitYet =>
      'ఈ పరీక్షకు ఇంకా కిట్ తయారు కాలేదు. పరీక్ష పేజీ నుండి తయారు చేయండి.';

  @override
  String get fillOtherFile => 'ఇతర';

  @override
  String get fillChooseFromPhone => 'ఫోన్ నుండి ఎంచుకోండి';

  @override
  String get fillCameraTitle => 'కెమెరా అనుమతించాలా?';

  @override
  String fillCameraBody(String site) {
    return '$site కెమెరా వాడాలనుకుంటోంది, ఉదా. లైవ్ ఫోటో తీయడానికి.';
  }

  @override
  String get fillIntroTitle => 'ఫారం నింపడం ఎలా పనిచేస్తుంది';

  @override
  String get fillIntro1 => 'ఎప్పటిలాగే లాగిన్ అయి దరఖాస్తు ఫారం తెరవండి.';

  @override
  String get fillIntro2 =>
      '\'ఈ పేజీ నింపండి\' తాకండి. మీ ప్రొఫైల్ వివరాలు సరిపోయే ఖాళీల్లో నిండుతాయి.';

  @override
  String get fillIntro3 =>
      'ప్రతి విలువ తనిఖీ చేయండి. క్యాప్చా, OTP, డిక్లరేషన్, సమర్పించు బటన్ ఎప్పుడూ మీరే చేయాలి.';

  @override
  String get fillIntro4 =>
      'ఇది అధికారిక సైట్‌లలో మాత్రమే పనిచేస్తుంది. మీ వివరాలు ఫోన్ బయటికి వెళ్లవు.';

  @override
  String get portalsNational => 'జాతీయ పరీక్షలు';

  @override
  String get portalsState => 'రాష్ట్ర పరీక్షలు';

  @override
  String get portalSearch => 'పోర్టల్‌లు వెతకండి';

  @override
  String get portalOpenOther => 'మరో అధికారిక సైట్ తెరవండి';

  @override
  String get portalUrlHint => 'https://….gov.in';

  @override
  String get portalOpen => 'తెరవండి';

  @override
  String get remindersChannel => 'సర్టిఫికెట్ గడువు';

  @override
  String get remindersChannelSub =>
      'ఆదాయ, EWS లేదా NCL సర్టిఫికెట్ గడువు ముగిసే ముందు గుర్తుచేయడం';

  @override
  String reminderSoonTitle(String doc, String date) {
    return '$doc $date వరకు చెల్లుతుంది';
  }

  @override
  String get reminderSoonBody =>
      'తర్వాతి ఫారానికి సిద్ధంగా ఉండేలా ఇప్పుడే కొత్తదానికి దరఖాస్తు చేయండి.';

  @override
  String reminderExpiredTitle(String doc) {
    return '$doc గడువు ముగిసింది';
  }

  @override
  String reminderExpiredBody(String date) {
    return 'ఇది $date వరకు చెల్లింది. దరఖాస్తు చేసే ముందు కొత్తది తీసుకోండి.';
  }

  @override
  String get remindersSetting => 'రిమైండర్లు';

  @override
  String get remindersSettingSub =>
      'ట్రాక్ చేసే దరఖాస్తు తేదీలు, వాల్ట్ సర్టిఫికెట్ల గడువు ముగిసే ముందు';

  @override
  String docsExpireSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count త్వరలో గడువు ముగుస్తాయి',
      one: '1 త్వరలో గడువు ముగుస్తుంది',
    );
    return '$_temp0';
  }

  @override
  String docExpiredOn(String date) {
    return '$dateన గడువు ముగిసింది';
  }

  @override
  String docDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days రోజులు మిగిలాయి',
      one: '1 రోజు మిగిలింది',
      zero: 'ఈరోజే చివరి రోజు',
    );
    return '$_temp0';
  }

  @override
  String docValidTill(String date) {
    return '$date వరకు చెల్లుతుంది';
  }

  @override
  String get docSetValidUntil => 'చెల్లుబాటు తేదీ ఇవ్వండి';

  @override
  String get docClearValidUntil => 'చెల్లుబాటు తేదీ తీసివేయండి';

  @override
  String get docValidUntilPrompt =>
      'ఎప్పటి వరకు చెల్లుతుంది (సర్టిఫికెట్‌పై ముద్రించినది)';

  @override
  String get homeCertsLapsing => 'పునరుద్ధరించాల్సిన సర్టిఫికెట్లు';

  @override
  String get ocrTitle => 'పత్రం నుండి నింపండి';

  @override
  String get ocrProfileCard => 'ఆధార్ లేదా మార్కుల జాబితా నుండి నింపండి';

  @override
  String get ocrProfileCardSub =>
      'ఫోటో తీయండి; సేవ్ చేసే ముందు ప్రతి వివరం తనిఖీ చేయండి';

  @override
  String get ocrReadIntoProfile => 'వివరాలు ప్రొఫైల్‌లోకి తీసుకోండి';

  @override
  String get ocrChooseDoc => 'ఏ పత్రం?';

  @override
  String get ocrReadsAadhaar =>
      'పేరు, పుట్టిన తేదీ, లింగం, చిరునామా, చివరి 4 అంకెలు';

  @override
  String get ocrReadsMarksheet =>
      'బోర్డు, రోల్ నంబర్, సంవత్సరం, మార్కులు, తల్లిదండ్రుల పేర్లు';

  @override
  String get ocrPhotoTips =>
      'మంచి వెలుతురులో చదునుగా ఉంచి, పేజీ మొత్తం ఫ్రేమ్‌లో ఉండేలా, మెరుపు లేకుండా చూడండి.';

  @override
  String get ocrFromVault => 'వాల్ట్ నుండి';

  @override
  String get ocrNewPhotoOrPdf => 'ఫోటో తీయండి లేదా ఫైల్ ఎంచుకోండి';

  @override
  String get ocrNewPhotoOrPdfSub =>
      'కెమెరా, గ్యాలరీ, స్కానర్ లేదా PDF (DigiLocker PDF ఉత్తమం)';

  @override
  String get ocrReading => 'మీ ఫోన్‌లో పత్రం చదువుతున్నాం…';

  @override
  String get ocrPrivacy =>
      'మీ ఫోన్‌లోనే చదువుతాం; ఏదీ అప్‌లోడ్ కాదు. ఆధార్‌లో చివరి 4 అంకెలు మాత్రమే ఉంచుతాం.';

  @override
  String get ocrCheckEach =>
      'ప్రతి విలువను పత్రంతో సరిపోల్చండి. తప్పుగా చదివినదాన్ని సరిచేయండి; వద్దనుకున్నదాని టిక్ తీసేయండి.';

  @override
  String get ocrAlreadyInProfile => 'ఇప్పటికే ప్రొఫైల్‌లో ఉంది';

  @override
  String ocrReplaces(String value) {
    return 'దీని స్థానంలో: $value';
  }

  @override
  String ocrAddToProfile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count వివరాలు జోడించండి',
      one: '1 వివరం జోడించండి',
      zero: 'సేవ్ చేయండి',
    );
    return '$_temp0';
  }

  @override
  String ocrSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ప్రొఫైల్‌కు $count వివరాలు జోడించాం',
      one: 'ప్రొఫైల్‌కు 1 వివరం జోడించాం',
      zero: 'సేవ్ అయింది',
    );
    return '$_temp0';
  }

  @override
  String ocrAlsoSaveToVault(String doc) {
    return 'ఈ $docను వాల్ట్‌లో కూడా ఉంచండి';
  }

  @override
  String get ocrNothingFound =>
      'ఏ వివరమూ చదవలేకపోయాం. మంచి వెలుతురులో స్పష్టమైన ఫోటో లేదా DigiLocker PDF ప్రయత్నించండి.';

  @override
  String get ocrTryAgain => 'మరో ఫోటో ప్రయత్నించండి';

  @override
  String get ocrShowText => 'చదివిన వచనం చూపించండి';

  @override
  String get ocrFailed => 'ఈ ఫైల్ చదవలేకపోయాం. బదులుగా ఫోటో ప్రయత్నించండి.';

  @override
  String get ocrLockedPdf =>
      'ఈ PDF లాక్ అయి ఉంది. పాస్‌వర్డ్ ఇవ్వండి లేదా ఫోటో వాడండి.';

  @override
  String get ocrPdfPassword => 'PDF పాస్‌వర్డ్';

  @override
  String get ocrPdfPasswordHint =>
      'ఇ-ఆధార్‌కు: పేరులోని మొదటి 4 అక్షరాలు ఇంగ్లీష్ క్యాపిటల్స్‌లో, తర్వాత పుట్టిన సంవత్సరం (ఉదా. RAHU2001).';

  @override
  String get myApplications => 'నా దరఖాస్తులు';

  @override
  String get trackAnExam => 'పరీక్షను ట్రాక్ చేయండి';

  @override
  String get trackerEmpty =>
      'ప్రతి దరఖాస్తును ఒకేచోట ఉంచండి: దరఖాస్తు నంబర్, ఫీజు, చివరి తేదీ, అడ్మిట్ కార్డ్, పరీక్ష తేదీ, రిమైండర్లతో. మొదలుపెట్టడానికి \'పరీక్షను ట్రాక్ చేయండి\' నొక్కండి.';

  @override
  String get feePaid => 'ఫీజు చెల్లించారు';

  @override
  String get feeNotPaid => 'ఫీజు బాకీ';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days రోజుల్లో',
      one: 'రేపు',
      zero: 'ఈరోజు',
    );
    return '$_temp0';
  }

  @override
  String appNoShort(String no) {
    return 'దరఖాస్తు నం. $no';
  }

  @override
  String trackOtherExam(String name) {
    return '\"$name\" ట్రాక్ చేయండి (జాబితాలో లేదు)';
  }

  @override
  String get deleteApplication => 'దరఖాస్తు తొలగించండి';

  @override
  String deleteApplicationBody(String name) {
    return '$name, దాని ఫైళ్లను ఈ ఫోన్ నుండి తొలగించాలా? పోర్టల్‌లోని దరఖాస్తుపై ప్రభావం ఉండదు.';
  }

  @override
  String get applicationNotFound => 'ఈ దరఖాస్తు తొలగించబడింది.';

  @override
  String get copy => 'కాపీ చేయండి';

  @override
  String get openExamPage => 'పరీక్ష పేజీ తెరవండి';

  @override
  String get applicationYear => 'సంవత్సరం';

  @override
  String get openPortal => 'పోర్టల్ తెరవండి';

  @override
  String get applicationStatus => 'స్థితి';

  @override
  String get applicationNumbers => 'నంబర్లు';

  @override
  String get applicationNo => 'దరఖాస్తు నంబర్';

  @override
  String get registrationNo => 'రిజిస్ట్రేషన్ / OTR నంబర్';

  @override
  String get registrationNoHelp =>
      'వన్ టైమ్ రిజిస్ట్రేషన్ ID, పోర్టల్ వాడితే (UPSC, SSC, రాష్ట్ర PSC)';

  @override
  String get passwordHint => 'పాస్‌వర్డ్ సూచన';

  @override
  String get passwordHintHelp =>
      'గుర్తుంచుకోవడానికి సూచన మాత్రమే, అసలు పాస్‌వర్డ్ ఎప్పుడూ కాదు';

  @override
  String get fee => 'ఫీజు';

  @override
  String get feeAmount => 'మొత్తం (₹)';

  @override
  String get transactionId => 'లావాదేవీ / రిఫరెన్స్ ID';

  @override
  String get importantDates => 'ముఖ్యమైన తేదీలు';

  @override
  String get importantDatesHelp =>
      'నోటిఫికేషన్ నుండి తేదీలు ఇవ్వండి. ప్రతిదానికి ముందు గుర్తు చేస్తాం.';

  @override
  String get addDate => 'తేదీ ఇవ్వండి';

  @override
  String get resultNote => 'ఫలితం (అర్హత, మార్కులు, ర్యాంక్…)';

  @override
  String get applicationFiles => 'ఫైళ్లు';

  @override
  String get addApplicationFile =>
      'కన్ఫర్మేషన్ పేజీ, రసీదు లేదా అడ్మిట్ కార్డ్ జోడించండి';

  @override
  String get notes => 'గమనికలు';

  @override
  String get trackerPrivacy =>
      'ఈ ఫోన్‌లో ఎన్‌క్రిప్ట్ చేసి సేవ్ అవుతుంది, బ్యాకప్ వాడితే అందులోనూ.';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count దరఖాస్తులు',
      one: '1 దరఖాస్తు',
    );
    return '$_temp0';
  }

  @override
  String get openMyApplication => 'నా దరఖాస్తు తెరవండి';

  @override
  String get trackThisApplication => 'ఈ దరఖాస్తును ట్రాక్ చేయండి';

  @override
  String get comingUp => 'రాబోయేవి';

  @override
  String get seeAll => 'అన్నీ చూడండి';

  @override
  String get saveToTracker => 'నా దరఖాస్తుల్లో సేవ్ చేయండి';

  @override
  String get kdLastDate => 'దరఖాస్తుకు చివరి తేదీ';

  @override
  String get kdFeeLastDate => 'ఫీజుకు చివరి తేదీ';

  @override
  String get kdCorrectionFrom => 'సవరణ విండో తెరుచుకుంటుంది';

  @override
  String get kdCorrectionTill => 'సవరణ విండో మూసుకుంటుంది';

  @override
  String get kdAdmitCard => 'అడ్మిట్ కార్డ్ విడుదల';

  @override
  String get kdExamDate => 'పరీక్ష తేదీ';

  @override
  String get kdAnswerKey => 'ఆన్సర్ కీ';

  @override
  String get kdResult => 'ఫలితం';

  @override
  String get stPlanned => 'దరఖాస్తు చేయాలి';

  @override
  String get stApplied => 'దరఖాస్తు చేశాను';

  @override
  String get stAdmitCard => 'అడ్మిట్ కార్డ్ వచ్చింది';

  @override
  String get stAppeared => 'పరీక్ష రాశాను';

  @override
  String get stResult => 'ఫలితం వచ్చింది';

  @override
  String get fkConfirmation => 'కన్ఫర్మేషన్ పేజీ';

  @override
  String get fkFeeReceipt => 'ఫీజు రసీదు';

  @override
  String get fkAdmitCard => 'అడ్మిట్ కార్డ్';

  @override
  String get fkOther => 'ఇతర ఫైల్';

  @override
  String reminderAppTitle(String exam, String what) {
    return '$exam: $what';
  }

  @override
  String reminderAppEarly(String date) {
    return '3 రోజుల్లో, $dateన. చివరి రోజు వరకు ఆగకండి; పోర్టల్‌లు నెమ్మదిస్తాయి.';
  }

  @override
  String reminderAppToday(String date) {
    return 'ఈరోజు, $date.';
  }

  @override
  String get reminderExamEve =>
      'రేపు. అడ్మిట్ కార్డ్, అసలు ఫోటో ID, ఫోటోలు సిద్ధంగా ఉంచి, రిపోర్టింగ్ సమయం చూసుకోండి.';

  @override
  String get reminderExamDay =>
      'ఈరోజు. అడ్మిట్ కార్డ్, అసలు ఫోటో ID తీసుకెళ్లి, గేట్ మూసే ముందే చేరుకోండి. ఆల్ ది బెస్ట్!';

  @override
  String get remindersAppChannel => 'దరఖాస్తు తేదీలు';

  @override
  String get remindersAppChannelSub =>
      'మీరు ట్రాక్ చేసే పరీక్షల చివరి తేదీలు, అడ్మిట్ కార్డ్, పరీక్ష రోజు, ఫలితాలు';

  @override
  String get notices => 'పరీక్ష ప్రకటనలు';

  @override
  String get noticesFollowing => 'ఫాలో చేస్తున్నవి';

  @override
  String get noticesAll => 'అన్నీ';

  @override
  String get noticesNone => 'ఇంకా ప్రకటనలు లేవు.';

  @override
  String get noticesNoneFollowing =>
      'ఒక పరీక్షను ఫాలో చేయండి లేదా దరఖాస్తును ట్రాక్ చేయండి, దాని ప్రకటనలు ఇక్కడ కనిపిస్తాయి.';

  @override
  String get noticeNew => 'కొత్తది';

  @override
  String get noticeTentative => 'తాత్కాలికం';

  @override
  String get noticeTentativeHelp => 'తేదీలు మారవచ్చు. అధికారిక ప్రకటన చూడండి.';

  @override
  String get noticeSource => 'అధికారిక ప్రకటన';

  @override
  String noticePublished(String date) {
    return 'ప్రచురణ $date';
  }

  @override
  String get noticeReferenceOnly =>
      'సమాచారం కోసం మాత్రమే: ఈ తేదీలు మీ దరఖాస్తులో చేరవు.';

  @override
  String get followExam => 'ఫాలో చేయండి';

  @override
  String get followingExam => 'ఫాలో చేస్తున్నారు';

  @override
  String get followHelp =>
      'అధికారిక ప్రకటనల నుండి చివరి తేదీ రిమైండర్లు పొందండి';

  @override
  String get followedViaApplication =>
      'ఈ దరఖాస్తును ట్రాక్ చేస్తున్నంత వరకు ఫాలో అవుతుంది';

  @override
  String get feedUpdated => 'ప్రకటనలు అప్‌డేట్ అయ్యాయి';

  @override
  String get feedUpToDate => 'ప్రకటనలు తాజాగా ఉన్నాయి';

  @override
  String get feedOffline =>
      'కొత్త ప్రకటనలు చూడలేకపోయాం. ఆన్‌లైన్‌లో ఉన్నప్పుడు మళ్లీ ప్రయత్నించండి.';

  @override
  String get feedNotConfigured =>
      'ఈ వెర్షన్ దానితో వచ్చిన ప్రకటనలను మాత్రమే చూపిస్తుంది.';

  @override
  String get officialDatesTitle => 'అధికారిక తేదీలు';

  @override
  String get officialDatesBody =>
      'అధికారిక ప్రకటనలో మీ దరఖాస్తులో లేని తేదీలు ఉన్నాయి:';

  @override
  String officialDateYours(String date) {
    return 'మీది: $date';
  }

  @override
  String get useOfficialDates => 'అధికారిక తేదీలు వాడండి';

  @override
  String get officialDatesApplied => 'అధికారిక తేదీలు జోడించబడ్డాయి';

  @override
  String get homeNewNotices => 'కొత్త పరీక్ష ప్రకటనలు';

  @override
  String get nkCalendar => 'వార్షిక క్యాలెండర్';

  @override
  String get nkNotification => 'నోటిఫికేషన్';

  @override
  String get nkDates => 'షెడ్యూల్';

  @override
  String get nkCorrection => 'సవరణ గడువు';

  @override
  String get nkAdmitCard => 'హాల్ టికెట్';

  @override
  String get nkAnswerKey => 'ఆన్సర్ కీ';

  @override
  String get nkResult => 'ఫలితం';

  @override
  String get nkOther => 'ప్రకటన';

  @override
  String get fillAuto => 'ఆటోమేటిక్‌గా నింపండి';

  @override
  String get rememberTitle => 'తదుపరి ఫారమ్‌ల కోసం గుర్తుంచుకోండి';

  @override
  String get rememberHelp =>
      'ఇవి మీరే నింపారు. ఇతర అధికారిక ఫారమ్‌లలో ఇవే ప్రశ్నలను ExamKit నింపగలదు. ఇవి మీ ప్రొఫైల్‌తో ఎన్‌క్రిప్ట్ అయి ఉంటాయి.';

  @override
  String get rememberToProfile => 'మీ ప్రొఫైల్‌లో చేరుతుంది';

  @override
  String get rememberDiscard => 'సేవ్ చేయవద్దు';

  @override
  String rememberSaved(int n) {
    return '$n సమాధానాలు సేవ్ అయ్యాయి';
  }

  @override
  String get fillAttachTitle => 'మీ కిట్ నుండి జత చేయండి:';

  @override
  String get fillAttach => 'ఫైళ్లు జత చేయండి';

  @override
  String fillAttached(int n) {
    return '$n ఫైళ్లు జత అయ్యాయి. పేజీలో ప్రివ్యూ చూడండి.';
  }

  @override
  String get savedAnswersTitle => 'సేవ్ చేసిన ఫారమ్ సమాధానాలు';

  @override
  String savedAnswersSub(int n) {
    return 'ప్రొఫైల్‌లో లేని ప్రశ్నలకు $n సమాధానాలు';
  }

  @override
  String get savedAnswersHelp =>
      'అధికారిక పోర్టల్‌లలో మీరు నింపిన సమాధానాలు. ఇతర ఫారమ్‌లలో ఇవే ప్రశ్నలను ExamKit నింపుతుంది.';

  @override
  String get savedAnswersEmpty =>
      'ఇంకా ఏమీ సేవ్ కాలేదు. పోర్టల్‌లో ప్రొఫైల్‌లో లేని సమాధానం నింపితే, దాన్ని గుర్తుంచుకోవాలా అని ExamKit అడుగుతుంది.';

  @override
  String get savedAnswersDeleteAll => 'సేవ్ చేసిన అన్ని సమాధానాలు తొలగించండి';

  @override
  String get editAnswer => 'సమాధానం మార్చండి';

  @override
  String get secPostGraduation => 'పీజీ';

  @override
  String get fReligion => 'మతం';

  @override
  String get optHindu => 'హిందూ';

  @override
  String get optMuslim => 'ముస్లిం';

  @override
  String get optChristian => 'క్రైస్తవ';

  @override
  String get optSikh => 'సిక్కు';

  @override
  String get optBuddhist => 'బౌద్ధ';

  @override
  String get optJain => 'జైన';

  @override
  String get optParsi => 'పార్సీ';

  @override
  String get optOther => 'ఇతర';

  @override
  String get jobsTitle => 'తాజా ఉద్యోగాలు';

  @override
  String get jobsOpenNow => 'ఇప్పుడు తెరిచి ఉంది';

  @override
  String get jobsUpcoming => 'రాబోయేవి';

  @override
  String get jobsEmpty =>
      'ఇప్పుడు ఇక్కడ ఏమీ లేదు. కొత్త ప్రకటనల కోసం కిందికి లాగండి.';

  @override
  String get jobsOfficialOnly =>
      'ప్రతి ఉద్యోగం నియామక సంస్థ స్వంత ప్రకటన నుండి తీసుకున్నది. దరఖాస్తు అధికారిక సైట్‌లో తెరుచుకుంటుంది.';

  @override
  String get jobsMyState => 'నా రాష్ట్రం + అఖిల భారత';

  @override
  String jobPosts(int n) {
    return '$n పోస్టులు';
  }

  @override
  String jobClosesIn(int n) {
    return 'తెరిచి ఉంది · $n రోజులు మిగిలాయి';
  }

  @override
  String get jobLastDayToday => 'తెరిచి ఉంది · ఈరోజే చివరి రోజు';

  @override
  String get jobOpen => 'తెరిచి ఉంది';

  @override
  String jobOpensOn(String date) {
    return '$date నుండి తెరుచుకుంటుంది';
  }

  @override
  String jobLastDate(String date) {
    return 'చివరి తేదీ $date';
  }

  @override
  String get jobFee => 'ఫీజు';

  @override
  String get jobApply => 'దరఖాస్తు చేయండి';

  @override
  String get jobApplied => 'దరఖాస్తు చేశారు';

  @override
  String get fitLikely => 'అర్హత ఉండవచ్చు';

  @override
  String get fitTooYoung => 'కటాఫ్ తేదీకి వయసు తక్కువ';

  @override
  String get fitTooOld => 'వయోపరిమితి దాటింది';

  @override
  String get fitQualification => 'ఎక్కువ విద్యార్హత కావాలి';

  @override
  String get fitNeedDob => 'వయసు తనిఖీకి పుట్టిన తేదీ చేర్చండి';

  @override
  String get fitHint =>
      'మీ ప్రొఫైల్ నుండి అంచనా. అధికారిక ప్రకటనలో నిర్ధారించుకోండి.';

  @override
  String get applyChecklistTitle => 'ఫారం తెరిచే ముందు';

  @override
  String get applyProfileReady =>
      'ఫారాలు సాధారణంగా అడిగేవి మీ ప్రొఫైల్‌లో ఉన్నాయి.';

  @override
  String applyProfileMissing(String fields) {
    return 'మీ ప్రొఫైల్‌లో ఖాళీగా ఉన్నవి: $fields';
  }

  @override
  String get applyFillProfile => 'ప్రొఫైల్ నింపండి';

  @override
  String get applyKitReady => 'ఈ పరీక్షకు ఫోటో, సంతకం కిట్ సిద్ధంగా ఉంది.';

  @override
  String get applyKitMissing => 'ఈ పరీక్షకు ఫోటో, సంతకం కిట్ ఇంకా లేదు.';

  @override
  String get applyMakeKit => 'కిట్ తయారు చేయండి';

  @override
  String get applyNoAutofill =>
      'ExamKit ఈ వెబ్‌సైట్ ఫారమ్‌ను నింపలేదు. మీ ప్రొఫైల్‌ను తెరిచి ఉంచి, వివరాలను మీరే నమోదు చేయండి.';

  @override
  String get applyOtrNote =>
      'ఈ ప్రకటనకు ముందుగా వన్ టైమ్ రిజిస్ట్రేషన్ (OTR) అవసరం. అదే సైట్‌లో నమోదు చేసి, తర్వాత దరఖాస్తు చేయండి.';

  @override
  String get applyOpenForm => 'ఫారం తెరవండి';

  @override
  String get applyDidSubmit => 'మీరు ఫారం సమర్పించారా?';

  @override
  String get applyDidSubmitBody =>
      'ExamKit దీన్ని అధికారిక తేదీలతో నా దరఖాస్తుల్లో చేర్చి గుర్తు చేస్తుంది.';

  @override
  String get applyYesSubmitted => 'అవును, సమర్పించాను';

  @override
  String get applyNotYet => 'ఇంకా లేదు';

  @override
  String get applyTrackedApplied =>
      'నా దరఖాస్తుల్లో \'దరఖాస్తు చేశారు\'గా చేర్చబడింది';

  @override
  String get applyTrackedPlanned =>
      'నా దరఖాస్తుల్లో చేర్చబడింది. చివరి తేదీకి ముందు గుర్తు చేస్తాము.';

  @override
  String homeJobsOpen(int n) {
    return 'ఇప్పుడు తెరిచిన ఉద్యోగాలు: $n';
  }

  @override
  String loginNotSetUp(String code) {
    return 'ఈ యాప్‌కు సైన్-ఇన్ ఇంకా సెట్ చేయలేదు ($code). తర్వాత మళ్లీ ప్రయత్నించండి.';
  }

  @override
  String get welcomeTitle => 'ExamKit కు స్వాగతం';

  @override
  String get welcomeSubtitle =>
      'మీ ప్రొఫైల్, పత్రాలు, దరఖాస్తులను సురక్షితంగా ఉంచడానికి Google ఖాతాతో సైన్ ఇన్ చేయండి.';

  @override
  String get welcomeSkipWarning =>
      'ఖాతా లేకుండా కూడా అన్నీ వాడుకోవచ్చు. కానీ అప్పుడు మీ ప్రొఫైల్, పత్రాలు, దరఖాస్తులు ఈ ఫోన్‌లో మాత్రమే ఉంటాయి: యాప్‌ను అన్‌ఇన్‌స్టాల్ చేసినా, దాని డేటా తొలగించినా, లేదా ఫోన్ పోయినా మారినా అవి శాశ్వతంగా పోతాయి.';

  @override
  String get welcomeSkip => 'ప్రస్తుతానికి దాటవేయండి';

  @override
  String get goalsTitle => 'మీరు దేనికి సిద్ధమవుతున్నారు?';

  @override
  String get goalsHint =>
      'ఒకటి లేదా ఎక్కువ ఎంచుకోండి. వీటి ఉద్యోగాలు, అధికారిక ప్రకటనలు ముందుగా కనిపిస్తాయి; ఎప్పుడైనా మార్చుకోవచ్చు.';

  @override
  String get goalsPickOne => 'కనీసం ఒకటి ఎంచుకోండి';

  @override
  String goalsContinue(int n) {
    return 'కొనసాగించండి ($n ఎంచుకున్నారు)';
  }

  @override
  String get goalsEdit => 'నా లక్ష్యాలు మార్చండి';

  @override
  String get goalsAsk =>
      'సరిపోయే ఉద్యోగాలు ముందుగా చూడటానికి, మీరు దేనికి సిద్ధమవుతున్నారో చెప్పండి';

  @override
  String get goalsMine => 'నా పరీక్ష లక్ష్యాలు';

  @override
  String get jobsMyGoals => 'నా లక్ష్యాలు';

  @override
  String get goalGroupEntrance => 'ప్రవేశ పరీక్షలు';

  @override
  String get goalGroupGovernment => 'ప్రభుత్వ ఉద్యోగాలు';

  @override
  String get goalJee => 'JEE (ఇంజినీరింగ్)';

  @override
  String get goalNeet => 'NEET UG (మెడికల్)';

  @override
  String get goalNeetPg => 'NEET PG';

  @override
  String get goalCuet => 'CUET (UG)';

  @override
  String get goalClat => 'CLAT (లా)';

  @override
  String get goalCat => 'CAT (MBA)';

  @override
  String get goalGate => 'GATE';

  @override
  String get goalUpsc => 'UPSC సివిల్ సర్వీసెస్';

  @override
  String get goalStatePsc => 'రాష్ట్ర PSC / PCS';

  @override
  String get goalSsc => 'SSC (CGL, CHSL, GD)';

  @override
  String get goalRailways => 'రైల్వే (RRB)';

  @override
  String get goalBanking => 'బ్యాంకింగ్ (IBPS, SBI, RBI)';

  @override
  String get goalPolice => 'పోలీస్ (కానిస్టేబుల్, SI)';

  @override
  String get goalDefence => 'రక్షణ (NDA, CDS, అగ్నివీర్)';

  @override
  String get goalTeaching => 'ఉపాధ్యాయ (TET, CTET)';

  @override
  String get goalJudiciary => 'న్యాయవ్యవస్థ (PCS-J)';

  @override
  String get goalAgriculture => 'వ్యవసాయం (ICAR, ASRB)';

  @override
  String get goalStateJobs => 'ఇతర రాష్ట్ర ప్రభుత్వ ఉద్యోగాలు';

  @override
  String homeHello(String name) {
    return 'నమస్కారం, $name';
  }

  @override
  String get homeHelloAnon => 'నమస్కారం!';

  @override
  String get homeHeroSub =>
      'ప్రతి ఫారానికి మీ వివరాలు, పత్రాలు సిద్ధంగా ఉంచుకోండి.';

  @override
  String get homeForYou => 'మీ కోసం';

  @override
  String get toolsGroupForms => 'ఫారాలు, ఫైళ్లు';

  @override
  String get toolsGroupPhotos => 'ఫోటో, సంతకం, ID';

  @override
  String get toolsGroupPdf => 'PDF టూల్స్';

  @override
  String get profileDetails => 'మీ వివరాలు';

  @override
  String get profileMore => 'మరిన్ని';

  @override
  String get vaultCertificates => 'సర్టిఫికెట్లు, గుర్తింపు పత్రాలు';

  @override
  String get signInGoogle => 'Googleతో కొనసాగండి';

  @override
  String get signInGoogleNote =>
      'మేము మీ పేరు, ఈమెయిల్ చిరునామా మాత్రమే చూస్తాము. ఎప్పుడూ ఏదీ పోస్ట్ చేయము, మీ మెయిల్ చదవము.';

  @override
  String get backupSetupTitle => 'మీ డేటాను సురక్షితంగా ఉంచండి';

  @override
  String get backupSetupSub =>
      'బ్యాకప్ పాస్‌ఫ్రేజ్ సెట్ చేయండి. తర్వాత ExamKit మీ ప్రొఫైల్, పత్రాలు, దరఖాస్తులను తనంతట తానే బ్యాకప్ చేస్తుంది, అప్‌లోడ్‌కు ముందు ఈ ఫోన్‌లోనే ఎన్‌క్రిప్ట్ చేసి.';

  @override
  String backupSetupRestoreSub(String date) {
    return 'మీ ఖాతాలో $date నాటి బ్యాకప్ ఉంది. అన్నింటినీ ఈ ఫోన్‌కు తిరిగి తేవడానికి దాని పాస్‌ఫ్రేజ్ ఇవ్వండి.';
  }

  @override
  String get backupSkipTitle => 'బ్యాకప్ దాటవేయాలా?';

  @override
  String get backupSkipBody =>
      'బ్యాకప్ లేకుండా యాప్ తీసేస్తే లేదా ఫోన్ పోతే మీ ప్రొఫైల్, పత్రాలు, దరఖాస్తులు చెరిగిపోతాయి. తర్వాత ప్రొఫైల్, ఆపై ఖాతా నుండి దీన్ని ఆన్ చేయవచ్చు.';

  @override
  String get backupSkipConfirm => 'అయినా దాటవేయండి';

  @override
  String get homeNotBackedUp =>
      'మీరు సైన్ ఇన్ అయ్యారు, కానీ మీ డేటాకు ఇంకా బ్యాకప్ లేదు. యాప్ తీసేస్తే లేదా ఫోన్ పోతే అది పోతుంది.';

  @override
  String get sizeStampSmall => 'చిన్న స్టాంప్ (20×25 mm)';

  @override
  String get photoHowMany => 'ఎన్ని ఫోటోలు';

  @override
  String photoCountOf(int count, int max) {
    return '$maxలో $count';
  }

  @override
  String get createPhoto => 'ఫోటో తయారు చేయండి';

  @override
  String get photoReady => 'ఫోటో సిద్ధం';

  @override
  String get toolConvert => 'ఫోటో ఫార్మాట్ మార్చండి';

  @override
  String get toolConvertSub => 'JPG, PNG, WebP, PDF ఇంకా మరిన్ని';

  @override
  String convertSource(String format, String size) {
    return 'ఇప్పుడు: $format, $size';
  }

  @override
  String get convertTo => 'దేనికి మార్చాలి';

  @override
  String convertQuality(int q) {
    return 'నాణ్యత: $q%';
  }

  @override
  String get convertNoTransparency =>
      'ఈ ఫార్మాట్‌లో పారదర్శక భాగాలు ఉండవు: అవి తెల్లగా మారతాయి.';

  @override
  String get convertButton => 'మార్చండి';

  @override
  String get convertReady => 'మార్చిన ఫైల్ సిద్ధం';

  @override
  String get toolSignature => 'ఇ-సంతకం';

  @override
  String get toolSignatureSub => 'వేలితో సంతకం చేసి, స్పష్టమైన సంతకం పొందండి';

  @override
  String get sigHint =>
      'బాక్స్ లోపల సంతకం చేయండి. ఎక్కువ స్థలం కోసం ఫోన్‌ను అడ్డంగా తిప్పండి.';

  @override
  String get sigUndo => 'అన్‌డూ';

  @override
  String get sigClear => 'అంతా తుడిచివేయండి';

  @override
  String get sigInk => 'ఇంకు';

  @override
  String get sigInkBlack => 'నలుపు';

  @override
  String get sigInkBlue => 'నీలం';

  @override
  String get sigTransparent => 'పారదర్శక బ్యాక్‌గ్రౌండ్ (PNG)';

  @override
  String get sigEmpty => 'ముందు బాక్స్‌లో సంతకం చేయండి.';

  @override
  String get sigMake => 'సంతకం ఫైల్ తయారు చేయండి';

  @override
  String get sigReady => 'సంతకం సిద్ధం';

  @override
  String get sigSaveVault => 'వాల్ట్‌లో నా సంతకంగా ఉంచండి';

  @override
  String get sigResize => 'ఫారం కోసం సైజు మార్చండి';

  @override
  String get sigNote =>
      'చాలా పరీక్షలు కాగితంపై చేసిన సంతకం ఫోటోను అడుగుతాయి. నోటీసు చూడండి; వాటి కోసం వాల్ట్‌లో స్కాన్ చేసిన సంతకాన్ని వాడండి.';

  @override
  String get docReadingDates => 'సర్టిఫికెట్‌పై తేదీలు చదువుతోంది…';

  @override
  String get docDatesFound => 'సర్టిఫికెట్ నుండి చదివిన తేదీలు';

  @override
  String docFoundValidPrinted(String date) {
    return '$date వరకు చెల్లుతుంది (దానిపై ముద్రించింది)';
  }

  @override
  String get docDatesCheck => 'సర్టిఫికెట్‌తో సరిచూసుకోండి.';

  @override
  String get docDatesOk => 'సరైనది';

  @override
  String get docDatesChange => 'తేదీ మార్చండి';

  @override
  String get docIssueNotRead =>
      'జారీ తేదీ చదవలేకపోయింది. సర్టిఫికెట్‌పై ముద్రించిన తేదీని ఎంచుకోండి.';

  @override
  String docValidTillEstimate(String date) {
    return '$date వరకు చెల్లుతుంది (అంచనా)';
  }

  @override
  String get docValidityEstimateNote =>
      'చెల్లుబాటు ముద్రించలేదు, కాబట్టి జారీ చేసిన ఆర్థిక సంవత్సరం వరకు అంచనా వేశాం. ఏ తేదీ తర్వాత జారీ అయినది చెల్లుతుందో ప్రతి పరీక్ష నోటీసు చెబుతుంది: దాన్ని చూడండి.';

  @override
  String get docReadDates => 'సర్టిఫికెట్ నుండి తేదీలు చదవండి';

  @override
  String get toolPhotoMaker => 'పాస్‌పోర్ట్ & స్టాంప్ ఫోటో మేకర్';

  @override
  String get toolPhotoMakerSub =>
      'క్రాప్, తెల్ల బ్యాక్‌గ్రౌండ్, ఎడిట్, సంతకం జోడించండి';

  @override
  String get makerTabCrop => 'క్రాప్';

  @override
  String get makerTabAdjust => 'సర్దుబాటు';

  @override
  String get makerTabBackground => 'బ్యాక్‌గ్రౌండ్';

  @override
  String get makerTabExtras => 'అదనపు';

  @override
  String get makerCropHint =>
      'ముఖాన్ని ఫ్రేమ్‌లోకి తేవడానికి ఫోటోను లాగి, పించ్ చేయండి.';

  @override
  String get makerRotate => 'తిప్పండి';

  @override
  String get makerFlip => 'అద్దం';

  @override
  String get makerStraighten => 'నిటారుగా చేయండి';

  @override
  String get makerReset => 'రీసెట్';

  @override
  String get adjExposure => 'ఎక్స్‌పోజర్';

  @override
  String get adjBrilliance => 'బ్రిలియన్స్';

  @override
  String get adjBrightness => 'ప్రకాశం';

  @override
  String get adjContrast => 'కాంట్రాస్ట్';

  @override
  String get adjHighlights => 'హైలైట్స్';

  @override
  String get adjShadows => 'నీడలు';

  @override
  String get adjSaturation => 'రంగు గాఢత';

  @override
  String get adjWarmth => 'వెచ్చదనం';

  @override
  String get bgOriginal => 'అసలు';

  @override
  String get bgWhite => 'తెలుపు';

  @override
  String get bgOffWhite => 'లేత తెలుపు';

  @override
  String get bgLightBlue => 'లేత నీలం';

  @override
  String get bgLightGrey => 'లేత బూడిద';

  @override
  String get bgFinding => 'ఫోటోలో మిమ్మల్ని వెతుకుతోంది…';

  @override
  String get bgNeedsDownload =>
      'బ్యాక్‌గ్రౌండ్ టూల్ ఒకసారి Google Play services ద్వారా డౌన్‌లోడ్ అవుతుంది. ఇంటర్నెట్ ఆన్ చేసి, ఒక నిమిషం ఆగి మళ్ళీ ప్రయత్నించండి.';

  @override
  String get bgNoPerson =>
      'ఈ ఫోటోలో వ్యక్తి కనబడలేదు. ముఖం, భుజాలు ఉన్న ఫోటో వాడండి.';

  @override
  String get bgHint =>
      'ఇది మీ ఫోన్‌లోనే జరుగుతుంది. జుట్టు అంచులు చూసుకోండి. చాలా నోటీసులు తెల్లని లేదా లేత బ్యాక్‌గ్రౌండ్ అడుగుతాయి.';

  @override
  String get borderLabel => 'బార్డర్';

  @override
  String get borderNone => 'లేదు';

  @override
  String get borderBlack => 'నల్ల గీత';

  @override
  String get borderGrey => 'బూడిద గీత';

  @override
  String get makerNameLabel => 'పేరు';

  @override
  String get makerDateLabel => 'తేదీ';

  @override
  String get makerSignature => 'ఫోటో కింద నా సంతకం జోడించండి';

  @override
  String get makerSigVault => 'వాల్ట్ సంతకం';

  @override
  String get makerSigPick => 'చిత్రం ఎంచుకోండి';

  @override
  String get makerSigNone =>
      'వాల్ట్‌లో ఇంకా సంతకం లేదు. చిత్రం ఎంచుకోండి, లేదా ఇ-సంతకంతో తయారు చేయండి.';

  @override
  String get makerUseVault => 'వాల్ట్‌లో నా ఫోటోగా ఉంచండి';

  @override
  String get makerPrint => 'A4పై ప్రింట్ చేయండి';

  @override
  String get printFromMade => 'ExamKitలో తయారైనవి';

  @override
  String get printNoneMade =>
      'ఇంకా ఫోటో తయారు చేయలేదు. ముందు ఫోటో మేకర్ వాడండి.';

  @override
  String get printReadyMade =>
      'ఇప్పటికే సైజులో తయారైంది: కత్తిరించకుండా ఉన్నది ఉన్నట్టు ప్రింట్ అవుతుంది.';

  @override
  String get unlockApp => 'ExamKit తెరవండి';

  @override
  String get enterPin => 'మీ PIN ఇవ్వండి';

  @override
  String get wrongPin => 'తప్పు PIN';

  @override
  String tooManyTries(int seconds) {
    return 'చాలా సార్లు ప్రయత్నించారు. $seconds సెకన్లు ఆగండి';
  }

  @override
  String get setPin => 'PIN సెట్ చేయండి';

  @override
  String get choosePin => '4 అంకెల PIN ఎంచుకోండి';

  @override
  String get enterPinAgain => 'PIN మళ్ళీ ఇవ్వండి';

  @override
  String get pinsDidNotMatch => 'PINలు సరిపోలలేదు. మళ్ళీ మొదలుపెట్టండి.';

  @override
  String get toolSignPdf => 'PDF పై సంతకం చేయండి';

  @override
  String get toolSignPdfSub => 'ఫారం లేదా డిక్లరేషన్‌పై మీ సంతకం పెట్టండి';

  @override
  String get signPdfHint =>
      'PDF తెరిచి, అవసరమైన పేజీలపై సంతకం పెట్టండి. అంతా మీ ఫోన్‌లోనే ఉంటుంది.';

  @override
  String get signPdfNoSignature =>
      'ఇంకా సంతకం లేదు. ఒకటి గీయండి, లేదా మీ సంతకం ఫోటో వాడండి.';

  @override
  String get signPdfUsingVault => 'వాల్ట్‌లో సేవ్ చేసిన సంతకం వాడుతున్నాం';

  @override
  String get signPdfUsingPicked => 'మీరు ఎంచుకున్న సంతకం వాడుతున్నాం';

  @override
  String get signPdfDraw => 'సంతకం గీయండి';

  @override
  String get signPdfPickImage => 'ఫోటో వాడండి';

  @override
  String signPdfPageOf(int n, int total) {
    return 'పేజీ $n / $total';
  }

  @override
  String get signPdfPlaceHere => 'ఈ పేజీపై సంతకం చేయండి';

  @override
  String get signPdfRemove => 'ఈ పేజీ నుండి తీసేయండి';

  @override
  String get signPdfDragHint =>
      'సంతకాన్ని లాగి సరైన చోట పెట్టండి. సైజు మార్చడానికి స్లైడర్ వాడండి.';

  @override
  String get signPdfSize => 'సైజు';

  @override
  String signPdfSignedPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count పేజీలపై సంతకం',
      one: '1 పేజీపై సంతకం',
      zero: 'ఇంకా ఏ పేజీపైనా సంతకం లేదు',
    );
    return '$_temp0';
  }

  @override
  String get signPdfSave => 'సంతకం చేసిన PDF సేవ్ చేయండి';

  @override
  String get signPdfNothingPlaced => 'ముందు కనీసం ఒక పేజీపై సంతకం పెట్టండి.';

  @override
  String get signedPdf => 'సంతకం చేసిన PDF';

  @override
  String get signPdfNote =>
      'సంతకం చేసిన పేజీలు చిత్రాలుగా సేవ్ అవుతాయి; మిగతా పేజీలు అలాగే ఉంటాయి.';

  @override
  String get toolMaskAadhaar => 'మాస్క్డ్ ఆధార్';

  @override
  String get toolMaskAadhaarSub => 'షేర్ చేసే ముందు మొదటి 8 అంకెలు దాచండి';

  @override
  String get maskHint =>
      'ఆధార్ ఫోటో లేదా ఇ-ఆధార్ PDF ఎంచుకోండి. మొదటి 8 అంకెలు మీ ఫోన్‌లోనే దాచబడతాయి; ఏదీ అప్‌లోడ్ కాదు.';

  @override
  String get maskPickPhoto => 'ఆధార్ ఫోటో';

  @override
  String get maskPickPdf => 'ఇ-ఆధార్ PDF';

  @override
  String get maskFromVault => 'వాల్ట్ నుండి';

  @override
  String get maskFinding => 'ఆధార్ నంబర్ వెతుకుతున్నాం…';

  @override
  String get maskFoundNone =>
      'ఆధార్ నంబర్ కనబడలేదు. చిత్రంపై లాగి మీరే కప్పండి.';

  @override
  String maskFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count చోట్ల దాచాం.',
      one: '1 చోట దాచాం.',
    );
    return '$_temp0 నంబర్ ప్రతిచోటా కప్పబడిందో చూసుకోండి.';
  }

  @override
  String get maskEditHint =>
      'నల్ల బాక్స్ జోడించడానికి చిత్రంపై లాగండి. తీసేయడానికి బాక్స్‌పై ట్యాప్ చేయండి.';

  @override
  String get maskQrNote =>
      'QR కోడ్ దాచలేదు. పాత ఆధార్ కార్డుల్లో అందులో పూర్తి నంబర్ ఉంటుంది, అనుమానం ఉంటే దాన్నీ కప్పండి.';

  @override
  String get maskMake => 'మాస్క్డ్ కాపీ చేయండి';

  @override
  String get sharedFileUnreadable =>
      'ఈ ఫైల్ తెరవలేకపోయాం. ముందు ఫోన్‌లో సేవ్ చేసి, మళ్ళీ ప్రయత్నించండి.';

  @override
  String get fileDownloading =>
      'ఫైల్ తెస్తున్నాం… Google Drive ఫైళ్లు ముందు డౌన్‌లోడ్ అవుతాయి.';

  @override
  String get docChooseFile => 'ఫైల్ ఎంచుకోండి (PDF లేదా ఫోటో)';

  @override
  String get imageChooseFile => 'ఫైల్ ఎంచుకోండి (Drive లేదా ఫోన్)';

  @override
  String jobAdvtNo(String no) {
    return 'ప్రకటన సం. $no';
  }

  @override
  String get jobPay => 'జీతం';

  @override
  String get jobTypePermanent => 'శాశ్వత';

  @override
  String get jobTypeContract => 'కాంట్రాక్ట్';

  @override
  String get jobTypeApprentice => 'అప్రెంటిస్‌షిప్';

  @override
  String noticeUpdatedOn(String date) {
    return '$dateన మార్చారు';
  }

  @override
  String get noticeUpdatedBy =>
      'తర్వాతి ప్రకటనతో మారింది. చూపిన తేదీల్లో మార్పు ఉంది.';

  @override
  String noticeUpdates(String title) {
    return 'ముందటి ప్రకటనలో మార్పు: $title';
  }

  @override
  String get notAPdf => 'ఈ ఫైల్ PDF కాదు.';

  @override
  String get onPhone => 'ఫోన్‌లో';

  @override
  String get statComplete => 'పూర్తి';

  @override
  String get statInProgress => 'కొనసాగుతోంది';

  @override
  String statFields(int filled, int total) {
    return '$filled/$total వివరాలు';
  }

  @override
  String get statReady => 'సిద్ధం';

  @override
  String statLeft(int n) {
    return '$n మిగిలాయి';
  }

  @override
  String get statAdded => 'జోడించినవి';

  @override
  String get officialSourcesOnly => 'అధికారిక మూలాలు మాత్రమే';

  @override
  String homeMatchedTo(String goals) {
    return '$goals కోసం';
  }

  @override
  String get examsHeaderSub =>
      'అధికారిక పరీక్ష తేదీలు, ఫోటో మరియు సంతకం సైజులు.';

  @override
  String get toolsHeaderSub => 'ఫోటోలు, సంతకాలు, PDFలు: ఏ ఫారమ్‌కైనా సిద్ధం.';

  @override
  String get searchTools => 'టూల్స్ వెతకండి';

  @override
  String get toolsAll => 'అన్ని టూల్స్';

  @override
  String get noToolFound => 'మీ వెతుకులాటకు సరిపోయే టూల్ లేదు.';

  @override
  String get mostUsed => 'ఎక్కువగా వాడేది';

  @override
  String vaultReadyOf(int ready, int total) {
    return '$totalలో $ready సిద్ధం';
  }

  @override
  String get profileTapToEdit => 'మార్చడానికి నొక్కండి';

  @override
  String get profileComplete => 'ప్రొఫైల్ పూర్తి';

  @override
  String fieldsOf(int filled, int total) {
    return '$totalలో $filled';
  }

  @override
  String get languageSheetSub => '6 భాషల్లో, ఇంటర్నెట్ లేకుండా';

  @override
  String get languageNote =>
      'మెనూలు, సూచనలు వెంటనే మారతాయి. మీ సేవ్ చేసిన ప్రొఫైల్ అధికారిక ఫారమ్‌లకు కావలసినట్లు ఇంగ్లీష్‌లోనే ఉంటుంది.';

  @override
  String get onPhoneTitle => 'మీ ఫోన్‌లో ఎన్‌క్రిప్ట్ అయి ఉంటుంది';

  @override
  String get onPhoneBody =>
      'మీ ప్రొఫైల్, పత్రాలు ఈ ఫోన్‌లోనే ఎన్‌క్రిప్ట్ అయి ఉంటాయి. బ్యాకప్ ఆన్ చేయకపోతే ఏదీ అప్‌లోడ్ కాదు.';

  @override
  String get featBackupTitle => 'ఎన్‌క్రిప్ట్ చేసిన క్లౌడ్ బ్యాకప్';

  @override
  String get featBackupSub => 'ఐచ్ఛికం. కొత్త ఫోన్‌లో అన్నీ తిరిగి పొందండి.';

  @override
  String get featToolsTitle => 'ఫోటో, సంతకం, PDF టూల్స్';

  @override
  String get featToolsSub =>
      'సరైన KB పరిమితికి సైజు మార్చి, తగ్గించండి, ఇంటర్నెట్ లేకుండా.';

  @override
  String get featRemindersTitle => 'చివరి తేదీ రిమైండర్‌లు';

  @override
  String get featRemindersSub => 'మీరు దరఖాస్తు చేసే పరీక్షల చివరి తేదీలు.';

  @override
  String get showPassphrase => 'పాస్‌ఫ్రేజ్ చూపించు లేదా దాచు';

  @override
  String filesSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count సేవ్ చేసిన ఫైల్‌లు',
      one: '1 సేవ్ చేసిన ఫైల్',
    );
    return '$_temp0 · $size';
  }

  @override
  String get searchFiles => 'సేవ్ చేసిన ఫైల్‌లు వెతకండి';

  @override
  String get filterPhotos => 'ఫోటోలు';

  @override
  String get filterPdfs => 'PDFలు';

  @override
  String get fileDeleteNote => 'మీ వాల్ట్‌లోని అసలు పత్రం మారదు.';

  @override
  String get preview => 'చూడండి';

  @override
  String get sheetPreview => 'షీట్ ప్రివ్యూ';

  @override
  String get convertPickHint =>
      'ఫోన్ నుండి ఏ ఇమేజ్‌నైనా ఎంచుకుని, ఇంటర్నెట్ లేకుండా మార్చండి.';

  @override
  String get viewPdf => 'PDF చూడండి';

  @override
  String get viewPhoto => 'ఫోటో చూడండి';

  @override
  String get fileUseActions => 'ఈ ఫైల్‌ను ఎడిట్ చేయండి లేదా ఉపయోగించండి';

  @override
  String get fillUndoKeptDropdowns =>
      'రద్దు చేయబడింది. డ్రాప్-డౌన్ ఎంపికలు అలాగే ఉన్నాయి: అవసరమైతే మీరే మార్చండి.';

  @override
  String get examsFilterState => 'రాష్ట్రం';

  @override
  String get examsFilterCategory => 'విభాగం';

  @override
  String get examsAllCategories => 'అన్ని విభాగాలు';

  @override
  String get examsFilterMyGoals => 'నా లక్ష్యాలు';

  @override
  String get examsFilterAgeFits => 'నా వయసుకు సరిపడేవి';

  @override
  String get examsFilterSizes => 'ఫోటో & సంతకం సైజులు';

  @override
  String get examsStateHint =>
      'ఆ రాష్ట్ర పరీక్షలు మరియు అఖిల భారత పరీక్షలు కనిపిస్తాయి.';

  @override
  String examsShowing(int shown, int total) {
    return '$total లో $shown పరీక్షలు';
  }

  @override
  String get examsClearFilters => 'ఫిల్టర్లు తీసివేయండి';

  @override
  String get examsHowTo => 'ఎలా వెతకాలి';

  @override
  String get examsTipTitle => '3 దశల్లో మీ పరీక్షను కనుగొనండి';

  @override
  String get examsTipStep1 =>
      'సెర్చ్ బాక్స్‌లో పరీక్ష లేదా సంస్థ పేరు టైప్ చేయండి, ఉదా. SSC CGL, BPSC లేదా teacher.';

  @override
  String get examsTipStep2 =>
      'మీ రాష్ట్రం మరియు విభాగం ఎంచుకోండి, లేదా మీరు సిద్ధమవుతున్న పరీక్షలు మాత్రమే చూడటానికి నా లక్ష్యాలు నొక్కండి.';

  @override
  String get examsTipStep3 =>
      'మీ వయసు తక్కువ లేదా ఎక్కువ ఉన్న పరీక్షలను దాచడానికి నా వయసుకు సరిపడేవి నొక్కండి. ఇది మీ ప్రొఫైల్‌లోని పుట్టిన తేదీని ఉపయోగిస్తుంది.';

  @override
  String get examsTipOpen =>
      'తర్వాత పరీక్షను తెరిచి దాని తేదీలు, వయోపరిమితి, ఫోటో మరియు సంతకం సైజులు చూడండి.';

  @override
  String get examsNoMatch =>
      'మీ వెతుకులాట మరియు ఫిల్టర్లకు సరిపోయే పరీక్ష లేదు. చిన్న పదం ప్రయత్నించండి, లేదా ఫిల్టర్లు తీసివేయండి.';

  @override
  String get examsNeedDob =>
      'నా వయసుకు సరిపడేవి ఉపయోగించడానికి ప్రొఫైల్‌లో మీ పుట్టిన తేదీ జోడించండి.';

  @override
  String get examsNeedGoals =>
      'నా లక్ష్యాలు ఉపయోగించడానికి మీరు దేనికి సిద్ధమవుతున్నారో ఎంచుకోండి.';

  @override
  String get examsAgeFits => 'వయసు సరిపోతుంది';

  @override
  String get examsAgeOver => 'వయసు ఎక్కువ';

  @override
  String get examsAgeUnder => 'వయసు తక్కువ';

  @override
  String get appNextPlanned => 'ఫారం ఇంకా సమర్పించలేదు';

  @override
  String get appNextPlannedBody =>
      'ఆపిన చోటు నుండి కొనసాగించండి. మీ రిజిస్ట్రేషన్ నంబర్‌తో లాగిన్ అవ్వండి: చాలా వెబ్‌సైట్‌లు సగం నింపిన ఫారాన్ని ఉంచుతాయి.';

  @override
  String get appNextPlannedNoLink =>
      'ఈ ఫారం లింక్ ExamKit దగ్గర లేదు. నోటీసు నుండి అధికారిక వెబ్‌సైట్ తెరిచి లాగిన్ అయి కొనసాగించండి.';

  @override
  String appClosedOn(String date) {
    return 'దరఖాస్తులు $dateన ముగిశాయి';
  }

  @override
  String get appContinue => 'దరఖాస్తు కొనసాగించండి';

  @override
  String get appMarkSubmitted => 'నేను సమర్పించాను';

  @override
  String get appNextApplied => 'ఫారం సమర్పించబడింది';

  @override
  String get appNextAppliedBody =>
      'మీ దరఖాస్తు నంబర్, నిర్ధారణ పేజీని ఇక్కడ ఉంచండి, పరీక్ష రోజున సులభంగా దొరుకుతాయి.';

  @override
  String get appAddConfirmation => 'నిర్ధారణ పేజీ జోడించండి';

  @override
  String get appOpenWebsite => 'వెబ్‌సైట్ తెరవండి';

  @override
  String get appNextAdmitCard => 'అడ్మిట్ కార్డ్ వచ్చింది';

  @override
  String get appNextAdmitCardBody =>
      'మీ అడ్మిట్ కార్డ్‌ను ఇక్కడ ఉంచి, పరీక్ష కేంద్రం, రిపోర్టింగ్ సమయం చూసుకోండి.';

  @override
  String get appAddAdmitCard => 'అడ్మిట్ కార్డ్ జోడించండి';

  @override
  String get appNextAppeared => 'పరీక్ష రాశారు';

  @override
  String get appNextAppearedBody =>
      'తర్వాత ఆన్సర్ కీ, ఫలితం వస్తాయి. ఆ తేదీల్లో మీకు గుర్తు చేస్తాం.';

  @override
  String get appNextResult => 'ఫలితం వచ్చింది';

  @override
  String get appNextResultBody =>
      'మీ రికార్డు కోసం ఫలితాన్ని కింద నమోదు చేయండి.';

  @override
  String get appAddDate => 'తేదీ జోడించండి';

  @override
  String get appNoDates =>
      'ఇంకా తేదీలు లేవు. నోటిఫికేషన్ నుండి జోడిస్తే, ప్రతిదానికి ముందు గుర్తు చేస్తాం.';

  @override
  String get profileActivity => 'మీ కార్యకలాపం';

  @override
  String get profileAppsNone => 'మీరు దరఖాస్తు చేసే పరీక్షలను ట్రాక్ చేయండి';

  @override
  String get profileFilesSub => 'మీరు తయారు చేసిన ఫోటోలు, సంతకాలు, PDFలు';

  @override
  String get profileVaultSub => 'మీ అసలు పత్రాలు, ఈ ఫోన్‌లోనే';

  @override
  String get profileNoticesSub => 'మీరు ఫాలో చేసే పరీక్షల అధికారిక నోటీసులు';

  @override
  String appDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'దరఖాస్తుకు $days రోజులు మిగిలాయి',
      one: 'దరఖాస్తుకు 1 రోజు మిగిలింది',
      zero: 'దరఖాస్తుకు చివరి రోజు: ఈరోజు',
    );
    return '$_temp0';
  }

  @override
  String profileAppsSub(int active, int done) {
    return '$active కొనసాగుతున్నాయి · $done పూర్తయ్యాయి';
  }

  @override
  String get fTehsil => 'తహసీల్ / తాలూకా / మండలం';

  @override
  String get fPostOffice => 'పోస్ట్ ఆఫీస్';

  @override
  String get fPoliceStation => 'పోలీస్ స్టేషన్';

  @override
  String get fAreaType => 'గ్రామీణ లేదా పట్టణ ప్రాంతం';

  @override
  String get fSchool => 'పాఠశాల పేరు';

  @override
  String get fCollege => 'కళాశాల / సంస్థ';

  @override
  String get fSubject => 'సబ్జెక్టు / స్పెషలైజేషన్';

  @override
  String get fPassingMonth => 'ఉత్తీర్ణత నెల';

  @override
  String get fPassingYearDegree => 'ఉత్తీర్ణత సంవత్సరం (చదువుతుంటే అంచనా)';

  @override
  String get optRural => 'గ్రామీణ';

  @override
  String get optUrban => 'పట్టణ';

  @override
  String get docSignatureHindi => 'హిందీలో సంతకం';

  @override
  String get docSignatureHindiHint =>
      'కొన్ని రాష్ట్రాల ఫారాలు మాత్రమే అడుగుతాయి. తెల్ల కాగితంపై నల్ల పెన్‌తో హిందీలో సంతకం చేయండి';
}
