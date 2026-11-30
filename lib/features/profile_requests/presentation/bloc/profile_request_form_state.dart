part of 'profile_request_form_bloc.dart';

/// Trạng thái màn tạo yêu cầu cập nhật hồ sơ (tải baseline + gửi diff).
final class ProfileRequestFormState extends Equatable {
  const ProfileRequestFormState({
    this.prefillStatus = LoadStatus.initial,
    this.studentId,
    this.baseline,
    this.prefillFailure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
  });

  final LoadStatus prefillStatus;
  final String? studentId;
  final StudentDetail? baseline;
  final Failure? prefillFailure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;

  ProfileRequestFormState copyWith({
    LoadStatus? prefillStatus,
    String? studentId,
    StudentDetail? baseline,
    bool clearBaseline = false,
    Failure? prefillFailure,
    bool clearPrefillFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
  }) {
    return ProfileRequestFormState(
      prefillStatus: prefillStatus ?? this.prefillStatus,
      studentId: studentId ?? this.studentId,
      baseline: clearBaseline ? null : (baseline ?? this.baseline),
      prefillFailure: clearPrefillFailure ? null : (prefillFailure ?? this.prefillFailure),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    );
  }

  @override
  List<Object?> get props => [prefillStatus, studentId, baseline, prefillFailure, submitStatus, submitFailure];
}
