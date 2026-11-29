enum FeedSort {
  hot(label: 'Hot'),
  top(label: 'Top'),
  newest(label: 'New');

  const FeedSort({required this.label});

  final String label;
}
