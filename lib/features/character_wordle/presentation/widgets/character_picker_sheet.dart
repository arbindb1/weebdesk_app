import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../data/character_wordle_repository.dart';
import '../../domain/wordle_character.dart';
import 'suggestion_row.dart';

/// Opens the character search. Resolves to the pick, or null when dismissed.
Future<WordleSuggestion?> showCharacterPicker(
  BuildContext context, {
  required bool offline,
  required Set<String> guessedIds,
  required int guessNumber,
}) {
  return showModalBottomSheet<WordleSuggestion>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => CharacterPickerSheet(
      offline: offline,
      guessedIds: guessedIds,
      guessNumber: guessNumber,
    ),
  );
}

class CharacterPickerSheet extends ConsumerStatefulWidget {
  const CharacterPickerSheet({
    super.key,
    required this.offline,
    required this.guessedIds,
    required this.guessNumber,
  });

  final bool offline;
  final Set<String> guessedIds;
  final int guessNumber;

  static const Duration searchDebounce = Duration(milliseconds: 300);

  @override
  ConsumerState<CharacterPickerSheet> createState() =>
      _CharacterPickerSheetState();
}

class _CharacterPickerSheetState extends ConsumerState<CharacterPickerSheet> {
  Timer? _debounce;
  int _query = 0;
  String _term = '';
  bool _searching = false;
  List<WordleSuggestion> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String raw) {
    _debounce?.cancel();
    final query = ++_query;
    final term = raw.trim();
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
    _debounce = Timer(CharacterPickerSheet.searchDebounce, () async {
      final hits = await ref
          .read(characterWordleRepositoryProvider)
          .search(term, offline: widget.offline);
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
            key: const Key('wordle-picker'),
            height: height,
            child: Padding(
              padding: EdgeInsets.fromLTRB(t.gutter, 16, t.gutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'GUESS ${widget.guessNumber}',
                    maxLines: 1,
                    style: text.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('wordle-search'),
                    autofocus: true,
                    onChanged: _onChanged,
                    textInputAction: TextInputAction.search,
                    textCapitalization: TextCapitalization.words,
                    style: text.bodyMedium,
                    cursorColor: t.ink,
                    decoration: InputDecoration(
                      hintText: 'Search characters',
                      isDense: true,
                      prefixIcon: Icon(Icons.search, color: t.inkMuted),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: _results.isEmpty ? _hint() : _list()),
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
      key: const Key('wordle-results'),
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _results.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: t.divider),
      itemBuilder: (context, i) {
        final s = _results[i];
        return SuggestionRow(
          key: Key('wordle-result-${s.id}'),
          suggestion: s,
          guessed: widget.guessedIds.contains(s.id),
          onTap: () => Navigator.of(context).pop(s),
        );
      },
    );
  }

  Widget _hint() {
    final message = _searching
        ? 'Searching…'
        : _term.length < 2
        ? 'Type at least 2 letters.'
        : 'No characters found for "$_term".';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: context.arcadeText.bodySmall,
      ),
    );
  }
}
