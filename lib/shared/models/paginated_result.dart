import 'package:equatable/equatable.dart';

/// Mô hình dữ liệu phân trang dùng chung cho các danh sách trả về từ máy chủ
/// (`GET /api/students`, `GET /api/notifications`...).
class PaginatedResult<T> extends Equatable {
  const PaginatedResult({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  /// Danh sách phần tử của trang hiện tại.
  final List<T> items;

  /// Số thứ tự trang hiện tại (bắt đầu từ 1).
  final int page;

  /// Số lượng bản ghi tối đa trên mỗi trang.
  final int limit;

  /// Tổng số bản ghi thỏa mãn điều kiện lọc.
  final int total;

  /// Tổng số trang có thể tải.
  final int totalPages;

  /// Kiểm tra còn trang tiếp theo để tải thêm hay không.
  bool get hasMore => page < totalPages;

  @override
  List<Object?> get props => [items, page, limit, total, totalPages];
}
