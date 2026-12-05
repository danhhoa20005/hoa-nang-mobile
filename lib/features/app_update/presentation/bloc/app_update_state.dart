part of 'app_update_bloc.dart';

enum AppUpdateManualStatus { idle, upToDate, updateAvailable, failed }

final class AppUpdateState extends Equatable {
  const AppUpdateState({
    required this.currentVersion,
    this.isChecking = false,
    this.availableRelease,
    this.dismissedVersion,
    this.autoPromptTick = 0,
    this.manualCheckResultTick = 0,
    this.manualStatus = AppUpdateManualStatus.idle,
    this.manualFailure,
  });

  final String currentVersion;
  final bool isChecking;
  final AppReleaseInfo? availableRelease;
  final String? dismissedVersion;
  final int autoPromptTick;
  final int manualCheckResultTick;
  final AppUpdateManualStatus manualStatus;
  final Failure? manualFailure;

  AppUpdateState copyWith({
    String? currentVersion,
    bool? isChecking,
    AppReleaseInfo? availableRelease,
    bool clearAvailableRelease = false,
    String? dismissedVersion,
    int? autoPromptTick,
    int? manualCheckResultTick,
    AppUpdateManualStatus? manualStatus,
    Failure? manualFailure,
    bool clearManualFailure = false,
  }) {
    return AppUpdateState(
      currentVersion: currentVersion ?? this.currentVersion,
      isChecking: isChecking ?? this.isChecking,
      availableRelease: clearAvailableRelease ? null : (availableRelease ?? this.availableRelease),
      dismissedVersion: dismissedVersion ?? this.dismissedVersion,
      autoPromptTick: autoPromptTick ?? this.autoPromptTick,
      manualCheckResultTick: manualCheckResultTick ?? this.manualCheckResultTick,
      manualStatus: manualStatus ?? this.manualStatus,
      manualFailure: clearManualFailure ? null : (manualFailure ?? this.manualFailure),
    );
  }

  @override
  List<Object?> get props => [
    currentVersion,
    isChecking,
    availableRelease,
    dismissedVersion,
    autoPromptTick,
    manualCheckResultTick,
    manualStatus,
    manualFailure,
  ];
}
