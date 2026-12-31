import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_typography.dart';

/// The name of a part of a page.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.label),
  );
}
