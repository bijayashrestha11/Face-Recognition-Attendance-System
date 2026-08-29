class ApiResponse {
  final String operation;
  final bool success;
  final String message;
  final dynamic data;

  ApiResponse({
    required this.operation,
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      operation: json['operation'] ?? '',
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'],
    );
  }
}
