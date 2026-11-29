/// An anime that can be ranked. [id] is the backend's `anime.id`.
class TierItem {
  const TierItem({required this.id, required this.title, this.imageUrl});

  final int id;
  final String title;
  final String? imageUrl;
}
