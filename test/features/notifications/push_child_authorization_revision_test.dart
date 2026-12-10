import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/platform/fcm_push_messaging_adapter.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/notifications/domain/usecases/push_payload_parser.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NotificationService extends Mock implements SystemNotificationService {}

const _scopeA = PushSessionContext(
  tenantId: 'fixture-tenant',
  userId: 'fixture-parent',
  role: UserRole.parent,
  allowedStudentIds: {'fixture-child-a'},
  childScopeVerified: true,
);
const _scopePending = PushSessionContext(
  tenantId: 'fixture-tenant',
  userId: 'fixture-parent',
  role: UserRole.parent,
  allowedStudentIds: {},
  childScopeVerified: false,
);
const _scopeB = PushSessionContext(
  tenantId: 'fixture-tenant',
  userId: 'fixture-parent',
  role: UserRole.parent,
  allowedStudentIds: {'fixture-child-b'},
  childScopeVerified: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SEC-01: same-account child revocation invalidates an in-flight authorized push tap', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = SharedPreferencesStorage(await SharedPreferences.getInstance());
    final service = _NotificationService();
    when(() => service.onNotificationTapRoute).thenAnswer((_) => const Stream<String>.empty());
    when(service.cancelAll).thenAnswer((_) async {});
    final access = Completer<PushTargetAccessResult>();
    final now = DateTime.utc(2026, 12, 9);
    var verificationCalls = 0;
    final bloc = PushNotificationBloc(
      notificationService: service,
      preferences: preferences,
      clock: () => now,
      verifyConversationAccess: (_) {
        verificationCalls++;
        return access.future;
      },
    );
    addTearDown(bloc.close);
    bloc.add(const PushNotificationSessionUpdated(_scopeA));
    await Future<void>.delayed(Duration.zero);
    bloc.add(
      PushRemoteTapReceived(
        RawPushMessage(
          data: {
            'v': '1',
            'type': 'chat.message.created',
            'eventId': 'fixture-event-a',
            'tenantId': 'fixture-tenant',
            'recipientUserId': 'fixture-parent',
            'studentId': 'fixture-child-a',
            'conversationId': '65f000000000000000000042',
            'expiresAt': now.add(const Duration(minutes: 5)).toIso8601String(),
          },
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(verificationCalls, 1);

    bloc.add(const PushNotificationSessionUpdated(_scopePending));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const PushNotificationSessionUpdated(_scopeB));
    await Future<void>.delayed(Duration.zero);
    access.complete(PushTargetAccessResult.allowed);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.pendingRoute, isNull);
    expect(bloc.state.sessionGeneration, 1);
  });
}
