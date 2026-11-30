part of 'create_pickup_bloc.dart';

final class CreatePickupState extends Equatable {
  const CreatePickupState({
    this.studentId,
    this.loadStatus = LoadStatus.initial,
    this.pickers = const [],
    this.loadFailure,
    this.selectedPickerId,
    this.pickupDate = '',
    this.expectedPickupTime,
    this.note = '',
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.createdRecord,
  });

  final String? studentId;
  final LoadStatus loadStatus;
  final List<AuthorizedPicker> pickers;
  final Failure? loadFailure;
  final String? selectedPickerId;
  final String pickupDate;
  final String? expectedPickupTime;
  final String note;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final PickupRecord? createdRecord;

  bool get canSubmit =>
      loadStatus == LoadStatus.success &&
      (selectedPickerId?.isNotEmpty ?? false) &&
      pickupDate.isNotEmpty &&
      note.trim().length <= kPickupNoteMaxLength &&
      submitStatus != SubmitStatus.submitting;

  CreatePickupState copyWith({
    LoadStatus? loadStatus,
    List<AuthorizedPicker>? pickers,
    Failure? Function()? loadFailure,
    String? Function()? selectedPickerId,
    String? pickupDate,
    String? Function()? expectedPickupTime,
    String? note,
    SubmitStatus? submitStatus,
    Failure? Function()? submitFailure,
    PickupRecord? Function()? createdRecord,
  }) {
    return CreatePickupState(
      studentId: studentId,
      loadStatus: loadStatus ?? this.loadStatus,
      pickers: pickers ?? this.pickers,
      loadFailure: loadFailure == null ? this.loadFailure : loadFailure(),
      selectedPickerId: selectedPickerId == null ? this.selectedPickerId : selectedPickerId(),
      pickupDate: pickupDate ?? this.pickupDate,
      expectedPickupTime: expectedPickupTime == null ? this.expectedPickupTime : expectedPickupTime(),
      note: note ?? this.note,
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: submitFailure == null ? this.submitFailure : submitFailure(),
      createdRecord: createdRecord == null ? this.createdRecord : createdRecord(),
    );
  }

  @override
  List<Object?> get props => [
    studentId,
    loadStatus,
    pickers,
    loadFailure,
    selectedPickerId,
    pickupDate,
    expectedPickupTime,
    note,
    submitStatus,
    submitFailure,
    createdRecord,
  ];
}
