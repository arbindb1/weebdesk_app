import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/sharing/image_saver.dart';
import '../../../core/sharing/image_sharer.dart';
import '../../../core/sharing/share_card_frame.dart';
import '../../../core/sharing/share_card_renderer.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../../core/ui/arcade_header.dart';
import '../application/passport_controller.dart';
import '../domain/passport_stats.dart';
import 'widgets/passport_actions.dart';
import 'widgets/passport_card.dart';

class PassportScreen extends ConsumerStatefulWidget {
  const PassportScreen({super.key});

  @override
  ConsumerState<PassportScreen> createState() => _PassportScreenState();
}

class _PassportScreenState extends ConsumerState<PassportScreen> {
  static const String _filePrefix = 'otaku_passport';
  bool _busy = false;

  Future<void> _export(Future<void> Function(Uint8List bytes) use) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final stats = ref.read(passportControllerProvider);
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, PassportCard(stats: stats));
      await use(bytes);
    } catch (_) {
      _toast('Could not create the image. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() => _export((bytes) async {
    final name = datedPngName(_filePrefix, ref.read(clockProvider)());
    final result = await ref
        .read(imageSaverProvider)
        .saveImage(bytes, name: name.replaceAll('.png', ''));
    if (result == SaveImageResult.saved) HapticFeedback.mediumImpact();
    _toast(switch (result) {
      SaveImageResult.saved => 'Saved to your gallery.',
      SaveImageResult.accessDenied => 'Allow photo access in Settings to save.',
      SaveImageResult.noSpace => 'Not enough storage to save the image.',
      SaveImageResult.failed => 'Could not save the image. Try again.',
    });
  });

  Future<void> _share(Rect? origin) => _export(
    (bytes) => ref
        .read(imageSharerProvider)
        .shareImage(
          bytes,
          fileName: datedPngName(_filePrefix, ref.read(clockProvider)()),
          origin: origin,
        ),
  );

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(passportControllerProvider);
    final t = context.arcade;

    final header = ArcadeHeader(
      eyebrow: 'Your record',
      title: 'Passport',
      accent: t.dailyDrop,
    );
    final actions = PassportActions(busy: _busy, onSave: _save, onShare: _share);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, t.gutter, t.gutter, t.gutter),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxHeight >= 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    const SizedBox(height: 16),
                    Expanded(child: _CardPreview(stats: stats)),
                    const SizedBox(height: 16),
                    actions,
                  ],
                );
              }
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    const SizedBox(height: 16),
                    SizedBox(height: 320, child: _CardPreview(stats: stats)),
                    const SizedBox(height: 16),
                    actions,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The export widget itself, scaled to fit.
class _CardPreview extends StatelessWidget {
  const _CardPreview({required this.stats});

  final PassportStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Center(
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: t.borderRadius,
            border: Border.all(color: t.dailyDrop, width: t.borderWidth),
          ),
          child: ClipRRect(
            borderRadius: t.borderRadius,
            child: FittedBox(
              child: ShareCardFrame(child: PassportCard(stats: stats)),
            ),
          ),
        ),
      ),
    );
  }
}
