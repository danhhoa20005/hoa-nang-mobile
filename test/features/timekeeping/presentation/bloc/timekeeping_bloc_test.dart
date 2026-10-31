import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/timekeeping/domain/entities/timekeeping_record.dart';
import 'package:hoa_nang_mobile/features/timekeeping/domain/repositories/timekeeping_repository.dart';
import 'package:hoa_nang_mobile/features/timekeeping/domain/usecases/create_timekeeping_correction_usecase.dart';
import 'package:hoa_nang_mobile/features/timekeeping/domain/usecases/get_my_timekeeping_usecase.dart';
import 'package:hoa_nang_mobile/features/timekeeping/domain/usecases/manual_check_in_usecase.dart';
import 'package:hoa_nang_mobile/features/timekeeping/presentation/bloc/timekeeping_bloc.dart';
import 'package:hoa_nang_mobile/features/timekeeping/presentation/bloc/timekeeping_event.dart';
import 'package:hoa_nang_mobile/features/timekeeping/presentation/bloc/timekeeping_state.dart';

class _FakeTimekeepingRepository implements TimekeepingRepository {
  @override
  Future<MyTimekeepingOverview> getMyTimekeeping() async {
    return MyTimekeepingOverview(
      records: [
        StaffAttendanceRecord(
          id: 'tk-1',
          workDate: '2026-10-30',
          checkInTime: DateTime(2026, 10, 30, 7, 15),
          shiftName: 'Ca hành chính',
          lateMinutes: 0,
        ),
      ],
      corrections: const [
        TimekeepingCorrection(
          id: 'corr-1',
          workDate: '2026-10-28',
          reason: 'Quên chấm công do đón trẻ sớm tại sảnh chính',
          status: 'pending',
        ),
      ],
    );
  }

  @override
  Future<StaffAttendanceRecord> manualCheckIn({String note = ''}) async {
    return StaffAttendanceRecord(
      id: 'tk-2',
      workDate: '2026-10-30',
      checkInTime: DateTime(2026, 10, 30, 7, 20),
      shiftName: 'Ca sáng',
      note: note,
    );
  }

  @override
  Future<TimekeepingCorrection> createCorrectionRequest({
    required String workDate,
    required String reason,
    String? requestedCheckInTime,
    String? requestedCheckOutTime,
  }) async {
    return TimekeepingCorrection(
      id: 'corr-2',
      workDate: workDate,
      reason: reason,
      status: 'pending',
    );
  }
}

void main() {
  late _FakeTimekeepingRepository repository;

  setUp(() {
    repository = _FakeTimekeepingRepository();
  });

  TimekeepingBloc buildBloc() => TimekeepingBloc(
    getMyTimekeepingUseCase: GetMyTimekeepingUseCase(repository),
    manualCheckInUseCase: ManualCheckInUseCase(repository),
    createCorrectionUseCase: CreateTimekeepingCorrectionUseCase(repository),
  );

  group('TimekeepingBloc', () {
    blocTest<TimekeepingBloc, TimekeepingState>(
      'tải danh sách công cá nhân và đơn chấm công bù khi phát MyTimekeepingRequested',
      build: buildBloc,
      act: (bloc) => bloc.add(const MyTimekeepingRequested()),
      expect: () => [
        isA<TimekeepingState>()
            .having((s) => s.status, 'status', TimekeepingStatus.loading)
            .having((s) => s.requestGeneration, 'requestGeneration', 1),
        isA<TimekeepingState>()
            .having((s) => s.status, 'status', TimekeepingStatus.success)
            .having((s) => s.records.length, 'records.length', 1)
            .having((s) => s.corrections.length, 'corrections.length', 1),
      ],
    );

    blocTest<TimekeepingBloc, TimekeepingState>(
      'chấm công thủ công vào ca thành công khi phát ManualCheckInSubmitted',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const ManualCheckInSubmitted(note: 'Trực đón trẻ ca sáng')),
      expect: () => [
        isA<TimekeepingState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          isTrue,
        ),
        isA<TimekeepingState>()
            .having((s) => s.isSubmitting, 'isSubmitting', isFalse)
            .having((s) => s.records.length, 'records.length', 1)
            .having(
              (s) => s.actionMessage,
              'actionMessage',
              contains('ghi nhận chấm công hôm nay'),
            ),
      ],
    );

    blocTest<TimekeepingBloc, TimekeepingState>(
      'gửi đơn xin chấm công bù hợp lệ thành công',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const TimekeepingCorrectionSubmitted(
          reason: 'Thiết bị chấm công vân tay mất kết nối mạng lúc 07:10',
          requestedCheckInTime: '07:10',
          requestedCheckOutTime: '17:00',
        ),
      ),
      expect: () => [
        isA<TimekeepingState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          isTrue,
        ),
        isA<TimekeepingState>()
            .having((s) => s.isSubmitting, 'isSubmitting', isFalse)
            .having((s) => s.corrections.length, 'corrections.length', 1)
            .having(
              (s) => s.actionMessage,
              'actionMessage',
              contains('Đã gửi đơn chấm công bù'),
            ),
      ],
    );
  });
}
