import 'api_exception.dart';

/// Helpers to unwrap the Laravel `{ success, message, data }` envelope.
List<T> parseDataList<T>(
  Map<String, dynamic> response,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final data = response['data'];
  if (data is! List) return <T>[];

  return data.whereType<Map>().map((item) => fromJson(Map<String, dynamic>.from(item))).toList();
}

T parseDataItem<T>(
  Map<String, dynamic> response,
  T Function(Map<String, dynamic> json) fromJson, {
  String notFoundMessage = 'Data tidak ditemukan pada respons server.',
}) {
  final data = response['data'];
  if (data is! Map) throw ApiException(notFoundMessage);

  return fromJson(Map<String, dynamic>.from(data));
}
