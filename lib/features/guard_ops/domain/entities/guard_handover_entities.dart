import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

/// Ca trực bàn giao (`morning | afternoon | evening`).
enum GuardShiftName {
  morning('morning'),
  afternoon('afternoon'),
  evening('evening');

  const GuardShiftName(this.apiValue);

  final String apiValue;

  String get label => switch (this) {
    GuardShiftName.morning => PureL10n.pGuardShiftMorning(),
    GuardShiftName.afternoon => PureL10n.pGuardShiftAfternoon(),
    GuardShiftName.evening => PureL10n.pGuardShiftEvening(),
  };

  static GuardShiftName fromApi(String? value) => switch (value) {
    'afternoon' => GuardShiftName.afternoon,
    'evening' => GuardShiftName.evening,
    _ => GuardShiftName.morning,
  };
}

/// Nhân sự có thể nhận bàn giao ca trực (`GET /guard/receivers`).
class GuardReceiver extends Equatable {
  const GuardReceiver({required this.id, required this.name, this.role = ''});

  final String id;
  final String name;
  final String role;

  @override
  List<Object?> get props => [id, name, role];
}

/// Khách còn trong trường đính kèm trên biên bản bàn giao ca.
class HandoverVisitorSnapshot extends Equatable {
  const HandoverVisitorSnapshot({this.visitorId = '', this.fullName = '', this.hostName = ''});

  final String visitorId;
  final String fullName;
  final String hostName;

  @override
  List<Object?> get props => [visitorId, fullName, hostName];
}

/// Sự cố còn tồn đính kèm trên biên bản bàn giao ca.
class HandoverIncidentSnapshot extends Equatable {
  const HandoverIncidentSnapshot({this.incidentId = '', this.location = '', this.description = '', this.status = ''});

  final String incidentId;
  final String location;
  final String description;
  final String status;

  @override
  List<Object?> get props => [incidentId, location, description, status];
}

/// Biên bản bàn giao ca trực (`GET /guard/handovers`).
///
/// NOTE: Backend lược bỏ `childrenSnapshot` & `childrenRemaining` với vai trò `guard`.
class GuardShiftHandover extends Equatable {
  const GuardShiftHandover({
    required this.id,
    required this.handoverDate,
    required this.shiftName,
    required this.receiverName,
    required this.status,
    this.receiverId = '',
    this.handedOverBy = '',
    this.handedOverByName = '',
    this.handedOverAt,
    this.acceptedAt,
    this.acceptanceNote = '',
    this.visitorsRemaining = 0,
    this.openIncidents = 0,
    this.childrenRemaining,
    this.visitorsSnapshot = const [],
    this.incidentsSnapshot = const [],
    this.keysAndEquipment = '',
    this.notes = '',
  });

  final String id;
  final String handoverDate;
  final GuardShiftName shiftName;
  final String receiverId;
  final String receiverName;
  final String status;
  final String handedOverBy;
  final String handedOverByName;
  final DateTime? handedOverAt;
  final DateTime? acceptedAt;
  final String acceptanceNote;
  final int visitorsRemaining;
  final int openIncidents;
  final int? childrenRemaining;
  final List<HandoverVisitorSnapshot> visitorsSnapshot;
  final List<HandoverIncidentSnapshot> incidentsSnapshot;
  final String keysAndEquipment;
  final String notes;

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';

  /// Chỉ người nhận được chỉ định (và không phải người bàn giao) mới được xác nhận nhận ca.
  bool canAcceptBy(String currentUserId) =>
      isPending && currentUserId.isNotEmpty && receiverId == currentUserId && handedOverBy != currentUserId;

  @override
  List<Object?> get props => [
    id,
    handoverDate,
    shiftName,
    receiverId,
    receiverName,
    status,
    handedOverBy,
    handedOverByName,
    handedOverAt,
    acceptedAt,
    acceptanceNote,
    visitorsRemaining,
    openIncidents,
    childrenRemaining,
    visitorsSnapshot,
    incidentsSnapshot,
    keysAndEquipment,
    notes,
  ];
}
