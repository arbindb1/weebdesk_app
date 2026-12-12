import '../domain/guess_who_models.dart';

const String _cdn = 'https://cdn.myanimelist.net/images/characters';

GwCharacter _c(
  int id,
  String name,
  String anime,
  String path,
  Set<GwTrait> traits,
) => GwCharacter(
  id: id,
  name: name,
  anime: anime,
  imageUrl: '$_cdn/$path.jpg',
  traits: {for (final t in traits) t.key},
);

/// Offline Rival Bot pool. Image paths are the MAL CDN URLs already used
/// elsewhere in this app; trait tags are hand-curated and approximate.
final List<GwCharacter> guessWhoBotPool = [
  _c(1, 'Satoru Gojo', 'Jujutsu Kaisen', '15/422168', {
    GwTrait.whiteHair,
    GwTrait.maskOrGlasses,
    GwTrait.usesMagic,
    GwTrait.superStrength,
    GwTrait.diedInCanon,
  }),
  _c(2, 'Kakashi Hatake', 'Naruto', '7/284129', {
    GwTrait.whiteHair,
    GwTrait.maskOrGlasses,
    GwTrait.usesMagic,
    GwTrait.scarOrMark,
    GwTrait.isLeader,
  }),
  _c(3, 'Roronoa Zoro', 'One Piece', '3/100534', {
    GwTrait.hasSword,
    GwTrait.scarOrMark,
    GwTrait.superStrength,
  }),
  _c(4, 'Monkey D. Luffy', 'One Piece', '9/310307', {
    GwTrait.darkHair,
    GwTrait.scarOrMark,
    GwTrait.superStrength,
    GwTrait.isLeader,
    GwTrait.teenHero,
  }),
  _c(5, 'Naruto Uzumaki', 'Naruto', '2/284121', {
    GwTrait.scarOrMark,
    GwTrait.usesMagic,
    GwTrait.isLeader,
    GwTrait.teenHero,
    GwTrait.superStrength,
  }),
  _c(6, 'Light Yagami', 'Death Note', '6/63870', {
    GwTrait.isVillain,
    GwTrait.diedInCanon,
  }),
  _c(7, 'Lelouch Lamperouge', 'Code Geass', '8/406163', {
    GwTrait.darkHair,
    GwTrait.isLeader,
    GwTrait.usesMagic,
    GwTrait.diedInCanon,
    GwTrait.teenHero,
  }),
  _c(8, 'L Lawliet', 'Death Note', '10/249647', {
    GwTrait.darkHair,
    GwTrait.diedInCanon,
  }),
  _c(9, 'Sasuke Uchiha', 'Naruto', '9/131317', {
    GwTrait.darkHair,
    GwTrait.hasSword,
    GwTrait.usesMagic,
    GwTrait.scarOrMark,
    GwTrait.teenHero,
  }),
  _c(10, 'Vegeta', 'Dragon Ball Z', '14/86185', {
    GwTrait.darkHair,
    GwTrait.isLeader,
    GwTrait.superStrength,
    GwTrait.usesMagic,
    GwTrait.diedInCanon,
  }),
  _c(11, 'Levi', 'Attack on Titan', '2/241413', {
    GwTrait.darkHair,
    GwTrait.hasSword,
    GwTrait.superStrength,
    GwTrait.isLeader,
  }),
  _c(12, 'Itachi Uchiha', 'Naruto', '9/284122', {
    GwTrait.darkHair,
    GwTrait.usesMagic,
    GwTrait.diedInCanon,
    GwTrait.scarOrMark,
  }),
  _c(13, 'Mikasa Ackerman', 'Attack on Titan', '9/215563', {
    GwTrait.darkHair,
    GwTrait.hasSword,
    GwTrait.isFemale,
    GwTrait.superStrength,
    GwTrait.scarOrMark,
    GwTrait.teenHero,
  }),
  _c(14, 'Rem', 'Re:Zero', '9/311327', {
    GwTrait.isFemale,
    GwTrait.usesMagic,
    GwTrait.superStrength,
  }),
  _c(15, 'Killua Zoldyck', 'Hunter x Hunter', '2/327920', {
    GwTrait.whiteHair,
    GwTrait.teenHero,
    GwTrait.superStrength,
    GwTrait.usesMagic,
  }),
  _c(16, 'Frieren', "Frieren: Beyond Journey's End", '7/525105', {
    GwTrait.whiteHair,
    GwTrait.isFemale,
    GwTrait.usesMagic,
  }),
  _c(17, 'Makima', 'Chainsaw Man', '4/489561', {
    GwTrait.isFemale,
    GwTrait.isVillain,
    GwTrait.usesMagic,
    GwTrait.diedInCanon,
  }),
  _c(18, 'Ichigo Kurosaki', 'Bleach', '3/512788', {
    GwTrait.hasSword,
    GwTrait.teenHero,
    GwTrait.usesMagic,
    GwTrait.superStrength,
  }),
  _c(19, 'Erwin Smith', 'Attack on Titan', '14/559023', {
    GwTrait.hasSword,
    GwTrait.isLeader,
    GwTrait.diedInCanon,
  }),
  _c(20, 'Giyu Tomioka', 'Demon Slayer', '3/423445', {
    GwTrait.hasSword,
    GwTrait.darkHair,
    GwTrait.usesMagic,
  }),
];

/// Trait lookup by name, used to auto-eliminate on online boards where the
/// server never sends trait data.
Set<String>? guessWhoTraitsForName(String name) {
  final n = name.toLowerCase().trim();
  for (final c in guessWhoBotPool) {
    final p = c.name.toLowerCase();
    if (p == n || p.contains(n) || n.contains(p)) return c.traits;
  }
  return null;
}
