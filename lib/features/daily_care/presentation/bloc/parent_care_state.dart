part of 'parent_care_bloc.dart';

final class ParentCareState extends Equatable {
  const ParentCareState({
    this.studentId,
    this.classroomId,
    this.status = LoadStatus.initial,
    this.classReports = const [],
    this.personalReports = const [],
    this.classFailure,
    this.personalFailure,
    this.filterDateKey,
    this.filterInitialized = false,
    this.lastUpdated,
    this.hasLoadedOnce = false,
  });

  final String? studentId;
  final String? classroomId;
  final LoadStatus status;
  final List<ClassCareReport> classReports;
  final List<StudentDailyReport> personalReports;

  /// Lỗi nguồn sổ lớp (độc lập với nguồn nhật ký riêng).
  final Failure? classFailure;

  /// Lỗi nguồn nhật ký riêng.
  final Failure? personalFailure;
  final String? filterDateKey;
  final bool filterInitialized;
  final DateTime? lastUpdated;
  final bool hasLoadedOnce;

  /// Lỗi tổng khi cả hai nguồn đều hỏng (dùng cho AppErrorState toàn trang).
  Failure? get failure => classFailure ?? personalFailure;

  List<CareDay> get timeline => studentId == null
      ? const []
      : buildCareTimeline(studentId: studentId!, classReports: classReports, personalReports: personalReports);

  List<CareDay> get visibleDays {
    final all = timeline;
    if (filterDateKey == null) return all;
    return all.where((d) => d.dateKey == filterDateKey).toList(growable: false);
  }

  ParentCareState copyWith({
    LoadStatus? status,
    List<ClassCareReport>? classReports,
    List<StudentDailyReport>? personalReports,
    Failure? Function()? classFailure,
    Failure? Function()? personalFailure,
    String? Function()? filterDateKey,
    bool? filterInitialized,
    DateTime? lastUpdated,
    bool? hasLoadedOnce,
  }) {
    return ParentCareState(
      studentId: studentId,
      classroomId: classroomId,
      status: status ?? this.status,
      classReports: classReports ?? this.classReports,
      personalReports: personalReports ?? this.personalReports,
      classFailure: classFailure == null ? this.classFailure : classFailure(),
      personalFailure: personalFailure == null ? this.personalFailure : personalFailure(),
      filterDateKey: filterDateKey == null ? this.filterDateKey : filterDateKey(),
      filterInitialized: filterInitialized ?? this.filterInitialized,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
    );
  }

  @override
  List<Object?> get props => [
    studentId,
    classroomId,
    status,
    classReports,
    personalReports,
    classFailure,
    personalFailure,
    filterDateKey,
    filterInitialized,
    lastUpdated,
    hasLoadedOnce,
  ];
}
