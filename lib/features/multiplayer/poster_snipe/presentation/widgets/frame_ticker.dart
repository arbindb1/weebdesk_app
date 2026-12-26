import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Rebuilds [builder] every frame, so server-clock driven visuals stay smooth
/// without rebuilding the whole screen.
class FrameTicker extends StatefulWidget {
  const FrameTicker({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<FrameTicker> createState() => _FrameTickerState();
}

class _FrameTickerState extends State<FrameTicker>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => setState(() {}))..start();

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
