typedef Json = Map<String, dynamic>;

/// Unwraps a Laravel `JsonResource` response: `{"data": {...}}`.
Json dataObject(Object? body) => (body as Map)['data'] as Json;

/// Unwraps a Laravel resource collection: `{"data": [...]}`.
List<Json> dataList(Object? body) =>
    ((body as Map)['data'] as List).cast<Json>();

/// Counts are `null` on freshly created rows that were not reloaded.
int jsonInt(Object? value) => value == null ? 0 : int.parse('$value');

DateTime jsonDate(Object? value) =>
    DateTime.tryParse('${value ?? ''}') ?? DateTime.now();
