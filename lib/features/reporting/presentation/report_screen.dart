import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/capture_step.dart';
import 'package:salam/features/reporting/presentation/category_step.dart';
import 'package:salam/features/reporting/presentation/existing_step.dart';
import 'package:salam/features/reporting/presentation/leave_sheet.dart';
import 'package:salam/features/reporting/presentation/location_step.dart';
import 'package:salam/features/reporting/presentation/queued_page.dart';
import 'package:salam/features/reporting/presentation/receipt_page.dart';
import 'package:salam/features/reporting/presentation/submit_step.dart';
import 'package:salam/features/reporting/presentation/thanks_page.dart';

/// The whole flow of a new report, one step at a time.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({
    required this.onClose,
    required this.onOpenReport,
    super.key,
  });

  /// Leaves the flow.
  final VoidCallback onClose;

  /// Leaves the flow for the page of the report with this id.
  final ValueChanged<String> onOpenReport;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  late final ReportFlowController _controller;
  var _isLeaving = false;

  /// What happens to the draft once the page is closed.
  late Future<void> Function() _end = _controller.discard;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(reportFlowProvider.notifier);
  }

  @override
  void dispose() {
    // Only now, or the first step would appear while the page closes. When the
    // session expires, the page closes too, but the draft must stay.
    if (_isLeaving) Future.microtask(_end);
    super.dispose();
  }

  Future<void> _leave() async {
    final flow = ref.read(reportFlowProvider);
    if (flow.end == null && !flow.draft.isEmpty) {
      final choice = await askBeforeLeaving(context);
      if (choice == null || !mounted) return;
      if (choice == LeaveChoice.keep) return _keep();
    }
    _close();
  }

  /// Leaves, and keeps the draft for later.
  void _keep() {
    _end = _controller.putAside;
    _close();
  }

  void _close() {
    if (_isLeaving) return;
    _isLeaving = true;
    widget.onClose();
  }

  void _openReport(String id) {
    if (_isLeaving) return;
    _isLeaving = true;
    widget.onOpenReport(id);
  }

  @override
  Widget build(BuildContext context) {
    final (step, end) = ref.watch(
      reportFlowProvider.select((flow) => (flow.step, flow.end)),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_controller.goBack()) _leave();
      },
      child: switch (step) {
        _ when end is ReportConfirmed => ThanksPage(end, onDone: _leave),
        _ when end is ReportQueued => QueuedPage(onDone: _leave),
        _ when end is ReportSent => ReceiptPage(
          end.report,
          onDone: _leave,
          onOpen: () => _openReport(end.report.id),
        ),
        ReportStep.capture => CaptureStep(onLeave: _leave),
        ReportStep.category => CategoryStep(onLeave: _leave),
        ReportStep.location => LocationStep(onLeave: _leave),
        ReportStep.existing => ExistingStep(onLeave: _leave, onSave: _keep),
        ReportStep.submit => SubmitStep(onLeave: _leave),
      },
    );
  }
}
