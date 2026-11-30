import 'failure.dart';

/// Ngoại lệ mang theo [Failure] đã chuẩn hóa, ném từ tầng data.
///
/// Repository bắt [AppException] và chuyển thành `Result.failure`.
class AppException implements Exception {
  const AppException(this.failure);

  final Failure failure;

  @override
  String toString() => 'AppException(${failure.runtimeType}, ${failure.code})';
}
