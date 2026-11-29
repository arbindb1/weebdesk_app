import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Opens a keyboard-aware, scrollable bottom sheet above the bottom nav.
Future<T?> showArcadeSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        context.arcade.gutter,
        24,
        context.arcade.gutter,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: child,
    ),
  );
}
