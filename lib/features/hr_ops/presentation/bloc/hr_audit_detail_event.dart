import 'package:equatable/equatable.dart';

sealed class HrAuditDetailEvent extends Equatable {
  const HrAuditDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class HrAuditDetailRequested extends HrAuditDetailEvent {
  const HrAuditDetailRequested({required this.source, required this.id});

  final String source;
  final String id;

  @override
  List<Object?> get props => [source, id];
}

final class HrAuditHistoryRequested extends HrAuditDetailEvent {
  const HrAuditHistoryRequested({this.category});

  final String? category;

  @override
  List<Object?> get props => [category];
}
