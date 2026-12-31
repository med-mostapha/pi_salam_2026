import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/router.dart';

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
      bottomNavigationBar: BottomBar(
        selectedTab: shell.currentIndex,
        // A second tap on a tab goes back to its first page.
        onTabSelected: (tab) =>
            shell.goBranch(tab, initialLocation: tab == shell.currentIndex),
        onReport: () => context.push(AppRoutes.newReport),
      ),
    ),
  );
}
