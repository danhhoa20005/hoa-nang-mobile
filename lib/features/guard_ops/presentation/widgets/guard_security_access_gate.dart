import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

/// Kiểm tra an toàn tài khoản hiện tại có phải nhân viên hỗ trợ không trực cổng
/// (`nurse` / `cleaner` / `maintenance` / `driver`) hay không.
///
/// NOTE: Trả `false` an toàn khi widget được dựng độc lập trong test không có [AuthBloc].
bool isNonSecuritySupportStaffOf(BuildContext context) {
  try {
    return context.select<AuthBloc, bool>((b) => b.state.session?.user.isNonSecuritySupportStaff ?? false);
  } on ProviderNotFoundException {
    return false;
  }
}

/// Màn hình thông báo phân quyền thay cho các trang an ninh cổng khi tài khoản là
/// nhân viên hỗ trợ không trực cổng — tuyệt đối không khởi tạo BLoC hay gọi API an ninh.
class GuardSecurityLockedScaffold extends StatelessWidget {
  const GuardSecurityLockedScaffold({super.key, required this.title, required this.featureDescription});

  final String title;
  final String featureDescription;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      body: Column(
        children: [
          HnManagementTopBar(title: title, showBrandLogo: false),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(gutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppNoticeBanner(
                        tone: StatusTone.info,
                        icon: Icons.lock_outline_rounded,
                        title: 'Chức năng dành riêng cho bảo vệ trực cổng',
                        message:
                            'Tài khoản nhân viên hỗ trợ không sử dụng mục $featureDescription. '
                            'Vui lòng quay lại không gian làm việc của bạn để chấm công, xem lịch và thông báo.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: 'Về không gian nhân viên hỗ trợ',
                        icon: Icons.home_rounded,
                        onPressed: () => context.go(AppPaths.guardHome),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
