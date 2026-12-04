import '../../../../core/network/api_client.dart';

/// Lớp nền chia sẻ [ApiClient] cho các mixin triển khai `HrOpsRepository`.
abstract class HrOpsBaseRepository {
  const HrOpsBaseRepository(this.client);

  final ApiClient client;
}
