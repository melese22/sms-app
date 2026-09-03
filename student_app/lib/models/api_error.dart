class ApiError {
  final bool success;
  final String code;
  final String message;

  ApiError({
    required this.success,
    required this.code,
    required this.message,
  });

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      success: json['success'] as bool? ?? false,
      code: json['code'] as String? ?? 'UNKNOWN',
      message: json['message'] as String? ?? 'An unexpected error occurred',
    );
  }
}

class ApiException implements Exception {
  final ApiError error;

  ApiException(this.error);

  @override
  String toString() => error.message;
}
