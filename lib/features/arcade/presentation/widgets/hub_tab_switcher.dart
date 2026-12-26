import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

enum HubTab {
  solo('SOLO'),
  party('PARTY & 1v1'),
  passAndPlay('PASS & PLAY');

  const HubTab(this.label);

  final String label;
}

/// Chunky pill switcher between the Solo, Party & 1v1 and Pass & Play lists.
class HubTabSwitcher extends StatelessWidget {
  const HubTabSwitcher({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final HubTab selected;
  final ValueChanged<HubTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.ink, width: 2),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: t.ink, offset: const Offset(3, 3))],
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final tab in HubTab.values)
            Expanded(
              child: _Pill(
                key: Key('hub-tab-${tab.name}'),
                tab: tab,
                active: tab == selected,
                onTap: () => onChanged(tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.tab,
    required this.active,
    required this.onTap,
  });

  final HubTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Semantics(
      button: true,
      selected: active,
      label: tab.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? t.dailyDrop : Colors.transparent,
            border: Border.all(
              color: active ? t.ink : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              tab.label,
              maxLines: 1,
              style: text.titleMedium!.copyWith(color: t.ink),
            ),
          ),
        ),
      ),
    );
  }
}
