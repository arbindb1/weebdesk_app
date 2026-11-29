enum FeedSort {
  hot(label: 'Hot', apiValue: 'hot'),
  top(label: 'Top', apiValue: 'top'),
  newest(label: 'New', apiValue: 'new');

  const FeedSort({required this.label, required this.apiValue});

  final String label;
  final String apiValue;
}
