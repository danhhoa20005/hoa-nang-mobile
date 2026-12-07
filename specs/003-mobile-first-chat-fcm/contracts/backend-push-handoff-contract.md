# Contract Summary: Proposed Backend Push & Realtime Handoff (Negotiation Spec — NOT Live)

> **IMPORTANT**: None of these proposed endpoints are added to `lib/core/network/api_endpoints.dart` in M1. Full specification is published in `docs/handoff/CHAT_PUSH_BACKEND_CONTRACT.md`.

- `PUT /push/devices/current`: Authenticated idempotent FID upsert (`registrationKind: "fid"`, `registrationId`, `platform`, `appVersion`, `locale`, `notificationsAuthorized`) -> `{ "data": { "bindingId": "...", "status": "active", "updatedAt": "..." } }`. Server derives `tenantId`/`userId`/`role` strictly from JWT.
- `DELETE /push/devices/:bindingId`: Authenticated idempotent revocation; also executed atomically server-side on logout/session revocation/rebind.
- Auth/Tenant Capability Flag: Server exposes `pushCapability` (`enabled`, `registrationKind: "fid"`, `contractVersion: "1"`), defaulting to disabled when absent.
- Generic Non-PII FCM Envelope: `notification: { title: "Hoa Nắng", body: generic }` + `data: { v: "1", type, eventId, expiresAt, optional conversationId/notificationId/tenantId }`, Android channels `hn_general_v1` / `hn_chat_v1`.
