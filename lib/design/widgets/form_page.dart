import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';

/// A page with one question. The buttons follow the field, so that the keyboard
/// does not hide them.
class FormPage extends StatelessWidget {
  const FormPage({
    required this.title,
    required this.children,
    this.text,
    super.key,
  });

  final String title;
  final String? text;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space24,
            AppSpacing.space8,
            AppSpacing.space24,
            AppSpacing.space24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(title, style: styles.title)),
              if (text != null) ...[
                const SizedBox(height: AppSpacing.space12),
                Text(text!, style: styles.body),
              ],
              const SizedBox(height: AppSpacing.space32),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.space24,
                children: children,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A message inside a page that stays usable, read aloud when it appears.
class Notice extends StatelessWidget {
  /// Something failed.
  const Notice.error(this.message, {this.spokenMessage, super.key})
    : _icon = Icons.error_outline,
      _iconColor = AppColors.critical,
      _background = AppColors.destructiveFill;

  /// Something to know.
  const Notice.info(this.message, {this.spokenMessage, super.key})
    : _icon = Icons.info_outline,
      _iconColor = AppColors.asphalt,
      _background = AppColors.cream;

  final String message;

  /// Read aloud instead of [message]. A message with a countdown needs one, or
  /// it is read again each second.
  final String? spokenMessage;
  final IconData _icon;
  final Color _iconColor;
  final Color _background;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: spokenMessage,
    excludeSemantics: spokenMessage != null,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _background,
        borderRadius: AppRadius.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space16),
        child: Row(
          spacing: AppSpacing.space12,
          children: [
            Icon(_icon, color: _iconColor),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    ),
  );
}
