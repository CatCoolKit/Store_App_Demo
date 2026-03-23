class AppException implements Exception {
  final String? message;
  final String? prefix;

  AppException([this.message, this.prefix]);

  @override
  String toString() {
    return '${prefix ?? ''}${message ?? ''}';
  }
}

class FetchDataException extends AppException {
  FetchDataException([String? message]) : super(message, 'Lỗi khi tải dữ liệu: ');
}

class BadRequestException extends AppException {
  BadRequestException([String? message]) : super(message, 'Yêu cầu không hợp lệ: ');
}

class UnauthorizedException extends AppException {
  UnauthorizedException([String? message]) : super(message, 'Không có quyền truy cập: ');
}

class NotFoundException extends AppException {
  NotFoundException([String? message]) : super(message, 'Không tìm thấy dữ liệu: ');
}

class RequestTimeoutException extends AppException {
  RequestTimeoutException([String? message]) : super(message, 'Yêu cầu quá thời gian: ');
}

class NoInternetException extends AppException {
  NoInternetException([String? message]) : super(message, 'Không có kết nối Internet: ');
}

class ValidationException extends AppException {
  ValidationException([String? message]) : super(message, 'Dữ liệu không hợp lệ: ');
}
