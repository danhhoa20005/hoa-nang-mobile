import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/assets/app_assets.dart';
import '../../core/bloc/load_status.dart';
import '../../core/localization/l10n.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_skeleton.dart';
import '../../core/widgets/app_states.dart';
import '../../features/classrooms/domain/entities/classroom.dart';
import '../../features/classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../features/students/domain/entities/student.dart';
import '../../features/students/presentation/bloc/child_selector_bloc.dart';

export '../../features/classrooms/presentation/widgets/class_switcher.dart' show ClassSwitcher;

/// Cổng ngữ cảnh "con đang chọn" dùng chung cho toàn bộ màn phụ huynh.
///
/// - Hiển thị skeleton/lỗi/rỗng của [ChildSelectorBloc] (chưa liên kết con).
/// - Gọi [onChanged] khi phụ huynh đổi con để trang phát event (restartable)
///   cho BLoC feature, tránh hiển thị dữ liệu của bé cũ.
class ChildScope extends StatelessWidget {
  const ChildScope({super.key, required this.builder, this.onChanged});

  final Widget Function(BuildContext context, StudentSummary child) builder;
  final ValueChanged<StudentSummary>? onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChildSelectorBloc, ChildSelectorState>(
      listenWhen: (a, b) =>
          (a.selectedId != b.selectedId ||
              a.selected?.classroomId != b.selected?.classroomId ||
              a.selected?.className != b.selected?.className ||
              a.selected?.status != b.selected?.status) &&
          b.selected != null,
      listener: (context, state) => onChanged?.call(state.selected!),
      buildWhen: (a, b) =>
          a.status != b.status || a.selectedId != b.selectedId || a.children != b.children || a.failure != b.failure,
      builder: (context, state) {
        final child = state.selected;
        if (child != null) return builder(context, child);
        return switch (state.status) {
          LoadStatus.empty => _ScrollableCenter(
            child: AppEmptyState(
              title: context.l10n.studentsNoChildren,
              icon: Icons.family_restroom_outlined,
              illustrationAsset: AppAssets.illustrationSchool,
            ),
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

/// Cổng ngữ cảnh "lớp đang chọn" dùng chung cho toàn bộ màn giáo viên.
class ClassScope extends StatelessWidget {
  const ClassScope({super.key, required this.builder, this.onChanged});

  final Widget Function(BuildContext context, Classroom classroom) builder;
  final ValueChanged<Classroom>? onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClassSelectorBloc, ClassSelectorState>(
      listenWhen: (a, b) =>
          (a.selectedId != b.selectedId || a.selected?.schoolYear != b.selected?.schoolYear) && b.selected != null,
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
            child: AppEmptyState(
              title: context.l10n.classroomsNoClasses,
              icon: Icons.groups_outlined,
              illustrationAsset: AppAssets.illustrationSchool,
            ),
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

/// Đọc `selectedId` hiện tại của [ClassSelectorBloc] an toàn (kể cả trong widget test độc lập).
String? readSelectedClassroomId(BuildContext context) {
  try {
    return context.read<ClassSelectorBloc>().state.selectedId;
  } on ProviderNotFoundException {
    return null;
  }
}

/// Khôi phục hoặc đặt lớp đang chọn trên [ClassSelectorBloc] mà không cần feature import trực tiếp `classrooms`.
void selectClassroom(BuildContext context, String classroomId) {
  try {
    context.read<ClassSelectorBloc>().add(ClassSelected(classroomId));
  } on ProviderNotFoundException {
    // NOTE: widget dựng độc lập trong test không có ClassSelectorBloc.
  }
}

/// Lắng nghe sự kiện đổi lớp của [ClassSelectorBloc] mà không cần feature import trực tiếp `classrooms`.
class ClassSelectionListener extends StatelessWidget {
  const ClassSelectionListener({super.key, required this.onSelected, this.onCleared, required this.child});

  final void Function(BuildContext context, String classroomId) onSelected;
  final void Function(BuildContext context)? onCleared;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClassSelectorBloc, ClassSelectorState>(
      listenWhen: (a, b) => a.selectedId != b.selectedId,
      listener: (context, state) {
        final id = state.selectedId;
        if (id != null && id.isNotEmpty) {
          onSelected(context, id);
        } else {
          onCleared?.call(context);
        }
      },
      child: child,
    );
  }
}

/// Trạng thái dự phòng chuẩn khi chưa có lớp (đang tải / lỗi / chưa phân công).
class ClassScopeFallback extends StatelessWidget {
  const ClassScopeFallback({super.key});

  @override
  Widget build(BuildContext context) {
    ClassSelectorBloc? bloc;
    try {
      bloc = context.read<ClassSelectorBloc>();
    } on ProviderNotFoundException {
      bloc = null;
    }
    if (bloc == null) {
      return AppEmptyState(title: context.l10n.classroomsNoClasses, icon: Icons.groups_outlined);
    }
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      builder: (context, classState) {
        if (classState.status.isBusy) {
          return const _ScrollableCenter(child: AppSkeleton());
        }
        if (classState.status == LoadStatus.failure && classState.failure != null) {
          return _ScrollableCenter(
            child: AppErrorState(
              failure: classState.failure!,
              onRetry: () => context.read<ClassSelectorBloc>().add(const ClassSelectorRefreshed()),
            ),
          );
        }
        return _ScrollableCenter(
          child: AppEmptyState(title: context.l10n.classroomsNoClasses, icon: Icons.groups_outlined),
        );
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
