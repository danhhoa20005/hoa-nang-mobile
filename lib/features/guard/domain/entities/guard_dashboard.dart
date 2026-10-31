import 'package:equatable/equatable.dart';
import 'guard_visitor.dart';
import 'security_incident.dart';

/// Tổng quan ca trực cổng của Bảo vệ (`GET /api/guard/dashboard`).
class GuardDashboardData extends Equatable {
  const GuardDashboardData({
    required this.date,
    required this.visitorsInsideCount,
    required this.openIncidentsCount,
    required this.visitorsInside,
    required this.incidents,
  });

  final String date;
  final int visitorsInsideCount;
  final int openIncidentsCount;
  final List<GuardVisitor> visitorsInside;
  final List<SecurityIncidentItem> incidents;

  @override
  List<Object?> get props => [
    date,
    visitorsInsideCount,
    openIncidentsCount,
    visitorsInside,
    incidents,
  ];
}
