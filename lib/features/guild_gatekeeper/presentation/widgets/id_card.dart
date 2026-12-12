import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../data/gatekeeper_pool.dart';

enum CardStamp { approved, denied }

/// The manga ID card: header, portrait, four data rows, plus the stamp slam
/// and the coral callout after a wrong call.
class GatekeeperIdCard extends StatelessWidget {
  const GatekeeperIdCard({
    super.key,
    required this.visitor,
    this.stamp,
    this.highlight,
    this.callout,
  });

  final Visitor visitor;
  final CardStamp? stamp;

  /// Row shown in coral after a wrong call.
  final IdField? highlight;
  final String? callout;

  static const _labels = {
    IdField.name: 'NAME',
    IdField.series: 'SERIES',
    IdField.role: 'ROLE',
    IdField.intel: 'INTEL',
  };

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.ink, width: 2),
            boxShadow: t.hardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const _CardHeader(),
              Expanded(child: _Portrait(visitor: visitor)),
              for (final f in IdField.values)
                _DataRow(
                  label: _labels[f]!,
                  value: visitor.value(f),
                  flagged: highlight == f,
                ),
            ],
          ),
        ),
        if (callout != null)
          Positioned(left: 8, right: 8, bottom: 8, child: _Callout(callout!)),
        if (stamp != null) Positioned.fill(child: _StampSlam(stamp: stamp!)),
      ],
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      height: 30,
      width: double.infinity,
      decoration: BoxDecoration(
        color: t.aniGrid,
        border: Border(bottom: BorderSide(color: t.ink, width: 2)),
      ),
      alignment: Alignment.center,
      child: Text(
        'ANIME GUILD ID',
        style: context.arcadeText.labelLarge!.copyWith(letterSpacing: 2),
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.visitor});

  final Visitor visitor;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final c = visitor.character;
    return LayoutBuilder(
      builder: (context, box) {
        final h = (box.maxHeight - 12).clamp(40.0, 400.0);
        final w = (h * 0.78).clamp(30.0, box.maxWidth - 16);
        return Center(
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: t.divider,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.ink, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: c.imageUrl.isEmpty
                ? _Monogram(name: c.shortName)
                : CachedNetworkImage(
                    imageUrl: c.imageUrl,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    fadeInDuration: const Duration(milliseconds: 80),
                    placeholder: (_, _) => _Monogram(name: c.shortName),
                    errorWidget: (_, _, _) => _Monogram(name: c.shortName),
                  ),
          ),
        );
      },
    );
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ColoredBox(
      color: t.chronoDrop,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              name.characters.first.toUpperCase(),
              style: context.arcadeText.displayLarge!.copyWith(fontSize: 56),
            ),
          ),
        ),
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.label,
    required this.value,
    required this.flagged,
  });

  final String label;
  final String value;
  final bool flagged;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: flagged ? t.redFlag : null,
        border: Border(top: BorderSide(color: t.ink, width: 1)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              label,
              style: text.labelSmall!.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: flagged ? t.ink : t.inkMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium!.copyWith(fontSize: 14, height: 1.15),
            ),
          ),
        ],
      ),
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: t.redFlag,
        borderRadius: BorderRadius.circular(10),
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.arcadeText.titleMedium!.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Tilted stamp that slams from 1.6x to 1.0x in 180ms.
class _StampSlam extends StatelessWidget {
  const _StampSlam({required this.stamp});

  final CardStamp stamp;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final approved = stamp == CardStamp.approved;
    final color = approved ? const Color(0xFF1E8E4E) : t.slashRed;
    final instant = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: instant ? 1.0 : 1.6, end: 1.0),
          duration: Duration(milliseconds: instant ? 0 : 180),
          curve: Curves.easeIn,
          builder: (context, scale, child) => Opacity(
            opacity: (1 - (scale - 1) / 0.6).clamp(0.0, 1.0),
            child: Transform.rotate(
              angle: approved ? -0.22 : 0.22,
              child: Transform.scale(scale: scale, child: child),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: t.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color, width: 4),
            ),
            child: Text(
              approved ? 'APPROVED' : 'DENIED',
              style: context.arcadeText.headlineMedium!.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
