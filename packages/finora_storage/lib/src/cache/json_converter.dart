/// JSON-shaped value: what `dart:convert` produces and what Hive stores.
typedef JsonObject = Map<String, Object?>;

/// Bidirectional mapping between a type and its JSON-shaped representation.
/// Features define one per cached model so the cache stays type-safe without
/// a serialisation framework.
final class JsonConverter<T> {
  const JsonConverter({required this.toJson, required this.fromJson});

  final Object? Function(T value) toJson;
  final T Function(Object? json) fromJson;

  /// Converter for a list of [T] built from an element converter.
  static JsonConverter<List<T>> listOf<T>(JsonConverter<T> element) {
    return JsonConverter<List<T>>(
      toJson: (values) => values.map(element.toJson).toList(growable: false),
      fromJson: (json) => (json! as List<Object?>)
          .map(element.fromJson)
          .toList(growable: false),
    );
  }
}
