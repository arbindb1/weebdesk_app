import 'package:flutter/material.dart';

/// Title search for puzzles without multiple choice; tapping a suggestion
/// guesses it.
class PosterSearchField extends StatelessWidget {
  const PosterSearchField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('poster-guess-input'),
      controller: controller,
      textInputAction: TextInputAction.send,
      textCapitalization: TextCapitalization.words,
      maxLength: 120,
      onChanged: onChanged,
      onSubmitted: enabled ? onSubmitted : null,
      decoration: const InputDecoration(
        hintText: 'Search, then tap to guess',
        prefixIcon: Icon(Icons.search_rounded),
        counterText: '',
        isDense: true,
      ),
    );
  }
}
