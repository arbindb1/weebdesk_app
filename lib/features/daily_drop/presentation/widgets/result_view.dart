import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_saver.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/storage/arcade_state/date_key.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../domain/daily_drop_result.dart';
import 'daily_drop_result_card.dart';
import 'result_actions.dart';

/// End state: card preview, emoji grid, Save + Share.
class ResultView extends ConsumerStatefulWidget {
  const ResultView({super.key, required this.result});

  final DailyDropResult result;

  @override
  ConsumerState<ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends ConsumerState<ResultView> {
  static const String _filePrefix = 'daily_drop';
  bool _busy = false;

  Future<void> _export(Future<void> Function(Uint8List bytes) use) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, DailyDropResultCard(result: widget.result));
      await use(bytes);
    } catch (_) {
      _toast('Could not create the image. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _fileName => datedPngName(_filePrefix, ref.read(clockProvider)());

  Future<void> _save() => _export((bytes) async {
    final result = await ref
        .read(imageSaverProvider)
        .saveImage(bytes, name: _fileName.replaceAll('.png', ''));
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
        .shareImage(bytes, fileName: _fileName, origin: origin),
  );

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final result = widget.result;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Short screens scroll with a fixed-height preview.
              final tall = constraints.maxHeight >= 360;
              final body = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (tall)
                    Expanded(child: _CardPreview(result: result))
                  else
                    SizedBox(height: 300, child: _CardPreview(result: result)),
                  const SizedBox(height: 12),
                  SelectableText(
                    'Daily Drop ${result.score}  ${result.emojiGrid}',
                    key: const Key('daily-drop-emoji-grid'),
                    textAlign: TextAlign.center,
                    style: context.arcadeText.bodyMedium!.tabular,
                  ),
                ],
              );
              return tall ? body : SingleChildScrollView(child: body);
            },
          ),
        ),
        const SizedBox(height: 12),
        NextGameButton(current: ArcadeMode.dailyDrop, accent: t.dailyDrop),
        const SizedBox(height: 12),
        Padding(
          padding: EdgeInsets.only(bottom: t.gutter),
          child: ResultActions(busy: _busy, onSave: _save, onShare: _share),
        ),
      ],
    );
  }
}

/// The export widget itself, scaled to fit.
class _CardPreview extends StatelessWidget {
  const _CardPreview({required this.result});

  final DailyDropResult result;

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
            border: Border.all(color: t.ink, width: t.borderWidth),
          ),
          child: ClipRRect(
            borderRadius: t.borderRadius,
            child: FittedBox(
              child: ShareCardFrame(child: DailyDropResultCard(result: result)),
            ),
          ),
        ),
      ),
    );
  }
}
