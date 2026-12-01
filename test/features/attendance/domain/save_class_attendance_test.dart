import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';

class _MockRepo extends Mock implements AttendanceRepository {}

AttendanceRecord _rec(String id, String studentId, String status) =>
    AttendanceRecord(id: id, studentId: studentId, dateKey: '2026-11-30', rawStatus: status);

void main() {
  late _MockRepo repo;
  late SaveClassAttendance useCase;

  setUpAll(() => registerFallbackValue(AttendanceStatus.present));

  setUp(() {
    repo = _MockRepo();
    useCase = SaveClassAttendance(repo);
  });

  test('tách diff: tạo mới gọi bulk 1 lần, cập nhật gọi PUT tuần tự theo đúng thứ tự', () async {
    final callOrder = <String>[];
    when(
      () => repo.createBulk(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        changes: any(named: 'changes'),
      ),
    ).thenAnswer((_) async {
      callOrder.add('bulk');
      return Result.success([_rec('r1', 's1', 'present'), _rec('r2', 's2', 'late')]);
    });
    when(() => repo.update('r3', status: AttendanceStatus.absent, note: 'Ốm')).thenAnswer((_) async {
      callOrder.add('put-r3');
      return Result.success(_rec('r3', 's3', 'absent'));
    });
    when(() => repo.update('r4', status: AttendanceStatus.absentPermission, note: 'Phép')).thenAnswer((_) async {
      callOrder.add('put-r4');
      return Result.success(_rec('r4', 's4', 'absent_permission'));
    });

    final outcome = await useCase(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      changes: const [
        AttendanceChange(studentId: 's1', status: AttendanceStatus.present),
        AttendanceChange(studentId: 's2', status: AttendanceStatus.late),
        AttendanceChange(studentId: 's3', recordId: 'r3', status: AttendanceStatus.absent, note: 'Ốm'),
        AttendanceChange(studentId: 's4', recordId: 'r4', status: AttendanceStatus.absentPermission, note: 'Phép'),
      ],
    );

    expect(callOrder, ['bulk', 'put-r3', 'put-r4']);
    expect(outcome.allSucceeded, isTrue);
    expect(outcome.savedCount, 4);
    verify(
      () => repo.createBulk(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        changes: any(named: 'changes'),
      ),
    ).called(1);
  });

  test('partial failure: bulk bỏ qua bé đã có bản ghi, 1 PUT thành công và 1 PUT lỗi', () async {
    when(
      () => repo.createBulk(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        changes: any(named: 'changes'),
      ),
    ).thenAnswer((_) async => Result.success([_rec('r1', 's1', 'present')]));
    when(
      () => repo.update('r3', status: AttendanceStatus.late, note: ''),
    ).thenAnswer((_) async => Result.success(_rec('r3', 's3', 'late')));
    when(
      () => repo.update('r4', status: AttendanceStatus.absent, note: ''),
    ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi máy chủ')));

    final outcome = await useCase(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      changes: const [
        AttendanceChange(studentId: 's1', status: AttendanceStatus.present),
        AttendanceChange(studentId: 's2', status: AttendanceStatus.present),
        AttendanceChange(studentId: 's3', recordId: 'r3', status: AttendanceStatus.late),
        AttendanceChange(studentId: 's4', recordId: 'r4', status: AttendanceStatus.absent),
      ],
    );

    expect(outcome.allSucceeded, isFalse);
    expect(outcome.savedCount, 2);
    expect(outcome.failedCount, 2);
    expect(outcome.rows.firstWhere((r) => r.studentId == 's1').status, RowSaveStatus.saved);
    expect(outcome.rows.firstWhere((r) => r.studentId == 's2').status, RowSaveStatus.alreadyExists);
    expect(outcome.rows.firstWhere((r) => r.studentId == 's3').status, RowSaveStatus.saved);
    expect(outcome.rows.firstWhere((r) => r.studentId == 's4').status, RowSaveStatus.failed);
  });

  test('timeout thao tác ghi trả RowSaveStatus.unknown và không tự retry', () async {
    when(
      () => repo.createBulk(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        changes: any(named: 'changes'),
      ),
    ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));

    final outcome = await useCase(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      changes: const [AttendanceChange(studentId: 's1', status: AttendanceStatus.present)],
    );

    expect(outcome.hasUnknown, isTrue);
    expect(outcome.rows.single.status, RowSaveStatus.unknown);
    verify(
      () => repo.createBulk(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        changes: any(named: 'changes'),
      ),
    ).called(1);
  });
}
