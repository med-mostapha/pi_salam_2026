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
}
