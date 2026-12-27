class AppException implements Exception {
  const AppException(this.message,
      {this.statusCode, this.requiresLogin = false});

  final String message;
  final int? statusCode;
  final bool requiresLogin;

  @override
  String toString() => message;
}
