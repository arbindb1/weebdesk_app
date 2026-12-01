/// One light novel title and whether it was actually published.
class LightNovelTitle {
  const LightNovelTitle.real(this.title, this.fact) : isReal = true;
  const LightNovelTitle.fake(this.title, this.fact) : isReal = false;

  final String title;
  final bool isReal;

  /// One short line shown after the guess.
  final String fact;
}
