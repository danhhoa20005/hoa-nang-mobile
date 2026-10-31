import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_classroom_dietary_alerts_usecase.dart';
import '../../domain/usecases/get_menu_detail_usecase.dart';
import '../../domain/usecases/get_weekly_menus_usecase.dart';
import '../bloc/nutrition_bloc.dart';
import '../bloc/nutrition_event.dart';
import '../forms/weekly_menu_form.dart';

/// Trang Thực đơn dinh dưỡng tuần & Cảnh báo dị ứng lớp học (`WeeklyMenuPage`).
class WeeklyMenuPage extends StatelessWidget {
  const WeeklyMenuPage({
    super.key,
    this.classroomId,
    this.className,
    this.includeDietaryAlerts = false,
  });

  final String? classroomId;
  final String? className;
  final bool includeDietaryAlerts;

  @override
  Widget build(BuildContext context) {
    final title = className != null && className!.isNotEmpty
        ? 'Thực đơn — Lớp $className'
        : 'Thực đơn dinh dưỡng tuần';

    return BlocProvider<NutritionBloc>(
      create: (ctx) =>
          NutritionBloc(
            getWeeklyMenusUseCase: ctx.read<GetWeeklyMenusUseCase>(),
            getMenuDetailUseCase: ctx.read<GetMenuDetailUseCase>(),
            getClassroomDietaryAlertsUseCase: ctx
                .read<GetClassroomDietaryAlertsUseCase>(),
          )..add(
            WeeklyMenusRequested(
              classroomId: classroomId,
              includeDietaryAlerts: includeDietaryAlerts,
            ),
          ),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: WeeklyMenuForm(
            classroomId: classroomId,
            includeDietaryAlerts: includeDietaryAlerts,
          ),
        ),
      ),
    );
  }
}
