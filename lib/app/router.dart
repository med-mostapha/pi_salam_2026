import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/placeholder_page.dart';
import 'package:salam/app/tabs_screen.dart';
import 'package:salam/design/gallery/gallery_screen.dart';
import 'package:salam/features/auth/application/sign_in.dart';
import 'package:salam/features/auth/presentation/code_screen.dart';
import 'package:salam/features/auth/presentation/phone_screen.dart';
import 'package:salam/features/auth/presentation/welcome_screen.dart';
import 'package:salam/features/connection/presentation/server_check_screen.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The addresses of the pages.
abstract final class AppRoutes {
  static const home = '/home';
  static const map = '/map';
  static const reports = '/reports';
  static const profile = '/profile';
  static const newReport = '/new-report';

  /// Signed out.
  static const welcome = '/welcome';
  static const phone = '/welcome/phone';
  static const code = '/welcome/phone/code';

  /// Debug builds only.
  static const serverCheck = '/server-check';
  static const gallery = '/gallery';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TabsScreen(shell: shell),
        branches: [
          _tab(
            AppRoutes.home,
            (l10n) => PlaceholderPage.home(title: l10n.appTitle),
          ),
          _tab(
            AppRoutes.map,
            (l10n) =>
                PlaceholderPage(title: l10n.tabMap, icon: Icons.map_outlined),
          ),
          _tab(
            AppRoutes.reports,
            (l10n) => PlaceholderPage(
              title: l10n.reportsTitle,
              icon: Icons.list_alt_outlined,
            ),
          ),
          _tab(
            AppRoutes.profile,
            (l10n) => PlaceholderPage(
              title: l10n.tabProfile,
              icon: Icons.person_outline,
              showDeveloperPages: kDebugMode,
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
        path: AppRoutes.newReport,
        builder: (context, state) => PlaceholderPage(
          title: AppLocalizations.of(context).newReportTitle,
          icon: Icons.photo_camera_outlined,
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
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _tab(String path, Widget Function(AppLocalizations) page) =>
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: path,
          builder: (context, state) => page(AppLocalizations.of(context)),
        ),
      ],
    );
