import '../../domain/repositories/kitchen_ops_repository.dart';
import 'kitchen_daily_menu_ops_mixin.dart';
import 'kitchen_menu_dishes_ops_mixin.dart';
import 'kitchen_ops_base.dart';
import 'kitchen_resources_ops_mixin.dart';
import 'kitchen_safety_inventory_ops_mixin.dart';

/// Triển khai [KitchenOpsRepository] bám sát 100% API `/nutrition/*` và `/procurement/*`.
class KitchenOpsRepositoryImpl extends KitchenOpsBaseRepository
    with KitchenDailyMenuOpsMixin, KitchenMenuDishesOpsMixin, KitchenSafetyInventoryOpsMixin, KitchenResourcesOpsMixin
    implements KitchenOpsRepository {
  const KitchenOpsRepositoryImpl(super.api);
}
