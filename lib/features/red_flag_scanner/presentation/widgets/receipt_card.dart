import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../domain/red_flag_receipt.dart';
import '../../domain/scan_result.dart';
import 'red_flag_meter.dart';

/// Thermal-receipt styled diagnosis: itemised picks and charges, the total,
/// the verdict and a roast, with a torn bottom edge.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.result, required this.receipt});

  final ScanResult result;
  final RedFlagReceipt receipt;

  static const Color _paper = Color(0xFFFFFCF2);

  MascotMood get _mood => result.isDanger
      ? MascotMood.panic
      : result.isWholesome
      ? MascotMood.celebrate
      : MascotMood.idle;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final mono = context.arcadeText.bodyMedium!.copyWith(
      fontFamily: 'monospace',
      color: t.ink,
    );

    return Container(
      key: const Key('red-flag-receipt'),
      decoration: BoxDecoration(
        color: _paper,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: DefaultTextStyle(
        style: mono,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '★ RED FLAG RECEIPT ★',
              textAlign: TextAlign.center,
              style: context.arcadeText.titleLarge!.copyWith(letterSpacing: 1),
            ),
            const Text('ANIME CRUSH DIVISION', textAlign: TextAlign.center),
            const _Rule(),
            for (final scanned in result.results)
              _Line(scanned.character.name, '${scanned.score}'),
            const _Rule(),
            const Text(
              'CHARGES',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            for (final charge in receipt.charges)
              _Line(charge.label, '+${charge.weight}%'),
            const _Rule(),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'TOTAL RED FLAG',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                MascotAvatar(
                  key: const Key('red-flag-mascot'),
                  mood: _mood,
                  size: 48,
                ),
              ],
            ),
            AnimatedRedFlagMeter(value: receipt.score),
            const SizedBox(height: 14),
            Text(
              receipt.verdict.toUpperCase(),
              key: const Key('red-flag-title'),
              textAlign: TextAlign.center,
              style: context.arcadeText.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '"${receipt.roast}"',
              key: const Key('red-flag-roast'),
              textAlign: TextAlign.center,
            ),
            const _Rule(),
            const _Barcode(),
            const SizedBox(height: 4),
            const Text(
              'THANK YOU FOR YOUR TASTE',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    final color = context.arcade.inkMuted;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (context, c) {
          final dashes = (c.maxWidth / 8).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < dashes; i++)
                SizedBox(
                  width: 4,
                  height: 1.5,
                  child: ColoredBox(color: color),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Barcode extends StatelessWidget {
  const _Barcode();

  static const List<int> _widths = [2, 1, 3, 1, 2, 2, 1, 3, 1, 1, 2, 3, 1, 2];

  @override
  Widget build(BuildContext context) {
    final ink = context.arcade.ink;
    return ExcludeSemantics(
      child: SizedBox(
        height: 36,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final w in [..._widths, ..._widths.reversed])
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: SizedBox(
                  width: w * 1.5,
                  child: ColoredBox(color: ink),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
