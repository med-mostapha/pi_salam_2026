import 'package:material_ui/material_ui.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/features/reporting/presentation/end_page.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The report is finished, but the server could not be reached.
class QueuedPage extends StatelessWidget {
  const QueuedPage({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return EndPage(
      icon: Icons.schedule_send_outlined,
      title: l10n.queuedTitle,
      onDone: onDone,
      children: [
        Text(l10n.queuedText, textAlign: TextAlign.center),
        Notice.info(l10n.sendAgainIsSafe),
      ],
    );
  }
}
