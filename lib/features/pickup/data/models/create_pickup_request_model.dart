/// Mô hình dữ liệu yêu cầu tạo lịch đón trẻ (`POST /api/pickups`).
class CreatePickupRequestModel {
  const CreatePickupRequestModel({
    required this.studentId,
    required this.pickerId,
    required this.pickupDate,
    this.expectedPickupTime = '',
    this.note = '',
  });

  /// Mã định danh học sinh cần đăng ký đón.
  final String studentId;

  /// Mã định danh người đón trong `authorizedPickers`.
  final String pickerId;

  /// Ngày đón định dạng `YYYY-MM-DD`.
  final String pickupDate;

  /// Giờ đón dự kiến định dạng `HH:mm`.
  final String expectedPickupTime;

  /// Ghi chú dặn dò thêm của phụ huynh.
  final String note;

  /// Chuyển đổi sang bản đồ JSON gửi lên máy chủ.
  Map<String, dynamic> toJson() {
    final trimmedTime = expectedPickupTime.trim();
    final trimmedNote = note.trim();
    return {
      'studentId': studentId,
      'pickerId': pickerId,
      'pickupDate': pickupDate,
      if (trimmedTime.isNotEmpty) 'expectedPickupTime': trimmedTime,
      if (trimmedNote.isNotEmpty) 'note': trimmedNote,
    };
  }
}
