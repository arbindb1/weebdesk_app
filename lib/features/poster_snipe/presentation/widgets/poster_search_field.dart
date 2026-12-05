import 'package:flutter/material.dart';

/// Title search. Guessing happens by tapping a chip; the keyboard's own action
/// takes the first one.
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
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('poster-guess-input'),
      controller: controller,
      enabled: enabled,
      textInputAction: TextInputAction.search,
      textCapitalization: TextCapitalization.words,
      autocorrect: false,
      maxLength: 120,
      onChanged: onChanged,
      // Replaces the default, which would close the keyboard with no match.
      onEditingComplete: onSubmitted,
      decoration: const InputDecoration(
        hintText: 'Search anime',
        prefixIcon: Icon(Icons.search_rounded, size: 20),
        prefixIconConstraints: BoxConstraints(minWidth: 36, minHeight: 36),
        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        counterText: '',
        isDense: true,
      ),
    );
  }
}
