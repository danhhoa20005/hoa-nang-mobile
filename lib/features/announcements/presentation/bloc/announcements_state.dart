part of 'announcements_bloc.dart';

final class AnnouncementsState extends Equatable {
  const AnnouncementsState({
    this.status = LoadStatus.initial,
    this.classroomId,
    this.childClassroomId,
    this.filterByChildClass = true,
    this.items = const [],
    this.careReportDateKeys = const <String>{},
    this.visibleCount = defaultPageSize,
    this.failure,
    this.lastUpdated,
  });

  static const int defaultPageSize = 10;

  final LoadStatus status;
  final String? classroomId;
  final String? childClassroomId;
  final bool filterByChildClass;
  final List<Announcement> items;

  /// Tập hợp các ngày `yyyy-MM-dd` của lớp bé đã có báo cáo Sổ bé (`35.1`).
  final Set<String> careReportDateKeys;

  /// Số lượng thông báo đang hiển thị trên giao diện (`36.2`).
  final int visibleCount;
  final Failure? failure;
  final DateTime? lastUpdated;

  ScopeKey get scope => ScopeKey([classroomId, childClassroomId, filterByChildClass]);

  List<Announcement> get visibleItems => items.length <= visibleCount ? items : items.sublist(0, visibleCount);

  bool get hasMoreVisible => items.length > visibleCount;

  AnnouncementsState copyWith({
    LoadStatus? status,
    String? classroomId,
    bool clearClassroomId = false,
    String? childClassroomId,
    bool clearChildClassroomId = false,
    bool? filterByChildClass,
    List<Announcement>? items,
    Set<String>? careReportDateKeys,
    int? visibleCount,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    return AnnouncementsState(
      status: status ?? this.status,
      classroomId: clearClassroomId ? null : (classroomId ?? this.classroomId),
      childClassroomId: clearChildClassroomId ? null : (childClassroomId ?? this.childClassroomId),
      filterByChildClass: filterByChildClass ?? this.filterByChildClass,
      items: items ?? this.items,
      careReportDateKeys: careReportDateKeys ?? this.careReportDateKeys,
      visibleCount: visibleCount ?? this.visibleCount,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    status,
    classroomId,
    childClassroomId,
    filterByChildClass,
    items,
    careReportDateKeys,
    visibleCount,
    failure,
    lastUpdated,
  ];
}
