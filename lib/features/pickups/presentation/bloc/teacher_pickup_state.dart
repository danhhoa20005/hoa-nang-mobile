part of 'teacher_pickup_bloc.dart';

final class TeacherPickupState extends Equatable {
  const TeacherPickupState({
    this.classroomId,
    this.selectedDate = '',
    this.status = LoadStatus.initial,
    this.classRoster,
    this.filter = PickupRosterFilter.waiting,
    this.searchQuery = '',
    this.failure,
    this.lastUpdated,
    this.actionStatus = SubmitStatus.idle,
    this.actionFailure,
    this.actionMessage,
    this.pendingAbsentRequest,
    this.absentConflictMessage,
    this.needsVerificationReload = false,
    this.conflictReloaded = false,
  });

  final String? classroomId;

  /// Ngày đang xem `yyyy-MM-dd` (rỗng = mặc định ngày hôm nay).
  final String selectedDate;
  final LoadStatus status;
  final PickupClassRoster? classRoster;
  final PickupRosterFilter filter;
  final String searchQuery;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus actionStatus;
  final Failure? actionFailure;
  final String? actionMessage;

  /// Yêu cầu đang chờ giáo viên xác nhận bàn giao ngoại lệ khi server trả 409 vắng.
  final TeacherHandoverRequest? pendingAbsentRequest;
  final String? absentConflictMessage;

  /// `true` khi lỗi mạng/timeout trên thao tác bàn giao/hoàn tác — cần tải lại để kiểm tra.
  final bool needsVerificationReload;

  /// `true` khi 409 không phải ngoại lệ vắng (vd: đã bàn giao trên thiết bị khác) và roster tự tải lại.
  final bool conflictReloaded;

  /// Khóa ngày hiệu lực `yyyy-MM-dd` đang xem (giữ nguyên nhãn ngày của `classRoster` khi đã bước qua nửa đêm).
  String effectiveDateKey([String? fallbackToday]) {
    if (selectedDate.isNotEmpty) return selectedDate;
    final rosterDate = classRoster?.pickupDate ?? '';
    if (rosterDate.isNotEmpty) return rosterDate;
    return fallbackToday ?? SchoolTime.todayKey();
  }

  /// `true` khi `classRoster` đang giữ dữ liệu của ngày cũ so với ngày hiện tại của trường (`UTC+7`, `HN9-005`).
  bool isStaleRosterDate([String? todayKey]) {
    final today = todayKey ?? SchoolTime.todayKey();
    return classRoster != null && classRoster!.pickupDate.isNotEmpty && classRoster!.pickupDate != today;
  }

  /// `true` khi giáo viên chọn ngày khác hôm nay HOẶC dữ liệu mặc định "hôm nay" đã bước qua nửa đêm chưa tải lại.
  bool isReadOnlyDate([String? todayKey]) {
    final today = todayKey ?? SchoolTime.todayKey();
    return (selectedDate.isNotEmpty && selectedDate != today) || isStaleRosterDate(today);
  }

  /// Điều kiện bất biến cho phép thao tác bàn giao, hoàn tác và xác thực mã đón (`HN9-002`, `HN9-005`).
  bool canMutate([String? todayKey]) {
    final today = todayKey ?? SchoolTime.todayKey();
    return classroomId != null &&
        classroomId!.isNotEmpty &&
        classRoster != null &&
        status.hasContent &&
        status != LoadStatus.loading &&
        actionStatus != SubmitStatus.submitting &&
        !needsVerificationReload &&
        !isReadOnlyDate(today);
  }

  List<PickupRosterItem> get roster => classRoster?.roster ?? const [];
  PickupRosterSummary get summary => classRoster?.summary ?? const PickupRosterSummary();

  /// Nguồn sự thật thống nhất cho cả thẻ thống kê và chip lọc (HN-R06):
  /// phân hoạch rời nhau `waiting + unmarked + departed + absent == roster.length`.
  int get totalCount => roster.isNotEmpty ? roster.length : summary.totalStudents;
  int get presentCount => roster.isNotEmpty ? roster.where((i) => i.isPresent).length : summary.presentCount;
  int get waitingCount => roster.isNotEmpty ? countFor(PickupRosterFilter.waiting) : summary.waitingCount;
  int get unmarkedCount => countFor(PickupRosterFilter.unmarked);
  int get departedCount => roster.isNotEmpty ? countFor(PickupRosterFilter.departed) : summary.departedCount;
  int get absentCount => countFor(PickupRosterFilter.absent);

  int countFor(PickupRosterFilter target) => roster.where((i) => _matchesFilter(i, target)).length;

  List<PickupRosterItem> get visibleRoster {
    final q = searchQuery.trim().toLowerCase();
    return roster
        .where((item) {
          if (!_matchesFilter(item, filter)) return false;
          if (q.isEmpty) return true;
          return item.fullName.toLowerCase().contains(q) || item.studentCode.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  PickupRosterItem? findStudent(String studentId) {
    for (final item in roster) {
      if (item.studentId == studentId) return item;
    }
    return null;
  }

  static bool _matchesFilter(PickupRosterItem item, PickupRosterFilter target) => switch (target) {
    PickupRosterFilter.waiting => !item.departed && item.isPresent,
    PickupRosterFilter.unmarked => !item.departed && item.isUnmarked,
    PickupRosterFilter.departed => item.departed,
    PickupRosterFilter.absent => !item.departed && item.isAbsent,
  };

  TeacherPickupState copyWith({
    String? selectedDate,
    LoadStatus? status,
    PickupClassRoster? Function()? classRoster,
    PickupRosterFilter? filter,
    String? searchQuery,
    Failure? Function()? failure,
    DateTime? lastUpdated,
    SubmitStatus? actionStatus,
    Failure? Function()? actionFailure,
    String? Function()? actionMessage,
    TeacherHandoverRequest? Function()? pendingAbsentRequest,
    String? Function()? absentConflictMessage,
    bool? needsVerificationReload,
    bool? conflictReloaded,
  }) {
    return TeacherPickupState(
      classroomId: classroomId,
      selectedDate: selectedDate ?? this.selectedDate,
      status: status ?? this.status,
      classRoster: classRoster == null ? this.classRoster : classRoster(),
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      failure: failure == null ? this.failure : failure(),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      actionStatus: actionStatus ?? this.actionStatus,
      actionFailure: actionFailure == null ? this.actionFailure : actionFailure(),
      actionMessage: actionMessage == null ? this.actionMessage : actionMessage(),
      pendingAbsentRequest: pendingAbsentRequest == null ? this.pendingAbsentRequest : pendingAbsentRequest(),
      absentConflictMessage: absentConflictMessage == null ? this.absentConflictMessage : absentConflictMessage(),
      needsVerificationReload: needsVerificationReload ?? this.needsVerificationReload,
      conflictReloaded: conflictReloaded ?? this.conflictReloaded,
    );
  }

  @override
  List<Object?> get props => [
    classroomId,
    selectedDate,
    status,
    classRoster,
    filter,
    searchQuery,
    failure,
    lastUpdated,
    actionStatus,
    actionFailure,
    actionMessage,
    pendingAbsentRequest,
    absentConflictMessage,
    needsVerificationReload,
    conflictReloaded,
  ];
}
