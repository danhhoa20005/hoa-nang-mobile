part of 'child_selector_bloc.dart';

final class ChildSelectorState extends Equatable {
  const ChildSelectorState({
    this.status = LoadStatus.initial,
    this.children = const [],
    this.selectedId,
    this.failure,
    this.authorizationRevision = 0,
  });

  final LoadStatus status;
  final List<StudentSummary> children;
  final String? selectedId;
  final Failure? failure;

  /// Tăng khi quyền con cần xác minh lại; ngăn scope cũ được xác nhận trong lúc event mới đang chờ.
  final int authorizationRevision;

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
    int? authorizationRevision,
  }) {
    return ChildSelectorState(
      status: status ?? this.status,
      children: children ?? this.children,
      selectedId: selectedId ?? this.selectedId,
      failure: failure,
      authorizationRevision: authorizationRevision ?? this.authorizationRevision,
    );
  }

  @override
  List<Object?> get props => [status, children, selectedId, failure, authorizationRevision];
}
