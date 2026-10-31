import 'package:equatable/equatable.dart';

/// Thực thể Người được ủy quyền đón trẻ (`authorizedPickers` trong `StudentSchema`).
///
/// Lưu ý hợp đồng API (`studentCoreService.js`):
/// - Với `parent`: có trường `id` (`_id`) dùng để gửi `pickerId` khi tạo lịch đón, ẩn `identityCard`.
/// - Với `teacher`: chỉ trả những người đón có `isActive != false`.
class AuthorizedPicker extends Equatable {
  const AuthorizedPicker({
    this.id = '',
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
    this.isActive = true,
  });

  /// Mã `_id` của người đón trong mảng `authorizedPickers` (có khi role là `parent`).
  final String id;

  /// Họ và tên người được phép đón.
  final String fullName;

  /// Số điện thoại liên hệ.
  final String phone;

  /// Mối quan hệ với trẻ (ví dụ: Bố, Mẹ, Ông, Bà, Cô, Chú).
  final String relationship;

  /// Đường dẫn ảnh đối chiếu HTTPS (nếu có).
  final String photoUrl;

  /// Loại phương tiện (ví dụ: Xe máy, Ô tô).
  final String vehicleType;

  /// Biển số xe đăng ký.
  final String vehiclePlate;

  /// Trạng thái còn hiệu lực ủy quyền đón trẻ.
  final bool isActive;

  @override
  List<Object?> get props => [
    id,
    fullName,
    phone,
    relationship,
    photoUrl,
    vehicleType,
    vehiclePlate,
    isActive,
  ];
}
