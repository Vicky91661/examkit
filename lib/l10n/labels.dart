import '../core/imaging/document_scan.dart';
import '../core/imaging/face_check.dart';
import '../core/imaging/image_pipeline.dart';
import '../core/pdf/pdf_tools.dart';
import '../features/account/data/account_service.dart';
import '../features/account/data/cloud_backup.dart';
import '../features/exams/data/exam_repository.dart';
import '../features/feed/data/notice.dart';
import '../features/goals/data/goals.dart';
import '../features/profile/data/profile_schema.dart';
import '../features/settings/data/backup_service.dart';
import '../features/tracker/data/application.dart';
import '../features/vault/data/vault_doc.dart';
import 'gen/app_localizations.dart';

/// Maps the app's language-neutral codes to text in the current language.
extension Labels on AppLocalizations {
  String docLabel(DocType t) => switch (t) {
        DocType.photo => docPhoto,
        DocType.signature => docSignature,
        DocType.signatureHindi => docSignatureHindi,
        DocType.leftThumb => docLeftThumb,
        DocType.declaration => docDeclaration,
        DocType.aadhaar => docAadhaar,
        DocType.pan => docPan,
        DocType.voterId => docVoterId,
        DocType.drivingLicence => docDrivingLicence,
        DocType.class10 => docClass10,
        DocType.class12 => docClass12,
        DocType.graduation => docGraduation,
        DocType.postGraduation => docPostGraduation,
        DocType.caste => docCaste,
        DocType.nclCentral => docNclCentral,
        DocType.nclState => docNclState,
        DocType.ewsCentral => docEwsCentral,
        DocType.ewsState => docEwsState,
        DocType.income => docIncome,
        DocType.domicile => docDomicile,
        DocType.disability => docDisability,
        DocType.other => docOther,
      };

  String docHint(DocType t) => switch (t) {
        DocType.photo => docPhotoHint,
        DocType.signature => docSignatureHint,
        DocType.signatureHindi => docSignatureHindiHint,
        DocType.leftThumb => docLeftThumbHint,
        DocType.declaration => docDeclarationHint,
        DocType.aadhaar => docAadhaarHint,
        DocType.pan => docPanHint,
        DocType.voterId => docVoterIdHint,
        DocType.drivingLicence => docDrivingLicenceHint,
        DocType.class10 => docClass10Hint,
        DocType.class12 => docClass12Hint,
        DocType.graduation => docGraduationHint,
        DocType.postGraduation => docPostGraduationHint,
        DocType.caste => docCasteHint,
        DocType.nclCentral => docNclCentralHint,
        DocType.nclState => docNclStateHint,
        DocType.ewsCentral => docEwsCentralHint,
        DocType.ewsState => docEwsStateHint,
        DocType.income => docIncomeHint,
        DocType.domicile => docDomicileHint,
        DocType.disability => docDisabilityHint,
        DocType.other => docOtherHint,
      };

  String pageFilterLabel(PageFilter f) => switch (f) {
        PageFilter.original => filterOriginal,
        PageFilter.enhanced => filterEnhanced,
        PageFilter.grayscale => filterGrayscale,
        PageFilter.blackWhite => filterBlackWhite,
      };

  String docGroupLabel(DocGroup g) => switch (g) {
        DocGroup.examUploads => docGroupExamUploads,
        DocGroup.identity => docGroupIdentity,
        DocGroup.education => docGroupEducation,
        DocGroup.category => docGroupCategory,
        DocGroup.other => docGroupOther,
      };

  String keyDateLabel(KeyDate k) => switch (k) {
        KeyDate.lastDate => kdLastDate,
        KeyDate.feeLastDate => kdFeeLastDate,
        KeyDate.correctionFrom => kdCorrectionFrom,
        KeyDate.correctionTill => kdCorrectionTill,
        KeyDate.admitCard => kdAdmitCard,
        KeyDate.examDate => kdExamDate,
        KeyDate.answerKey => kdAnswerKey,
        KeyDate.result => kdResult,
      };

  String noticeKindLabel(NoticeKind k) => switch (k) {
        NoticeKind.calendar => nkCalendar,
        NoticeKind.notification => nkNotification,
        NoticeKind.dates => nkDates,
        NoticeKind.correction => nkCorrection,
        NoticeKind.admitCard => nkAdmitCard,
        NoticeKind.answerKey => nkAnswerKey,
        NoticeKind.result => nkResult,
        NoticeKind.other => nkOther,
      };

  String goalLabel(Goal g) => switch (g) {
        Goal.jee => goalJee,
        Goal.neet => goalNeet,
        Goal.neetPg => goalNeetPg,
        Goal.cuet => goalCuet,
        Goal.clat => goalClat,
        Goal.cat => goalCat,
        Goal.gate => goalGate,
        Goal.upsc => goalUpsc,
        Goal.statePsc => goalStatePsc,
        Goal.ssc => goalSsc,
        Goal.railways => goalRailways,
        Goal.banking => goalBanking,
        Goal.police => goalPolice,
        Goal.defence => goalDefence,
        Goal.teaching => goalTeaching,
        Goal.judiciary => goalJudiciary,
        Goal.agriculture => goalAgriculture,
        Goal.stateJobs => goalStateJobs,
      };

  String goalGroupLabel(GoalGroup g) => switch (g) {
        GoalGroup.entrance => goalGroupEntrance,
        GoalGroup.government => goalGroupGovernment,
      };

  String appStatusLabel(AppStatus s) => switch (s) {
        AppStatus.planned => stPlanned,
        AppStatus.applied => stApplied,
        AppStatus.admitCard => stAdmitCard,
        AppStatus.appeared => stAppeared,
        AppStatus.result => stResult,
      };

  String fileKindLabel(FileKind k) => switch (k) {
        FileKind.confirmation => fkConfirmation,
        FileKind.feeReceipt => fkFeeReceipt,
        FileKind.admitCard => fkAdmitCard,
        FileKind.other => fkOther,
      };

  String photoProblem(PhotoProblem p) => switch (p) {
        PhotoProblem.noFace => ppNoFace,
        PhotoProblem.manyFaces => ppManyFaces,
        PhotoProblem.tooSmall => ppTooSmall,
        PhotoProblem.turned => ppTurned,
        PhotoProblem.tilted => ppTilted,
        PhotoProblem.eyesClosed => ppEyesClosed,
        PhotoProblem.tooDark => ppTooDark,
        PhotoProblem.tooBright => ppTooBright,
        PhotoProblem.background => ppBackground,
      };

  String photoProblems(PhotoReport r) => r.problems.map((p) => '• ${photoProblem(p)}').join('\n');

  String checkLabel(CheckKind k) => switch (k) {
        CheckKind.format => checkFormat,
        CheckKind.dimensions => checkDimensions,
        CheckKind.fileSize => checkFileSize,
      };

  String checkDetail(SpecCheck c) {
    if (c.kind == CheckKind.format) return c.ok ? 'JPG' : notJpg;
    return c.ok ? c.value : checkNeeds(c.value, c.required);
  }

  String pageSizeLabel(PageSize s) => switch (s) {
        PageSize.a4 => 'A4',
        PageSize.letter => 'Letter',
        PageSize.fit => pageSizeFit,
      };

  String compressLevel(CompressLevel l) => switch (l) {
        CompressLevel.light => levelLight,
        CompressLevel.medium => levelMedium,
        CompressLevel.strong => levelStrong,
        CompressLevel.extreme => levelSmallest,
      };

  String specUpdate(SpecUpdate u) => switch (u.status) {
        SpecUpdateStatus.notConfigured => updNotConfigured,
        SpecUpdateStatus.unreachable => updUnreachable,
        SpecUpdateStatus.upToDate => updUpToDate(u.count),
        SpecUpdateStatus.updated => updUpdated(u.count),
        SpecUpdateStatus.failed => updFailed,
      };

  /// Text for errors the app expects; anything else falls back to its own text.
  String error(Object e) => switch (e) {
        SpecUnreachable(:final maxKb) => specUnreachable(maxKb),
        FormatException() => notAnImage,
        WrongPassphrase() => wrongPassphrase,
        NotABackup() => notABackup,
        LoginException(:final error, :final code) => switch (error) {
            LoginError.tooManyRequests => loginTooMany,
            LoginError.network => noInternet,
            LoginError.notSetUp => loginNotSetUp(code ?? '-'),
            LoginError.unknown => code == null ? somethingWrong : '$somethingWrong ($code)',
          },
        CloudException(:final error) => switch (error) {
            CloudError.wrongPassphrase => wrongPassphrase,
            CloudError.notFound => cloudNotFound,
            CloudError.network => noInternet,
            CloudError.needsRecentLogin => cloudNeedsLogin,
            CloudError.unknown => somethingWrong,
          },
        _ => e.toString(),
      };

  String sectionTitle(ProfileSection s) => switch (s.id) {
        'personal' => secPersonal,
        'family' => secFamily,
        'contact' => secContact,
        'address' => secAddress,
        'category' => secCategory,
        'identity' => secIdentity,
        'class10' => secClass10,
        'class12' => secClass12,
        'graduation' => secGraduation,
        'postGraduation' => secPostGraduation,
        'physical' => secPhysical,
        _ => s.title,
      };

  String fieldLabel(ProfileField f) => switch (f.key) {
        'fullName' => fFullName,
        'firstName' => fFirstName,
        'middleName' => fMiddleName,
        'lastName' => fLastName,
        'nameHindi' => fNameHindi,
        'dob' => fDob,
        'gender' => fGender,
        'maritalStatus' => fMaritalStatus,
        'nationality' => fNationality,
        'religion' => fReligion,
        'fatherName' => fFatherName,
        'motherName' => fMotherName,
        'guardianName' => fGuardianName,
        'mobile' => fMobile,
        'altMobile' => fAltMobile,
        'email' => fEmail,
        'addrLine1' => fAddrLine1,
        'addrLine2' => fAddrLine2,
        'city' => fCity,
        'tehsil' => fTehsil,
        'postOffice' => fPostOffice,
        'policeStation' => fPoliceStation,
        'areaType' => fAreaType,
        'district' => fDistrict,
        'state' => fState,
        'pin' => fPin,
        'category' => fCategory,
        'pwd' => fPwd,
        'pwdType' => fPwdType,
        'exServiceman' => fExServiceman,
        'domicileState' => fDomicileState,
        'aadhaarLast4' => fAadhaarLast4,
        'c10Board' || 'c12Board' => fBoard,
        'c10Roll' || 'c12Roll' => fRollNo,
        'c10Year' || 'c12Year' => fPassingYear,
        'ugYear' || 'pgYear' => fPassingYearDegree,
        'c10Percent' || 'c12Percent' || 'ugPercent' || 'pgPercent' => fPercent,
        'c12Stream' => fStream,
        'c10School' || 'c12School' => fSchool,
        'ugCollege' || 'pgCollege' => fCollege,
        'ugSubject' || 'pgSubject' => fSubject,
        'c10Month' || 'c12Month' || 'ugMonth' || 'pgMonth' => fPassingMonth,
        'ugDegree' || 'pgDegree' => fDegree,
        'ugUniversity' || 'pgUniversity' => fUniversity,
        'heightCm' => fHeight,
        'idMark1' => fIdMark1,
        'idMark2' => fIdMark2,
        _ => f.label,
      };

  String? fieldHint(ProfileField f) => switch (f.key) {
        'aadhaarLast4' => fAadhaarHint,
        _ => f.hint, // e.g. "Indian": an example value, kept in English
      };

  /// Choice values are stored in English (forms need them so); this only
  /// changes how they are shown. Abbreviations like OBC and SC stay as is.
  String option(String value) => switch (value) {
        'Male' => optMale,
        'Female' => optFemale,
        'Transgender' => optTransgender,
        'Unmarried' => optUnmarried,
        'Married' => optMarried,
        'Divorced' => optDivorced,
        'Widowed' => optWidowed,
        'Yes' => optYes,
        'No' => optNo,
        'General (UR)' => optGeneral,
        'Hindu' => optHindu,
        'Muslim' => optMuslim,
        'Christian' => optChristian,
        'Sikh' => optSikh,
        'Buddhist' => optBuddhist,
        'Jain' => optJain,
        'Parsi' => optParsi,
        'Other' => optOther,
        'Rural' => optRural,
        'Urban' => optUrban,
        _ => value,
      };
}
