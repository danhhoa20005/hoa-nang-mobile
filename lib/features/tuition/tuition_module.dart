import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/tuition_repository_impl.dart';
import 'domain/repositories/tuition_repository.dart';
import 'domain/usecases/tuition_usecases.dart';
import 'presentation/bloc/tuition_detail_bloc.dart';
import 'presentation/bloc/tuition_list_bloc.dart';
import 'presentation/bloc/tuition_receipt_bloc.dart';

/// Đăng ký phụ thuộc của feature `tuition`.
void registerTuitionModule(GetIt sl) {
  sl
    ..registerLazySingleton<TuitionRepository>(() => TuitionRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetStudentInvoices(sl()))
    ..registerLazySingleton(() => GetInvoicePayments(sl()))
    ..registerLazySingleton(() => GetInvoiceAdjustments(sl()))
    ..registerLazySingleton(() => GetPaymentReceipt(sl()))
    ..registerFactory(() => TuitionListBloc(sl()))
    ..registerFactory(
      () => TuitionDetailBloc(getStudentInvoices: sl(), getInvoicePayments: sl(), getInvoiceAdjustments: sl()),
    )
    ..registerFactory(() => TuitionReceiptBloc(sl()));
}
