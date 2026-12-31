import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/end_page.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// After "It is this one". The server keeps neither the photo nor the text, and
/// gives this user no news of the report, so the page says it.
class ThanksPage extends ConsumerWidget {
  const ThanksPage(this.end, {required this.onDone, super.key});

  final ReportConfirmed end;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final flow = ref.watch(reportFlowProvider);
    final isBusy = flow.busyReport != null;
    final failure = flow.failure;

    return EndPage(
      title: end.report.isMine ? l10n.thanksMineTitle : l10n.thanksTitle,
      onDone: isBusy ? null : onDone,
      other: end.isNew
          ? SalamButton.secondary(
              label: l10n.actionUndo,
              icon: Icons.undo,
              isLoading: isBusy,
              onPressed: ref.read(reportFlowProvider.notifier).undoConfirmation,
            )
          : null,
      children: [
        Text(
          end.report.isMine
              ? l10n.thanksMineText
              : end.isNew
              ? l10n.thanksText
              : l10n.thanksAgainText,
          textAlign: TextAlign.center,
        ),
        if (failure != null)
          Notice.error(switch (failure) {
            ConflictFailure() || NotFoundFailure() => l10n.errorUndo,
            _ => l10n.failure(failure),
          }),
      ],
    );
  }
}
