import '../../domain/entities/authorized_picker.dart';

/// Mô hình dữ liệu ánh xạ người được ủy quyền đón trẻ (`authorizedPickers`).
class AuthorizedPickerModel {
  const AuthorizedPickerModel({
    this.id = '',
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final String phone;
  final String relationship;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;
  final bool isActive;

  factory AuthorizedPickerModel.fromJson(Map<String, dynamic> json) {
    return AuthorizedPickerModel(
      id: (json['_id'] ?? json['pickerId'] ?? json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString().trim(),
      phone: (json['phone'] ?? '').toString(),
      relationship: (json['relationship'] ?? '').toString(),
      photoUrl: (json['photoURL'] ?? json['photoUrl'] ?? '').toString(),
      vehicleType: (json['vehicleType'] ?? '').toString(),
      vehiclePlate: (json['vehiclePlate'] ?? '').toString(),
      isActive: json['isActive'] != false,
    );
  }

  AuthorizedPicker toEntity() {
    return AuthorizedPicker(
      id: id,
      fullName: fullName,
      phone: phone,
      relationship: relationship,
      photoUrl: photoUrl,
      vehicleType: vehicleType,
      vehiclePlate: vehiclePlate,
      isActive: isActive,
    );
  }
}
