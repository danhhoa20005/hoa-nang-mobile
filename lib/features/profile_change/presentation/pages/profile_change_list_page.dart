import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_profile_change_requests_usecase.dart';
import '../bloc/profile_change_bloc.dart';
import '../bloc/profile_change_event.dart';
import '../forms/profile_change_list_form.dart';

/// Trang danh sách yêu cầu chỉnh sửa hồ sơ của học sinh (`ProfileChangeListPage`).
///
/// Tuân thủ `R07`: cấp [BlocProvider] cho [ProfileChangeBloc] và bọc [ProfileChangeListForm].
class ProfileChangeListPage extends StatelessWidget {
  const ProfileChangeListPage({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileChangeBloc>(
      create: (ctx) => ProfileChangeBloc(
        getRequestsUseCase: ctx.read<GetProfileChangeRequestsUseCase>(),
      )..add(ProfileChangeRequestsRequested(studentId: studentId)),
      child: Scaffold(
        appBar: AppBar(title: Text('Cập nhật hồ sơ — $studentName')),
        body: SafeArea(
          child: ProfileChangeListForm(
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
