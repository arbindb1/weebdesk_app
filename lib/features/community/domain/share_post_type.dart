/// What a shared Community post carries, as sent in `post_type`.
enum SharePostType {
  gameResult('game_result'),
  guildLicense('guild_license'),
  redFlagReport('red_flag_report');

  const SharePostType(this.apiValue);

  final String apiValue;

  static SharePostType? fromApi(Object? value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}
