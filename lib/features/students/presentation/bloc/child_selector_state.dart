part of 'child_selector_bloc.dart';

final class ChildSelectorState extends Equatable {
  const ChildSelectorState({this.status = LoadStatus.initial, this.children = const [], this.selectedId, this.failure});

  final LoadStatus status;
  final List<StudentSummary> children;
  final String? selectedId;
  final Failure? failure;

  StudentSummary? get selected {
    for (final c in children) {
      if (c.id == selectedId) return c;
    }
    return null;
  }

  bool get hasMultiple => children.length > 1;

  ChildSelectorState copyWith({
    LoadStatus? status,
    List<StudentSummary>? children,
    String? selectedId,
    Failure? failure,
  }) {
    return ChildSelectorState(
      status: status ?? this.status,
      children: children ?? this.children,
      selectedId: selectedId ?? this.selectedId,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, children, selectedId, failure];
}
