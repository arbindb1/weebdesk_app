enum PostFlair {
  discussion(label: 'Discussion'),
  fanArt(label: 'Fan Art'),
  review(label: 'Review'),
  meme(label: 'Meme'),
  news(label: 'News');

  const PostFlair({required this.label});

  final String label;
}
