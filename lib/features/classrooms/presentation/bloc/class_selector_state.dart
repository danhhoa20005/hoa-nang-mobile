part of 'class_selector_bloc.dart';

final class ClassSelectorState extends Equatable {
  const ClassSelectorState({
    this.status = LoadStatus.initial,
    this.classrooms = const [],
    this.selectedId,
    this.failure,
  });

  final LoadStatus status;
  final List<Classroom> classrooms;
  final String? selectedId;
  final Failure? failure;

  Classroom? get selected {
    for (final c in classrooms) {
      if (c.id == selectedId) return c;
    }
    return null;
  }

  bool get hasMultiple => classrooms.length > 1;

  ClassSelectorState copyWith({LoadStatus? status, List<Classroom>? classrooms, String? selectedId, Failure? failure}) {
    return ClassSelectorState(
      status: status ?? this.status,
      classrooms: classrooms ?? this.classrooms,
      selectedId: selectedId ?? this.selectedId,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, classrooms, selectedId, failure];
}
