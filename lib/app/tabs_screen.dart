import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/router.dart';
import 'package:salam/core/network/network_status.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The four main pages above the bottom bar.
class TabsScreen extends StatelessWidget {
  const TabsScreen({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => PopScope(
    // As in other Android apps, Back goes to the first tab, then closes.
    canPop: shell.currentIndex == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) shell.goBranch(0);
    },
    child: Scaffold(
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _OfflineStrip(),
          BottomBar(
            selectedTab: shell.currentIndex,
            // A second tap on a tab goes back to its first page.
            onTabSelected: (tab) =>
                shell.goBranch(tab, initialLocation: tab == shell.currentIndex),
            onReport: () => context.push(AppRoutes.newReport),
          ),
        ],
      ),
    ),
  );
}

/// Says that the phone has no network, on every main page.
class _OfflineStrip extends ConsumerWidget {
  const _OfflineStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(networkStatusProvider)) return const SizedBox.shrink();

    return Semantics(
      liveRegion: true,
      child: ColoredBox(
        color: AppColors.asphalt,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space16,
            vertical: AppSpacing.space8,
          ),
          child: Row(
            spacing: AppSpacing.space8,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: AppSpacing.space16,
                color: AppColors.white,
              ),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).offlineStrip,
                  style: Theme.of(context).textTheme.caption
                      .copyWith(color: AppColors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
