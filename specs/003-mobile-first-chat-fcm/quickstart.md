# Quickstart & Verification Commands (`003-mobile-first-chat-fcm`)

```bash
cd mobile
flutter pub get --enforce-lockfile
dart run tools/merge_arb.dart && flutter gen-l10n
TZ=UTC flutter test test/features/chat/ test/features/notifications/ test/app/session_scope_account_switch_cleanup_test.dart -r compact
TZ=UTC bash tools/run_quality_gates.sh --full
```

Default build keeps `FCM_ENABLED=false` and requires zero Firebase credentials. See `docs/handoff/CHAT_PUSH_MOBILE_READINESS.md` for dev Firebase (`M2`) and Backend (`M3`) activation runbooks.
