import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/arcade_fx.dart';
import '../../application/connections_controller.dart';
import 'connections_controls.dart';
import 'group_banner.dart';
import 'mistake_pips.dart';
import 'one_away_toast.dart';
import 'tile_grid.dart';

/// Playing state: solved banners on top, the remaining tiles, mistake pips,
/// and the controls.
class ConnectionsPlayView extends ConsumerStatefulWidget {
  const ConnectionsPlayView({super.key, required this.session});

  final ConnectionsSession session;

  @override
  ConsumerState<ConnectionsPlayView> createState() =>
      _ConnectionsPlayViewState();
}

class _ConnectionsPlayViewState extends ConsumerState<ConnectionsPlayView> {
  Timer? _toastTimer;
  String? _toast;
  bool _toastVisible = false;
  Set<String> _shakeIds = const {};
  int _shakeToken = 0;

  ConnectionsController get _controller =>
      ref.read(connectionsControllerProvider.notifier);

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _showToast(String message) {
    _toastTimer?.cancel();
    setState(() {
      _toast = message;
      _toastVisible = true;
    });
    _toastTimer = Timer(OneAwayToast.visibleFor, () {
      if (mounted) setState(() => _toastVisible = false);
    });
  }

  void _shakeTiles(Set<String> ids) => setState(() {
    _shakeIds = ids;
    _shakeToken++;
  });

  Future<void> _submit() async {
    final guess = widget.session.selected.toSet();
    // Resolved before the await: a finished round swaps in the result view.
    final fx = ArcadeFx.of(context);
    final outcome = await _controller.submit();
    switch (outcome) {
      case ConnectionsOutcome.correct:
        fx.hit(label: 'Connected!');
      case ConnectionsOutcome.won:
        fx.celebrate(label: 'All connected!');
      case ConnectionsOutcome.lost:
        fx.miss(label: 'Out of mistakes');
      case ConnectionsOutcome.oneAway:
        fx.miss();
        if (mounted) {
          _shakeTiles(guess);
          _showToast('One away...');
        }
      case ConnectionsOutcome.wrong:
        fx.miss(label: 'Nope!');
        if (mounted) _shakeTiles(guess);
      case ConnectionsOutcome.repeat ||
          ConnectionsOutcome.failed ||
          ConnectionsOutcome.ignored:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final session = widget.session;
    final board = session.board;
    final idle = !session.busy;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusLine(error: session.error),
          const SizedBox(height: 8),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GroupBannerList(
                          puzzle: session.puzzle!,
                          groups: board.solved,
                        ),
                        TileGrid(
                          puzzle: session.puzzle!,
                          order: board.order,
                          selected: session.selected,
                          shakeIds: _shakeIds,
                          shakeToken: _shakeToken,
                          onTap: idle ? _controller.toggle : null,
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: MistakePips(
                            left: board.mistakesLeft,
                            total: board.maxMistakes,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: OneAwayToast(
                      message: _toast,
                      visible: _toastVisible,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ConnectionsControls(
            busy: session.busy,
            onShuffle: idle ? _controller.shuffle : null,
            onDeselectAll: idle && session.selected.isNotEmpty
                ? _controller.deselectAll
                : null,
            onSubmit: session.canSubmit ? _submit : null,
          ),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Row(
      children: [
        if (error != null) ...[
          Icon(Icons.error_outline, size: 16, color: t.ink),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            error ?? 'Find four groups of four.',
            key: Key(
              error == null ? 'connections-status' : 'connections-error',
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.arcadeText.labelSmall,
          ),
        ),
      ],
    );
  }
}
