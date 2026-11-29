enum ArcadeMode {
  dailyDrop(label: 'Daily Drop', isAvailable: false),
  malClash(label: 'MAL Clash', isAvailable: true),
  arena1v1(label: '1v1 Arena', isAvailable: false),
  redFlagScanner(label: 'Red Flag Scanner', isAvailable: true),
  tierList(label: 'Tier List', isAvailable: true);

  const ArcadeMode({required this.label, required this.isAvailable});

  final String label;
  final bool isAvailable;
}
