import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../domain/multiplayer_models.dart';

/// Rebuilds [builder] every 100ms so countdowns and bars stay smooth.
class FibbageTicking extends StatefulWidget {
  const FibbageTicking({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<FibbageTicking> createState() => _FibbageTickingState();
}

class _FibbageTickingState extends State<FibbageTicking> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

String fibbageCategoryLabel(String raw) =>
    raw.replaceAll('_', ' ').replaceAll('-', ' ').toUpperCase();

String fibbagePoints(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}$b';
}

class FibbagePill extends StatelessWidget {
  const FibbagePill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.bold = true,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            if (icon != null) Icon(icon, size: 14, color: t.ink),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.arcadeText.labelMedium!
                    .copyWith(
                      color: t.ink,
                      fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
                    )
                    .tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A mini avatar + optional name, used for voter / author chips.
class FibbagePlayerChip extends StatelessWidget {
  const FibbagePlayerChip({
    super.key,
    required this.player,
    this.size = 22,
    this.showName = false,
  });

  final GameRoomPlayer? player;
  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final p = player;
    final avatar = p == null
        ? Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: t.divider, shape: BoxShape.circle),
          )
        : MascotAvatar(loadout: p.mascotLoadout, size: size, circular: true);
    if (!showName) {
      return Tooltip(message: p?.displayName ?? 'Player', child: avatar);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        avatar,
        Flexible(
          child: Text(
            p?.displayName ?? 'Player',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.arcadeText.labelLarge!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Renders the `______` blank of a prompt as a bold highlighted slot.
class FibbagePromptText extends StatelessWidget {
  const FibbagePromptText({super.key, required this.text, this.style});

  final String text;
  final TextStyle? style;

  static final RegExp _blank = RegExp('_{3,}');

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final base = style ?? context.arcadeText.titleLarge!;
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _blank.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(
        TextSpan(
          text: '        ',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            decoration: TextDecoration.underline,
            decorationThickness: 3,
            decorationColor: t.malClash,
            backgroundColor: t.malClash.withValues(alpha: 0.35),
          ),
        ),
      );
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: base.copyWith(color: t.ink, fontWeight: FontWeight.w700),
        children: spans,
      ),
    );
  }
}

/// Horizontal shake keyed on [nonce].
class FibbageShake extends StatelessWidget {
  const FibbageShake({super.key, required this.nonce, required this.child});

  final int nonce;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(nonce),
    tween: Tween(begin: 0, end: nonce == 0 ? 0 : 1),
    duration: const Duration(milliseconds: 420),
    builder: (_, v, c) =>
        Transform.translate(offset: Offset(_wave(v), 0), child: c),
    child: child,
  );

  static double _wave(double v) => math.sin(v * math.pi * 6) * 10 * (1 - v);
}
