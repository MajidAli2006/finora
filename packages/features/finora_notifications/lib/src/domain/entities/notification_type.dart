/// What a notification is about; drives its icon and where a tap goes.
enum NotificationType {
  transaction('transaction'),
  budget('budget'),
  goal('goal'),
  security('security'),
  system('system');

  const NotificationType(this.key);

  final String key;

  /// Unknown types render as system notices rather than failing to load.
  static NotificationType fromKey(String key) => values.firstWhere(
    (type) => type.key == key,
    orElse: () => NotificationType.system,
  );
}
