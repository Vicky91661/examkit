// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get navHome => 'হোম';

  @override
  String get navExams => 'পরীক্ষা';

  @override
  String get navTools => 'টুলস';

  @override
  String get navVault => 'ভল্ট';

  @override
  String get navProfile => 'প্রোফাইল';

  @override
  String get cancel => 'বাতিল';

  @override
  String get save => 'সেভ করুন';

  @override
  String get share => 'শেয়ার করুন';

  @override
  String get saved => 'সেভ হয়েছে';

  @override
  String get delete => 'মুছুন';

  @override
  String get add => 'যোগ করুন';

  @override
  String get replace => 'বদলান';

  @override
  String get continueLabel => 'এগিয়ে যান';

  @override
  String get ok => 'ঠিক আছে';

  @override
  String get retake => 'আবার তুলুন';

  @override
  String get settings => 'সেটিংস';

  @override
  String get takePhoto => 'ছবি তুলুন';

  @override
  String get chooseFromGallery => 'গ্যালারি থেকে বাছুন';

  @override
  String get camera => 'ক্যামেরা';

  @override
  String get gallery => 'গ্যালারি';

  @override
  String get doesNotMeetSpec => 'নিয়ম অনুযায়ী নয়';

  @override
  String get checkFormat => 'ফরম্যাট';

  @override
  String get checkDimensions => 'মাপ (পিক্সেল)';

  @override
  String get checkFileSize => 'ফাইলের সাইজ';

  @override
  String checkNeeds(String value, String required) {
    return '$value (দরকার $required)';
  }

  @override
  String get notJpg => 'JPG নয়';

  @override
  String get notAnImage => 'এই ফাইলটি সঠিক ছবি নয়।';

  @override
  String specUnreachable(int maxKb) {
    return 'সবচেয়ে কম কোয়ালিটিতেও ছবিটি $maxKb KB-র বেশি।';
  }

  @override
  String get paddedNote =>
      'ছবিটি ন্যূনতম সাইজের চেয়ে ছোট ছিল, তাই ছবি না বদলে ফাইলের সাইজ ন্যূনতম পর্যন্ত বাড়ানো হয়েছে।';

  @override
  String get chooseAPdf => 'PDF বাছুন';

  @override
  String get chooseAnotherPdf => 'অন্য PDF বাছুন';

  @override
  String get couldNotOpenPdf => 'এই PDF খোলা গেল না।';

  @override
  String pageN(int n) {
    return 'পৃষ্ঠা $n';
  }

  @override
  String pageProgress(int done, int total) {
    return 'পৃষ্ঠা $done / $total';
  }

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পৃষ্ঠা',
      one: '1টি পৃষ্ঠা',
    );
    return '$_temp0';
  }

  @override
  String get dragToReorder => 'ক্রম বদলাতে টেনে আনুন';

  @override
  String get language => 'ভাষা';

  @override
  String get phoneLanguage => 'ফোনের ভাষা';

  @override
  String get homeDataBanner =>
      'আপনার ডেটা শুধু এই ফোনে আছে। অ্যাপ মুছে ফেললে বা ফোন হারালে তা চলে যাবে। নিরাপদ রাখতে একটি ব্যাকআপ ফাইল সেভ করুন।';

  @override
  String get backUp => 'ব্যাকআপ নিন';

  @override
  String get homePrepareTitle => 'পরীক্ষার ফর্ম তৈরি করুন';

  @override
  String get homePrepareSubtitle =>
      'ছবি, সই ও অন্যান্য ফাইল একদম সঠিক সাইজে, আর আপনার তথ্য কপি করার জন্য তৈরি';

  @override
  String get homeComplete => 'সম্পূর্ণ';

  @override
  String get homeUploadsReady => 'ছবি, স্বাক্ষর, বুড়ো আঙুল, ঘোষণা';

  @override
  String get quickTools => 'দ্রুত টুলস';

  @override
  String get couldNotLoadExams => 'পরীক্ষাগুলি লোড করা গেল না।';

  @override
  String get searchExams =>
      'পরীক্ষা, সংস্থা বা রাজ্য খুঁজুন (যেমন SSC CGL, বিহার)';

  @override
  String get noExamFound =>
      'কোনো পরীক্ষা পাওয়া যায়নি। অন্য সাইজের জন্য টুলস → ছবির সাইজ বদলান ব্যবহার করুন।';

  @override
  String uploadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি আপলোড',
      one: '1টি আপলোড',
    );
    return '$_temp0';
  }

  @override
  String get notVerified => 'সরকারি বিজ্ঞপ্তির সঙ্গে এখনও মেলানো হয়নি';

  @override
  String get examNotFound => 'পরীক্ষা পাওয়া যায়নি';

  @override
  String get checkNotification => 'সরকারি বিজ্ঞপ্তি অবশ্যই দেখুন';

  @override
  String get filesToUpload => 'যে ফাইলগুলি আপলোড করতে হবে';

  @override
  String addDocInVault(String doc) {
    return 'ভল্টে আপনার $doc যোগ করুন';
  }

  @override
  String get generateKit => 'পরীক্ষার কিট তৈরি করুন';

  @override
  String get openOfficialSite => 'সরকারি ওয়েবসাইট খুলুন';

  @override
  String get formFieldsTitle => 'ফর্মের তথ্য: কপি করতে ট্যাপ করুন';

  @override
  String get formFieldsHelp =>
      'তথ্য আপনার প্রোফাইল থেকে নেওয়া, এই ফর্মের মতো করে সাজানো। ফর্মের প্রয়োজনে এগুলি ইংরেজিতেই থাকে।';

  @override
  String get notFilled => 'পূরণ করা হয়নি। প্রোফাইলে যোগ করুন';

  @override
  String copiedField(String field) {
    return 'কপি হয়েছে: $field';
  }

  @override
  String examKitTitle(String exam) {
    return '$exam কিট';
  }

  @override
  String get examKit => 'পরীক্ষার কিট';

  @override
  String get photoMayBeRejected => 'আপনার ছবি বাতিল হতে পারে';

  @override
  String get generating => 'তৈরি হচ্ছে…';

  @override
  String shareAllFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'সব $countটি ফাইল শেয়ার করুন',
      one: '1টি ফাইল শেয়ার করুন',
    );
    return '$_temp0';
  }

  @override
  String get generateAgain => 'আবার তৈরি করুন';

  @override
  String addDocFirst(String doc) {
    return 'আগে ভল্টে আপনার $doc যোগ করুন';
  }

  @override
  String get openVault => 'ভল্ট খুলুন';

  @override
  String uploadFilesShareText(String exam) {
    return '$exam আপলোড ফাইল';
  }

  @override
  String get vaultIntro =>
      'প্রতিটি মূল নথি একবার যোগ করুন। প্রতিটি পরীক্ষার ফাইল এগুলি থেকেই তৈরি হয়, এগুলি কখনও বদলায় না।';

  @override
  String docSaved(String doc) {
    return '$doc সেভ হয়েছে';
  }

  @override
  String get photoLooksGood => 'ছবি ঠিক আছে';

  @override
  String get checkYourPhoto => 'আপনার ছবি দেখে নিন';

  @override
  String get photoAllGood =>
      'মুখ পাওয়া গেছে, সোজা, চোখ খোলা, আলো ও পটভূমি ঠিক আছে।';

  @override
  String get keepAnyway => 'তবুও রাখুন';

  @override
  String addedOn(String date) {
    return '$date তারিখে যোগ হয়েছে';
  }

  @override
  String deleteDocTitle(String doc) {
    return '$doc মুছবেন?';
  }

  @override
  String get deleteDocBody => 'এটি এই ফোন থেকে মুছে যাবে।';

  @override
  String get docPhoto => 'ছবি';

  @override
  String get docPhotoHint =>
      'সাম্প্রতিক রঙিন ছবি, সাদামাটা হালকা পটভূমি, মুখ স্পষ্ট দেখা যায়';

  @override
  String get docSignature => 'সই';

  @override
  String get docSignatureHint =>
      'সাদা কাগজে কালো কলমে সই করুন, ভালো আলোয় ছবি তুলুন';

  @override
  String get docLeftThumb => 'বাঁ হাতের বুড়ো আঙুলের ছাপ';

  @override
  String get docLeftThumbHint =>
      'সাদা কাগজে নীল বা কালো কালিতে বুড়ো আঙুলের ছাপ';

  @override
  String get docDeclaration => 'হাতে লেখা ঘোষণাপত্র';

  @override
  String get docDeclarationHint => 'ঘোষণার লেখা সাদা কাগজে ইংরেজিতে হাতে লিখুন';

  @override
  String get ppNoFace => 'মুখ পাওয়া যায়নি। ভালো আলোয় ক্যামেরার দিকে তাকান।';

  @override
  String get ppManyFaces => 'একাধিক মুখ আছে। ছবিতে শুধু আপনি থাকবেন।';

  @override
  String get ppTooSmall => 'মুখ খুব ছোট। কাছে আসুন যাতে ছবিতে মুখ বড় দেখায়।';

  @override
  String get ppTurned => 'ক্যামেরার দিকে সোজা তাকান।';

  @override
  String get ppTilted => 'মাথা সোজা রাখুন, হেলানো নয়।';

  @override
  String get ppEyesClosed => 'চোখ বন্ধ মনে হচ্ছে। দুই চোখ খোলা রাখুন।';

  @override
  String get ppTooDark =>
      'মুখ খুব অন্ধকার। জানলা বা উজ্জ্বল আলোর দিকে মুখ করুন।';

  @override
  String get ppTooBright =>
      'মুখে খুব বেশি আলো। সরাসরি ফ্ল্যাশ ব্যবহার করবেন না।';

  @override
  String get ppBackground =>
      'পটভূমি সাদামাটা ও হালকা হবে (সাদা বা হালকা রঙের দেয়াল)।';

  @override
  String get myProfile => 'আমার প্রোফাইল';

  @override
  String percentComplete(int pct) {
    return '$pct% সম্পূর্ণ';
  }

  @override
  String get profileIntro =>
      'এটি একবার পূরণ করুন। পরীক্ষার ফর্ম এখান থেকেই কপি হয়। ফর্মের মতো তথ্য ইংরেজিতে লিখুন।';

  @override
  String filledOf(int filled, int total) {
    return '$totalটির মধ্যে $filledটি পূরণ';
  }

  @override
  String sectionSaved(String section) {
    return '$section সেভ হয়েছে';
  }

  @override
  String get tapToChoose => 'বাছতে ট্যাপ করুন';

  @override
  String get secPersonal => 'ব্যক্তিগত';

  @override
  String get secFamily => 'পরিবার';

  @override
  String get secContact => 'যোগাযোগ';

  @override
  String get secAddress => 'ঠিকানা';

  @override
  String get secCategory => 'শ্রেণি ও সংরক্ষণ';

  @override
  String get secIdentity => 'পরিচয়';

  @override
  String get secClass10 => 'দশম শ্রেণি';

  @override
  String get secClass12 => 'দ্বাদশ শ্রেণি';

  @override
  String get secGraduation => 'স্নাতক';

  @override
  String get secPhysical => 'শারীরিক';

  @override
  String get fFullName => 'পুরো নাম (দশম শ্রেণির সার্টিফিকেট অনুযায়ী)';

  @override
  String get fFirstName => 'নামের প্রথম অংশ';

  @override
  String get fMiddleName => 'মাঝের নাম';

  @override
  String get fLastName => 'পদবি';

  @override
  String get fNameHindi => 'হিন্দিতে নাম (দেবনাগরী)';

  @override
  String get fDob => 'জন্ম তারিখ';

  @override
  String get fGender => 'লিঙ্গ';

  @override
  String get fMaritalStatus => 'বৈবাহিক অবস্থা';

  @override
  String get fNationality => 'জাতীয়তা';

  @override
  String get fFatherName => 'বাবার নাম';

  @override
  String get fMotherName => 'মায়ের নাম';

  @override
  String get fGuardianName => 'অভিভাবকের নাম (যদি থাকে)';

  @override
  String get fMobile => 'মোবাইল নম্বর';

  @override
  String get fAltMobile => 'বিকল্প মোবাইল নম্বর';

  @override
  String get fEmail => 'ইমেল';

  @override
  String get fAddrLine1 => 'বাড়ি / রাস্তা';

  @override
  String get fAddrLine2 => 'পাড়া / গ্রাম';

  @override
  String get fCity => 'শহর / নগর';

  @override
  String get fDistrict => 'জেলা';

  @override
  String get fState => 'রাজ্য';

  @override
  String get fPin => 'পিন কোড';

  @override
  String get fCategory => 'শ্রেণি';

  @override
  String get fPwd => 'প্রতিবন্ধী (PwD)';

  @override
  String get fPwdType => 'প্রতিবন্ধিতার ধরন ও শতাংশ';

  @override
  String get fExServiceman => 'প্রাক্তন সেনাকর্মী';

  @override
  String get fDomicileState => 'স্থায়ী বাসস্থানের রাজ্য';

  @override
  String get fAadhaarLast4 => 'আধার (শুধু শেষ 4টি সংখ্যা)';

  @override
  String get fAadhaarHint => 'শুধু শেষ 4টি সংখ্যা রাখা হয়';

  @override
  String get fBoard => 'বোর্ড';

  @override
  String get fRollNo => 'রোল নম্বর';

  @override
  String get fPassingYear => 'পাশের বছর';

  @override
  String get fPercent => 'শতাংশ / CGPA';

  @override
  String get fStream => 'বিভাগ / বিষয়';

  @override
  String get fDegree => 'ডিগ্রি';

  @override
  String get fUniversity => 'বিশ্ববিদ্যালয়';

  @override
  String get fHeight => 'উচ্চতা (সেমি)';

  @override
  String get fIdMark1 => 'শনাক্তকরণ চিহ্ন 1';

  @override
  String get fIdMark2 => 'শনাক্তকরণ চিহ্ন 2';

  @override
  String get optMale => 'পুরুষ';

  @override
  String get optFemale => 'মহিলা';

  @override
  String get optTransgender => 'রূপান্তরকামী';

  @override
  String get optUnmarried => 'অবিবাহিত';

  @override
  String get optMarried => 'বিবাহিত';

  @override
  String get optDivorced => 'বিবাহবিচ্ছিন্ন';

  @override
  String get optWidowed => 'বিধবা / বিপত্নীক';

  @override
  String get optYes => 'হ্যাঁ';

  @override
  String get optNo => 'না';

  @override
  String get optGeneral => 'সাধারণ (UR)';

  @override
  String get toolResize => 'ছবির সাইজ বদলান';

  @override
  String get toolResizeSub => 'px বা cm-এ যেকোনো সাইজ, KB সীমার মধ্যে';

  @override
  String get toolImagesToPdf => 'ছবি থেকে PDF';

  @override
  String get toolImagesToPdfSub => 'পৃষ্ঠা স্ক্যান করুন বা ছবি বাছুন';

  @override
  String get toolIdCopy => 'পরিচয়পত্রের কপি';

  @override
  String get toolIdCopySub => 'সামনে ও পিছনে এক A4-এ';

  @override
  String get toolMerge => 'PDF জোড়া লাগান';

  @override
  String get toolMergeSub => 'যেকোনো ক্রমে ফাইল জুড়ুন';

  @override
  String get toolOrganise => 'PDF-এর পৃষ্ঠা সম্পাদনা';

  @override
  String get toolOrganiseSub => 'মুছুন, ক্রম বদলান, ঘোরান';

  @override
  String get toolCompress => 'PDF ছোট করুন';

  @override
  String get toolCompressSub => '200 KB-র মতো সাইজে ছোট করুন';

  @override
  String get toolPdfToImages => 'PDF থেকে ছবি';

  @override
  String get toolPdfToImagesSub => 'প্রতিটি পৃষ্ঠা JPG হিসেবে সেভ করুন';

  @override
  String get pickPhotoToResize => 'সাইজ বদলাতে একটি ছবি বাছুন';

  @override
  String get pickPhoto => 'ছবি বাছুন';

  @override
  String get changePhoto => 'ছবি বদলান';

  @override
  String get pixels => 'পিক্সেল';

  @override
  String get centimetres => 'সেন্টিমিটার';

  @override
  String get widthCm => 'প্রস্থ (cm)';

  @override
  String get widthPx => 'প্রস্থ (px)';

  @override
  String get heightCm => 'উচ্চতা (cm)';

  @override
  String get heightPx => 'উচ্চতা (px)';

  @override
  String get keepProportions => 'অনুপাত ঠিক রাখতে একটি খালি রাখুন।';

  @override
  String get minKb => 'ন্যূনতম KB';

  @override
  String get maxKb => 'সর্বোচ্চ KB';

  @override
  String get thisIsA => 'এটি হল';

  @override
  String get kindAnyPhoto => 'যেকোনো ছবি (পরিষ্কার ছাড়া)';

  @override
  String get kindPassport => 'পাসপোর্ট ছবি';

  @override
  String get kindSignature => 'সই / বুড়ো আঙুল (কাগজ সাদা করুন)';

  @override
  String get resizeButton => 'সাইজ বদলান';

  @override
  String get resizedPhoto => 'নতুন সাইজের ছবি';

  @override
  String originalInfo(int w, int h) {
    return 'মূল: $w×$h px';
  }

  @override
  String get errMaxKb => 'ন্যূনতমের চেয়ে বড় সর্বোচ্চ KB দিন';

  @override
  String get errCmNeeded => 'প্রস্থ ও উচ্চতা cm-এ দিন';

  @override
  String get scanDocuments => 'নথি স্ক্যান করুন';

  @override
  String get scannerUnavailable => 'এই ফোনে ডকুমেন্ট স্ক্যানার নেই।';

  @override
  String get addPagesHint => 'ক্যামেরা বা গ্যালারি থেকে পৃষ্ঠা যোগ করুন';

  @override
  String get fileName => 'ফাইলের নাম';

  @override
  String get pageSize => 'পৃষ্ঠার মাপ';

  @override
  String get pageSizeFit => 'ছবির মাপে';

  @override
  String get createPdf => 'PDF তৈরি করুন';

  @override
  String get pdfReady => 'PDF তৈরি';

  @override
  String get idCopyIntro =>
      'কার্ডটি গাঢ় রঙের জায়গায় রেখে ছবি তুলুন, ফ্রেমের বেশিরভাগ জুড়ে। PDF-এ দুই দিক আসল মাপে এক A4-এ ছাপা হবে।';

  @override
  String get tapToAddFront => 'সামনের দিক যোগ করতে ট্যাপ করুন';

  @override
  String get tapToAddBack => 'পিছনের দিক যোগ করতে ট্যাপ করুন';

  @override
  String get createA4Copy => 'A4 কপি তৈরি করুন';

  @override
  String get idCopyReady => 'পরিচয়পত্রের কপি প্রিন্টের জন্য তৈরি';

  @override
  String get addPdfs => 'PDF যোগ করুন';

  @override
  String get mergeHint => 'জোড়া লাগাতে দুই বা ততোধিক PDF যোগ করুন';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফাইল',
      one: '1টি ফাইল',
    );
    return '$_temp0';
  }

  @override
  String get mergeButton => 'একটি PDF-এ জুড়ুন';

  @override
  String get mergedPdf => 'জোড়া লাগানো PDF';

  @override
  String get couldNotOpenFile => 'একটি ফাইল খোলা গেল না।';

  @override
  String get openAPdf => 'PDF খুলুন';

  @override
  String get openAnotherPdf => 'অন্য PDF খুলুন';

  @override
  String get organiseHint => 'পৃষ্ঠা মুছতে, ক্রম বদলাতে বা ঘোরাতে PDF খুলুন';

  @override
  String pagesKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পৃষ্ঠা রাখা হয়েছে',
      one: '1টি পৃষ্ঠা রাখা হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String pagesRemoved(int count) {
    return '$countটি মুছে ফেলা হয়েছে';
  }

  @override
  String get rotate => 'ঘোরান';

  @override
  String get removePage => 'পৃষ্ঠা মুছুন';

  @override
  String get saveNewPdf => 'নতুন PDF সেভ করুন';

  @override
  String get editedPdf => 'সম্পাদিত PDF';

  @override
  String get compressing => 'ছোট করা হচ্ছে…';

  @override
  String get enterTarget => 'লক্ষ্য সাইজ দিন';

  @override
  String couldNotReachTarget(String target, String size) {
    return '$target-এর নিচে নামানো গেল না। এটিই সবচেয়ে ছোট সম্ভব ($size)। আরও ছোট করতে পৃষ্ঠা মুছুন।';
  }

  @override
  String get alreadySmall =>
      'এই PDF আগে থেকেই ছোট; আর ছোট হয়নি। মূল ফাইল ব্যবহার করুন।';

  @override
  String get compressHint => 'ছোট করতে একটি PDF বাছুন';

  @override
  String get targetSize => 'লক্ষ্য সাইজ';

  @override
  String get level => 'মাত্রা';

  @override
  String get under => 'এর কম';

  @override
  String get compression => 'কম্প্রেশন';

  @override
  String get compressNote =>
      'পৃষ্ঠাগুলি ছবি হিসেবে সেভ হয়, তাই লেখা আর সিলেক্ট করা যাবে না। স্ক্যান, সার্টিফিকেট ও মার্কশিটের জন্য ঠিক আছে।';

  @override
  String get compressButton => 'ছোট করুন';

  @override
  String get compressedPdf => 'ছোট করা PDF';

  @override
  String tryingLevel(String level) {
    return 'চেষ্টা: $level…';
  }

  @override
  String get levelLight => 'হালকা';

  @override
  String get levelMedium => 'মাঝারি';

  @override
  String get levelStrong => 'বেশি';

  @override
  String get levelSmallest => 'সবচেয়ে ছোট';

  @override
  String get pdfToImagesHint => 'পৃষ্ঠাগুলি JPG ছবি হিসেবে সেভ করতে PDF বাছুন';

  @override
  String get qualitySmall => 'ছোট';

  @override
  String get qualityNormal => 'সাধারণ';

  @override
  String get qualitySharp => 'স্পষ্ট';

  @override
  String get convertToJpg => 'JPG-তে বদলান';

  @override
  String shareAllImages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'সব $countটি ছবি শেয়ার করুন',
      one: '1টি ছবি শেয়ার করুন',
    );
    return '$_temp0';
  }

  @override
  String get onlyPhotosAndPdfs => 'ExamKit-এ শুধু ছবি ও PDF খোলা যায়';

  @override
  String makePdfOfPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ছবির PDF তৈরি করুন',
      one: '1টি ছবির PDF তৈরি করুন',
    );
    return '$_temp0';
  }

  @override
  String get saveToVault => 'ভল্টে সেভ করুন';

  @override
  String get removeOrReorderPages => 'পৃষ্ঠা মুছুন বা ক্রম বদলান';

  @override
  String get savePagesAsImages => 'পৃষ্ঠাগুলি ছবি হিসেবে সেভ করুন';

  @override
  String get mergeWithOthers => 'অন্য PDF-এর সঙ্গে জুড়ুন';

  @override
  String mergeNPdfs(int count) {
    return '$countটি PDF জুড়ুন';
  }

  @override
  String get whatToDo => 'আপনি কী করতে চান?';

  @override
  String get saveThisPhotoAs => 'এই ছবিটি যে হিসেবে সেভ করবেন';

  @override
  String savedToVault(String doc) {
    return '$doc ভল্টে সেভ হয়েছে';
  }

  @override
  String get appLockOn => 'অ্যাপ লক চালু আছে';

  @override
  String get setBackupPassphrase => 'ব্যাকআপ পাসফ্রেজ সেট করুন';

  @override
  String get backupPassphrase => 'ব্যাকআপ পাসফ্রেজ';

  @override
  String get passphraseWarning =>
      'রিস্টোর করতে এটি লাগবে। ভুলে গেলে ব্যাকআপ কেউ খুলতে পারবে না, আমরাও না।';

  @override
  String get passphrase => 'পাসফ্রেজ';

  @override
  String get repeatPassphrase => 'পাসফ্রেজ আবার লিখুন';

  @override
  String get useAtLeast8 => 'অন্তত 8টি অক্ষর দিন';

  @override
  String get passphrasesDontMatch => 'দুটি পাসফ্রেজ মিলছে না';

  @override
  String get backupReady => 'ব্যাকআপ ফাইল তৈরি';

  @override
  String get backupKeepNote =>
      'এটি এই ফোন ছাড়া অন্য কোথাও রাখুন: Google Drive, নিজেকে ইমেল, বা পেন ড্রাইভ। এটি আপনার পাসফ্রেজ দিয়ে সুরক্ষিত।';

  @override
  String get backupFailed => 'ব্যাকআপ হয়নি।';

  @override
  String get replaceDataTitle => 'এই ফোনের ডেটা বদলাবেন?';

  @override
  String replaceDataBody(int count) {
    return 'আপনার প্রোফাইল ও ভল্টের $countটি নথি এই ব্যাকআপের নথি দিয়ে বদলে যাবে।';
  }

  @override
  String get restore => 'রিস্টোর করুন';

  @override
  String get restored => 'রিস্টোর হয়েছে';

  @override
  String get deleteAllTitle => 'আমার সব ডেটা মুছবেন?';

  @override
  String get deleteAllBody =>
      'আপনার প্রোফাইল, ভল্টের নথি, তৈরি করা ফাইল ও অ্যাপ লক এই ফোন থেকে মুছে যাবে। এটি আর ফেরানো যাবে না।';

  @override
  String get deleteEverything => 'সব মুছুন';

  @override
  String get allDataDeleted => 'সব ডেটা মুছে ফেলা হয়েছে';

  @override
  String get secSecurity => 'নিরাপত্তা';

  @override
  String get appLock => 'অ্যাপ লক';

  @override
  String get appLockSub =>
      'অ্যাপ খুললে PIN চাইবে। সাম্প্রতিক অ্যাপে অ্যাপটি লুকাবে ও স্ক্রিনশট আটকাবে।';

  @override
  String get unlockFingerprint => 'আঙুলের ছাপে খুলুন';

  @override
  String get dataEncrypted => 'আপনার ডেটা এনক্রিপ্ট করা';

  @override
  String get dataEncryptedSub =>
      'প্রোফাইল ও ভল্ট এই ফোনে এনক্রিপ্ট করে রাখা হয়, যার চাবি শুধু এই ফোনেই আছে।';

  @override
  String get secBackup => 'ব্যাকআপ';

  @override
  String get saveBackupFile => 'ব্যাকআপ ফাইল সেভ করুন';

  @override
  String get saveBackupFileSub =>
      'আপনার বাছা পাসফ্রেজ দিয়ে সুরক্ষিত। যেকোনো ফোনে রিস্টোর করুন।';

  @override
  String get restoreBackup => 'ব্যাকআপ ফাইল থেকে রিস্টোর করুন';

  @override
  String get checkExamUpdates => 'পরীক্ষার আপডেট দেখুন';

  @override
  String get checkExamUpdatesSub =>
      'সব পরীক্ষার সর্বশেষ আপলোড সাইজ ডাউনলোড করুন';

  @override
  String get secPrivacy => 'গোপনীয়তা';

  @override
  String get deleteAllData => 'আমার সব ডেটা মুছুন';

  @override
  String get wrongPassphrase => 'পাসফ্রেজ ভুল, বা ফাইলটি বদলানো হয়েছে।';

  @override
  String get notABackup => 'এটি ExamKit-এর ব্যাকআপ ফাইল নয়।';

  @override
  String get updNotConfigured => 'এই সংস্করণে পরীক্ষার আপডেট চালু নেই।';

  @override
  String get updUnreachable => 'আপডেট সার্ভারে পৌঁছানো গেল না।';

  @override
  String updUpToDate(int count) {
    return 'পরীক্ষার সাইজ হালনাগাদ আছে ($countটি পরীক্ষা)।';
  }

  @override
  String updUpdated(int count) {
    return 'আপডেট হয়েছে: $countটি পরীক্ষা।';
  }

  @override
  String get updFailed => 'আপডেট হয়নি। বর্তমান পরীক্ষার সাইজই থাকবে।';

  @override
  String get account => 'অ্যাকাউন্ট';

  @override
  String get accountsOff =>
      'অ্যাপের এই সংস্করণে সাইন-ইন চালু নেই। বাকি সব অ্যাকাউন্ট ছাড়াই চলে।';

  @override
  String get signInTitle => 'Google দিয়ে সাইন ইন করুন';

  @override
  String get signInWhy =>
      'ঐচ্ছিক। সাইন ইন করলে আপনার প্রোফাইল ও ভল্টের ক্লাউডে ব্যাকআপ রাখা যায় এবং নতুন ফোনে ফিরিয়ে আনা যায়। বাকি সব অ্যাকাউন্ট ছাড়াই চলে।';

  @override
  String get loginTooMany =>
      'অনেকবার চেষ্টা হয়েছে। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get noInternet => 'সংযোগ করা গেল না। ইন্টারনেট সংযোগ দেখুন।';

  @override
  String get somethingWrong => 'কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String signedInAs(String name) {
    return '$name দিয়ে সাইন ইন করা আছে';
  }

  @override
  String get cloudBackup => 'ক্লাউড ব্যাকআপ';

  @override
  String get cloudBackupExplain =>
      'আপলোডের আগে আপনার ডেটা এই ফোনেই আপনার পাসফ্রেজ দিয়ে এনক্রিপ্ট হয়। অন্য কেউ পড়তে পারে না, আমরাও না। এরপর অ্যাপ থেকে বেরোলে পরিবর্তনগুলির ব্যাকআপ নিজে থেকেই হয়।';

  @override
  String get turnOnCloudBackup => 'ক্লাউড ব্যাকআপ চালু করুন';

  @override
  String lastBackup(String time) {
    return 'শেষ ব্যাকআপ: $time';
  }

  @override
  String get notBackedUpYet => 'এখনও ব্যাকআপ হয়নি';

  @override
  String get backUpNow => 'এখনই ব্যাকআপ নিন';

  @override
  String get backedUp => 'ব্যাকআপ হয়েছে';

  @override
  String get nothingToBackUp =>
      'এখনও ব্যাকআপের কিছু নেই। আগে প্রোফাইল পূরণ করুন বা নথি যোগ করুন।';

  @override
  String get cloudFoundTitle => 'ব্যাকআপ পাওয়া গেছে';

  @override
  String cloudFoundBody(String date) {
    return '$date-এর একটি ক্লাউড ব্যাকআপ আছে। এটি এই ফোনে রিস্টোর করবেন? এই ফোনের প্রোফাইল ও ভল্ট বদলে যাবে।';
  }

  @override
  String get notNow => 'এখন নয়';

  @override
  String get restoreFromCloud => 'ক্লাউড ব্যাকআপ থেকে রিস্টোর করুন';

  @override
  String get stopCloudBackup => 'এই ফোন থেকে ব্যাকআপ বন্ধ করুন';

  @override
  String get deleteCloudCopy => 'ক্লাউড ব্যাকআপ মুছুন';

  @override
  String get deleteCloudCopyBody =>
      'ক্লাউডের এনক্রিপ্ট করা কপি মুছে যাবে। এই ফোনের ডেটায় হাত পড়বে না।';

  @override
  String get cloudCopyDeleted => 'ক্লাউড ব্যাকআপ মুছে ফেলা হয়েছে';

  @override
  String get signOut => 'সাইন আউট করুন';

  @override
  String get signOutBody =>
      'আপনার ডেটা এই ফোনে থাকবে। আবার সাইন ইন না করা পর্যন্ত ক্লাউড ব্যাকআপ বন্ধ থাকবে।';

  @override
  String get deleteAccount => 'অ্যাকাউন্ট মুছুন';

  @override
  String get deleteAccountBody =>
      'আপনার ক্লাউড ব্যাকআপ ও অ্যাকাউন্ট মুছে যাবে। এই ফোনের ডেটায় হাত পড়বে না।';

  @override
  String get accountDeleted => 'অ্যাকাউন্ট মুছে ফেলা হয়েছে';

  @override
  String get cloudNotFound => 'এই নম্বরের কোনো ক্লাউড ব্যাকআপ পাওয়া যায়নি।';

  @override
  String get cloudNeedsLogin =>
      'নিরাপত্তার জন্য সাইন আউট করে আবার সাইন ইন করুন, তারপর অ্যাকাউন্ট মুছুন।';

  @override
  String get accountCardSignedOut => 'ক্লাউডে ব্যাকআপ রাখুন';

  @override
  String get accountCardSignedOutSub =>
      'Google দিয়ে সাইন ইন করুন, যাতে ফোন হারালেও ডেটা না হারায়';

  @override
  String get toolMyFiles => 'আমার ফাইল';

  @override
  String get toolMyFilesSub => 'আপনার তৈরি সব ফাইল, আবার শেয়ারের জন্য তৈরি';

  @override
  String get toolAge => 'বয়সের যোগ্যতা';

  @override
  String get toolAgeSub => 'ছাড় সহ বয়সসীমা দেখুন';

  @override
  String get toolPhotoSheet => 'A4-এ ছবি প্রিন্ট করুন';

  @override
  String get toolPhotoSheetSub => 'যত কপি দরকার, আসল মাপে';

  @override
  String get noFilesYet =>
      'আপনার তৈরি ফাইল এখানে দেখা যাবে: পরীক্ষার কিট, PDF ও সাইজ বদলানো ছবি।';

  @override
  String filesKeptNote(int days) {
    return 'ফাইলগুলি এই ফোনে $days দিন থাকে। বেশিদিন রাখতে সেভ করুন।';
  }

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get deleteFileTitle => 'এই ফাইলটি মুছবেন?';

  @override
  String get fileDeleted => 'ফাইল মুছে ফেলা হয়েছে';

  @override
  String get open => 'খুলুন';

  @override
  String get openProfile => 'প্রোফাইল খুলুন';

  @override
  String get ageNoDob => 'আগে প্রোফাইলে আপনার জন্ম তারিখ যোগ করুন।';

  @override
  String get cutoffDate => 'বয়স গোনা হবে এই তারিখে';

  @override
  String get minAgeLabel => 'ন্যূনতম বয়স';

  @override
  String get maxAgeLabel => 'সর্বোচ্চ বয়সসীমা';

  @override
  String get maxAgeHelp =>
      'বিজ্ঞপ্তির মতো: \"20–30 বছর\" হলে 30 দিন। ওপরের তারিখে আপনার বয়স 30 পূর্ণ হওয়া চলবে না।';

  @override
  String ageOnDate(String date, int years, int months, int days) {
    return '$date তারিখে আপনার বয়স $years বছর, $months মাস, $days দিন।';
  }

  @override
  String get ageEligible => 'আপনি বয়সসীমার মধ্যে আছেন';

  @override
  String get ageTooYoung => 'আপনার বয়স ন্যূনতম বয়সের কম';

  @override
  String get ageTooOld => 'আপনার বয়স সর্বোচ্চ বয়সসীমার বেশি';

  @override
  String bornFrom(String date) {
    return '$date বা তার পরে জন্ম';
  }

  @override
  String bornUntil(String date) {
    return '$date বা তার আগে জন্ম';
  }

  @override
  String relaxationApplied(int years) {
    return 'আপনার শ্রেণি বা প্রতিবন্ধিতার জন্য $years বছরের ছাড় ধরা হয়েছে';
  }

  @override
  String get exServicemanNote =>
      'প্রাক্তন সেনাকর্মীরা চাকরির মেয়াদ অনুযায়ী বাড়তি ছাড় পান। বিজ্ঞপ্তি দেখুন।';

  @override
  String get ageDisclaimer =>
      'বয়সসীমা ও তারিখ প্রতিবার বদলায়। আবেদনের আগে সরকারি বিজ্ঞপ্তি থেকে নিশ্চিত হন।';

  @override
  String get checkAgeButton => 'দেখুন';

  @override
  String get photoSheetIntro =>
      'আসল প্রিন্ট মাপে একই ছবির একটি পাতা তৈরি করে। 100% স্কেলে প্রিন্ট করুন, \"পাতায় মানিয়ে\" নয়।';

  @override
  String get vaultPhoto => 'ভল্টের ছবি';

  @override
  String get photoSizeLabel => 'ছবির মাপ';

  @override
  String get sizePassport => 'পাসপোর্ট (35×45 mm)';

  @override
  String get sizeStamp => 'স্ট্যাম্প (25×35 mm)';

  @override
  String get sizeSquare => '2×2 ইঞ্চি (51×51 mm)';

  @override
  String get paper => 'কাগজ';

  @override
  String get paperA4 => 'A4';

  @override
  String get paperPhoto => '4×6 ইঞ্চি ফটো প্রিন্ট';

  @override
  String get addNameDate => 'ছবির নিচে নাম ও তারিখ ছাপুন';

  @override
  String get createSheet => 'প্রিন্ট শিট তৈরি করুন';

  @override
  String get sheetReady => 'প্রিন্ট শিট তৈরি';

  @override
  String get ageFemale => 'মহিলা প্রার্থী';

  @override
  String ageDomicile(String state) {
    return '$state-এর স্থায়ী বাসিন্দা';
  }

  @override
  String get ageDomicileHelp =>
      'বয়সের ছাড় শুধু রাজ্যের স্থায়ী বাসিন্দাদের জন্য; অন্যদের ক্ষেত্রে সাধারণ সীমা প্রযোজ্য।';

  @override
  String get examsAll => 'সব';

  @override
  String get examsNational => 'সর্বভারতীয়';

  @override
  String get noUploadsToMake =>
      'ExamKit এখনও এই পরীক্ষার আপলোড ফাইল তৈরি করতে পারে না। উপরের নোট দেখুন।';

  @override
  String get docGroupExamUploads => 'পরীক্ষার ফর্মের জন্য';

  @override
  String get docGroupIdentity => 'পরিচয়পত্র';

  @override
  String get docGroupEducation => 'শিক্ষা';

  @override
  String get docGroupCategory => 'শ্রেণি ও বাসস্থান';

  @override
  String get docGroupOther => 'অন্যান্য';

  @override
  String docsAddedCount(int added, int total) {
    return '$totalটির মধ্যে $addedটি যোগ হয়েছে';
  }

  @override
  String get docAadhaar => 'আধার কার্ড';

  @override
  String get docAadhaarHint => 'দুই দিক। কিছু ফর্মে সামনে ও পেছন একসঙ্গে চায়।';

  @override
  String get docPan => 'প্যান কার্ড';

  @override
  String get docPanHint => 'সামনের দিক';

  @override
  String get docVoterId => 'ভোটার কার্ড';

  @override
  String get docVoterIdHint => 'দুই দিক';

  @override
  String get docDrivingLicence => 'ড্রাইভিং লাইসেন্স';

  @override
  String get docDrivingLicenceHint => 'চালক পদের জন্য দরকার';

  @override
  String get docClass10 => 'দশম শ্রেণির মার্কশিট / সার্টিফিকেট';

  @override
  String get docClass10Hint => 'বেশিরভাগ পরীক্ষা জন্মতারিখ শুধু এটি থেকেই নেয়';

  @override
  String get docClass12 => 'দ্বাদশ শ্রেণির মার্কশিট / সার্টিফিকেট';

  @override
  String get docClass12Hint => 'মার্কশিট ও পাস সার্টিফিকেট';

  @override
  String get docGraduation => 'স্নাতক ডিগ্রি / মার্কশিট';

  @override
  String get docGraduationHint =>
      'ডিগ্রি বা প্রভিশনাল সার্টিফিকেট, এবং মার্কশিট';

  @override
  String get docPostGraduation => 'স্নাতকোত্তর ডিগ্রি / মার্কশিট';

  @override
  String get docPostGraduationHint => 'থাকলে';

  @override
  String get docCaste => 'জাতি শংসাপত্র';

  @override
  String get docCasteHint =>
      'SC, ST বা OBC। বিহারে: EBC (অনুসূচি-I) বা BC (অনুসূচি-II)।';

  @override
  String get docNclCentral => 'OBC-NCL সার্টিফিকেট (কেন্দ্রীয় ফরম্যাট)';

  @override
  String get docNclCentralHint =>
      'UPSC, SSC, ব্যাংক, রেল ও NTA পরীক্ষার জন্য: ভারত সরকারের ফরম্যাট';

  @override
  String get docNclState => 'নন-ক্রিমি লেয়ার সার্টিফিকেট (রাজ্যের ফরম্যাট)';

  @override
  String get docNclStateHint =>
      'রাজ্যের পরীক্ষার জন্য, যেমন বিহারে BC/EBC নন-ক্রিমি লেয়ার';

  @override
  String get docEwsCentral => 'EWS সার্টিফিকেট (কেন্দ্রীয় ফরম্যাট)';

  @override
  String get docEwsCentralHint =>
      'কেন্দ্রীয় পরীক্ষার জন্য ভারত সরকারের ফরম্যাটে আয় ও সম্পদ শংসাপত্র';

  @override
  String get docEwsState => 'EWS সার্টিফিকেট (রাজ্যের ফরম্যাট)';

  @override
  String get docEwsStateHint => 'রাজ্যের পরীক্ষার জন্য, আপনার রাজ্যের ফরম্যাটে';

  @override
  String get docIncome => 'আয়ের শংসাপত্র';

  @override
  String get docIncomeHint => 'আপনার তহসিল বা ব্লক অফিস থেকে দেওয়া';

  @override
  String get docDomicile => 'স্থায়ী বাসিন্দা / বাসস্থান শংসাপত্র';

  @override
  String get docDomicileHint => 'রাজ্যের সংরক্ষণ ও বয়সে ছাড়ের জন্য দরকার';

  @override
  String get docDisability => 'প্রতিবন্ধকতা শংসাপত্র (UDID)';

  @override
  String get docDisabilityHint => 'PwBD সংরক্ষণ ও বয়সে ছাড়ের জন্য';

  @override
  String get docOther => 'অন্য নথি';

  @override
  String get docOtherHint =>
      'প্রাক্তন সেনা, NCC, খেলাধুলা বা অন্য কোনো শংসাপত্র';

  @override
  String get docRenewYearly =>
      'সাধারণত চলতি আর্থিক বছরে দেওয়া হতে হয়। বিজ্ঞপ্তি দেখুন।';

  @override
  String get docScanPages => 'পৃষ্ঠা স্ক্যান করে একটি PDF';

  @override
  String get docChoosePdf => 'PDF বাছুন';

  @override
  String get docView => 'দেখুন';

  @override
  String get docMakeSmaller => 'ছোট করুন';

  @override
  String get saveThisFileAs => 'এই ফাইলটি যে হিসেবে সেভ করবেন';

  @override
  String docIssuedOn(String date) {
    return '$date তারিখে জারি';
  }

  @override
  String get docSetIssueDate => 'জারির তারিখ দিন';

  @override
  String get docIssueDatePrompt => 'শংসাপত্রে ছাপা তারিখ';

  @override
  String docIssuedBeforeFy(String date) {
    return '$date-এর আগে জারি, তাই নতুন বিজ্ঞপ্তির জন্য পুরোনো হতে পারে। বিজ্ঞপ্তি দেখুন।';
  }

  @override
  String get docNoIssueDate => 'পুরোনো হলে সতর্কবার্তা পেতে জারির তারিখ দিন।';

  @override
  String docsOutdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পুরোনো হতে পারে',
      one: '1টি পুরোনো হতে পারে',
    );
    return '$_temp0';
  }

  @override
  String docFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি ফাইল',
      one: '1টি ফাইল',
    );
    return '$_temp0';
  }

  @override
  String docFileN(int n) {
    return 'ফাইল $n';
  }

  @override
  String get docAddAnother => 'আরও একটি ফাইল যোগ করুন';

  @override
  String get docCombinePdf => 'সব একটি PDF-এ জুড়ুন';

  @override
  String get docMoveUp => 'উপরে সরান';

  @override
  String get docMoveDown => 'নিচে সরান';

  @override
  String get docDragToReorder => 'ক্রম বদলাতে টেনে আনুন';

  @override
  String get editPage => 'পৃষ্ঠা সম্পাদনা';

  @override
  String get done => 'হয়ে গেছে';

  @override
  String get dragCornersHint => 'কোণগুলি টেনে নথির কিনারায় বসান';

  @override
  String get edgesNotFound =>
      'কিনারা পাওয়া যায়নি। কোণগুলি নিজে টেনে নথির উপর বসান।';

  @override
  String get autoDetectEdges => 'কিনারা নিজে থেকে খুঁজুন';

  @override
  String get wholePhoto => 'পুরো ছবি';

  @override
  String get cropTab => 'ক্রপ';

  @override
  String get filterTab => 'ফিল্টার';

  @override
  String get filterOriginal => 'আসল';

  @override
  String get filterEnhanced => 'পরিষ্কার রঙিন';

  @override
  String get filterGrayscale => 'ধূসর';

  @override
  String get filterBlackWhite => 'সাদা-কালো';

  @override
  String get scanWithCamera => 'ক্যামেরা দিয়ে স্ক্যান করুন';

  @override
  String get scanWithCameraHint =>
      'কিনারা খুঁজে প্রতিটি পৃষ্ঠা সোজা ও পরিষ্কার করে';

  @override
  String get choosePhotos => 'ছবি বাছুন';

  @override
  String get addPages => 'পৃষ্ঠা যোগ করুন';

  @override
  String get tapPageToEdit =>
      'ক্রপ, ঘোরানো বা চেহারা বদলাতে পৃষ্ঠায় ট্যাপ করুন। ক্রম বদলাতে ⋮⋮ টানুন।';

  @override
  String get edgesFoundAdjust =>
      'কিনারা পাওয়া গেছে ও ক্রপ হয়েছে। বদলাতে পৃষ্ঠায় ট্যাপ করুন।';

  @override
  String get editPages => 'পৃষ্ঠা সম্পাদনা';

  @override
  String get startNewPdf => 'নতুন PDF';

  @override
  String get pdfSettings => 'PDF সেটিংস';

  @override
  String get makeAnotherCopy => 'আরেকটি কপি তৈরি করুন';

  @override
  String get gotIt => 'বুঝেছি';

  @override
  String get undo => 'আগের মতো করুন';

  @override
  String get allow => 'অনুমতি দিন';

  @override
  String get reload => 'আবার লোড করুন';

  @override
  String get openInBrowser => 'ব্রাউজারে খুলুন';

  @override
  String get copyLink => 'লিংক কপি করুন';

  @override
  String get copyPanel => 'তথ্য কপি করুন';

  @override
  String get copyPanelHelp =>
      'কোনো মানে ট্যাপ করে কপি করুন, তারপর ফর্মে পেস্ট করুন।';

  @override
  String get toolFillTitle => 'ফর্ম পূরণ';

  @override
  String get toolFillSubtitle => 'সরকারি পোর্টাল খুলে প্রোফাইল থেকে পূরণ করুন';

  @override
  String get fillInExamKit => 'ExamKit-এ ফর্ম পূরণ করুন';

  @override
  String get fillThisPage => 'এই পৃষ্ঠা পূরণ করুন';

  @override
  String get fillNotOfficial => 'সরকারি সাইট নয়';

  @override
  String get fillOnlyOfficial =>
      'আপনার তথ্য সুরক্ষিত রাখতে ExamKit শুধু সরকারি ও পরীক্ষা সংস্থার সাইটে ফর্ম পূরণ করে।';

  @override
  String get fillNoFields => 'এই পৃষ্ঠায় কোনো ফর্ম নেই। আগে আবেদন ফর্ম খুলুন।';

  @override
  String get fillProfileEmpty => 'আপনার প্রোফাইল খালি। আগে প্রোফাইলে তথ্য দিন।';

  @override
  String get fillNothingToDo =>
      'এখানে নতুন কিছু পূরণের নেই। আগে থেকে পূরণ করা ঘর যেমন ছিল তেমন রাখা হয়েছে।';

  @override
  String get fillFailed =>
      'এই পৃষ্ঠা পড়া গেল না। এর বদলে \'তথ্য কপি করুন\' ব্যবহার করুন।';

  @override
  String fillDone(int n) {
    return '$nটি ঘর পূরণ হয়েছে';
  }

  @override
  String get fillCheckBeforeSubmit =>
      'পূরণ করা ঘর সবুজ রঙে দেখানো হয়েছে। জমা দেওয়ার আগে প্রতিটি দেখে নিন। ExamKit কখনো নিজে জমা দেয় না।';

  @override
  String get fillChooseYourself => 'এগুলো নিজে বেছে নিন:';

  @override
  String get fillOverwrite => 'আবার পূরণ করুন, আগের মান বদলে';

  @override
  String get fillPickFile => 'আপলোডের জন্য ফাইল বেছে নিন';

  @override
  String get fillFromKit => 'এই পরীক্ষার কিট থেকে';

  @override
  String get fillNoKitYet =>
      'এই পরীক্ষার কিট এখনো তৈরি হয়নি। পরীক্ষার পৃষ্ঠা থেকে তৈরি করুন।';

  @override
  String get fillOtherFile => 'অন্যান্য';

  @override
  String get fillChooseFromPhone => 'ফোন থেকে বেছে নিন';

  @override
  String get fillCameraTitle => 'ক্যামেরা চালু করবেন?';

  @override
  String fillCameraBody(String site) {
    return '$site ক্যামেরা ব্যবহার করতে চায়, যেমন লাইভ ছবি তোলার জন্য।';
  }

  @override
  String get fillIntroTitle => 'ফর্ম পূরণ কীভাবে কাজ করে';

  @override
  String get fillIntro1 => 'সবসময়ের মতো লগ ইন করে আবেদন ফর্ম খুলুন।';

  @override
  String get fillIntro2 =>
      '\'এই পৃষ্ঠা পূরণ করুন\' ট্যাপ করুন। প্রোফাইলের তথ্য মিলিয়ে ঘরে বসবে।';

  @override
  String get fillIntro3 =>
      'প্রতিটি মান দেখে নিন। ক্যাপচা, OTP, ঘোষণা ও জমা দেওয়ার বোতাম সবসময় আপনার হাতে।';

  @override
  String get fillIntro4 =>
      'এটি শুধু সরকারি সাইটে কাজ করে। আপনার তথ্য ফোনের বাইরে যায় না।';

  @override
  String get portalsNational => 'জাতীয় পরীক্ষা';

  @override
  String get portalsState => 'রাজ্য পরীক্ষা';

  @override
  String get portalSearch => 'পোর্টাল খুঁজুন';

  @override
  String get portalOpenOther => 'অন্য সরকারি সাইট খুলুন';

  @override
  String get portalUrlHint => 'https://….gov.in';

  @override
  String get portalOpen => 'খুলুন';

  @override
  String get remindersChannel => 'শংসাপত্রের মেয়াদ';

  @override
  String get remindersChannelSub =>
      'আয়, EWS বা NCL শংসাপত্রের মেয়াদ শেষ হওয়ার আগে মনে করানো';

  @override
  String reminderSoonTitle(String doc, String date) {
    return '$doc $date পর্যন্ত বৈধ';
  }

  @override
  String get reminderSoonBody =>
      'এখনই নতুনটির জন্য আবেদন করুন, যাতে পরের ফর্মের আগে তৈরি থাকে।';

  @override
  String reminderExpiredTitle(String doc) {
    return '$doc-এর মেয়াদ শেষ';
  }

  @override
  String reminderExpiredBody(String date) {
    return 'এটি $date পর্যন্ত বৈধ ছিল। আবেদনের আগে নতুন করিয়ে নিন।';
  }

  @override
  String get remindersSetting => 'রিমাইন্ডার';

  @override
  String get remindersSettingSub =>
      'ট্র্যাক করা আবেদনের তারিখ, আর ভল্টের শংসাপত্রের মেয়াদ শেষের আগে';

  @override
  String docsExpireSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটির মেয়াদ শীঘ্রই শেষ',
      one: '1টির মেয়াদ শীঘ্রই শেষ',
    );
    return '$_temp0';
  }

  @override
  String docExpiredOn(String date) {
    return '$date-এ মেয়াদ শেষ';
  }

  @override
  String docDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days দিন বাকি',
      one: '1 দিন বাকি',
      zero: 'আজ শেষ দিন',
    );
    return '$_temp0';
  }

  @override
  String docValidTill(String date) {
    return '$date পর্যন্ত বৈধ';
  }

  @override
  String get docSetValidUntil => 'বৈধতার শেষ তারিখ দিন';

  @override
  String get docClearValidUntil => 'বৈধতার তারিখ সরান';

  @override
  String get docValidUntilPrompt => 'কত দিন পর্যন্ত বৈধ (শংসাপত্রে ছাপা)';

  @override
  String get homeCertsLapsing => 'নবীকরণ করার শংসাপত্র';

  @override
  String get ocrTitle => 'নথি থেকে পূরণ করুন';

  @override
  String get ocrProfileCard => 'আধার বা মার্কশিট থেকে পূরণ করুন';

  @override
  String get ocrProfileCardSub =>
      'ছবি তুলুন; সেভ হওয়ার আগে প্রতিটি তথ্য দেখে নিন';

  @override
  String get ocrReadIntoProfile => 'তথ্য প্রোফাইলে আনুন';

  @override
  String get ocrChooseDoc => 'কোন নথি?';

  @override
  String get ocrReadsAadhaar => 'নাম, জন্মতারিখ, লিঙ্গ, ঠিকানা, শেষ 4 অঙ্ক';

  @override
  String get ocrReadsMarksheet =>
      'বোর্ড, রোল নম্বর, বছর, নম্বর, বাবা-মায়ের নাম';

  @override
  String get ocrPhotoTips =>
      'ভালো আলোয় সমান করে রাখুন, পুরো পৃষ্ঠা ফ্রেমে রাখুন, চকচকে আলো যেন না পড়ে।';

  @override
  String get ocrFromVault => 'ভল্ট থেকে';

  @override
  String get ocrNewPhotoOrPdf => 'ছবি তুলুন বা ফাইল বেছে নিন';

  @override
  String get ocrNewPhotoOrPdfSub =>
      'ক্যামেরা, গ্যালারি, স্ক্যানার বা PDF (DigiLocker-এর PDF সবচেয়ে ভালো)';

  @override
  String get ocrReading => 'আপনার ফোনে নথি পড়া হচ্ছে…';

  @override
  String get ocrPrivacy =>
      'আপনার ফোনেই পড়া হয়; কিছুই আপলোড হয় না। আধারের শুধু শেষ 4 অঙ্ক রাখা হয়।';

  @override
  String get ocrCheckEach =>
      'প্রতিটি মান নথির সঙ্গে মিলিয়ে নিন। ভুল পড়া হলে ঠিক করুন; যা চান না তার টিক তুলে দিন।';

  @override
  String get ocrAlreadyInProfile => 'প্রোফাইলে আগে থেকেই আছে';

  @override
  String ocrReplaces(String value) {
    return 'এর বদলে: $value';
  }

  @override
  String ocrAddToProfile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি তথ্য যোগ করুন',
      one: '1টি তথ্য যোগ করুন',
      zero: 'সেভ করুন',
    );
    return '$_temp0';
  }

  @override
  String ocrSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'প্রোফাইলে $countটি তথ্য যোগ হয়েছে',
      one: 'প্রোফাইলে 1টি তথ্য যোগ হয়েছে',
      zero: 'সেভ হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String ocrAlsoSaveToVault(String doc) {
    return 'এই $doc ভল্টেও রাখুন';
  }

  @override
  String get ocrNothingFound =>
      'কোনো তথ্য পড়া গেল না। ভালো আলোয় স্পষ্ট ছবি বা DigiLocker-এর PDF চেষ্টা করুন।';

  @override
  String get ocrTryAgain => 'অন্য ছবি চেষ্টা করুন';

  @override
  String get ocrShowText => 'যে লেখা পড়া হয়েছে তা দেখান';

  @override
  String get ocrFailed => 'এই ফাইল পড়া গেল না। এর বদলে ছবি চেষ্টা করুন।';

  @override
  String get ocrLockedPdf =>
      'এই PDF লক করা। পাসওয়ার্ড দিন বা ছবি ব্যবহার করুন।';

  @override
  String get ocrPdfPassword => 'PDF পাসওয়ার্ড';

  @override
  String get ocrPdfPasswordHint =>
      'ই-আধারের জন্য: নামের প্রথম 4টি অক্ষর ইংরেজি ক্যাপিটালে, তারপর জন্মসাল (যেমন RAHU2001)।';

  @override
  String get myApplications => 'আমার আবেদন';

  @override
  String get trackAnExam => 'পরীক্ষা ট্র্যাক করুন';

  @override
  String get trackerEmpty =>
      'প্রতিটি আবেদন এক জায়গায় রাখুন: আবেদন নম্বর, ফি, শেষ তারিখ, অ্যাডমিট কার্ড ও পরীক্ষার তারিখ, রিমাইন্ডার সহ। শুরু করতে \'পরীক্ষা ট্র্যাক করুন\' চাপুন।';

  @override
  String get feePaid => 'ফি জমা';

  @override
  String get feeNotPaid => 'ফি বাকি';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days দিনে',
      one: 'আগামীকাল',
      zero: 'আজ',
    );
    return '$_temp0';
  }

  @override
  String appNoShort(String no) {
    return 'আবেদন নং $no';
  }

  @override
  String trackOtherExam(String name) {
    return '\"$name\" ট্র্যাক করুন (তালিকায় নেই)';
  }

  @override
  String get deleteApplication => 'আবেদন মুছুন';

  @override
  String deleteApplicationBody(String name) {
    return '$name ও এর ফাইল এই ফোন থেকে মুছবেন? পোর্টালের আবেদনে এর কোনো প্রভাব পড়বে না।';
  }

  @override
  String get applicationNotFound => 'এই আবেদন মুছে ফেলা হয়েছে।';

  @override
  String get copy => 'কপি করুন';

  @override
  String get openExamPage => 'পরীক্ষার পৃষ্ঠা খুলুন';

  @override
  String get applicationYear => 'বছর';

  @override
  String get openPortal => 'পোর্টাল খুলুন';

  @override
  String get applicationStatus => 'অবস্থা';

  @override
  String get applicationNumbers => 'নম্বর';

  @override
  String get applicationNo => 'আবেদন নম্বর';

  @override
  String get registrationNo => 'রেজিস্ট্রেশন / OTR নম্বর';

  @override
  String get registrationNoHelp =>
      'ওয়ান টাইম রেজিস্ট্রেশন ID, পোর্টালে থাকলে (UPSC, SSC, রাজ্য PSC)';

  @override
  String get passwordHint => 'পাসওয়ার্ডের ইঙ্গিত';

  @override
  String get passwordHintHelp =>
      'শুধু মনে রাখার ইঙ্গিত, আসল পাসওয়ার্ড কখনো নয়';

  @override
  String get fee => 'ফি';

  @override
  String get feeAmount => 'পরিমাণ (₹)';

  @override
  String get transactionId => 'লেনদেন / রেফারেন্স ID';

  @override
  String get importantDates => 'জরুরি তারিখ';

  @override
  String get importantDatesHelp =>
      'বিজ্ঞপ্তি থেকে তারিখগুলো দিন। প্রতিটির আগে মনে করিয়ে দেওয়া হবে।';

  @override
  String get addDate => 'তারিখ দিন';

  @override
  String get resultNote => 'ফল (উত্তীর্ণ, নম্বর, র‍্যাঙ্ক…)';

  @override
  String get applicationFiles => 'ফাইল';

  @override
  String get addApplicationFile =>
      'কনফার্মেশন পেজ, রসিদ বা অ্যাডমিট কার্ড যোগ করুন';

  @override
  String get notes => 'নোট';

  @override
  String get trackerPrivacy =>
      'এই ফোনে এনক্রিপ্ট করে সেভ, আর ব্যাকআপ নিলে তাতেও।';

  @override
  String applicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি আবেদন',
      one: '1টি আবেদন',
    );
    return '$_temp0';
  }

  @override
  String get openMyApplication => 'আমার আবেদন খুলুন';

  @override
  String get trackThisApplication => 'এই আবেদন ট্র্যাক করুন';

  @override
  String get comingUp => 'আসন্ন তারিখ';

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String get saveToTracker => 'আমার আবেদনে সেভ করুন';

  @override
  String get kdLastDate => 'আবেদনের শেষ তারিখ';

  @override
  String get kdFeeLastDate => 'ফি জমার শেষ তারিখ';

  @override
  String get kdCorrectionFrom => 'সংশোধনের সুযোগ শুরু';

  @override
  String get kdCorrectionTill => 'সংশোধনের সুযোগ শেষ';

  @override
  String get kdAdmitCard => 'অ্যাডমিট কার্ড প্রকাশ';

  @override
  String get kdExamDate => 'পরীক্ষার তারিখ';

  @override
  String get kdAnswerKey => 'উত্তরপত্র (আনসার কি)';

  @override
  String get kdResult => 'ফল';

  @override
  String get stPlanned => 'আবেদন করব';

  @override
  String get stApplied => 'আবেদন করেছি';

  @override
  String get stAdmitCard => 'অ্যাডমিট কার্ড এসেছে';

  @override
  String get stAppeared => 'পরীক্ষা দিয়েছি';

  @override
  String get stResult => 'ফল বেরিয়েছে';

  @override
  String get fkConfirmation => 'কনফার্মেশন পেজ';

  @override
  String get fkFeeReceipt => 'ফি রসিদ';

  @override
  String get fkAdmitCard => 'অ্যাডমিট কার্ড';

  @override
  String get fkOther => 'অন্য ফাইল';

  @override
  String reminderAppTitle(String exam, String what) {
    return '$exam: $what';
  }

  @override
  String reminderAppEarly(String date) {
    return '3 দিনে, $date-এ। শেষ দিনের অপেক্ষা করবেন না; পোর্টাল ধীর হয়ে যায়।';
  }

  @override
  String reminderAppToday(String date) {
    return 'আজ, $date।';
  }

  @override
  String get reminderExamEve =>
      'আগামীকাল। অ্যাডমিট কার্ড, আসল ফটো ID ও ছবি তৈরি রাখুন, রিপোর্টিং সময় দেখে নিন।';

  @override
  String get reminderExamDay =>
      'আজ। অ্যাডমিট কার্ড ও আসল ফটো ID সঙ্গে রাখুন, গেট বন্ধের আগে পৌঁছান। শুভকামনা!';

  @override
  String get remindersAppChannel => 'আবেদনের তারিখ';

  @override
  String get remindersAppChannelSub =>
      'আপনার ট্র্যাক করা পরীক্ষার শেষ তারিখ, অ্যাডমিট কার্ড, পরীক্ষার দিন ও ফল';

  @override
  String get notices => 'পরীক্ষার বিজ্ঞপ্তি';

  @override
  String get noticesFollowing => 'অনুসরণ করা';

  @override
  String get noticesAll => 'সব';

  @override
  String get noticesNone => 'এখনও কোনো বিজ্ঞপ্তি নেই।';

  @override
  String get noticesNoneFollowing =>
      'কোনো পরীক্ষা অনুসরণ করুন বা আবেদন ট্র্যাক করুন, তার বিজ্ঞপ্তি এখানে দেখা যাবে।';

  @override
  String get noticeNew => 'নতুন';

  @override
  String get noticeTentative => 'সম্ভাব্য';

  @override
  String get noticeTentativeHelp =>
      'তারিখ বদলাতে পারে। সরকারি বিজ্ঞপ্তি দেখুন।';

  @override
  String get noticeSource => 'সরকারি বিজ্ঞপ্তি';

  @override
  String noticePublished(String date) {
    return 'প্রকাশিত $date';
  }

  @override
  String get noticeReferenceOnly =>
      'শুধু জানার জন্য: এই তারিখগুলি আপনার আবেদনে যোগ হয় না।';

  @override
  String get followExam => 'অনুসরণ করুন';

  @override
  String get followingExam => 'অনুসরণ করছেন';

  @override
  String get followHelp => 'সরকারি বিজ্ঞপ্তি থেকে শেষ তারিখের রিমাইন্ডার পান';

  @override
  String get followedViaApplication =>
      'এই আবেদন ট্র্যাক করা পর্যন্ত অনুসরণ থাকবে';

  @override
  String get feedUpdated => 'বিজ্ঞপ্তি আপডেট হয়েছে';

  @override
  String get feedUpToDate => 'বিজ্ঞপ্তি হালনাগাদ আছে';

  @override
  String get feedOffline =>
      'নতুন বিজ্ঞপ্তি দেখা যায়নি। অনলাইন হলে আবার চেষ্টা করুন।';

  @override
  String get feedNotConfigured => 'এই সংস্করণ সঙ্গে আসা বিজ্ঞপ্তিই দেখায়।';

  @override
  String get officialDatesTitle => 'সরকারি তারিখ';

  @override
  String get officialDatesBody =>
      'সরকারি বিজ্ঞপ্তিতে এমন তারিখ আছে যা আপনার আবেদনে নেই:';

  @override
  String officialDateYours(String date) {
    return 'আপনার: $date';
  }

  @override
  String get useOfficialDates => 'সরকারি তারিখ নিন';

  @override
  String get officialDatesApplied => 'সরকারি তারিখ যোগ হয়েছে';

  @override
  String get homeNewNotices => 'নতুন পরীক্ষার বিজ্ঞপ্তি';

  @override
  String get nkCalendar => 'বার্ষিক ক্যালেন্ডার';

  @override
  String get nkNotification => 'বিজ্ঞপ্তি';

  @override
  String get nkDates => 'সময়সূচি';

  @override
  String get nkCorrection => 'সংশোধনের সময়';

  @override
  String get nkAdmitCard => 'প্রবেশপত্র';

  @override
  String get nkAnswerKey => 'উত্তরমালা';

  @override
  String get nkResult => 'ফলাফল';

  @override
  String get nkOther => 'বিজ্ঞপ্তি';

  @override
  String get fillAuto => 'নিজে থেকে পূরণ করুন';

  @override
  String get rememberTitle => 'পরের ফর্মের জন্য মনে রাখুন';

  @override
  String get rememberHelp =>
      'এগুলো আপনি নিজে লিখেছেন। ExamKit অন্য সরকারি ফর্মে একই প্রশ্ন পূরণ করতে পারে। এগুলো আপনার প্রোফাইলের সঙ্গে এনক্রিপ্ট করা থাকে।';

  @override
  String get rememberToProfile => 'আপনার প্রোফাইলে যোগ হবে';

  @override
  String get rememberDiscard => 'সেভ করবেন না';

  @override
  String rememberSaved(int n) {
    return '$nটি উত্তর সেভ হয়েছে';
  }

  @override
  String get fillAttachTitle => 'আপনার কিট থেকে যুক্ত করুন:';

  @override
  String get fillAttach => 'ফাইল যুক্ত করুন';

  @override
  String fillAttached(int n) {
    return '$nটি ফাইল যুক্ত হয়েছে। পৃষ্ঠায় প্রিভিউ দেখে নিন।';
  }

  @override
  String get savedAnswersTitle => 'সেভ করা ফর্মের উত্তর';

  @override
  String savedAnswersSub(int n) {
    return 'প্রোফাইলের বাইরের প্রশ্নের $nটি উত্তর';
  }

  @override
  String get savedAnswersHelp =>
      'সরকারি পোর্টালে আপনার লেখা উত্তর। ExamKit অন্য ফর্মে একই প্রশ্ন পূরণ করে।';

  @override
  String get savedAnswersEmpty =>
      'এখনও কিছু সেভ হয়নি। পোর্টালে প্রোফাইলের বাইরের উত্তর লিখলে ExamKit তা মনে রাখতে চাইবে।';

  @override
  String get savedAnswersDeleteAll => 'সব সেভ করা উত্তর মুছুন';

  @override
  String get editAnswer => 'উত্তর বদলান';

  @override
  String get secPostGraduation => 'স্নাতকোত্তর';

  @override
  String get fReligion => 'ধর্ম';

  @override
  String get optHindu => 'হিন্দু';

  @override
  String get optMuslim => 'মুসলিম';

  @override
  String get optChristian => 'খ্রিস্টান';

  @override
  String get optSikh => 'শিখ';

  @override
  String get optBuddhist => 'বৌদ্ধ';

  @override
  String get optJain => 'জৈন';

  @override
  String get optParsi => 'পার্সি';

  @override
  String get optOther => 'অন্যান্য';

  @override
  String get jobsTitle => 'নতুন নিয়োগ';

  @override
  String get jobsOpenNow => 'এখন খোলা';

  @override
  String get jobsUpcoming => 'আসন্ন';

  @override
  String get jobsEmpty =>
      'এখন এখানে কিছু নেই। নতুন বিজ্ঞপ্তি দেখতে নিচে টানুন।';

  @override
  String get jobsOfficialOnly =>
      'প্রতিটি নিয়োগ নিয়োগকারী সংস্থার নিজস্ব বিজ্ঞপ্তি থেকে নেওয়া। আবেদন সরকারি সাইটে খোলে।';

  @override
  String get jobsMyState => 'আমার রাজ্য + সর্বভারতীয়';

  @override
  String jobPosts(int n) {
    return '$nটি পদ';
  }

  @override
  String jobClosesIn(int n) {
    return 'খোলা · $n দিন বাকি';
  }

  @override
  String get jobLastDayToday => 'খোলা · আজ শেষ দিন';

  @override
  String get jobOpen => 'খোলা';

  @override
  String jobOpensOn(String date) {
    return '$date থেকে খুলবে';
  }

  @override
  String jobLastDate(String date) {
    return 'শেষ তারিখ $date';
  }

  @override
  String get jobFee => 'ফি';

  @override
  String get jobApply => 'আবেদন করুন';

  @override
  String get jobApplied => 'আবেদন করা হয়েছে';

  @override
  String get fitLikely => 'সম্ভবত যোগ্য';

  @override
  String get fitTooYoung => 'কাটঅফ তারিখে বয়স কম';

  @override
  String get fitTooOld => 'বয়সসীমার বেশি';

  @override
  String get fitQualification => 'উচ্চতর যোগ্যতা দরকার';

  @override
  String get fitNeedDob => 'বয়স যাচাই করতে জন্মতারিখ যোগ করুন';

  @override
  String get fitHint =>
      'আপনার প্রোফাইল থেকে অনুমান। সরকারি বিজ্ঞপ্তিতে নিশ্চিত করুন।';

  @override
  String get applyChecklistTitle => 'ফর্ম খোলার আগে';

  @override
  String get applyProfileReady =>
      'ফর্মে সাধারণত যা চাওয়া হয় তা আপনার প্রোফাইলে আছে।';

  @override
  String applyProfileMissing(String fields) {
    return 'আপনার প্রোফাইলে খালি: $fields';
  }

  @override
  String get applyFillProfile => 'প্রোফাইল পূরণ করুন';

  @override
  String get applyKitReady => 'এই পরীক্ষার ছবি ও স্বাক্ষর কিট তৈরি।';

  @override
  String get applyKitMissing => 'এই পরীক্ষার ছবি ও স্বাক্ষর কিট এখনও নেই।';

  @override
  String get applyMakeKit => 'কিট তৈরি করুন';

  @override
  String get applyNoAutofill =>
      'ExamKit এই ওয়েবসাইটের ফর্ম পূরণ করতে পারে না। আপনার প্রোফাইল খোলা রাখুন এবং তথ্য নিজে লিখুন।';

  @override
  String get applyOtrNote =>
      'এই বিজ্ঞপ্তির জন্য আগে ওয়ান টাইম রেজিস্ট্রেশন (OTR) দরকার। একই সাইটে রেজিস্টার করে আবেদন করুন।';

  @override
  String get applyOpenForm => 'ফর্ম খুলুন';

  @override
  String get applyDidSubmit => 'আপনি কি ফর্ম জমা দিয়েছেন?';

  @override
  String get applyDidSubmitBody =>
      'ExamKit এটি সরকারি তারিখসহ আমার আবেদনে যোগ করে মনে করিয়ে দেবে।';

  @override
  String get applyYesSubmitted => 'হ্যাঁ, জমা দিয়েছি';

  @override
  String get applyNotYet => 'এখনও না';

  @override
  String get applyTrackedApplied =>
      'আমার আবেদনে \'আবেদন করা হয়েছে\' হিসেবে যোগ হয়েছে';

  @override
  String get applyTrackedPlanned =>
      'আমার আবেদনে যোগ হয়েছে। শেষ তারিখের আগে মনে করানো হবে।';

  @override
  String homeJobsOpen(int n) {
    return 'এখন খোলা নিয়োগ: $n';
  }

  @override
  String loginNotSetUp(String code) {
    return 'এই অ্যাপের জন্য সাইন-ইন এখনও সেট করা হয়নি ($code)। পরে আবার চেষ্টা করুন।';
  }

  @override
  String get welcomeTitle => 'ExamKit-এ স্বাগতম';

  @override
  String get welcomeSubtitle =>
      'আপনার প্রোফাইল, নথি ও আবেদন সুরক্ষিত রাখতে Google অ্যাকাউন্ট দিয়ে সাইন ইন করুন।';

  @override
  String get welcomeSkipWarning =>
      'অ্যাকাউন্ট ছাড়াও সব কিছু ব্যবহার করা যায়। কিন্তু তখন আপনার প্রোফাইল, নথি ও আবেদন শুধু এই ফোনেই থাকবে: অ্যাপ আনইনস্টল করলে, তার ডেটা মুছলে, বা ফোন হারালে বা বদলালে সেগুলি চিরতরে মুছে যাবে।';

  @override
  String get welcomeSkip => 'এখন বাদ দিন';

  @override
  String get goalsTitle => 'আপনি কীসের প্রস্তুতি নিচ্ছেন?';

  @override
  String get goalsHint =>
      'এক বা একাধিক বাছুন। এগুলির নিয়োগ ও সরকারি বিজ্ঞপ্তি আগে দেখানো হবে; যখন খুশি বদলাতে পারেন।';

  @override
  String get goalsPickOne => 'অন্তত একটি বাছুন';

  @override
  String goalsContinue(int n) {
    return 'এগিয়ে যান ($nটি বাছা)';
  }

  @override
  String get goalsEdit => 'আমার লক্ষ্য বদলান';

  @override
  String get goalsAsk =>
      'আপনি কীসের প্রস্তুতি নিচ্ছেন জানান, মিলে যাওয়া নিয়োগ আগে দেখতে';

  @override
  String get goalsMine => 'আমার পরীক্ষার লক্ষ্য';

  @override
  String get jobsMyGoals => 'আমার লক্ষ্য';

  @override
  String get goalGroupEntrance => 'প্রবেশিকা পরীক্ষা';

  @override
  String get goalGroupGovernment => 'সরকারি চাকরি';

  @override
  String get goalJee => 'JEE (ইঞ্জিনিয়ারিং)';

  @override
  String get goalNeet => 'NEET UG (মেডিক্যাল)';

  @override
  String get goalNeetPg => 'NEET PG';

  @override
  String get goalCuet => 'CUET (UG)';

  @override
  String get goalClat => 'CLAT (আইন)';

  @override
  String get goalCat => 'CAT (MBA)';

  @override
  String get goalGate => 'GATE';

  @override
  String get goalUpsc => 'UPSC সিভিল সার্ভিস';

  @override
  String get goalStatePsc => 'রাজ্য PSC / PCS';

  @override
  String get goalSsc => 'SSC (CGL, CHSL, GD)';

  @override
  String get goalRailways => 'রেলওয়ে (RRB)';

  @override
  String get goalBanking => 'ব্যাংকিং (IBPS, SBI, RBI)';

  @override
  String get goalPolice => 'পুলিশ (কনস্টেবল, SI)';

  @override
  String get goalDefence => 'প্রতিরক্ষা (NDA, CDS, অগ্নিবীর)';

  @override
  String get goalTeaching => 'শিক্ষকতা (TET, CTET)';

  @override
  String get goalJudiciary => 'বিচার বিভাগ (PCS-J)';

  @override
  String get goalAgriculture => 'কৃষি (ICAR, ASRB)';

  @override
  String get goalStateJobs => 'অন্যান্য রাজ্য সরকারি চাকরি';

  @override
  String homeHello(String name) {
    return 'নমস্কার, $name';
  }

  @override
  String get homeHelloAnon => 'নমস্কার!';

  @override
  String get homeHeroSub => 'প্রতিটি ফর্মের জন্য আপনার তথ্য ও নথি তৈরি রাখুন।';

  @override
  String get homeForYou => 'আপনার জন্য';

  @override
  String get toolsGroupForms => 'ফর্ম ও ফাইল';

  @override
  String get toolsGroupPhotos => 'ছবি, সই ও ID';

  @override
  String get toolsGroupPdf => 'PDF টুলস';

  @override
  String get profileDetails => 'আপনার তথ্য';

  @override
  String get profileMore => 'আরও';

  @override
  String get vaultCertificates => 'সার্টিফিকেট ও পরিচয়পত্র';

  @override
  String get signInGoogle => 'Google দিয়ে চালিয়ে যান';

  @override
  String get signInGoogleNote =>
      'আমরা শুধু আপনার নাম ও ইমেল ঠিকানা দেখি। আমরা কখনও কিছু পোস্ট করি না বা আপনার মেল পড়ি না।';

  @override
  String get backupSetupTitle => 'আপনার ডেটা সুরক্ষিত রাখুন';

  @override
  String get backupSetupSub =>
      'ব্যাকআপ পাসফ্রেজ সেট করুন। তারপর ExamKit আপনার প্রোফাইল, নথি ও আবেদনের ব্যাকআপ নিজেই নেবে, আপলোডের আগে এই ফোনেই এনক্রিপ্ট করে।';

  @override
  String backupSetupRestoreSub(String date) {
    return 'আপনার অ্যাকাউন্টে $date-এর একটি ব্যাকআপ আছে। সবকিছু এই ফোনে ফিরিয়ে আনতে তার পাসফ্রেজ দিন।';
  }

  @override
  String get backupSkipTitle => 'ব্যাকআপ বাদ দেবেন?';

  @override
  String get backupSkipBody =>
      'ব্যাকআপ ছাড়া অ্যাপ আনইনস্টল করলে বা ফোন হারালে আপনার প্রোফাইল, নথি ও আবেদন মুছে যাবে। পরে প্রোফাইল, তারপর অ্যাকাউন্ট থেকে এটি চালু করতে পারেন।';

  @override
  String get backupSkipConfirm => 'তবুও বাদ দিন';

  @override
  String get homeNotBackedUp =>
      'আপনি সাইন ইন করেছেন, কিন্তু আপনার ডেটার এখনও ব্যাকআপ নেই। অ্যাপ আনইনস্টল করলে বা ফোন হারালে তা হারিয়ে যাবে।';

  @override
  String get sizeStampSmall => 'ছোট স্ট্যাম্প (20×25 mm)';

  @override
  String get photoHowMany => 'কতগুলি ছবি';

  @override
  String photoCountOf(int count, int max) {
    return '$maxটির মধ্যে $countটি';
  }

  @override
  String get createPhoto => 'ছবি তৈরি করুন';

  @override
  String get photoReady => 'ছবি তৈরি';

  @override
  String get toolConvert => 'ছবির ফরম্যাট বদলান';

  @override
  String get toolConvertSub => 'JPG, PNG, WebP, PDF ও আরও';

  @override
  String convertSource(String format, String size) {
    return 'এখন: $format, $size';
  }

  @override
  String get convertTo => 'কিসে বদলাবেন';

  @override
  String convertQuality(int q) {
    return 'মান: $q%';
  }

  @override
  String get convertNoTransparency =>
      'এই ফরম্যাটে স্বচ্ছ অংশ থাকে না: সেগুলি সাদা হবে।';

  @override
  String get convertButton => 'বদলান';

  @override
  String get convertReady => 'বদলানো ফাইল তৈরি';

  @override
  String get toolSignature => 'ই-স্বাক্ষর';

  @override
  String get toolSignatureSub => 'আঙুল দিয়ে সই করুন, পরিষ্কার স্বাক্ষর পান';

  @override
  String get sigHint =>
      'বাক্সের ভিতরে সই করুন। বেশি জায়গার জন্য ফোন আড়াআড়ি করুন।';

  @override
  String get sigUndo => 'আগেরটা মুছুন';

  @override
  String get sigClear => 'সব মুছুন';

  @override
  String get sigInk => 'কালি';

  @override
  String get sigInkBlack => 'কালো';

  @override
  String get sigInkBlue => 'নীল';

  @override
  String get sigTransparent => 'স্বচ্ছ পটভূমি (PNG)';

  @override
  String get sigEmpty => 'আগে বাক্সে সই করুন।';

  @override
  String get sigMake => 'স্বাক্ষর ফাইল তৈরি করুন';

  @override
  String get sigReady => 'স্বাক্ষর তৈরি';

  @override
  String get sigSaveVault => 'ভল্টে আমার স্বাক্ষর হিসেবে রাখুন';

  @override
  String get sigResize => 'ফর্মের জন্য মাপ বদলান';

  @override
  String get sigNote =>
      'অনেক পরীক্ষা কাগজে করা সইয়ের ছবি চায়। বিজ্ঞপ্তি দেখুন; সেগুলির জন্য ভল্টের স্ক্যান করা স্বাক্ষর ব্যবহার করুন।';

  @override
  String get docReadingDates => 'শংসাপত্রের তারিখ পড়া হচ্ছে…';

  @override
  String get docDatesFound => 'শংসাপত্র থেকে পড়া তারিখ';

  @override
  String docFoundValidPrinted(String date) {
    return '$date পর্যন্ত বৈধ (এতে ছাপা আছে)';
  }

  @override
  String get docDatesCheck => 'শংসাপত্রের সঙ্গে মিলিয়ে নিন।';

  @override
  String get docDatesOk => 'ঠিক আছে';

  @override
  String get docDatesChange => 'তারিখ বদলান';

  @override
  String get docIssueNotRead =>
      'জারির তারিখ পড়া যায়নি। শংসাপত্রে ছাপা তারিখটি বেছে নিন।';

  @override
  String docValidTillEstimate(String date) {
    return '$date পর্যন্ত বৈধ (আনুমানিক)';
  }

  @override
  String get docValidityEstimateNote =>
      'কোনো বৈধতা ছাপা নেই, তাই জারির আর্থিক বছর পর্যন্ত ধরা হয়েছে। প্রতিটি পরীক্ষার বিজ্ঞপ্তি জানায় কোন তারিখের পরে জারি শংসাপত্র চলবে: সেটি দেখুন।';

  @override
  String get docReadDates => 'শংসাপত্র থেকে তারিখ পড়ুন';

  @override
  String get toolPhotoMaker => 'পাসপোর্ট ও স্ট্যাম্প ছবি মেকার';

  @override
  String get toolPhotoMakerSub => 'ক্রপ, সাদা পটভূমি, এডিট, স্বাক্ষর যোগ';

  @override
  String get makerTabCrop => 'ক্রপ';

  @override
  String get makerTabAdjust => 'সামঞ্জস্য';

  @override
  String get makerTabBackground => 'পটভূমি';

  @override
  String get makerTabExtras => 'আরও';

  @override
  String get makerCropHint => 'মুখ ফ্রেমে আনতে ছবিটি টেনে ও পিঞ্চ করে সরান।';

  @override
  String get makerRotate => 'ঘোরান';

  @override
  String get makerFlip => 'উল্টান';

  @override
  String get makerStraighten => 'সোজা করুন';

  @override
  String get makerReset => 'রিসেট';

  @override
  String get adjExposure => 'এক্সপোজার';

  @override
  String get adjBrilliance => 'উজ্জ্বলতা বাড়ান';

  @override
  String get adjBrightness => 'উজ্জ্বলতা';

  @override
  String get adjContrast => 'কনট্রাস্ট';

  @override
  String get adjHighlights => 'হাইলাইট';

  @override
  String get adjShadows => 'ছায়া';

  @override
  String get adjSaturation => 'রঙের গাঢ়তা';

  @override
  String get adjWarmth => 'উষ্ণতা';

  @override
  String get bgOriginal => 'আসল';

  @override
  String get bgWhite => 'সাদা';

  @override
  String get bgOffWhite => 'হালকা সাদা';

  @override
  String get bgLightBlue => 'হালকা নীল';

  @override
  String get bgLightGrey => 'হালকা ধূসর';

  @override
  String get bgFinding => 'ছবিতে আপনাকে খোঁজা হচ্ছে…';

  @override
  String get bgNeedsDownload =>
      'ব্যাকগ্রাউন্ড টুলটি একবার Google Play services থেকে ডাউনলোড হয়। ইন্টারনেট চালু করুন, এক মিনিট অপেক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get bgNoPerson =>
      'এই ছবিতে কোনো মানুষ পাওয়া যায়নি। মুখ ও কাঁধের ছবি ব্যবহার করুন।';

  @override
  String get bgHint =>
      'এটি আপনার ফোনেই হয়। চুলের কিনারা দেখে নিন। বেশিরভাগ বিজ্ঞপ্তি সাদা বা হালকা পটভূমি চায়।';

  @override
  String get borderLabel => 'বর্ডার';

  @override
  String get borderNone => 'নেই';

  @override
  String get borderBlack => 'কালো রেখা';

  @override
  String get borderGrey => 'ধূসর রেখা';

  @override
  String get makerNameLabel => 'নাম';

  @override
  String get makerDateLabel => 'তারিখ';

  @override
  String get makerSignature => 'ছবির নিচে আমার স্বাক্ষর যোগ করুন';

  @override
  String get makerSigVault => 'ভল্টের স্বাক্ষর';

  @override
  String get makerSigPick => 'ছবি বেছে নিন';

  @override
  String get makerSigNone =>
      'ভল্টে এখনও স্বাক্ষর নেই। ছবি বেছে নিন, বা ই-স্বাক্ষর দিয়ে তৈরি করুন।';

  @override
  String get makerUseVault => 'ভল্টে আমার ছবি হিসেবে রাখুন';

  @override
  String get makerPrint => 'A4-এ প্রিন্ট করুন';

  @override
  String get printFromMade => 'ExamKit-এ তৈরি';

  @override
  String get printNoneMade =>
      'এখনও কোনো ছবি তৈরি হয়নি। আগে ছবি মেকার ব্যবহার করুন।';

  @override
  String get printReadyMade =>
      'আগেই মাপমতো তৈরি: না কেটে যেমন আছে তেমন প্রিন্ট হবে।';

  @override
  String get unlockApp => 'ExamKit খুলুন';

  @override
  String get enterPin => 'আপনার PIN দিন';

  @override
  String get wrongPin => 'ভুল PIN';

  @override
  String tooManyTries(int seconds) {
    return 'অনেকবার চেষ্টা হয়েছে। $seconds সেকেন্ড অপেক্ষা করুন';
  }

  @override
  String get setPin => 'PIN সেট করুন';

  @override
  String get choosePin => '4 সংখ্যার PIN বাছুন';

  @override
  String get enterPinAgain => 'PIN আবার দিন';

  @override
  String get pinsDidNotMatch => 'PIN মেলেনি। আবার শুরু করুন।';

  @override
  String get toolSignPdf => 'PDF-এ সই করুন';

  @override
  String get toolSignPdfSub => 'ফর্ম বা ঘোষণাপত্রে আপনার সই বসান';

  @override
  String get signPdfHint =>
      'PDF খুলুন, তারপর যে পৃষ্ঠায় দরকার সেখানে সই বসান। সবকিছু আপনার ফোনেই থাকে।';

  @override
  String get signPdfNoSignature =>
      'এখনও কোনো সই নেই। একটি আঁকুন, বা আপনার সইয়ের ছবি ব্যবহার করুন।';

  @override
  String get signPdfUsingVault => 'ভল্টে সেভ করা সই ব্যবহার হচ্ছে';

  @override
  String get signPdfUsingPicked => 'আপনার বাছা সই ব্যবহার হচ্ছে';

  @override
  String get signPdfDraw => 'সই আঁকুন';

  @override
  String get signPdfPickImage => 'ছবি ব্যবহার করুন';

  @override
  String signPdfPageOf(int n, int total) {
    return 'পৃষ্ঠা $n / $total';
  }

  @override
  String get signPdfPlaceHere => 'এই পৃষ্ঠায় সই করুন';

  @override
  String get signPdfRemove => 'এই পৃষ্ঠা থেকে সরান';

  @override
  String get signPdfDragHint =>
      'সইটি টেনে ঠিক জায়গায় রাখুন। আকার বদলাতে স্লাইডার ব্যবহার করুন।';

  @override
  String get signPdfSize => 'আকার';

  @override
  String signPdfSignedPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পৃষ্ঠায় সই',
      one: '1টি পৃষ্ঠায় সই',
      zero: 'এখনও কোনো পৃষ্ঠায় সই নেই',
    );
    return '$_temp0';
  }

  @override
  String get signPdfSave => 'সই করা PDF সেভ করুন';

  @override
  String get signPdfNothingPlaced => 'আগে অন্তত একটি পৃষ্ঠায় সই বসান।';

  @override
  String get signedPdf => 'সই করা PDF';

  @override
  String get signPdfNote =>
      'সই করা পৃষ্ঠাগুলো ছবি হিসেবে সেভ হয়; বাকি পৃষ্ঠা যেমন ছিল তেমনই থাকে।';

  @override
  String get toolMaskAadhaar => 'মাস্কড আধার';

  @override
  String get toolMaskAadhaarSub => 'শেয়ার করার আগে প্রথম 8টি সংখ্যা লুকান';

  @override
  String get maskHint =>
      'আধারের ছবি বা ই-আধার PDF বাছুন। প্রথম 8টি সংখ্যা আপনার ফোনেই লুকানো হয়; কিছুই আপলোড হয় না।';

  @override
  String get maskPickPhoto => 'আধারের ছবি';

  @override
  String get maskPickPdf => 'ই-আধার PDF';

  @override
  String get maskFromVault => 'ভল্ট থেকে';

  @override
  String get maskFinding => 'আধার নম্বর খোঁজা হচ্ছে…';

  @override
  String get maskFoundNone =>
      'কোনো আধার নম্বর পাওয়া যায়নি। ছবির ওপর আঙুল টেনে নিজেই ঢাকুন।';

  @override
  String maskFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি জায়গা লুকানো হয়েছে।',
      one: '1টি জায়গা লুকানো হয়েছে।',
    );
    return '$_temp0 দেখে নিন নম্বরটি সব জায়গায় ঢাকা আছে।';
  }

  @override
  String get maskEditHint =>
      'কালো বাক্স যোগ করতে ছবির ওপর আঙুল টানুন। সরাতে বাক্সে ট্যাপ করুন।';

  @override
  String get maskQrNote =>
      'QR কোড লুকানো হয়নি। পুরনো আধার কার্ডে এতে পুরো নম্বর থাকে, তাই সন্দেহ হলে এটিও ঢাকুন।';

  @override
  String get maskMake => 'মাস্কড কপি বানান';

  @override
  String get sharedFileUnreadable =>
      'এই ফাইলটি খোলা গেল না। আগে ফোনে সেভ করুন, তারপর আবার চেষ্টা করুন।';

  @override
  String get fileDownloading =>
      'ফাইল আনা হচ্ছে… Google Drive-এর ফাইল আগে ডাউনলোড হয়।';

  @override
  String get docChooseFile => 'ফাইল বাছুন (PDF বা ছবি)';

  @override
  String get imageChooseFile => 'ফাইল বাছুন (Drive বা ফোন)';

  @override
  String jobAdvtNo(String no) {
    return 'বিজ্ঞপ্তি নং $no';
  }

  @override
  String get jobPay => 'বেতন';

  @override
  String get jobTypePermanent => 'স্থায়ী';

  @override
  String get jobTypeContract => 'চুক্তিভিত্তিক';

  @override
  String get jobTypeApprentice => 'শিক্ষানবিশি';

  @override
  String noticeUpdatedOn(String date) {
    return '$date তারিখে বদলানো হয়েছে';
  }

  @override
  String get noticeUpdatedBy =>
      'পরের বিজ্ঞপ্তিতে বদলানো হয়েছে। দেখানো তারিখে পরিবর্তন ধরা আছে।';

  @override
  String noticeUpdates(String title) {
    return 'আগের বিজ্ঞপ্তিতে পরিবর্তন: $title';
  }

  @override
  String get notAPdf => 'এই ফাইলটি PDF নয়।';

  @override
  String get onPhone => 'ফোনে';

  @override
  String get statComplete => 'সম্পূর্ণ';

  @override
  String get statInProgress => 'চলছে';

  @override
  String statFields(int filled, int total) {
    return '$filled/$totalটি ঘর';
  }

  @override
  String get statReady => 'তৈরি';

  @override
  String statLeft(int n) {
    return '$nটি বাকি';
  }

  @override
  String get statAdded => 'যোগ হয়েছে';

  @override
  String get officialSourcesOnly => 'শুধু সরকারি সূত্র';

  @override
  String homeMatchedTo(String goals) {
    return '$goals-এর জন্য';
  }

  @override
  String get examsHeaderSub => 'সরকারি পরীক্ষার তারিখ, আর ছবি ও সইয়ের মাপ।';

  @override
  String get toolsHeaderSub => 'ছবি, সই আর PDF, যেকোনো ফর্মের জন্য তৈরি।';

  @override
  String get searchTools => 'টুল খুঁজুন';

  @override
  String get toolsAll => 'সব টুল';

  @override
  String get noToolFound => 'আপনার খোঁজের সাথে মেলে এমন টুল নেই।';

  @override
  String get mostUsed => 'সবচেয়ে বেশি ব্যবহৃত';

  @override
  String vaultReadyOf(int ready, int total) {
    return '$totalটির মধ্যে $readyটি তৈরি';
  }

  @override
  String get profileTapToEdit => 'বদলাতে ট্যাপ করুন';

  @override
  String get profileComplete => 'প্রোফাইল সম্পূর্ণ';

  @override
  String fieldsOf(int filled, int total) {
    return '$totalটির মধ্যে $filled';
  }

  @override
  String get languageSheetSub => '6টি ভাষায়, ইন্টারনেট ছাড়াই';

  @override
  String get languageNote =>
      'মেনু আর নির্দেশনা সঙ্গে সঙ্গে বদলে যায়। আপনার সেভ করা প্রোফাইল ইংরেজিতেই থাকে, যেমন সরকারি ফর্মে লাগে।';

  @override
  String get onPhoneTitle => 'আপনার ফোনে এনক্রিপ্ট হয়ে থাকে';

  @override
  String get onPhoneBody =>
      'আপনার প্রোফাইল আর নথি এই ফোনেই এনক্রিপ্ট হয়ে থাকে। ব্যাকআপ চালু না করলে কিছুই আপলোড হয় না।';

  @override
  String get featBackupTitle => 'এনক্রিপ্ট করা ক্লাউড ব্যাকআপ';

  @override
  String get featBackupSub => 'চাইলে। নতুন ফোনে সব ফিরে পান।';

  @override
  String get featToolsTitle => 'ছবি, সই আর PDF টুল';

  @override
  String get featToolsSub =>
      'ঠিক KB সীমা পর্যন্ত মাপ বদলান ও ছোট করুন, ইন্টারনেট ছাড়াই।';

  @override
  String get featRemindersTitle => 'শেষ তারিখের রিমাইন্ডার';

  @override
  String get featRemindersSub => 'যেসব পরীক্ষায় আবেদন করেন, তাদের শেষ তারিখ।';

  @override
  String get showPassphrase => 'পাসফ্রেজ দেখান বা লুকান';

  @override
  String filesSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি সেভ করা ফাইল',
      one: '1টি সেভ করা ফাইল',
    );
    return '$_temp0 · $size';
  }

  @override
  String get searchFiles => 'সেভ করা ফাইল খুঁজুন';

  @override
  String get filterPhotos => 'ছবি';

  @override
  String get filterPdfs => 'PDF';

  @override
  String get fileDeleteNote => 'আপনার ভল্টের মূল নথি বদলাবে না।';

  @override
  String get preview => 'দেখুন';

  @override
  String get sheetPreview => 'শিটের প্রিভিউ';

  @override
  String get convertPickHint =>
      'ফোন থেকে যেকোনো ছবি বেছে নিন, ইন্টারনেট ছাড়াই বদলান।';

  @override
  String get viewPdf => 'PDF দেখুন';

  @override
  String get viewPhoto => 'ছবি দেখুন';

  @override
  String get fileUseActions => 'এই ফাইল এডিট বা ব্যবহার করুন';

  @override
  String get fillUndoKeptDropdowns =>
      'আগের মতো করা হয়েছে। ড্রপ-ডাউনের বাছাই একই আছে: দরকার হলে নিজে বদলান।';

  @override
  String get examsFilterState => 'রাজ্য';

  @override
  String get examsFilterCategory => 'বিভাগ';

  @override
  String get examsAllCategories => 'সব বিভাগ';

  @override
  String get examsFilterMyGoals => 'আমার লক্ষ্য';

  @override
  String get examsFilterAgeFits => 'আমার বয়সে মেলে';

  @override
  String get examsFilterSizes => 'ছবি ও সইয়ের মাপ';

  @override
  String get examsStateHint =>
      'সেই রাজ্যের পরীক্ষা এবং সর্বভারতীয় পরীক্ষা দেখা যাবে।';

  @override
  String examsShowing(int shown, int total) {
    return '$totalটির মধ্যে $shownটি পরীক্ষা';
  }

  @override
  String get examsClearFilters => 'ফিল্টার সরান';

  @override
  String get examsHowTo => 'কীভাবে খুঁজবেন';

  @override
  String get examsTipTitle => '৩টি ধাপে আপনার পরীক্ষা খুঁজুন';

  @override
  String get examsTipStep1 =>
      'সার্চ বক্সে পরীক্ষা বা সংস্থার নাম লিখুন, যেমন SSC CGL, BPSC বা teacher।';

  @override
  String get examsTipStep2 =>
      'আপনার রাজ্য ও বিভাগ বেছে নিন, অথবা শুধু আপনার প্রস্তুতির পরীক্ষা দেখতে আমার লক্ষ্য চাপুন।';

  @override
  String get examsTipStep3 =>
      'যে পরীক্ষার জন্য আপনার বয়স কম বা বেশি, সেগুলো লুকোতে আমার বয়সে মেলে চাপুন। এতে আপনার প্রোফাইলের জন্মতারিখ ব্যবহার হয়।';

  @override
  String get examsTipOpen =>
      'তারপর কোনো পরীক্ষা খুলে তার তারিখ, বয়সসীমা এবং ছবি ও সইয়ের মাপ দেখুন।';

  @override
  String get examsNoMatch =>
      'আপনার খোঁজ ও ফিল্টারে কোনো পরীক্ষা মেলেনি। ছোট শব্দ লিখুন বা ফিল্টার সরান।';

  @override
  String get examsNeedDob =>
      'আমার বয়সে মেলে ব্যবহার করতে প্রোফাইলে আপনার জন্মতারিখ দিন।';

  @override
  String get examsNeedGoals =>
      'আমার লক্ষ্য ব্যবহার করতে বেছে নিন আপনি কীসের প্রস্তুতি নিচ্ছেন।';

  @override
  String get examsAgeFits => 'বয়স মেলে';

  @override
  String get examsAgeOver => 'বয়স বেশি';

  @override
  String get examsAgeUnder => 'বয়স কম';

  @override
  String get appNextPlanned => 'ফর্ম এখনও জমা হয়নি';

  @override
  String get appNextPlannedBody =>
      'যেখানে থেমেছিলেন সেখান থেকে চালিয়ে যান। রেজিস্ট্রেশন নম্বর দিয়ে লগ ইন করুন: বেশিরভাগ ওয়েবসাইট অর্ধেক পূরণ করা ফর্ম রেখে দেয়।';

  @override
  String get appNextPlannedNoLink =>
      'ExamKit-এর কাছে এই ফর্মের লিংক নেই। বিজ্ঞপ্তি থেকে সরকারি ওয়েবসাইট খুলুন এবং লগ ইন করে চালিয়ে যান।';

  @override
  String appClosedOn(String date) {
    return 'আবেদন $date তারিখে বন্ধ হয়েছে';
  }

  @override
  String get appContinue => 'আবেদন চালিয়ে যান';

  @override
  String get appMarkSubmitted => 'আমি জমা দিয়েছি';

  @override
  String get appNextApplied => 'ফর্ম জমা হয়েছে';

  @override
  String get appNextAppliedBody =>
      'আবেদন নম্বর আর কনফার্মেশন পেজ এখানে রাখুন, যাতে পরীক্ষার দিন সহজে পান।';

  @override
  String get appAddConfirmation => 'কনফার্মেশন পেজ যোগ করুন';

  @override
  String get appOpenWebsite => 'ওয়েবসাইট খুলুন';

  @override
  String get appNextAdmitCard => 'অ্যাডমিট কার্ড প্রকাশিত';

  @override
  String get appNextAdmitCardBody =>
      'অ্যাডমিট কার্ড এখানে রাখুন এবং পরীক্ষাকেন্দ্র ও রিপোর্টিং সময় দেখে নিন।';

  @override
  String get appAddAdmitCard => 'অ্যাডমিট কার্ড যোগ করুন';

  @override
  String get appNextAppeared => 'পরীক্ষা দেওয়া হয়েছে';

  @override
  String get appNextAppearedBody =>
      'এরপর উত্তরপত্র আর ফলাফল আসবে। সেই তারিখগুলোতে আপনাকে মনে করিয়ে দেওয়া হবে।';

  @override
  String get appNextResult => 'ফলাফল প্রকাশিত';

  @override
  String get appNextResultBody => 'নিজের রেকর্ডের জন্য নিচে ফলাফল লিখে রাখুন।';

  @override
  String get appAddDate => 'তারিখ যোগ করুন';

  @override
  String get appNoDates =>
      'এখনও কোনো তারিখ নেই। বিজ্ঞপ্তি থেকে তারিখ যোগ করুন, প্রতিটির আগে মনে করিয়ে দেওয়া হবে।';

  @override
  String get profileActivity => 'আপনার কার্যকলাপ';

  @override
  String get profileAppsNone =>
      'যেসব পরীক্ষায় আবেদন করেন, সেগুলো ট্র্যাক করুন';

  @override
  String get profileFilesSub => 'আপনার তৈরি ছবি, স্বাক্ষর আর PDF';

  @override
  String get profileVaultSub => 'আপনার আসল নথি, এই ফোনেই রাখা';

  @override
  String get profileNoticesSub => 'আপনার অনুসরণ করা পরীক্ষার সরকারি বিজ্ঞপ্তি';

  @override
  String appDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'আবেদনের জন্য $days দিন বাকি',
      one: 'আবেদনের জন্য 1 দিন বাকি',
      zero: 'আবেদনের শেষ দিন: আজ',
    );
    return '$_temp0';
  }

  @override
  String profileAppsSub(int active, int done) {
    return '$active চলছে · $done শেষ';
  }

  @override
  String get fTehsil => 'তহসিল / তালুক / মণ্ডল';

  @override
  String get fPostOffice => 'ডাকঘর';

  @override
  String get fPoliceStation => 'থানা';

  @override
  String get fAreaType => 'গ্রামীণ না শহুরে এলাকা';

  @override
  String get fSchool => 'স্কুলের নাম';

  @override
  String get fCollege => 'কলেজ / প্রতিষ্ঠান';

  @override
  String get fSubject => 'বিষয় / বিশেষীকরণ';

  @override
  String get fPassingMonth => 'পাসের মাস';

  @override
  String get fPassingYearDegree => 'পাসের বছর (পড়া চললে প্রত্যাশিত)';

  @override
  String get optRural => 'গ্রামীণ';

  @override
  String get optUrban => 'শহুরে';

  @override
  String get docSignatureHindi => 'হিন্দিতে স্বাক্ষর';

  @override
  String get docSignatureHindiHint =>
      'শুধু কিছু রাজ্যের ফর্মে লাগে। সাদা কাগজে কালো কলমে হিন্দিতে সই করুন';
}
