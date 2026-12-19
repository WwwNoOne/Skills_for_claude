---
name: mobile-architecture
description: >-
  Cross-platform mobile engineering patterns applicable to React Native, Flutter, Swift/iOS, and
  Kotlin/Android: offline-first sync, secure auth & biometrics, push notifications, deep links,
  battery/network resilience, crash telemetry, and App Store / Google Play release readiness.
  Use when designing mobile system architecture or preparing an app for production release.
---

# Mobile System Architecture & Release Readiness

## 1. Offline-First & Network Resilience

- **Local Source of Truth**: Render from local storage (SQLite/Realm/MMKV) immediately on launch, then reconcile with the server in the background.
- **Mutation Queue**: Queue offline writes with client-generated UUIDs (idempotency keys) and timestamps; retry with exponential backoff + jitter when connectivity returns.
- **Timeouts & Cancellation**: Every HTTP request must have explicit connect/read timeouts and cancel cleanly when the user leaves a screen.
- **Graceful Degradation**: Distinguish between *no internet*, *server 5xx*, and *401 expired session* in UI states—never show infinite spinners.

## 2. Security, Auth & Privacy

- **Token Lifecycle**: Store refresh/access tokens in OS hardware-backed storage (iOS Keychain / Android Keystore). Implement single-flight token refresh so concurrent 401s don't race and log the user out.
- **Biometrics**: Gate sensitive actions (payments, vault unlock) with OS biometric APIs backed by Keychain/Keystore access control—not just a boolean flag in preferences.
- **Data Minimization**: Never log tokens, PII, or full payloads in production logs or crash breadcrumbs.
- **Certificate / Transport**: Enforce HTTPS/TLS 1.2+ (ATS on iOS, Network Security Config on Android).

## 3. Push Notifications & Deep Linking

- **Universal Links (iOS) & App Links (Android)**: Configure `.well-known/apple-app-site-association` and `.well-known/assetlinks.json` alongside custom URL schemes as fallback.
- **Notification Routing**: Handle all 3 app states when a user taps a notification: **foreground**, **background**, and **cold-killed launch**.
- **Token Hygiene**: Refresh and sync FCM/APNs device tokens on login, token rotation, and **unregister on logout** so the next user on the device doesn't receive private pushes.

## 4. Battery, Memory & Telemetry

- **Background Work**: Use OS-scheduled background tasks (`BGTaskScheduler` / `WorkManager`) instead of polling timers.
- **Observability**: Wire crash reporting (Sentry / Crashlytics) with dSYMs / ProGuard-R8 mapping uploads in CI so production stack traces are symbolicated.
- **Feature Flags & Kill Switches**: Support minimum-supported-version checks (soft update banner vs forced update screen) and remote kill switches for risky features.

## 5. App Store & Google Play Checklist

- [ ] Privacy manifest (`PrivacyInfo.xcprivacy` on iOS) and Play Data Safety form match actual SDKs.
- [ ] Account deletion flow available in-app (mandatory on both stores if account creation exists).
- [ ] Release builds signed, obfuscated/minified (R8/ProGuard), and tested on low-end + notch/tablet devices.
- [ ] Cold start time, offline behavior, and permission denial flows verified.
