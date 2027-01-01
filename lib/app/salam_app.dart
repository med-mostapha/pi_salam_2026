import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/core/config/app_config.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/network_status.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/design/theme/app_theme.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/drafts/application/sending_queue.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/category_repository.dart';
import 'package:salam/features/reporting/data/report_repository.dart';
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
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // Android says nothing of the changes meanwhile.
        ref.invalidate(networkChangesProvider);
        unawaited(ref.read(unreadCountProvider.notifier).refresh());
        unawaited(ref.read(sendingQueueProvider.notifier).run());
      },
    );
    // Listening also keeps the queue at work on every page.
    ref.listenManual(sendingQueueProvider.select((queue) => queue.sent), (
      _,
      report,
    ) {
      if (report != null) _announce(report);
    });
    // The app opens at once with the saved profile, then checks it.
    unawaited(ref.read(sessionProvider.notifier).reload());
    unawaited(_recoverPhoto());
    // Kept on the phone, so that a first report can start without internet.
    ref.listenManual(citizenIdProvider, (_, user) {
      if (user != null) unawaited(_readCategories());
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _readCategories() async {
    try {
      await ref.read(categoryRepositoryProvider).readCategories();
    } on ApiFailure {
      // The page with the categories tries again, and explains.
    }
  }

  /// Says that a report of the queue has arrived.
  void _announce(SentReport report) {
    final messenger = _messenger.currentState;
    if (messenger == null) return;
    final l10n = AppLocalizations.of(messenger.context);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.queueSent(report.reference))),
    );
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
    scaffoldMessengerKey: _messenger,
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
