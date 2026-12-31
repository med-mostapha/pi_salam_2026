import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The four tabs, with the Report button in the middle.
class BottomBar extends StatelessWidget {
  const BottomBar({
    required this.selectedTab,
    required this.onTabSelected,
    required this.onReport,
    super.key,
  });

  /// Material uses the same limit. The page title has no limit.
  static const _maxTextScale = 1.3;

  final int selectedTab;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = [
      (Icons.home_outlined, Icons.home, l10n.tabHome),
      (Icons.map_outlined, Icons.map, l10n.tabMap),
      (Icons.list_alt_outlined, Icons.list_alt, l10n.tabReports),
      (Icons.person_outline, Icons.person, l10n.tabProfile),
    ];
    final items = [
      for (final (index, (icon, selectedIcon, label)) in tabs.indexed)
        _Item(
          label: label,
          isSelected: index == selectedTab,
          onTap: () => onTabSelected(index),
          child: _TabIcon(
            icon: index == selectedTab ? selectedIcon : icon,
            isSelected: index == selectedTab,
          ),
        ),
    ];

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: Material(
        shape: const Border(top: BorderSide(color: AppColors.divider)),
        child: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ...items.take(2),
              _Item(
                label: l10n.actionReport,
                onTap: onReport,
                child: const _ReportIcon(),
              ),
              ...items.skip(2),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.onTap,
    required this.child,
    this.isSelected,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  /// Null for the Report button, which is not a tab.
  final bool? isSelected;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Expanded(
      child: Semantics(
        container: true,
        button: true,
        selected: isSelected,
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.space4,
              children: [
                child,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: isSelected == false
                        ? text.caption
                        : text.captionStrong,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({required this.icon, required this.isSelected});

  final IconData icon;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: isSelected ? AppColors.lime : null,
      borderRadius: AppRadius.button,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space4,
      ),
      child: Icon(icon),
    ),
  );
}

class _ReportIcon extends StatelessWidget {
  const _ReportIcon();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: AppColors.asphalt, shape: BoxShape.circle),
    child: Padding(
      padding: EdgeInsets.all(AppSpacing.space12),
      child: Icon(Icons.photo_camera, color: AppColors.lime),
    ),
  );
}
