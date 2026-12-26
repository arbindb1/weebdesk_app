import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../domain/anime_fibbage_models.dart';
import 'fibbage_common.dart';

/// Prompt card shared by the bluff and voting phases.
class FibbagePromptCard extends StatelessWidget {
  const FibbagePromptCard({
    super.key,
    required this.prompt,
    this.compact = false,
  });

  final FibbagePrompt prompt;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final fin = prompt.isFinalRound;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 10 : 16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: Border.all(color: t.ink, width: t.borderWidth),
        boxShadow: fin
            ? [
                BoxShadow(
                  color: t.dailyDrop.withValues(alpha: 0.85),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ]
            : t.hardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: compact ? 6 : 12,
        children: [
          if (prompt.category.isNotEmpty)
            FibbagePill(
              label: fibbageCategoryLabel(prompt.category),
              color: fin ? t.dailyDrop : t.tierList,
            ),
          FibbagePromptText(
            text: prompt.promptText,
            style: compact ? text.titleMedium : text.titleLarge,
          ),
        ],
      ),
    );
  }
}

/// Lie entry before locking in; confirmation card after.
class FibbageBluffPad extends StatefulWidget {
  const FibbageBluffPad({super.key, required this.s, required this.onSubmit});

  final FibbageMatchState s;
  final ValueChanged<String> onSubmit;

  @override
  State<FibbageBluffPad> createState() => _FibbageBluffPadState();
}

class _FibbageBluffPadState extends State<FibbageBluffPad> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final v = _text.text.trim();
    if (v.isEmpty || widget.s.isSubmitting) return;
    widget.onSubmit(v);
  }

  @override
  void didUpdateWidget(FibbageBluffPad old) {
    super.didUpdateWidget(old);
    if (!old.s.hasLockedLie && widget.s.hasLockedLie) _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final s = widget.s;
    final prompt = s.prompt;
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, t.gutter),
      children: [
        if (prompt != null) FibbagePromptCard(prompt: prompt),
        const SizedBox(height: 16),
        if (s.hasLockedLie) _locked(context, s) else _input(context, s),
      ],
    );
  }

  Widget _input(BuildContext context, FibbageMatchState s) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Column(
      spacing: 10,
      children: [
        TextField(
          controller: _text,
          focusNode: _focus,
          maxLength: kFibbageMaxLieLength,
          textInputAction: TextInputAction.send,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => _send(),
          inputFormatters: [
            LengthLimitingTextInputFormatter(kFibbageMaxLieLength),
          ],
          style: text.titleMedium!.copyWith(color: t.ink),
          decoration: InputDecoration(
            hintText: 'Write a believable lie…',
            counterStyle: text.labelMedium!.copyWith(color: t.inkMuted),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        if (s.inlineError != null)
          FibbageShake(
            nonce: s.errorShakeNonce,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: t.redFlag,
                borderRadius: t.borderRadius,
                border: Border.all(color: t.ink, width: 2),
              ),
              child: Text(
                s.inlineError!,
                textAlign: TextAlign.center,
                style: text.labelLarge!.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: ListenableBuilder(
            listenable: _text,
            builder: (_, _) => ArcadeButton(
              label: 'Lock In Lie',
              icon: Icons.lock_rounded,
              accent: t.malClash,
              loading: s.isSubmitting,
              onPressed: _text.text.trim().isEmpty || s.isSubmitting
                  ? null
                  : _send,
            ),
          ),
        ),
      ],
    );
  }

  Widget _locked(BuildContext context, FibbageMatchState s) {
    final t = context.arcade;
    final text = context.arcadeText;
    final done = s.submittedProgressionIds.length;
    final total = s.activeCount;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ArcadePalette.blindRank,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        spacing: 8,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(Icons.lock_rounded, color: t.ink, size: 20),
              Text(
                'Lie Locked In',
                style: text.titleMedium!.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Text(
            '“${s.myLie}”',
            textAlign: TextAlign.center,
            style: text.titleMedium!.copyWith(color: t.ink),
          ),
          Text(
            'Waiting for party ($done/$total)...',
            style: text.labelLarge!.copyWith(color: t.ink).tabular,
          ),
        ],
      ),
    );
  }
}
