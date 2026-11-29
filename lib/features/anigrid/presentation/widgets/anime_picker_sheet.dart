import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../data/anigrid_repository.dart';
import '../../domain/anigrid_puzzle.dart';
import '../../domain/grid_anime.dart';
import 'picker_result_row.dart';

/// Opens the dark search picker for one cell. Resolves to the chosen anime,
/// or null when dismissed.
Future<GridAnime?> showAnimePicker(
  BuildContext context, {
  required AniGridPuzzle puzzle,
  required int row,
  required int col,
  required Set<String> placedIds,
}) {
  final t = context.arcade;
  return showModalBottomSheet<GridAnime>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: t.ink,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.radius)),
    ),
    builder: (context) => AnimePickerSheet(
      puzzle: puzzle,
      row: row,
      col: col,
      placedIds: placedIds,
    ),
  );
}

class AnimePickerSheet extends ConsumerStatefulWidget {
  const AnimePickerSheet({
    super.key,
    required this.puzzle,
    required this.row,
    required this.col,
    required this.placedIds,
  });

  final AniGridPuzzle puzzle;
  final int row;
  final int col;
  final Set<String> placedIds;

  static const Duration searchDebounce = Duration(milliseconds: 300);

  @override
  ConsumerState<AnimePickerSheet> createState() => _AnimePickerSheetState();
}

class _AnimePickerSheetState extends ConsumerState<AnimePickerSheet> {
  Timer? _debounce;
  int _query = 0;
  String _term = '';
  bool _searching = false;
  List<GridAnime> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final query = ++_query;
    final term = text.trim();
    if (term.length < 2) {
      setState(() {
        _term = term;
        _searching = false;
        _results = const [];
      });
      return;
    }
    setState(() {
      _term = term;
      _searching = true;
    });
    _debounce = Timer(AnimePickerSheet.searchDebounce, () async {
      final hits = await ref
          .read(aniGridRepositoryProvider)
          .search(term, offline: widget.puzzle.isOffline);
      // A newer keystroke makes this response stale.
      if (!mounted || query != _query) return;
      setState(() {
        _searching = false;
        _results = hits;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final inset = MediaQuery.viewInsetsOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxHeight - inset;
        final height = max(160.0, min(constraints.maxHeight * 0.8, room));
        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: SizedBox(
            key: const Key('anigrid-picker'),
            height: height,
            child: Padding(
              padding: EdgeInsets.fromLTRB(t.gutter, 16, t.gutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CellTitle(
                    rowLabel: widget.puzzle.rows[widget.row].label,
                    columnLabel: widget.puzzle.columns[widget.col].label,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('anigrid-search'),
                    autofocus: true,
                    onChanged: _onChanged,
                    textInputAction: TextInputAction.search,
                    textCapitalization: TextCapitalization.words,
                    style: text.bodyMedium,
                    cursorColor: t.ink,
                    decoration: InputDecoration(
                      hintText: 'Search anime',
                      isDense: true,
                      prefixIcon: Icon(Icons.search, color: t.inkMuted),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: _results.isEmpty ? _hint(context) : _list()),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _list() {
    final t = context.arcade;
    return ListView.separated(
      key: const Key('anigrid-results'),
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _results.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: t.inkMuted),
      itemBuilder: (context, i) {
        final anime = _results[i];
        return PickerResultRow(
          key: Key('anigrid-result-${anime.id}'),
          anime: anime,
          onBoard: widget.placedIds.contains(anime.id),
          onTap: () => Navigator.of(context).pop(anime),
        );
      },
    );
  }

  Widget _hint(BuildContext context) {
    final t = context.arcade;
    final message = _searching
        ? 'Searching…'
        : _term.length < 2
        ? 'Type at least 2 letters.'
        : 'No anime found for "$_term".';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: context.arcadeText.bodySmall!.copyWith(color: t.divider),
      ),
    );
  }
}

/// "MAPPA × ACTION" as two accent chips.
class _CellTitle extends StatelessWidget {
  const _CellTitle({required this.rowLabel, required this.columnLabel});

  final String rowLabel;
  final String columnLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    Widget chip(String label) => Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: t.aniGrid,
          borderRadius: BorderRadius.circular(t.radius / 2),
          border: Border.all(color: t.surface, width: 2),
        ),
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleLarge,
        ),
      ),
    );

    return Semantics(
      header: true,
      label: 'Pick an anime that is $rowLabel and $columnLabel',
      excludeSemantics: true,
      child: Row(
        children: [
          chip(rowLabel),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.close_rounded, size: 18, color: t.surface),
          ),
          chip(columnLabel),
        ],
      ),
    );
  }
}
