/// Pictograms a goal can be tagged with. Stored by key, never by index, so
/// reordering the enum cannot change saved goals.
enum GoalIcon {
  flight('flight'),
  shield('shield'),
  bike('bike'),
  laptop('laptop'),
  home('home'),
  car('car'),
  gift('gift'),
  education('education'),
  other('other');

  const GoalIcon(this.key);

  final String key;

  /// Unknown keys fall back to [other]: a goal must never fail to load
  /// because an icon was retired.
  static GoalIcon fromKey(String key) => values.firstWhere(
    (icon) => icon.key == key,
    orElse: () => GoalIcon.other,
  );
}
