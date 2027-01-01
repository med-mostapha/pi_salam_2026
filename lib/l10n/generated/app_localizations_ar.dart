// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Salam';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get serverCheckTitle => 'الاتصال بالخادم';

  @override
  String get serverCheckConnected => 'تم الاتصال';

  @override
  String get errorNetwork =>
      'تعذّر الوصول إلى الخادم. يُرجى التحقق من الاتصال بالإنترنت ثم إعادة المحاولة.';

  @override
  String get errorTimeout =>
      'يستغرق الخادم وقتًا طويلًا للرد. يُرجى إعادة المحاولة بعد قليل.';

  @override
  String get errorServer =>
      'توجد مشكلة في الخادم. يُرجى إعادة المحاولة لاحقًا.';

  @override
  String get errorUnexpected => 'حدث خطأ ما. يُرجى إعادة المحاولة.';

  @override
  String get stateLoading => 'جارٍ التحميل…';

  @override
  String get statusSubmitted => 'تم الاستلام';

  @override
  String get statusVerified => 'تم التحقق';

  @override
  String get statusAssigned => 'تم تكليف فريق';

  @override
  String get statusInProgress => 'العمل جارٍ';

  @override
  String get statusResolved => 'انتهى العمل، قيد المراجعة';

  @override
  String get statusClosed => 'تمت المعالجة';

  @override
  String get statusRejected => 'لم يُقبل';

  @override
  String get statusUnknown => 'حالة غير معروفة';

  @override
  String stateOffline(String date) {
    return 'أنت غير متصل بالإنترنت. حُفظ هذا المحتوى في $date.';
  }

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabMap => 'الخريطة';

  @override
  String get tabReports => 'بلاغاتي';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get actionReport => 'إبلاغ';

  @override
  String get reportsTitle => 'بلاغاتي';

  @override
  String get newReportTitle => 'بلاغ جديد';

  @override
  String get comingSoon => 'قريبًا.';

  @override
  String get tagline => 'طرق أكثر أمانًا. معًا.';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get actionSendReport => 'إرسال البلاغ';

  @override
  String get actionSaveDraft => 'حفظ المسودة';

  @override
  String get actionContinue => 'متابعة';

  @override
  String get actionDeleteDraft => 'حذف المسودة';

  @override
  String get fieldCategory => 'الفئة';

  @override
  String get fieldCategoryHint => 'اختر فئة';

  @override
  String get fieldDescription => 'الوصف';

  @override
  String get fieldDescriptionHint => 'صف المشكلة';

  @override
  String get errorRequired => 'هذا الحقل مطلوب.';

  @override
  String get galleryTitle => 'المكوّنات';

  @override
  String get galleryTextSize => 'حجم النص';

  @override
  String get galleryLogo => 'الشعار';

  @override
  String get galleryText => 'النصوص';

  @override
  String get galleryButtons => 'الأزرار';

  @override
  String get galleryFields => 'الحقول';

  @override
  String get galleryStatuses => 'الحالات';

  @override
  String get galleryStates => 'حالات الصفحات';

  @override
  String get welcomeText =>
      'أبلغ عن خطر على الطريق بصورة، ثم تابع ما يتم بشأنه.';

  @override
  String get phoneTitle => 'رقم هاتفك';

  @override
  String get phoneText => 'سنرسل إليك رمزًا برسالة نصية.';

  @override
  String get fieldPhone => 'رقم الهاتف';

  @override
  String get actionSendCode => 'إرسال الرمز';

  @override
  String get errorPhone => 'أدخل الأرقام الثمانية لرقم موريتاني.';

  @override
  String get errorTooManyRequests =>
      'محاولات كثيرة. يُرجى إعادة المحاولة لاحقًا.';

  @override
  String waitBeforeCode(String time) {
    return 'انتظر $time قبل طلب رمز.';
  }

  @override
  String get codeTitle => 'أدخل الرمز';

  @override
  String codeText(String phone) {
    return 'أُرسل برسالة نصية إلى $phone.';
  }

  @override
  String get fieldCode => 'رمز من 6 أرقام';

  @override
  String get actionSignIn => 'تسجيل الدخول';

  @override
  String get errorCode => 'هذا الرمز خاطئ أو انتهت صلاحيته.';

  @override
  String get errorCodeLength => 'أدخل أرقام الرمز الستة.';

  @override
  String waitBeforeTry(String time) {
    return 'انتظر $time قبل إعادة المحاولة.';
  }

  @override
  String get actionNewCode => 'إرسال رمز جديد';

  @override
  String newCodeIn(String time) {
    return 'رمز جديد بعد $time';
  }

  @override
  String get newCodeSent =>
      'أرسلنا إليك رمزًا جديدًا. الرمز القديم لم يعد صالحًا.';

  @override
  String get errorCodeBlocked => 'رموز خاطئة كثيرة. اطلب رمزًا جديدًا.';

  @override
  String get sessionExpired => 'انتهت جلستك. يُرجى تسجيل الدخول من جديد.';

  @override
  String get nameTitle => 'اسمك';

  @override
  String get nameText => 'اختياري. يمكن لمن يراجعون بلاغاتك رؤيته.';

  @override
  String get fieldName => 'الاسم الكامل';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionSkip => 'ليس الآن';

  @override
  String get unsupportedTitle => 'حساب غير مدعوم';

  @override
  String unsupportedText(String phone) {
    return 'هذا التطبيق مخصّص للمواطنين فقط. الرقم $phone مرتبط بحساب موظف.';
  }

  @override
  String get actionOtherNumber => 'استخدام رقم آخر';

  @override
  String get profileNoName => 'إضافة اسمك';

  @override
  String get actionSignOut => 'تسجيل الخروج';

  @override
  String get signOutTitle => 'هل تريد تسجيل الخروج؟';

  @override
  String get signOutText =>
      'لتسجيل الدخول من جديد، ستحتاج إلى رمز جديد برسالة نصية.';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String stepOf(int number, int count) {
    return 'الخطوة $number من $count';
  }

  @override
  String get actionLeave => 'إغلاق';

  @override
  String get captureTitle => 'صورة المشكلة';

  @override
  String captureText(int max) {
    return 'التقط صورة واضحة من مكان آمن. يمكنك إضافة ما يصل إلى $max صور.';
  }

  @override
  String photoCount(int count, int max) {
    return 'الصور: $count من $max';
  }

  @override
  String photoNumber(int number, int count) {
    return 'الصورة $number من $count';
  }

  @override
  String get actionTakePhoto => 'التقاط صورة';

  @override
  String get actionAddPhoto => 'إضافة صورة';

  @override
  String get actionRetakePhoto => 'إعادة التقاطها';

  @override
  String get actionRemovePhoto => 'حذف';

  @override
  String get errorCamera => 'تعذّر فتح الكاميرا.';

  @override
  String get errorPhoto => 'تعذّر استخدام هذه الصورة. التقطها من جديد.';

  @override
  String get errorReportChanged =>
      'تغيّر هذا البلاغ للتو. إليك القائمة المحدّثة.';

  @override
  String get categoryTitle => 'ما المشكلة؟';

  @override
  String get groupRoad => 'أضرار الطريق';

  @override
  String get groupOther => 'مشاكل أخرى';

  @override
  String get mapAuthors => '© مساهمو OpenStreetMap';

  @override
  String get locationTitle => 'أين المشكلة؟';

  @override
  String get locationSearching => 'جارٍ تحديد موقعك…';

  @override
  String locationFound(int meters) {
    return 'موقعك محدد بدقة $meters م. إذا لم تكن المشكلة تحت الدبوس، فحرّك الخريطة.';
  }

  @override
  String locationInaccurate(int meters) {
    return 'موقعك محدد بدقة $meters م فقط. حرّك الخريطة لوضع الدبوس على المشكلة.';
  }

  @override
  String get locationChosen => 'يشير الدبوس إلى المكان الذي اخترته.';

  @override
  String get locationOff =>
      'خدمة الموقع في هاتفك متوقفة. شغّلها، أو حرّك الخريطة إلى مكان المشكلة.';

  @override
  String get locationRefused =>
      'لا يُسمح للتطبيق بمعرفة موقعك. اسمح له، أو حرّك الخريطة إلى مكان المشكلة.';

  @override
  String get locationNotFound =>
      'تعذّر تحديد موقعك. أعد المحاولة في الخارج، أو حرّك الخريطة إلى مكان المشكلة.';

  @override
  String get actionMyPosition => 'موقعي';

  @override
  String get actionOpenSettings => 'فتح الإعدادات';

  @override
  String get actionAllow => 'السماح';

  @override
  String get actionConfirmPlace => 'تأكيد هذا المكان';

  @override
  String get existingSearching => 'جارٍ البحث عن المشكلة نفسها في الجوار…';

  @override
  String get existingTitle => 'هل أُبلغ عنها من قبل؟';

  @override
  String get existingText =>
      'أُبلغ عن مشكلة من النوع نفسه في الجوار. إذا كانت هي نفسها، فأكّدها: فذلك أنفع من بلاغ ثانٍ.';

  @override
  String reportDistance(int meters, String date) {
    return 'على بعد $meters م، أُبلغ عنها في $date';
  }

  @override
  String get reportNotVerified => 'سيظهر النص والصورة بعد التحقق من البلاغ.';

  @override
  String reportConfirmations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أكّده $count شخص',
      many: 'أكّده $count شخصًا',
      few: 'أكّده $count أشخاص',
      two: 'أكّده شخصان',
      one: 'أكّده شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String get reportIsMine => 'أنت من أرسل هذا البلاغ.';

  @override
  String get reportIsConfirmed => 'لقد أكّدته من قبل.';

  @override
  String get reportPhoto => 'صورة البلاغ';

  @override
  String get actionSameProblem => 'إنها هي';

  @override
  String get actionDifferent => 'مشكلتي مختلفة';

  @override
  String get actionDone => 'تم';

  @override
  String get actionUndo => 'التراجع';

  @override
  String get thanksTitle => 'شكرًا على تأكيدك';

  @override
  String get thanksText =>
      'يساعد تأكيدك على إظهار أهمية المشكلة. لم تُرسل صورتك، ولن تصلك أخبار عن هذا البلاغ.';

  @override
  String get thanksAgainText =>
      'سبق أن أكّدت هذا البلاغ، لذلك لم يُرسل أي شيء جديد.';

  @override
  String get thanksMineTitle => 'لقد أبلغت عنها من قبل';

  @override
  String get thanksMineText =>
      'بلاغك الأول ما زال مفتوحًا، لذلك لم يُرسل أي شيء جديد.';

  @override
  String get errorUndo =>
      'تغيّر هذا البلاغ، ولم يعد بالإمكان التراجع عن تأكيدك.';

  @override
  String get submitTitle => 'المراجعة والإرسال';

  @override
  String get submitMap => 'خريطة المكان الذي اخترته';

  @override
  String get fieldLandmark => 'معلم قريب (اختياري)';

  @override
  String get fieldLandmarkHint => 'قرب السوق مثلًا';

  @override
  String get fieldDanger => 'يوجد أشخاص في خطر';

  @override
  String get fieldDangerHint => 'يُعالج البلاغ بأولوية أعلى.';

  @override
  String get submitVisibility =>
      'بعد التحقق من البلاغ، يمكن للأشخاص القريبين رؤية الصورة والوصف.';

  @override
  String get sending => 'جارٍ الإرسال…';

  @override
  String sendingPart(int percent) {
    return 'جارٍ الإرسال… $percent%';
  }

  @override
  String get sendingCheck => 'جارٍ التحقق من الصور…';

  @override
  String get actionStop => 'إيقاف الإرسال';

  @override
  String get errorPhotoRefused =>
      'رفض الخادم إحدى الصور. التقطها من جديد ثم أرسل.';

  @override
  String get errorCategoryRefused => 'لم تعد هذه الفئة متاحة. اختر فئة أخرى.';

  @override
  String get errorPlaceRefused =>
      'رفض الخادم هذا المكان. غيّر موضع الدبوس ثم أكّد.';

  @override
  String get errorTextRefused =>
      'رفض الخادم الوصف أو المعلم القريب. عدّل النص ثم أرسل.';

  @override
  String get sendAgainIsSafe => 'بلاغك محفوظ، ولن يُرسل مرتين أبدًا.';

  @override
  String get receiptTitle => 'تم إرسال البلاغ';

  @override
  String get receiptReference => 'الرقم المرجعي';

  @override
  String get receiptText => 'شكرًا لك. سيتحقق منه أحد المشغّلين.';

  @override
  String get receiptGrouped =>
      'شكرًا لك. سبق الإبلاغ عن المشكلة نفسها هنا، لذلك يُعالج البلاغان معًا الآن. ويحتفظ بلاغك برقمه المرجعي.';

  @override
  String get receiptAlready =>
      'كان البلاغ قد وصل من المحاولة الأولى. ولم تُضف التعديلات التي أُجريت بعدها.';

  @override
  String get leaveTitle => 'هل تريد إكماله لاحقًا؟';

  @override
  String get leaveText =>
      'لم يُرسَل هذا البلاغ. احفظه كمسودة لإكماله لاحقًا، أو احذفه مع صوره.';

  @override
  String get mapLabel => 'خريطة. حرّكها لتغيير المكان تحت الدبوس.';

  @override
  String get mapMissing => 'تعذّر عرض الخريطة. تحقق من اتصالك بالإنترنت.';

  @override
  String get mapMissingSmall => 'تعذّر عرض الخريطة، لكن المكان محفوظ.';

  @override
  String locationWithoutMap(Object meters) {
    return 'سيُرسل موقعك على أنه مكان المشكلة، بدقة $meters م. قف بجانبها، وأضف معلمًا قريبًا في الخطوة الأخيرة.';
  }

  @override
  String get locationKept => 'المكان الذي اخترته من قبل محفوظ.';

  @override
  String get locationMissing =>
      'لا يمكن اختيار المكان يدويًا دون الخريطة. استخدم موقعك، أو أعد عرض الخريطة.';

  @override
  String get locationOffNoMap =>
      'خدمة الموقع في هاتفك متوقفة. شغّلها لتحديد مكان المشكلة.';

  @override
  String get locationRefusedNoMap =>
      'لا يُسمح للتطبيق بمعرفة موقعك. اسمح له لتحديد مكان المشكلة.';

  @override
  String get locationNotFoundNoMap =>
      'تعذّر تحديد موقعك. اخرج إلى مكان مفتوح ثم أعد المحاولة.';

  @override
  String get reportGrouped => 'ضُمّ إلى بلاغ آخر';

  @override
  String get reportsActive => 'الجارية';

  @override
  String get reportsFinished => 'المنتهية';

  @override
  String get reportsNoneActive => 'ليست لديك بلاغات جارية.';

  @override
  String get reportsNoneFinished => 'لا توجد بلاغات منتهية بعد.';

  @override
  String get actionNewReport => 'الإبلاغ عن مشكلة';

  @override
  String get reportsMayBeOld => 'ربما تغيّرت هذه البلاغات منذ ذلك الحين.';

  @override
  String get reportTitle => 'البلاغ';

  @override
  String get reportNotFound => 'تعذّر العثور على هذا البلاغ.';

  @override
  String get reportMayBeOld => 'ربما تغيّر هذا البلاغ منذ ذلك الحين.';

  @override
  String get reportLandmark => 'معلم قريب';

  @override
  String get reportSentOn => 'تاريخ الإرسال';

  @override
  String get reportPhotosBefore => 'صور المشكلة';

  @override
  String get reportPhotosAfter => 'صور الأشغال';

  @override
  String get photoMissing => 'تعذّر عرض هذه الصورة.';

  @override
  String get reportTimeline => 'ما الذي حدث';

  @override
  String get eventCreated => 'أرسلتَ البلاغ.';

  @override
  String get eventVerified => 'تحقق منه أحد المشغّلين.';

  @override
  String get eventRejected => 'لم يُقبل البلاغ.';

  @override
  String get eventAssigned => 'تم تكليف فريق.';

  @override
  String get eventStarted => 'بدأ العمل.';

  @override
  String get eventResolved => 'أنهى الفريق العمل، وتجري مراجعته.';

  @override
  String get eventClosed => 'حُلّت المشكلة.';

  @override
  String get eventGrouped => 'ضُمّ إلى بلاغ آخر عن المشكلة نفسها.';

  @override
  String get eventUnknown => 'حُدّث البلاغ.';

  @override
  String eventReason(Object reason) {
    return 'السبب: $reason';
  }

  @override
  String get reportSentBack => 'لم يكتمل العمل، والفريق يعمل عليه من جديد.';

  @override
  String get reportGroupedText =>
      'أبلغ شخص آخر عن المشكلة نفسها، لذلك يُعالَج البلاغان معًا. الحالة وصور الأشغال هي نفسها للبلاغين.';

  @override
  String get actionFollowReport => 'متابعة هذا البلاغ';

  @override
  String get homeNearby => 'بلاغات قريبة منك';

  @override
  String get homeLocationOff =>
      'خدمة الموقع في هاتفك متوقفة. فعّلها لرؤية البلاغات القريبة منك.';

  @override
  String get homeLocationRefused =>
      'اسمح للتطبيق بمعرفة موقعك لرؤية البلاغات القريبة منك.';

  @override
  String get homeLocationNotFound =>
      'تعذّر تحديد موقعك. حاول مجددًا في الخارج.';

  @override
  String get nearbyNone => 'لا توجد بلاغات مفتوحة ضمن 5 كم.';

  @override
  String nearbyFull(Object count) {
    return 'تظهر أقرب $count بلاغًا فقط.';
  }

  @override
  String get homeLatest => 'آخر بلاغ لك';

  @override
  String get mapReportsLabel => 'خريطة البلاغات المفتوحة';

  @override
  String get mapSearching => 'جارٍ البحث عن البلاغات…';

  @override
  String mapCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بلاغ مفتوح هنا',
      many: '$count بلاغًا مفتوحًا هنا',
      few: '$count بلاغات مفتوحة هنا',
      two: 'بلاغان مفتوحان هنا',
      one: 'بلاغ مفتوح واحد هنا',
      zero: 'لا توجد بلاغات مفتوحة هنا.',
    );
    return '$_temp0';
  }

  @override
  String get actionSearchArea => 'البحث هنا';

  @override
  String mapFull(Object count) {
    return 'تظهر فقط أقرب $count إلى وسط الخريطة. قرّب الخريطة لرؤية البقية.';
  }

  @override
  String get mapTooWide => 'تظهر فقط البلاغات ضمن 5 كم من وسط الخريطة.';

  @override
  String get filterStatus => 'الحالة';

  @override
  String get filterAll => 'الكل';

  @override
  String get actionConfirm => 'أراه أنا أيضًا';

  @override
  String get confirmText =>
      'هل ترى المشكلة نفسها؟ تأكيدك يبيّن مدى أهميتها. لن تصلك أخبار عن هذا البلاغ.';

  @override
  String get errorConfirm => 'تغيّر هذا البلاغ، ولم يعد من الممكن تأكيده.';

  @override
  String get mapLocationOff =>
      'خدمة الموقع في هاتفك متوقفة، لذلك تعرض الخريطة نواكشوط. فعّلها، أو حرّك الخريطة.';

  @override
  String get mapLocationRefused =>
      'لا يمكن للتطبيق معرفة موقعك، لذلك تعرض الخريطة نواكشوط. اسمح له بذلك، أو حرّك الخريطة.';

  @override
  String get mapLocationNotFound =>
      'تعذّر تحديد موقعك. حاول مجددًا في الخارج، أو حرّك الخريطة.';

  @override
  String get actionShowList => 'عرض كقائمة';

  @override
  String get actionShowMap => 'عرض الخريطة';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الإشعارات: $count إشعارًا غير مقروء',
      few: 'الإشعارات: $count إشعارات غير مقروءة',
      two: 'الإشعارات: إشعاران غير مقروءين',
      one: 'الإشعارات: إشعار واحد غير مقروء',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAll => 'الكل';

  @override
  String get notificationsNew => 'غير المقروءة';

  @override
  String get notificationsNone => 'لا توجد أخبار بعد. ستجد هنا تقدّم بلاغاتك.';

  @override
  String get notificationsNoneNew => 'لقد قرأت كل شيء.';

  @override
  String get actionReadAll => 'تحديد الكل كمقروء';

  @override
  String get notificationUnread => 'غير مقروء';

  @override
  String get listMayBeOld => 'ربما تغيّرت هذه القائمة منذ ذلك الحين.';

  @override
  String get homeNews => 'آخر الأخبار';

  @override
  String get draftsTitle => 'المسودات';

  @override
  String get draftsNone =>
      'لا شيء في الانتظار هنا. البلاغ الذي تحفظه لوقت لاحق يبقى على هذا الهاتف.';

  @override
  String get draftsUnsent => 'لم تُرسَل بعد';

  @override
  String get draftUntitled => 'بلاغ جديد';

  @override
  String get draftUnfinished => 'غير مكتمل';

  @override
  String get draftQueued => 'في انتظار الإرسال';

  @override
  String get draftAttention => 'يحتاج إلى تعديل';

  @override
  String get draftText =>
      'هذا البلاغ موجود على هذا الهاتف فقط. حذفه يحذف صوره أيضًا.';

  @override
  String get existingOffline =>
      'بدون إنترنت، احفظ هذا البلاغ وأكمله لاحقًا. كل ما أدخلته محفوظ.';

  @override
  String get queuedTitle => 'حُفظ ولم يُرسَل بعد';

  @override
  String get queuedText =>
      'تعذّر الوصول إلى الخادم. سيرسل سلام هذا البلاغ تلقائيًا عندما يصبح ذلك ممكنًا ما دام التطبيق مفتوحًا. تجده في بلاغاتي ضمن المسودات.';

  @override
  String queueSent(String reference) {
    return 'أُرسِل البلاغ $reference.';
  }

  @override
  String get draftSending => 'جارٍ الإرسال';

  @override
  String get actionSendNow => 'أرسل الآن';

  @override
  String get offlineStrip => 'لا يوجد إنترنت. تبقى بلاغاتك على هذا الهاتف.';

  @override
  String signOutDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيُحذف من هذا الهاتف $count بلاغ لم يُرسَل.',
      many: 'سيُحذف من هذا الهاتف $count بلاغًا لم يُرسَل.',
      few: 'ستُحذف من هذا الهاتف $count بلاغات لم تُرسَل.',
      two: 'سيُحذف من هذا الهاتف بلاغان لم يُرسَلا.',
      one: 'سيُحذف من هذا الهاتف بلاغ واحد لم يُرسَل.',
    );
    return '$_temp0';
  }
}
