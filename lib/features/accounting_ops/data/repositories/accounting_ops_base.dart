import '../../../../core/network/api_client.dart';
import '../../domain/repositories/accounting_ops_repository.dart';
import '../datasources/accounting_cashbook_datasource.dart';
import '../datasources/accounting_expenses_datasource.dart';
import '../datasources/accounting_tuition_datasource.dart';

/// Lớp nền lưu giữ các datasource cho các mixin triển khai [AccountingOpsRepository].
abstract class AccountingOpsBaseRepository implements AccountingOpsRepository {
  AccountingOpsBaseRepository(ApiClient client, {String Function()? idempotencyKeyGenerator})
    : tuitionSource = AccountingTuitionDatasource(client, idempotencyKeyGenerator: idempotencyKeyGenerator),
      expensesSource = AccountingExpensesDatasource(client, idempotencyKeyGenerator: idempotencyKeyGenerator),
      cashbookSource = AccountingCashbookDatasource(client);

  final AccountingTuitionDatasource tuitionSource;
  final AccountingExpensesDatasource expensesSource;
  final AccountingCashbookDatasource cashbookSource;
}
