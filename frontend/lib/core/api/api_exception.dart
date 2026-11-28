/// Error returned by the Laravel API or the network layer.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiException(this.message, {this.statusCode, this.errors});

  bool get isUnauthorized => statusCode == 401;

  bool get isValidationError => statusCode == 422;

  /// First validation error, useful to show inline feedback.
  String? get firstValidationError {
    final fieldErrors = errors;
    if (fieldErrors == null || fieldErrors.isEmpty) return null;
    final first = fieldErrors.values.first;
    if (first is List && first.isNotEmpty) return first.first.toString();
    return first?.toString();
  }

  @override
  String toString() => message;
}
