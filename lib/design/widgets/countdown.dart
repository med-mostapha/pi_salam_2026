import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

/// Builds its content again each second until [until].
///
/// It compares with the time of the phone, so it stays right when the app was
/// in the background, for example while the user reads the SMS.
class Countdown extends StatefulWidget {
  const Countdown({required this.until, required this.builder, super.key});

  final DateTime? until;

  /// Receives the time that is left, such as `0:42`, or null when it is over.
  final Widget Function(BuildContext context, String? left) builder;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _timer;

  /// Rounded up, so that zero means that the wait is really over.
  int get _seconds {
    final until = widget.until;
    if (until == null) return 0;
    return (until.difference(clock.now()).inMilliseconds / 1000).ceil();
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(Countdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.until != oldWidget.until) _start();
  }

  void _start() {
    _timer?.cancel();
    if (_seconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds <= 0) timer.cancel();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _seconds;
    return widget.builder(
      context,
      seconds <= 0
          ? null
          : '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}',
    );
  }
}
