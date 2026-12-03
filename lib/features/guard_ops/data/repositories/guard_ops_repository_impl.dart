import '../../domain/repositories/guard_ops_repository.dart';
import 'guard_gate_ops_mixin.dart';
import 'guard_logs_safety_ops_mixin.dart';
import 'guard_ops_base.dart';

/// Triển khai [GuardOpsRepository] khớp 100% API `/guard/*`, `/pickups/*` và `/timekeeping/live-events`.
class GuardOpsRepositoryImpl extends GuardOpsBaseRepository
    with GuardGateOpsMixin, GuardLogsSafetyOpsMixin
    implements GuardOpsRepository {
  GuardOpsRepositoryImpl(super.api, {super.clock, super.random});
}
