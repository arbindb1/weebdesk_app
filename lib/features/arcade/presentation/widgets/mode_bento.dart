import 'package:flutter/material.dart';

import '../../domain/arcade_mode.dart';

typedef ModeTileBuilder = Widget Function(ArcadeMode mode, {bool big});

/// Asymmetric layout that accepts any number of modes: a tall-plus-two bento,
/// a sideways strip, then alternating bentos for the rest.
class ModeBento extends StatelessWidget {
  const ModeBento({
    super.key,
    required this.modes,
    required this.tileFor,
    required this.gutter,
  });

  final List<ArcadeMode> modes;
  final ModeTileBuilder tileFor;
  final double gutter;

  static const int _bentoSize = 3;
  static const int _stripSize = 5;
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    final lead = modes.take(_bentoSize).toList();
    final strip = modes.skip(_bentoSize).take(_stripSize).toList();
    final rest = modes.skip(_bentoSize + _stripSize).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (lead.isNotEmpty) _padded(_block(lead, mirrored: false)),
        if (strip.isNotEmpty) _strip(strip),
        for (var i = 0; i < rest.length; i += _bentoSize)
          _padded(
            _block(
              rest.skip(i).take(_bentoSize).toList(),
              mirrored: (i ~/ _bentoSize).isEven,
            ),
          ),
      ],
    );
  }

  Widget _padded(Widget child) => Padding(
    padding: EdgeInsets.symmetric(horizontal: gutter),
    child: child,
  );

  /// Three modes make a bento; a short tail becomes an uneven row.
  Widget _block(List<ArcadeMode> group, {required bool mirrored}) {
    final List<Widget> columns;
    if (group.length == _bentoSize) {
      columns = [
        Expanded(flex: 4, child: tileFor(group[0], big: true)),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              Expanded(child: tileFor(group[1])),
              Expanded(child: tileFor(group[2])),
            ],
          ),
        ),
      ];
    } else {
      columns = [
        for (var i = 0; i < group.length; i++)
          Expanded(flex: i == 0 ? 4 : 3, child: tileFor(group[i])),
      ];
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: mirrored ? columns.reversed.toList() : columns,
      ),
    );
  }

  Widget _strip(List<ArcadeMode> group) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: gutter),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          for (final mode in group) SizedBox(width: 116, child: tileFor(mode)),
        ],
      ),
    ),
  );
}
