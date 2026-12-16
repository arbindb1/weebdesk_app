import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// `3d 14h` while days remain, then `04:22:15`.
String formatLeagueCountdown(Duration left) {
  if (left <= Duration.zero) return 'Ended';
  if (left.inDays >= 1) return '${left.inDays}d ${left.inHours % 24}h';
  String two(int n) => '$n'.padLeft(2, '0');
  return '${two(left.inHours)}:${two(left.inMinutes % 60)}:'
      '${two(left.inSeconds % 60)}';
}

/// Ticks down to [endsAt] and calls [onEnded] once when it gets there.
class LeagueCountdownPill extends StatefulWidget {
  const LeagueCountdownPill({
    super.key,
    required this.endsAt,
    required this.clock,
    this.onEnded,
  });

  final DateTime endsAt;
  final DateTime Function() clock;
  final VoidCallback? onEnded;

  @override
  State<LeagueCountdownPill> createState() => _LeagueCountdownPillState();
}

class _LeagueCountdownPillState extends State<LeagueCountdownPill> {
  Timer? _timer;

  Duration get _left => widget.endsAt.difference(widget.clock());

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(LeagueCountdownPill old) {
    super.didUpdateWidget(old);
    if (old.endsAt != widget.endsAt) _start();
  }

  void _start() {
    _timer?.cancel();
    if (_left <= Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
      if (_left <= Duration.zero) {
        timer.cancel();
        widget.onEnded?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final label = formatLeagueCountdown(_left);

    return Semantics(
      label: 'Time left: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: t.pillRadius,
          border: t.outline,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_outlined, size: 16, color: t.ink),
            const SizedBox(width: 6),
            Text(label, style: context.arcadeText.labelMedium!.tabular),
          ],
        ),
      ),
    );
  }
}
