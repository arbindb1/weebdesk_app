import 'dart:math';

import '../domain/chrono_anime.dart';

/// Bundled fallback deck (premiere year and season). Text-only.
class ChronoDropMockDeck {
  ChronoDropMockDeck({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<ChronoAnime> draw() => [..._all]..shuffle(_random);

  static ChronoAnime _a(String title, int year, AnimeSeason season) =>
      ChronoAnime(id: 'mock-$title', title: title, year: year, season: season);

  static const _wi = AnimeSeason.winter;
  static const _sp = AnimeSeason.spring;
  static const _su = AnimeSeason.summer;
  static const _fa = AnimeSeason.fall;

  static final List<ChronoAnime> _all = List.unmodifiable([
    _a('Dragon Ball Z', 1989, _sp),
    _a('Sailor Moon', 1992, _wi),
    _a('Neon Genesis Evangelion', 1995, _fa),
    _a('Cowboy Bebop', 1998, _sp),
    _a('One Piece', 1999, _fa),
    _a('Naruto', 2002, _fa),
    _a('Fullmetal Alchemist', 2003, _fa),
    _a('Monster', 2004, _sp),
    _a('Bleach', 2004, _fa),
    _a('Gintama', 2006, _sp),
    _a('Death Note', 2006, _fa),
    _a('Gurren Lagann', 2007, _sp),
    _a('Toradora!', 2008, _fa),
    _a('Fullmetal Alchemist: Brotherhood', 2009, _sp),
    _a('Angel Beats!', 2010, _sp),
    _a('Steins;Gate', 2011, _sp),
    _a('Sword Art Online', 2012, _su),
    _a('Attack on Titan', 2013, _sp),
    _a('Tokyo Ghoul', 2014, _su),
    _a('One-Punch Man', 2015, _fa),
    _a('Mob Psycho 100', 2016, _su),
    _a('Made in Abyss', 2017, _su),
    _a('Violet Evergarden', 2018, _wi),
    _a('Demon Slayer', 2019, _sp),
    _a('Jujutsu Kaisen', 2020, _fa),
    _a('Spy x Family', 2022, _sp),
    _a('Chainsaw Man', 2022, _fa),
    _a("Frieren: Beyond Journey's End", 2023, _fa),
    _a('Solo Leveling', 2024, _wi),
    _a('Dandadan', 2024, _fa),
  ]);
}
