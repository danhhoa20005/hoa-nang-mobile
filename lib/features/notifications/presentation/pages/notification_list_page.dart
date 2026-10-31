import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_notifications_usecase.dart';
import '../../domain/usecases/mark_all_notifications_read_usecase.dart';
import '../../domain/usecases/mark_notification_read_usecase.dart';
import '../bloc/notification_bloc.dart';
import '../bloc/notification_event.dart';
import '../forms/notification_list_form.dart';

/// Trang Danh sách Thông báo cá nhân (`Page` — chỉ khởi tạo [NotificationBloc] và bọc [NotificationListForm]).
class NotificationListPage extends StatelessWidget {
  const NotificationListPage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NotificationBloc>(
      create: (context) => NotificationBloc(
        getNotificationsUseCase: context.read<GetNotificationsUseCase>(),
        markNotificationReadUseCase: context
            .read<MarkNotificationReadUseCase>(),
        markAllNotificationsReadUseCase: context
            .read<MarkAllNotificationsReadUseCase>(),
      )..add(const NotificationsRequested()),
      child: Scaffold(
        appBar: showAppBar ? AppBar(title: const Text('Thông báo')) : null,
        body: const SafeArea(child: NotificationListForm()),
      ),
    );
  }
}
