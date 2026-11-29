import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: t.borderRadius,
      borderSide: BorderSide(color: color, width: t.borderWidth),
    );

    return TextField(
      key: const Key('red-flag-search'),
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: context.arcadeText.bodyMedium,
      cursorColor: t.redFlag,
      decoration: InputDecoration(
        hintText: 'Search characters or anime',
        prefixIcon: Icon(Icons.search, color: t.inkMuted),
        filled: true,
        fillColor: t.surface,
        enabledBorder: border(t.ink),
        focusedBorder: border(t.ink),
      ),
    );
  }
}
