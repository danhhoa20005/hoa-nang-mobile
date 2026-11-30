import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../classrooms/domain/entities/classroom.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';

/// Cổng ngữ cảnh "con đang chọn" cho màn phụ huynh.
///
/// - Hiển thị skeleton/lỗi/rỗng của [ChildSelectorBloc] (chưa liên kết con).
/// - Gọi [onChanged] khi phụ huynh đổi con để trang phát event (restartable)
///   cho BLoC feature, tránh hiển thị dữ liệu của bé cũ.
///
/// NOTE: Đặt tạm trong `parent_home` vì worker không được sửa `core/`; Lead có
/// thể chuyển sang `core/widgets` khi tích hợp.
class ChildScope extends StatelessWidget {
  const ChildScope({super.key, required this.builder, this.onChanged});

  final Widget Function(BuildContext context, StudentSummary child) builder;
  final ValueChanged<StudentSummary>? onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChildSelectorBloc, ChildSelectorState>(
      listenWhen: (a, b) => a.selectedId != b.selectedId && b.selected != null,
      listener: (context, state) => onChanged?.call(state.selected!),
      buildWhen: (a, b) =>
          a.status != b.status || a.selectedId != b.selectedId || a.children != b.children || a.failure != b.failure,
      builder: (context, state) {
        final child = state.selected;
        if (child != null) return builder(context, child);
        return switch (state.status) {
          LoadStatus.empty => _ScrollableCenter(
            child: AppEmptyState(title: context.l10n.studentsNoChildren, icon: Icons.family_restroom_outlined),
          ),
          LoadStatus.failure when state.failure != null => _ScrollableCenter(
            child: AppErrorState(
              failure: state.failure!,
              onRetry: () => context.read<ChildSelectorBloc>().add(const ChildSelectorStarted()),
            ),
          ),
          _ => const _ScrollableCenter(child: AppSkeleton()),
        };
      },
    );
  }
}

/// Cổng ngữ cảnh "lớp đang chọn" cho màn giáo viên (tương tự [ChildScope]).
class ClassScope extends StatelessWidget {
  const ClassScope({super.key, required this.builder, this.onChanged});

  final Widget Function(BuildContext context, Classroom classroom) builder;
  final ValueChanged<Classroom>? onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClassSelectorBloc, ClassSelectorState>(
      listenWhen: (a, b) => a.selectedId != b.selectedId && b.selected != null,
      listener: (context, state) => onChanged?.call(state.selected!),
      buildWhen: (a, b) =>
          a.status != b.status ||
          a.selectedId != b.selectedId ||
          a.classrooms != b.classrooms ||
          a.failure != b.failure,
      builder: (context, state) {
        final selected = state.selected;
        if (selected != null) return builder(context, selected);
        return switch (state.status) {
          LoadStatus.empty => _ScrollableCenter(
            child: AppEmptyState(title: context.l10n.classroomsNoClasses, icon: Icons.groups_outlined),
          ),
          LoadStatus.failure when state.failure != null => _ScrollableCenter(
            child: AppErrorState(
              failure: state.failure!,
              onRetry: () => context.read<ClassSelectorBloc>().add(const ClassSelectorStarted()),
            ),
          ),
          _ => const _ScrollableCenter(child: AppSkeleton()),
        };
      },
    );
  }
}

class _ScrollableCenter extends StatelessWidget {
  const _ScrollableCenter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      child: child,
    );
  }
}
