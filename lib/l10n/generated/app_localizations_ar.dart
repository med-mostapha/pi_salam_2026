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
  String get serverCheckLoading => 'جارٍ التحقق من الخادم…';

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
}
