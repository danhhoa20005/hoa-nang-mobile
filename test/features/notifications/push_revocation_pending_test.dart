import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/platform/fcm_push_messaging_adapter.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/features/notifications/data/datasources/http_push_device_binding_gateway.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ApiClient extends Mock implements ApiClient {}

class _NotificationService extends Mock implements SystemNotificationService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SEC-03: failed backend revoke remains pending after push is disabled, without a blind retry', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = SharedPreferencesStorage(await SharedPreferences.getInstance());
    final api = _ApiClient();
    when(() => api.sessionGeneration).thenReturn(1);
    when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body'))).thenAnswer(
      (_) async => {
        'data': {'bindingId': 'fixture-binding-a'},
      },
    );
    when(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('fixture-binding-a')))
        .thenAnswer((_) async => throw const AppException(NetworkFailure()));
    final gateway = HttpPushDeviceBindingGateway(api, platformOverride: TargetPlatform.android);
    expect(
      await gateway.upsertCurrentDevice(
        registrationId: 'fixture-installation',
        localeCode: 'vi',
        notificationsAuthorized: true,
      ),
      PushBackendBindingStatus.linked,
    );
    final service = _NotificationService();
    when(() => service.onNotificationTapRoute).thenAnswer((_) => const Stream<String>.empty());
    when(service.cancelAll).thenAnswer((_) async {});
    final bloc = PushNotificationBloc(notificationService: service, preferences: preferences, bindingGateway: gateway);
    addTearDown(bloc.close);

    bloc.add(const PushNotificationMasterToggled(false));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.pushEnabled, isFalse);
    expect(bloc.state.backendBindingStatus, PushBackendBindingStatus.revocationPending);
    expect(bloc.state.isServerPushConnected, isFalse);
    await gateway.revokeCurrentDevice();
    verify(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('fixture-binding-a'))).called(1);
  });
}
