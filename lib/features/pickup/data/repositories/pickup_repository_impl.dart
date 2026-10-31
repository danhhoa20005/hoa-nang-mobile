import '../../domain/entities/pickup_record.dart';
import '../../domain/repositories/pickup_repository.dart';
import '../datasources/pickup_remote_data_source.dart';
import '../models/create_pickup_request_model.dart';

/// Triển khai [PickupRepository] sử dụng [PickupRemoteDataSource].
class PickupRepositoryImpl implements PickupRepository {
  const PickupRepositoryImpl({required this.remoteDataSource});

  final PickupRemoteDataSource remoteDataSource;

  @override
  Future<List<PickupRecord>> getPickupRecords({
    String? pickupDate,
    String? studentId,
    String? classroomId,
  }) async {
    final models = await remoteDataSource.getPickupRecords(
      pickupDate: pickupDate,
      studentId: studentId,
      classroomId: classroomId,
    );
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<PickupRecord> createPickupRecord({
    required String studentId,
    required String pickerId,
    required String pickupDate,
    String expectedPickupTime = '',
    String note = '',
  }) async {
    final model = await remoteDataSource.createPickupRecord(
      CreatePickupRequestModel(
        studentId: studentId,
        pickerId: pickerId,
        pickupDate: pickupDate,
        expectedPickupTime: expectedPickupTime,
        note: note,
      ),
    );
    return model.toEntity();
  }

  @override
  Future<PickupRecord> cancelPickupRecord({
    required String pickupId,
    String reason = '',
  }) async {
    final model = await remoteDataSource.cancelPickupRecord(
      pickupId: pickupId,
      reason: reason,
    );
    return model.toEntity();
  }

  @override
  Future<PickupRecord> confirmPickupRecord({
    required String pickupId,
    String confirmationNote = '',
    bool photoCompared = true,
    bool vehicleCompared = true,
  }) async {
    final model = await remoteDataSource.confirmPickupRecord(
      pickupId: pickupId,
      confirmationNote: confirmationNote,
      photoCompared: photoCompared,
      vehicleCompared: vehicleCompared,
    );
    return model.toEntity();
  }
}
