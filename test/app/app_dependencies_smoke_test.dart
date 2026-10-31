import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/app/app_dependencies.dart';
import 'package:hoa_nang_mobile/core/config/app_config.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/usecases/get_student_attendance_usecase.dart';
import 'package:hoa_nang_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:hoa_nang_mobile/features/chat/domain/usecases/get_chat_conversations_usecase.dart';
import 'package:hoa_nang_mobile/features/feedback/domain/usecases/get_parent_feedbacks_usecase.dart';
import 'package:hoa_nang_mobile/features/guard/domain/usecases/get_guard_dashboard_usecase.dart';
import 'package:hoa_nang_mobile/features/nutrition/domain/usecases/get_weekly_menus_usecase.dart';
import 'package:hoa_nang_mobile/features/profile_change/domain/usecases/get_profile_change_requests_usecase.dart';
import 'package:hoa_nang_mobile/features/staff_hr/domain/usecases/get_my_staff_leave_requests_usecase.dart';
import 'package:hoa_nang_mobile/features/students/domain/usecases/get_students_usecase.dart';
import 'package:hoa_nang_mobile/features/timekeeping/domain/usecases/get_my_timekeeping_usecase.dart';

void main() {
  group('AppConfig.normalizeBaseUrl', () {
    test('chuẩn hóa URL bỏ dấu gạch chéo cuối và hậu tố /api trùng lặp', () {
      expect(
        AppConfig.normalizeBaseUrl('http://localhost:5000'),
        'http://localhost:5000',
      );
      expect(
        AppConfig.normalizeBaseUrl('http://localhost:5000/'),
        'http://localhost:5000',
      );
      expect(
        AppConfig.normalizeBaseUrl('http://localhost:5000/api'),
        'http://localhost:5000',
      );
      expect(
        AppConfig.normalizeBaseUrl('http://localhost:5000/api/'),
        'http://localhost:5000',
      );
    });
  });

  group('AppDependencies DI Smoke Test', () {
    testWidgets(
      'cung cấp đúng kiểu cụ thể cho toàn bộ UseCase P0, P1, P2, P3 qua MultiRepositoryProvider',
      (tester) async {
        final dependencies = AppDependencies.create(autoRestoreSession: false);
        addTearDown(() async {
          await dependencies.sessionBloc.close();
          await dependencies.themeBloc.close();
          await dependencies.connectivityBloc.close();
        });

        LoginUseCase? loginUseCase;
        GetStudentsUseCase? getStudentsUseCase;
        GetStudentAttendanceUseCase? getStudentAttendanceUseCase;
        GetChatConversationsUseCase? getChatConversationsUseCase;
        GetProfileChangeRequestsUseCase? getProfileChangeRequestsUseCase;
        GetParentFeedbacksUseCase? getParentFeedbacksUseCase;
        GetGuardDashboardUseCase? getGuardDashboardUseCase;
        GetMyTimekeepingUseCase? getMyTimekeepingUseCase;
        GetWeeklyMenusUseCase? getWeeklyMenusUseCase;
        GetMyStaffLeaveRequestsUseCase? getMyStaffLeaveRequestsUseCase;

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: dependencies.repositoryProviders,
            child: MaterialApp(
              home: Builder(
                builder: (context) {
                  loginUseCase = context.read<LoginUseCase>();
                  getStudentsUseCase = context.read<GetStudentsUseCase>();
                  getStudentAttendanceUseCase = context
                      .read<GetStudentAttendanceUseCase>();
                  getChatConversationsUseCase = context
                      .read<GetChatConversationsUseCase>();
                  getProfileChangeRequestsUseCase = context
                      .read<GetProfileChangeRequestsUseCase>();
                  getParentFeedbacksUseCase = context
                      .read<GetParentFeedbacksUseCase>();
                  getGuardDashboardUseCase = context
                      .read<GetGuardDashboardUseCase>();
                  getMyTimekeepingUseCase = context
                      .read<GetMyTimekeepingUseCase>();
                  getWeeklyMenusUseCase = context.read<GetWeeklyMenusUseCase>();
                  getMyStaffLeaveRequestsUseCase = context
                      .read<GetMyStaffLeaveRequestsUseCase>();
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        expect(loginUseCase, isNotNull);
        expect(getStudentsUseCase, isNotNull);
        expect(getStudentAttendanceUseCase, isNotNull);
        expect(getChatConversationsUseCase, isNotNull);
        expect(getProfileChangeRequestsUseCase, isNotNull);
        expect(getParentFeedbacksUseCase, isNotNull);
        expect(getGuardDashboardUseCase, isNotNull);
        expect(getMyTimekeepingUseCase, isNotNull);
        expect(getWeeklyMenusUseCase, isNotNull);
        expect(getMyStaffLeaveRequestsUseCase, isNotNull);
      },
    );
  });
}
