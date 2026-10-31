import 'package:equatable/equatable.dart';

/// Tập hợp sự kiện của [ProfileChangeBloc] quản lý yêu cầu chỉnh sửa hồ sơ con (`P1-02`).
sealed class ProfileChangeEvent extends Equatable {
  const ProfileChangeEvent();

  @override
  List<Object?> get props => const [];
}

/// Sự kiện tải danh sách các yêu cầu chỉnh sửa hồ sơ của học sinh:
/// - (1) Nguồn kích hoạt: Khởi tạo [ProfileChangeListPage] hoặc kéo làm mới tại [ProfileChangeListForm].
/// - (2) Dữ liệu truyền vào: Mã học sinh [studentId] cần tra cứu.
/// - (3) Trạng thái/UseCase thực thi: Tăng `requestGeneration`, gọi [GetProfileChangeRequestsUseCase].
final class ProfileChangeRequestsRequested extends ProfileChangeEvent {
  const ProfileChangeRequestsRequested({required this.studentId});

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Sự kiện gửi yêu cầu chỉnh sửa thông tin hồ sơ học sinh:
/// - (1) Nguồn kích hoạt: Người dùng bấm nút Gửi yêu cầu trên [CreateProfileChangeForm] sau khi xác nhận hộp thoại.
/// - (2) Dữ liệu truyền vào: Mã học sinh [studentId] và các trường thay đổi (`address`, `allergies`, `disease`, `emergencyContact`).
/// - (3) Trạng thái/UseCase thực thi: Kiểm tra ít nhất 1 trường thay đổi, chặn bấm trùng bằng `isSubmitting`, gọi [CreateProfileChangeRequestUseCase].
final class ProfileChangeRequestSubmitted extends ProfileChangeEvent {
  const ProfileChangeRequestSubmitted({
    required this.studentId,
    required this.address,
    required this.allergies,
    required this.disease,
    required this.emergencyContact,
  });

  final String studentId;
  final String address;
  final String allergies;
  final String disease;
  final String emergencyContact;

  @override
  List<Object?> get props => [
    studentId,
    address,
    allergies,
    disease,
    emergencyContact,
  ];
}
