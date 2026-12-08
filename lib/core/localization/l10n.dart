import 'package:flutter/widgets.dart';

import '../../l10n/gen/app_localizations.dart';
import '../errors/failure.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Thông điệp hiển thị cho một [Failure].
///
/// NOTE: Ưu tiên thông điệp tiếng Việt từ server (đã thân thiện, đúng nghiệp
/// vụ) khi ngôn ngữ là tiếng Việt; nếu không có thì dùng chuỗi bản địa hóa.
String failureMessage(AppLocalizations l10n, Failure failure, {bool preferServerMessage = true}) {
  final server = failure.message;
  final useServer = preferServerMessage && server != null && server.isNotEmpty && l10n.localeName.startsWith('vi');
  return switch (failure) {
    NetworkFailure() => l10n.errorNetwork,
    TimeoutFailure(:final isMutation) => isMutation ? l10n.errorTimeoutMutation : l10n.errorTimeout,
    ForbiddenFailure() when failure.isModuleDisabled => l10n.errorModuleDisabled,
    ForbiddenFailure() when failure.isTenantSuspended => l10n.authTenantSuspended,
    MalformedResponseFailure() => l10n.errorMalformed,
    StorageFailure() => l10n.errorStorage,
    CancelledFailure() => '',
    _ when useServer => server,
    BadRequestFailure() => l10n.errorBadRequest,
    UnauthorizedFailure() => l10n.errorUnauthorized,
    ForbiddenFailure() => l10n.errorForbidden,
    NotFoundFailure() => l10n.errorNotFound,
    ConflictFailure() => l10n.errorConflict,
    ValidationFailure() => l10n.errorValidation,
    RateLimitedFailure() => l10n.errorRateLimited,
    VersionIncompatibleFailure() => l10n.errorVersionIncompatible,
    ModuleUnavailableFailure() => l10n.errorModuleUnavailable,
    MaintenanceFailure() => l10n.errorMaintenance,
    ServerFailure() => l10n.errorServer,
    UnknownFailure() => l10n.errorUnknown,
  };
}
