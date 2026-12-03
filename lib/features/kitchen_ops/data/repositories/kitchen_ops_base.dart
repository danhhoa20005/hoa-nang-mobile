import '../../../../core/network/api_client.dart';

/// Lớp nền lưu giữ [ApiClient] cho các mixin triển khai `KitchenOpsRepository`.
abstract class KitchenOpsBaseRepository {
  const KitchenOpsBaseRepository(this.api);

  final ApiClient api;
}
