import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/developer_links.dart';
import 'package:salam/app/tabs_screen.dart';
import 'package:salam/design/gallery/gallery_screen.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/application/sign_in.dart';
import 'package:salam/features/auth/data/user.dart';
import 'package:salam/features/auth/presentation/code_screen.dart';
import 'package:salam/features/auth/presentation/name_screen.dart';
import 'package:salam/features/auth/presentation/phone_screen.dart';
import 'package:salam/features/auth/presentation/unsupported_screen.dart';
import 'package:salam/features/auth/presentation/welcome_screen.dart';
import 'package:salam/features/connection/presentation/server_check_screen.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/drafts/presentation/drafts_list.dart';
import 'package:salam/features/my_reports/presentation/my_reports_screen.dart';
import 'package:salam/features/my_reports/presentation/report_detail_screen.dart';
import 'package:salam/features/nearby/presentation/home_screen.dart';
import 'package:salam/features/nearby/presentation/map_screen.dart';
import 'package:salam/features/notifications/presentation/notifications_button.dart';
import 'package:salam/features/notifications/presentation/notifications_screen.dart';
import 'package:salam/features/notifications/presentation/recent_news.dart';
import 'package:salam/features/profile/presentation/profile_screen.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/report_screen.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The addresses of the pages.
abstract final class AppRoutes {
  static const home = '/home';
  static const map = '/map';
  static const reports = '/reports';
  static const profile = '/profile';
  static const newReport = '/new-report';
  static const editName = '/edit-name';
  static const notifications = '/notifications';
  static String report(String id) => '/report/$id';

  /// Signed out.
  static const welcome = '/welcome';
  static const phone = '/welcome/phone';
  static const code = '/welcome/phone/code';

  /// Just after the first sign-in.
  static const name = '/name';

  /// For the accounts that are not citizens.
  static const unsupported = '/unsupported';

  /// Debug builds only.
  static const serverCheck = '/server-check';
  static const gallery = '/gallery';
}

final routerProvider = Provider<GoRouter>((ref) {
  // The router checks its pages again when this changes. It must not do so for
  // a new name or language: that can bring back a page that is closing.
  final access = ValueNotifier(_Access.of(ref.read(sessionProvider)));
  ref.listen(
    sessionProvider,
    (_, session) => access.value = _Access.of(session),
  );

  late final GoRouter router;
  void continueDraft(SavedDraft draft) {
    unawaited(ref.read(reportFlowProvider.notifier).restore(draft));
    router.push(AppRoutes.newReport);
  }

  router = GoRouter(
    refreshListenable: access,
    redirect: (context, state) => access.value.redirect(state.matchedLocation),
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TabsScreen(shell: shell),
        branches: [
          _tab(
            AppRoutes.home,
            (_) => HomeScreen(
              onReport: () => router.push(AppRoutes.newReport),
              onOpenMine: (id) => router.push(AppRoutes.report(id)),
              actions: [
                NotificationsButton(
                  onPressed: () => router.push(AppRoutes.notifications),
                ),
              ],
              sections: [
                UnsentReports(onContinue: continueDraft),
                RecentNews(
                  onOpenReport: (id) => router.push(AppRoutes.report(id)),
                  onOpenReports: () => router.go(AppRoutes.reports),
                ),
              ],
            ),
          ),
          _tab(
            AppRoutes.map,
            (_) => MapScreen(
              onOpenMine: (id) => router.push(AppRoutes.report(id)),
            ),
          ),
          _tab(
            AppRoutes.reports,
            (_) => MyReportsScreen(
              onOpen: (report) => router.push(AppRoutes.report(report.id)),
              onReport: () => router.push(AppRoutes.newReport),
              drafts: DraftsList(onContinue: continueDraft),
            ),
          ),
          _tab(
            AppRoutes.profile,
            (_) => ProfileScreen(
              onEditName: () => router.push(AppRoutes.editName),
              links: const [if (kDebugMode) DeveloperLinks()],
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) =>
            WelcomeScreen(onContinue: () => context.go(AppRoutes.phone)),
        routes: [
          GoRoute(
            path: 'phone',
            builder: (context, state) =>
                PhoneScreen(onCodeSent: () => context.go(AppRoutes.code)),
            routes: [
              GoRoute(
                path: 'code',
                // A code goes with the number that received it.
                redirect: (context, state) =>
                    ref.read(signInProvider).phone == null
                    ? AppRoutes.phone
                    : null,
                builder: (context, state) => const CodeScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.name,
        builder: (context, state) =>
            NameScreen(onSkip: ref.read(sessionProvider.notifier).skipName),
      ),
      GoRoute(
        path: AppRoutes.unsupported,
        builder: (context, state) => const UnsupportedScreen(),
      ),
      GoRoute(
        path: AppRoutes.editName,
        builder: (context, state) => NameScreen(onSaved: () => context.pop()),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => NotificationsScreen(
          onOpenReport: (id) => context.push(AppRoutes.report(id)),
          onOpenReports: () => context.go(AppRoutes.reports),
        ),
      ),
      GoRoute(
        path: AppRoutes.report(':id'),
        builder: (context, state) =>
            ReportDetailScreen(state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.newReport,
        builder: (context, state) => ReportScreen(
          onClose: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
          onOpenReport: (id) => context.pushReplacement(AppRoutes.report(id)),
        ),
      ),
      if (kDebugMode) ...[
        GoRoute(
          path: AppRoutes.serverCheck,
          builder: (context, state) => const ServerCheckScreen(),
        ),
        GoRoute(
          path: AppRoutes.gallery,
          builder: (context, state) => const GalleryScreen(),
        ),
      ],
    ],
  );
  ref
    ..onDispose(router.dispose)
    ..onDispose(access.dispose);
  return router;
});

/// Which pages the session opens.
enum _Access {
  signIn,
  signInAgain,
  name,
  unsupported,
  citizen;

  factory _Access.of(SessionState session) => switch (session) {
    SignedOut(hasExpired: true) => signInAgain,
    SignedOut() => signIn,
    SignedIn(:final user) when user.role != UserRole.citizen => unsupported,
    SignedIn(asksName: true) => name,
    SignedIn() => citizen,
  };

  /// Where to go instead of [location], or null when it is open.
  String? redirect(String location) {
    // They help most when the sign-in itself does not work.
    const forDevelopers = {AppRoutes.serverCheck, AppRoutes.gallery};
    if (forDevelopers.contains(location)) return null;

    final isSignIn = location.startsWith(AppRoutes.welcome);
    return switch (this) {
      signIn => isSignIn ? null : AppRoutes.welcome,
      signInAgain => isSignIn ? null : AppRoutes.phone,
      name => AppRoutes.name,
      unsupported => AppRoutes.unsupported,
      citizen =>
        isSignIn ||
                location == AppRoutes.name ||
                location == AppRoutes.unsupported
            ? AppRoutes.home
            : null,
    };
  }
}

StatefulShellBranch _tab(String path, Widget Function(AppLocalizations) page) =>
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: path,
          builder: (context, state) => page(AppLocalizations.of(context)),
        ),
      ],
    );
