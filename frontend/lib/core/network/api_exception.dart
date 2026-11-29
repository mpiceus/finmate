sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

final class ValidationApiException extends ApiException {
  const ValidationApiException(super.message, this.errors);
  final Map<String, List<String>> errors;
}

final class UnauthorizedApiException extends ApiException {
  const UnauthorizedApiException(super.message);
}

final class ConflictApiException extends ApiException {
  const ConflictApiException(super.message);
}

final class RateLimitApiException extends ApiException {
  const RateLimitApiException(super.message);
}

final class ClientApiException extends ApiException {
  const ClientApiException(super.message, this.statusCode);
  final int statusCode;
}

final class NetworkApiException extends ApiException {
  const NetworkApiException() : super('Không thể kết nối máy chủ.');
}

final class ServerApiException extends ApiException {
  const ServerApiException()
    : super('Máy chủ đang gặp sự cố. Vui lòng thử lại.');
}

final class UnknownApiException extends ApiException {
  const UnknownApiException(super.message);
}
