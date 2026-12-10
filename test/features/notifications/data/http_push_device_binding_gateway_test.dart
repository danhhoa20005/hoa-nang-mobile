import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/platform/fcm_push_messaging_adapter.dart';
import 'package:school_mobile/features/notifications/data/datasources/http_push_device_binding_gateway.dart';
import 'package:school_mobile/features/notifications/notifications_module.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;
  late HttpPushDeviceBindingGateway gateway;

  setUp(() {
    api = _MockApiClient();
    when(() => api.sessionGeneration).thenReturn(0);
    gateway = HttpPushDeviceBindingGateway(api, platformOverride: TargetPlatform.android);
  });

  group('SEC-03: revoke outcome and session ownership', () {
    Future<void> bind() async {
      when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {'bindingId': 'fixture-binding-a'},
        },
      );
      expect(
        await gateway.upsertCurrentDevice(
          registrationId: 'fixture-registration',
          localeCode: 'vi',
          notificationsAuthorized: true,
        ),
        PushBackendBindingStatus.linked,
      );
    }

    test('network failure remains pending on a second call without replaying DELETE', () async {
      await bind();
      when(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('fixture-binding-a')))
          .thenAnswer((_) async => throw const AppException(NetworkFailure()));
      expect(await gateway.revokeCurrentDevice(), PushBackendRevocationStatus.pending);
      expect(gateway.activeBindingId, isNull);
      expect(await gateway.revokeCurrentDevice(), PushBackendRevocationStatus.pending);
      verify(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('fixture-binding-a'))).called(1);
    });

    test('a new API session never revokes the previous account binding with its credentials', () async {
      await bind();
      when(() => api.sessionGeneration).thenReturn(1);
      expect(await gateway.revokeCurrentDevice(), PushBackendRevocationStatus.pending);
      verifyNever(() => api.delete(any()));
      expect(gateway.activeBindingId, isNull);
    });

    test('revoke while PUT is in flight stays pending and drops its late binding result', () async {
      final write = Completer<Object?>();
      when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body')))
          .thenAnswer((_) => write.future);
      final binding = gateway.upsertCurrentDevice(
        registrationId: 'fixture-registration',
        localeCode: 'vi',
        notificationsAuthorized: true,
      );
      expect(await gateway.revokeCurrentDevice(), PushBackendRevocationStatus.pending);
      write.complete({
        'data': {'bindingId': 'fixture-late-binding'},
      });
      expect(await binding, PushBackendBindingStatus.revocationPending);
      expect(gateway.activeBindingId, isNull);
      verifyNever(() => api.delete(any()));
    });

    test('unacknowledged PUT prevents a later revoke from falsely reporting confirmed', () async {
      when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body')))
          .thenAnswer((_) async => throw const AppException(TimeoutFailure(isMutation: true)));
      expect(
        await gateway.upsertCurrentDevice(
          registrationId: 'fixture-registration',
          localeCode: 'vi',
          notificationsAuthorized: true,
        ),
        PushBackendBindingStatus.failure,
      );
      expect(await gateway.revokeCurrentDevice(), PushBackendRevocationStatus.pending);
      verifyNever(() => api.delete(any()));
    });

    test('only an acknowledged DELETE reports confirmed revocation', () async {
      await bind();
      when(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('fixture-binding-a')))
          .thenAnswer((_) async => {'success': true});
      expect(await gateway.revokeCurrentDevice(), PushBackendRevocationStatus.confirmed);
      expect(await gateway.revokeCurrentDevice(), PushBackendRevocationStatus.confirmed);
      verify(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('fixture-binding-a'))).called(1);
    });
  });

  group('HttpPushDeviceBindingGateway contract & honest 404/501 fallback (HN9-012 / FR-012)', () {
    test(
      'binds current device via PUT /push/devices/current and revokes via DELETE /push/devices/:bindingId',
      () async {
        when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body'))).thenAnswer(
          (_) async => <String, Object?>{
            'success': true,
            'data': <String, Object?>{'bindingId': 'bind-tenantA-01', 'status': 'active'},
          },
        );
        when(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('bind-tenantA-01')))
            .thenAnswer((_) async => <String, Object?>{'success': true});

        expect(gateway.isBackendSupported, isTrue);
        final status = await gateway.upsertCurrentDevice(
          registrationId: 'fid_abc123_installation',
          localeCode: 'vi',
          notificationsAuthorized: true,
        );

        expect(status, PushBackendBindingStatus.linked);
        expect(gateway.activeBindingId, 'bind-tenantA-01');
        final captured =
            verify(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: captureAny(named: 'body')))
                    .captured
                    .single
                as Map<String, Object?>;
        expect(captured['registrationId'], 'fid_abc123_installation');
        expect(captured['platform'], 'android');
        expect(captured['locale'], 'vi');
        expect(captured['notificationsAuthorized'], isTrue);

        await gateway.revokeCurrentDevice();
        expect(gateway.activeBindingId, isNull);
        verify(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('bind-tenantA-01'))).called(1);

        // Second revoke after session cleared does not re-send stale tenant binding ID.
        await gateway.revokeCurrentDevice();
        verifyNever(() => api.delete(HttpPushDeviceBindingGateway.deviceByIdPath('bind-tenantA-01')));
      },
    );

    test(
      'maps 404 NotFoundFailure and 501 ModuleUnavailableFailure honestly to unavailable (never fake linked)',
      () async {
        when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body')))
            .thenThrow(const AppException(NotFoundFailure(message: 'Cannot PUT /api/v1/push/devices/current')));

        final status404 = await gateway.upsertCurrentDevice(
          registrationId: 'fid_m1_probe',
          localeCode: 'vi',
          notificationsAuthorized: true,
        );
        expect(status404, PushBackendBindingStatus.unavailable);
        expect(gateway.isBackendSupported, isFalse);

        final gateway501 = HttpPushDeviceBindingGateway(api, platformOverride: TargetPlatform.iOS);
        when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body')))
            .thenThrow(const AppException(ModuleUnavailableFailure(code: 'NOT_IMPLEMENTED')));

        final status501 = await gateway501.upsertCurrentDevice(
          registrationId: 'fid_m1_probe_ios',
          localeCode: 'en',
          notificationsAuthorized: true,
        );
        expect(status501, PushBackendBindingStatus.unavailable);
        expect(gateway501.isBackendSupported, isFalse);
      },
    );

    test('fails closed as failure when response lacks bindingId or network/auth error occurs', () async {
      when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body')))
          .thenAnswer((_) async => <String, Object?>{'success': true, 'data': <String, Object?>{}});

      final missingIdStatus = await gateway.upsertCurrentDevice(
        registrationId: 'fid_abc123',
        localeCode: 'vi',
        notificationsAuthorized: true,
      );
      expect(missingIdStatus, PushBackendBindingStatus.failure);
      expect(gateway.activeBindingId, isNull);

      when(() => api.put(HttpPushDeviceBindingGateway.currentDevicePath, body: any(named: 'body')))
          .thenThrow(const AppException(NetworkFailure()));

      final offlineStatus = await gateway.upsertCurrentDevice(
        registrationId: 'fid_abc123',
        localeCode: 'vi',
        notificationsAuthorized: true,
      );
      expect(offlineStatus, PushBackendBindingStatus.failure);
    });

    test(
      'DI registers UnavailablePushDeviceBindingGateway in M1 and HttpPushDeviceBindingGateway when approved',
      () async {
        final m1Container = GetIt.asNewInstance()
          ..registerSingleton<ApiClient>(api)
          ..registerSingleton<AppConfig>(
            const AppConfig(environment: AppEnvironment.production, apiBaseUrl: 'https://api.kindexa.vn/api/v1'),
          );
        registerNotificationsModule(m1Container);
        expect(m1Container<PushDeviceBindingGateway>(), isA<UnavailablePushDeviceBindingGateway>());
        await m1Container.reset();

        final m2Container = GetIt.asNewInstance()
          ..registerSingleton<ApiClient>(api)
          ..registerSingleton<AppConfig>(
            const AppConfig(
              environment: AppEnvironment.production,
              apiBaseUrl: 'https://api.kindexa.vn/api/v1',
              fcmEnabled: true,
              fcmProdApproved: true,
            ),
          );
        registerNotificationsModule(m2Container);
        expect(m2Container<PushDeviceBindingGateway>(), isA<HttpPushDeviceBindingGateway>());
        await m2Container.reset();
      },
    );
  });
}
