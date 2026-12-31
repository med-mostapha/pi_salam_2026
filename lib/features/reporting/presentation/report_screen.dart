import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/capture_step.dart';
import 'package:salam/features/reporting/presentation/category_step.dart';
import 'package:salam/features/reporting/presentation/existing_step.dart';
import 'package:salam/features/reporting/presentation/location_step.dart';
import 'package:salam/features/reporting/presentation/receipt_page.dart';
import 'package:salam/features/reporting/presentation/submit_step.dart';
import 'package:salam/features/reporting/presentation/thanks_page.dart';

/// The whole flow of a new report, one step at a time.
class ReportScreen extends ConsumerWidget {
  const ReportScreen({required this.onClose, super.key});

  /// Leaves the flow.
  final VoidCallback onClose;

  void _leave(WidgetRef ref) {
    unawaited(ref.read(reportFlowProvider.notifier).discard());
    onClose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (step, end) = ref.watch(
      reportFlowProvider.select((flow) => (flow.step, flow.end)),
    );
    void leave() => _leave(ref);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (!ref.read(reportFlowProvider.notifier).goBack()) leave();
      },
      child: switch (step) {
        _ when end is ReportConfirmed => ThanksPage(end, onDone: leave),
        _ when end is ReportSent => ReceiptPage(end.report, onDone: leave),
        ReportStep.capture => CaptureStep(onLeave: leave),
        ReportStep.category => CategoryStep(onLeave: leave),
        ReportStep.location => LocationStep(onLeave: leave),
        ReportStep.existing => ExistingStep(onLeave: leave),
        ReportStep.submit => SubmitStep(onLeave: leave),
      },
    );
  }
}
