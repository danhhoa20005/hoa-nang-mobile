import 'package:get_it/get_it.dart';

import '../students/domain/usecases/student_usecases.dart';
import 'presentation/bloc/student_health_bloc.dart';

/// Đăng ký phụ thuộc của feature `health`.
void registerHealthModule(GetIt sl) {
  sl.registerFactory(
    () => StudentHealthBloc(sl<GetStudentDetail>(), getTransferHistory: sl<GetStudentTransferHistory>()),
  );
}
