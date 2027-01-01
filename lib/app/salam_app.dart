import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/core/config/app_config.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/design/theme/app_theme.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';
import 'package:salam/l10n/localizations_delegates.dart';

/// The application with everything it needs around it.
class SalamRoot extends StatelessWidget {
  const SalamRoot({
    required this.config,
    this.savedLanguage,
    this.savedSession,
    this.overrides = const [],
    super.key,
  });

  final AppConfig config;
  final AppLanguage? savedLanguage;
  final Session? savedSession;

  /// Replaces parts of the app in tests.
  final List<Override> overrides;

  @override
  Widget build(BuildContext context) => ProviderScope(
    retry: neverRetry,
    overrides: [
      appConfigProvider.overrideWithValue(config),
      savedLanguageProvider.overrideWithValue(savedLanguage),
      savedTokensProvider.overrideWithValue(savedSession?.tokens),
      savedUserProvider.overrideWithValue(savedSession?.user),
      ...overrides,
    ],
    child: const SalamApp(),
  );
}

final _latinTheme = appTheme(isArabic: false);
final _arabicTheme = appTheme(isArabic: true);

class SalamApp extends ConsumerStatefulWidget {
  const SalamApp({super.key});

  @override
  ConsumerState<SalamApp> createState() => _SalamAppState();
}

class _SalamAppState extends ConsumerState<SalamApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: ref.read(unreadCountProvider.notifier).refresh,
    );
    // The app opens at once with the saved profile, then checks it.
    unawaited(ref.read(sessionProvider.notifier).reload());
    unawaited(_recoverPhoto());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Phones with little memory can close the app behind the camera. The photo
  /// then waits for the next start.
  Future<void> _recoverPhoto() async {
    final isFound = await ref.read(reportFlowProvider.notifier).recoverPhoto();
    if (isFound && mounted) {
      unawaited(ref.read(routerProvider).push(AppRoutes.newReport));
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    routerConfig: ref.watch(routerProvider),
    locale: ref.watch(languageProvider)?.locale,
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    localizationsDelegates: localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: _latinTheme,
    // The language is known only here, below the localizations.
    builder: (context, child) => Theme(
      data: Localizations.localeOf(context).languageCode == 'ar'
          ? _arabicTheme
          : _latinTheme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: appSystemBars,
        child: child!,
      ),
    ),
  );
}
