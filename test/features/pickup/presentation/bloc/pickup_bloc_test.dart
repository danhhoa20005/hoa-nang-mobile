import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/pickup/domain/entities/pickup_record.dart';
import 'package:hoa_nang_mobile/features/pickup/domain/repositories/pickup_repository.dart';
import 'package:hoa_nang_mobile/features/pickup/domain/usecases/cancel_pickup_record_usecase.dart';
import 'package:hoa_nang_mobile/features/pickup/domain/usecases/confirm_pickup_record_usecase.dart';
import 'package:hoa_nang_mobile/features/pickup/domain/usecases/create_pickup_record_usecase.dart';
import 'package:hoa_nang_mobile/features/pickup/domain/usecases/get_pickup_records_usecase.dart';
import 'package:hoa_nang_mobile/features/pickup/presentation/bloc/pickup_bloc.dart';
import 'package:hoa_nang_mobile/features/pickup/presentation/bloc/pickup_event.dart';
import 'package:hoa_nang_mobile/features/pickup/presentation/bloc/pickup_state.dart';

class _FakePickupRepository implements PickupRepository {
  @override
  Future<List<PickupRecord>> getPickupRecords({
    String? pickupDate,
    String? studentId,
    String? classroomId,
  }) async => const [];

  @override
  Future<PickupRecord> createPickupRecord({
    required String studentId,
    required String pickerId,
    required String pickupDate,
    String expectedPickupTime = '',
    String note = '',
  }) async {
    return PickupRecord(
      id: 'pk_rec_01',
      studentId: studentId,
      studentName: 'Bé Nguyễn Minh An',
      pickupDate: pickupDate,
      expectedPickupTime: expectedPickupTime,
      status: 'scheduled',
      pickerId: pickerId,
      pickerFullName: 'Trần Văn Nam',
      pickerRelationship: 'Ông ngoại',
      pickupQrPayload: 'QR-PK-01',
    );
  }

  @override
  Future<PickupRecord> cancelPickupRecord({
    required String pickupId,
    String reason = '',
  }) async {
    return const PickupRecord(
      id: 'pk_rec_01',
      studentId: 'st_01',
      studentName: 'Bé Nguyễn Minh An',
      pickupDate: '2026-10-29',
      status: 'cancelled',
      pickerFullName: 'Trần Văn Nam',
    );
  }

  @override
  Future<PickupRecord> confirmPickupRecord({
    required String pickupId,
    String confirmationNote = '',
    bool photoCompared = true,
    bool vehicleCompared = true,
  }) async {
    return const PickupRecord(
      id: 'pk_rec_01',
      studentId: 'st_01',
      studentName: 'Bé Nguyễn Minh An',
      pickupDate: '2026-10-29',
      status: 'confirmed',
      pickerFullName: 'Trần Văn Nam',
      confirmedByName: 'Cô Trần Thu Hà',
    );
  }
}

void main() {
  group('PickupBloc — Đăng ký, hủy và xác nhận đón trẻ (M2-06, M3-05)', () {
    late _FakePickupRepository repo;
    late PickupBloc bloc;

    setUp(() {
      repo = _FakePickupRepository();
      bloc = PickupBloc(
        getPickupRecordsUseCase: GetPickupRecordsUseCase(repo),
        createPickupRecordUseCase: CreatePickupRecordUseCase(repo),
        cancelPickupRecordUseCase: CancelPickupRecordUseCase(repo),
        confirmPickupRecordUseCase: ConfirmPickupRecordUseCase(repo),
        initialPickupDate: '2026-10-29',
      );
    });

    tearDown(() => bloc.close());

    blocTest<PickupBloc, PickupState>(
      'chặn tạo lịch đón nếu chưa chọn pickerId từ authorizedPickers',
      build: () => bloc,
      act: (b) => b.add(const PickupCreateSubmitted(studentId: 'st_01')),
      verify: (b) {
        expect(b.state.submissionStatus, PickupSubmissionStatus.failure);
        expect(
          b.state.errorMessage,
          'Vui lòng chọn người được ủy quyền đón trẻ.',
        );
      },
    );

    blocTest<PickupBloc, PickupState>(
      'đăng ký đón trẻ thành công và cho phép Giáo viên xác nhận bàn giao',
      build: () => bloc,
      act: (b) async {
        b.add(const PickupPickerSelected('picker_01'));
        b.add(const PickupExpectedTimeChanged('16:30'));
        b.add(const PickupCreateSubmitted(studentId: 'st_01'));
        await Future<void>.delayed(Duration.zero);
        b.add(
          const PickupConfirmRequested(
            pickupId: 'pk_rec_01',
            confirmationNote: 'Đã đối chiếu ảnh và biển số xe',
          ),
        );
      },
      verify: (b) {
        expect(b.state.submissionStatus, PickupSubmissionStatus.success);
        expect(b.state.records.first.status, 'confirmed');
      },
    );
  });
}
