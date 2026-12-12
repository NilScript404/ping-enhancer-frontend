class ApiError implements Exception {
  const ApiError({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  final String message;
  final int? statusCode;

  factory ApiError.fromResponse({
    required int? statusCode,
    required dynamic data,
    String fallback = 'در ارتباط با سرور خطایی رخ داد.',
  }) {
    if (data is Map) {
      return ApiError(
        code: data['code']?.toString() ?? 'UNKNOWN_ERROR',
        message: data['message']?.toString() ?? fallback,
        statusCode: statusCode,
      );
    }
    return ApiError(
      code: statusCode == null ? 'NETWORK_ERROR' : 'HTTP_$statusCode',
      message: fallback,
      statusCode: statusCode,
    );
  }

  @override
  String toString() => message;
}