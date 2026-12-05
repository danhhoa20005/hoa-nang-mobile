import 'package:equatable/equatable.dart';

/// Tóm tắt điểm danh hôm nay của bé cho trang chủ phụ huynh.
class TodayAttendance extends Equatable {
  const TodayAttendance({this.status, this.checkInTime, this.checkOutTime, this.note = '', this.recordedByName = ''});

  /// present | late | absent | absent_permission | null.
  final String? status;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String note;
  final String recordedByName;

  @override
  List<Object?> get props => [status, checkInTime, checkOutTime, note, recordedByName];
}

/// Tóm tắt sổ chăm sóc hôm nay của lớp kèm lưu ý riêng của bé (nếu có).
class TodayCareSummary extends Equatable {
  const TodayCareSummary({
    required this.dateKey,
    this.activities = '',
    this.meals = '',
    this.sleep = '',
    this.health = '',
    this.privateNote = '',
    this.recordedByName = '',
    this.sentAt,
  });

  final String dateKey;
  final String activities;
  final String meals;
  final String sleep;
  final String health;
  final String privateNote;
  final String recordedByName;
  final DateTime? sentAt;

  bool get hasContent =>
      activities.isNotEmpty || meals.isNotEmpty || sleep.isNotEmpty || health.isNotEmpty || privateNote.isNotEmpty;

  @override
  List<Object?> get props => [dateKey, activities, meals, sleep, health, privateNote, recordedByName, sentAt];
}

/// Tóm tắt các món chính trong thực đơn hôm nay.
class TodayMenuSummary extends Equatable {
  const TodayMenuSummary({
    this.breakfast = '',
    this.lunch = '',
    this.afternoonSnack = '',
    this.totalCalories = 0,
    this.className = '',
    this.isWeekPublished = true,
  });

  final String breakfast;
  final String lunch;
  final String afternoonSnack;
  final int totalCalories;
  final String className;
  final bool isWeekPublished;

  bool get hasDishes => breakfast.isNotEmpty || lunch.isNotEmpty || afternoonSnack.isNotEmpty;

  @override
  List<Object?> get props => [breakfast, lunch, afternoonSnack, totalCalories, className, isWeekPublished];
}

/// Tổng hợp học phí còn phải đóng của bé (chỉ đọc).
class TuitionDueSummary extends Equatable {
  const TuitionDueSummary({
    required this.totalRemaining,
    required this.unpaidCount,
    required this.totalInvoices,
    this.nearestDueDate,
  });

  final int totalRemaining;
  final int unpaidCount;
  final int totalInvoices;
  final DateTime? nearestDueDate;

  bool get hasDue => unpaidCount > 0 && totalRemaining > 0;

  @override
  List<Object?> get props => [totalRemaining, unpaidCount, totalInvoices, nearestDueDate];
}

/// Thông báo lớp mới nhất hiển thị rút gọn trên trang chủ.
class HomeAnnouncementItem extends Equatable {
  const HomeAnnouncementItem({
    required this.id,
    required this.title,
    required this.content,
    this.className = '',
    this.createdByName = '',
    this.publishedAt,
  });

  final String id;
  final String title;
  final String content;
  final String className;
  final String createdByName;
  final DateTime? publishedAt;

  @override
  List<Object?> get props => [id, title, content, className, createdByName, publishedAt];
}
