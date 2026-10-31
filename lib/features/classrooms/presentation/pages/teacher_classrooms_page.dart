import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_assigned_classrooms_usecase.dart';
import '../../domain/usecases/get_classroom_detail_usecase.dart';
import '../bloc/classroom_bloc.dart';
import '../bloc/classroom_event.dart';
import '../forms/teacher_classrooms_form.dart';

/// Trang Danh sách lớp học được phân công của Giáo viên (`Page` bọc [TeacherClassroomsForm]).
class TeacherClassroomsPage extends StatelessWidget {
  const TeacherClassroomsPage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ClassroomBloc>(
      create: (context) => ClassroomBloc(
        getAssignedClassroomsUseCase: context
            .read<GetAssignedClassroomsUseCase>(),
        getClassroomDetailUseCase: context.read<GetClassroomDetailUseCase>(),
      )..add(const AssignedClassroomsRequested()),
      child: Scaffold(
        appBar: showAppBar
            ? AppBar(title: const Text('Lớp học phụ trách'))
            : null,
        body: const SafeArea(child: TeacherClassroomsForm()),
      ),
    );
  }
}
