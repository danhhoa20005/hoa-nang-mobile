import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../bloc/principal_operations_bloc.dart';
import '../widgets/approval_vice_principal_section.dart';
import '../widgets/ops_classes_section.dart';
import '../widgets/ops_classroom_sheets.dart';
import '../widgets/ops_module_drilldown_strip.dart';
import '../widgets/ops_security_section.dart';
import '../widgets/ops_student_sheets.dart';

/// Tab 3 (`/principal/operations`) — Điều hành trường: Lớp & HS, Phụ huynh & Hồ sơ, An ninh cổng.
class PrincipalOperationsPage extends StatelessWidget {
  const PrincipalOperationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PrincipalOperationsBloc>()..add(const OperationsStarted()),
      child: const PrincipalOperationsView(),
    );
  }
}

class PrincipalOperationsView extends StatefulWidget {
  const PrincipalOperationsView({super.key});

  @override
  State<PrincipalOperationsView> createState() => _PrincipalOperationsViewState();
}

class _PrincipalOperationsViewState extends State<PrincipalOperationsView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _reviewStudentLeave(BuildContext context, StudentLeaveItem item, bool approve) async {
    final note = approve
        ? (await showAppConfirmDialog(
                context,
                title: 'Duyệt đơn nghỉ học sinh?',
                message: 'Bé ${item.studentName} (${item.className})',
                confirmLabel: 'Duyệt đơn',
              )
              ? ''
              : null)
        : await showAppReasonDialog(
            context,
            title: 'Từ chối đơn nghỉ học sinh',
            label: 'Ghi chú phản hồi',
            confirmLabel: 'Từ chối',
          );
    if (note != null && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(
        OpsStudentLeaveReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note.trim()),
      );
    }
  }

  Future<void> _respondFeedback(BuildContext context, ParentFeedbackItem item) async {
    final reply = await showAppReasonDialog(
      context,
      title: 'Phản hồi phụ huynh',
      label: 'Nội dung phản hồi (tối thiểu 3 ký tự) *',
      message: '${item.studentName}: ${item.subject}',
      confirmLabel: 'Gửi phản hồi',
    );
    if (reply != null && reply.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(OpsFeedbackResponded(id: item.id, response: reply.trim()));
    }
  }

  Future<void> _reviewProfileChange(BuildContext context, ProfileChangeRequestItem item, bool approve) async {
    final note = approve
        ? (await showAppConfirmDialog(
                context,
                title: 'Duyệt sửa hồ sơ học sinh?',
                message: 'Áp dụng thông tin mới cho bé ${item.studentName}?',
                confirmLabel: 'Phê duyệt',
              )
              ? ''
              : null)
        : await showAppReasonDialog(
            context,
            title: 'Từ chối sửa hồ sơ',
            label: 'Lý do từ chối *',
            confirmLabel: 'Từ chối',
          );
    if (note != null && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(
        OpsProfileChangeReviewed(id: item.id, decision: approve ? 'approved' : 'rejected', reviewNote: note.trim()),
      );
    }
  }

  Future<void> _closeIncident(BuildContext context, SecurityIncidentItem item) async {
    final note = await showAppReasonDialog(
      context,
      title: 'Đóng sự cố an ninh',
      label: 'Kết quả xử lý sự cố *',
      message: item.location,
      confirmLabel: 'Xác nhận đóng',
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(SecurityIncidentClosed(id: item.id, resolutionNote: note.trim()));
    }
  }

  Future<void> _resolveEmergency(BuildContext context, EmergencyModeInfo emergency) async {
    final note = await showAppReasonDialog(
      context,
      title: 'Kết thúc chế độ khẩn cấp',
      label: 'Ghi chú kết quả xử lý *',
      message: emergency.title,
      confirmLabel: 'Kết thúc khẩn cấp',
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalOperationsBloc>().add(OpsEmergencyResolved(id: emergency.id, resolutionNote: note.trim()));
    }
  }

  bool _isVicePrincipal(BuildContext context) {
    try {
      return context.read<AuthBloc>().state.session?.user.isVicePrincipal ?? false;
    } on ProviderNotFoundException {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final isVp = _isVicePrincipal(context);

    return BlocConsumer<PrincipalOperationsBloc, PrincipalOperationsState>(
      listenWhen: (a, b) => a.actionTick != b.actionTick,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<PrincipalOperationsBloc>();
        final busy = state.submitStatus == SubmitStatus.submitting;
        return Scaffold(
          floatingActionButton: state.segment == PrincipalOpsSegment.classes
              ? FloatingActionButton.extended(
                  onPressed: busy ? null : () => showCreateClassroomSheet(context, bloc: bloc),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tạo lớp'),
                )
              : null,
          body: Column(
            children: [
              const HnManagementTopBar(title: 'Điều hành nhà trường', showBrandLogo: false),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  showLastUpdated: true,
                  onRetry: () => bloc.add(const OperationsStarted()),
                  onRefresh: () async {
                    bloc.add(const OperationsRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          AppSpacing.xxs,
                          gutter,
                          state.segment == PrincipalOpsSegment.classes ? 88 : AppSpacing.xl,
                        ),
                        children: [
                          const HnPageHeading(
                            eyebrow: 'BAN GIÁM ĐỐC · VẬN HÀNH',
                            title: 'Lớp học, Phụ huynh & Cổng',
                            subtitle: 'Quản lý lớp học, chuyển lớp, phản hồi phụ huynh và giám sát an ninh cổng.',
                          ),
                          OpsModuleDrilldownStrip(
                            isVicePrincipal: isVp,
                            onIncidentMutated: () => bloc.add(const OperationsRefreshed()),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildSegmentStats(context, state),
                          const SizedBox(height: AppSpacing.sm),
                          HnSegmentedTabs<PrincipalOpsSegment>(
                            selected: state.segment,
                            onChanged: (seg) => bloc.add(OperationsSegmentChanged(seg)),
                            options: const [
                              HnSegmentOption(value: PrincipalOpsSegment.classes, label: 'Lớp & HS'),
                              HnSegmentOption(value: PrincipalOpsSegment.parents, label: 'PH & Hồ sơ'),
                              HnSegmentOption(value: PrincipalOpsSegment.security, label: 'An ninh'),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildSegment(context, state, bloc, busy),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSegmentStats(BuildContext context, PrincipalOperationsState state) {
    final sem = context.semantic;
    return switch (state.segment) {
      PrincipalOpsSegment.classes => HnStatStrip(
        items: [
          HnStatItem(label: 'Lớp học', value: '${state.classrooms.length}', accentColor: sem.success),
          HnStatItem(label: 'Học sinh', value: '${state.students.length}', accentColor: sem.info),
          HnStatItem(
            label: 'Chưa GVCN',
            value: '${state.classrooms.where((c) => c.homeroomTeacherName.isEmpty).length}',
            accentColor: state.classrooms.any((c) => c.homeroomTeacherName.isEmpty) ? sem.warning : sem.success,
          ),
        ],
      ),
      PrincipalOpsSegment.parents => HnStatStrip(
        items: [
          HnStatItem(
            label: 'Đơn nghỉ HS',
            value: '${state.studentLeaves.where((e) => e.status == 'pending').length}',
            accentColor: sem.warning,
          ),
          HnStatItem(
            label: 'Góp ý PH',
            value: '${state.parentFeedbacks.where((e) => e.status != 'closed').length}',
            accentColor: sem.info,
          ),
          HnStatItem(
            label: 'Sửa hồ sơ',
            value: '${state.profileChanges.where((e) => e.status == 'pending').length}',
            accentColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
      PrincipalOpsSegment.security => HnStatStrip(
        items: [
          HnStatItem(
            label: 'Qua cổng',
            value: '${state.guardDashboard?.arrived ?? 0}/${state.guardDashboard?.enrolled ?? 0}',
            accentColor: sem.success,
          ),
          HnStatItem(label: 'Khách vào', value: '${state.guardDashboard?.visitorsInside ?? 0}', accentColor: sem.info),
          HnStatItem(
            label: 'Sự cố mở',
            value: '${state.incidents.where((i) => i.status != 'closed').length}',
            accentColor: state.incidents.any((i) => i.status != 'closed') ? sem.danger : sem.success,
          ),
        ],
      ),
    };
  }

  Widget _buildSegment(BuildContext context, PrincipalOperationsState state, PrincipalOperationsBloc bloc, bool busy) =>
      switch (state.segment) {
        PrincipalOpsSegment.classes => OpsClassesSection(
          classrooms: state.classrooms,
          students: state.students,
          selectedClassroomId: state.selectedClassroomId,
          searchQuery: state.searchQuery,
          searchController: _searchCtrl,
          busy: busy,
          onSelectClassroomFilter: (id) =>
              bloc.add(OperationsStudentFilterChanged(classroomId: id, clearClassroom: id == null)),
          onSearchChanged: (q) => bloc.add(OperationsStudentFilterChanged(search: q)),
          onClearStudentFilters: () {
            _searchCtrl.clear();
            bloc.add(const OperationsStudentFilterChanged(clearClassroom: true, search: ''));
          },
          onAssignHomeroom: (cls) =>
              showAssignHomeroomSheet(context, bloc: bloc, classroom: cls, candidates: state.teacherCandidates),
          onChangeStudentStatus: (st) => showChangeStudentStatusSheet(context, bloc: bloc, student: st),
          onTransferStudent: (st) =>
              showTransferStudentSheet(context, bloc: bloc, student: st, classrooms: state.classrooms),
        ),
        PrincipalOpsSegment.parents => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudentLeaveListSection(
              items: state.studentLeaves,
              busy: busy,
              onReview: (item, approve) => _reviewStudentLeave(context, item, approve),
            ),
            ParentFeedbackListSection(
              items: state.parentFeedbacks,
              busy: busy,
              onRespond: (item) => _respondFeedback(context, item),
            ),
            ProfileChangeListSection(
              items: state.profileChanges,
              busy: busy,
              onReview: (item, approve) => _reviewProfileChange(context, item, approve),
            ),
          ],
        ),
        PrincipalOpsSegment.security => OpsSecuritySection(
          busy: busy,
          dashboard: state.guardDashboard,
          incidents: state.incidents,
          activeEmergency: state.activeEmergency,
          onAcknowledgeIncident: (item) => bloc.add(SecurityIncidentAcknowledged(item.id)),
          onCloseIncident: (item) => _closeIncident(context, item),
          onResolveEmergency: (em) => _resolveEmergency(context, em),
          onIncidentMutated: () => bloc.add(const OperationsRefreshed()),
        ),
      };
}
