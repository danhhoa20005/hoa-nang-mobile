import 'package:equatable/equatable.dart';

/// Giới hạn độ dài mỗi trường sổ chăm sóc (khớp backend `slice(0, 1000)`).
const int kCareFieldMaxLength = 1000;

/// Bốn mục nội dung chung của một ngày chăm sóc.
class CareContent extends Equatable {
  const CareContent({this.activities = '', this.meals = '', this.sleep = '', this.health = ''});

  final String activities;
  final String meals;
  final String sleep;
  final String health;

  bool get isEmpty =>
      activities.trim().isEmpty && meals.trim().isEmpty && sleep.trim().isEmpty && health.trim().isEmpty;

  /// Có trường vượt giới hạn — chặn gửi thay vì để server cắt bớt âm thầm.
  bool get exceedsLimit => [activities, meals, sleep, health].any((v) => v.trim().length > kCareFieldMaxLength);

  CareContent copyWith({String? activities, String? meals, String? sleep, String? health}) => CareContent(
    activities: activities ?? this.activities,
    meals: meals ?? this.meals,
    sleep: sleep ?? this.sleep,
    health: health ?? this.health,
  );

  CareContent get trimmed =>
      CareContent(activities: activities.trim(), meals: meals.trim(), sleep: sleep.trim(), health: health.trim());

  @override
  List<Object?> get props => [activities, meals, sleep, health];
}

/// Lưu ý riêng cho một trẻ trong sổ lớp.
class StudentCareNote extends Equatable {
  const StudentCareNote({required this.studentId, required this.note, this.studentName = ''});

  final String studentId;
  final String studentName;
  final String note;

  @override
  List<Object?> get props => [studentId, studentName, note];
}

/// Sổ chăm sóc chung của lớp trong một ngày.
class ClassCareReport extends Equatable {
  const ClassCareReport({
    required this.id,
    required this.classroomId,
    required this.dateKey,
    required this.content,
    this.className = '',
    this.studentNotes = const [],
    this.recordedByName = '',
    this.sentAt,
  });

  final String id;
  final String classroomId;
  final String className;

  /// Ngày nghiệp vụ `yyyy-MM-dd`.
  final String dateKey;
  final CareContent content;
  final List<StudentCareNote> studentNotes;
  final String recordedByName;
  final DateTime? sentAt;

  /// SECURITY: chỉ trả lưu ý gắn ĐÚNG [studentId]; không bao giờ hiển thị lưu ý
  /// của trẻ khác dù server đã lọc (phòng thủ nhiều lớp).
  StudentCareNote? noteFor(String studentId) {
    for (final n in studentNotes) {
      if (n.studentId == studentId && n.note.trim().isNotEmpty) return n;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, classroomId, className, dateKey, content, studentNotes, recordedByName, sentAt];
}

/// Nhật ký riêng của một trẻ trong một ngày.
class StudentDailyReport extends Equatable {
  const StudentDailyReport({
    required this.id,
    required this.dateKey,
    required this.content,
    this.recordedByName = '',
    this.sentAt,
  });

  final String id;
  final String dateKey;
  final CareContent content;
  final String recordedByName;
  final DateTime? sentAt;

  @override
  List<Object?> get props => [id, dateKey, content, recordedByName, sentAt];
}

/// Một ngày trên timeline sổ bé (phụ huynh): gộp sổ lớp + nhật ký riêng.
class CareDay extends Equatable {
  const CareDay({required this.dateKey, this.classReport, this.privateNote, this.personal});

  final String dateKey;
  final ClassCareReport? classReport;
  final StudentCareNote? privateNote;
  final StudentDailyReport? personal;

  @override
  List<Object?> get props => [dateKey, classReport, privateNote, personal];
}

/// Bản nháp sổ lớp giáo viên đang soạn.
class CareReportDraft extends Equatable {
  const CareReportDraft({
    required this.classroomId,
    required this.dateKey,
    this.content = const CareContent(),
    this.notes = const {},
  });

  final String classroomId;
  final String dateKey;
  final CareContent content;

  /// studentId → lưu ý riêng. Khóa là ID nên mỗi lưu ý gắn đúng một trẻ.
  final Map<String, String> notes;

  /// Danh sách lưu ý không rỗng, mỗi trẻ tối đa một mục (server từ chối trùng).
  List<StudentCareNote> get nonEmptyNotes => [
    for (final e in notes.entries)
      if (e.value.trim().isNotEmpty) StudentCareNote(studentId: e.key, note: e.value.trim()),
  ];

  bool get hasContent => !content.isEmpty || nonEmptyNotes.isNotEmpty;

  bool get exceedsLimit => content.exceedsLimit || notes.values.any((v) => v.trim().length > kCareFieldMaxLength);

  /// So sánh nội dung thực (bỏ khoảng trắng, bỏ lưu ý rỗng) để biết có thay đổi chưa lưu.
  bool sameContentAs(CareReportDraft other) {
    if (content.trimmed != other.content.trimmed) return false;
    final a = {for (final n in nonEmptyNotes) n.studentId: n.note};
    final b = {for (final n in other.nonEmptyNotes) n.studentId: n.note};
    return a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
  }

  CareReportDraft copyWith({CareContent? content, Map<String, String>? notes}) => CareReportDraft(
    classroomId: classroomId,
    dateKey: dateKey,
    content: content ?? this.content,
    notes: notes ?? this.notes,
  );

  @override
  List<Object?> get props => [classroomId, dateKey, content, notes];
}

/// Trường nội dung có thể sửa trên form.
enum CareField { activities, meals, sleep, health }

extension CareContentField on CareContent {
  String valueOf(CareField field) => switch (field) {
    CareField.activities => activities,
    CareField.meals => meals,
    CareField.sleep => sleep,
    CareField.health => health,
  };

  CareContent withField(CareField field, String value) => switch (field) {
    CareField.activities => copyWith(activities: value),
    CareField.meals => copyWith(meals: value),
    CareField.sleep => copyWith(sleep: value),
    CareField.health => copyWith(health: value),
  };
}
