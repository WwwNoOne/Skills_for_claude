---
name: react-native-expo
description: >-
  Production guidelines for React Native (New Architecture: Fabric & TurboModules) and Expo SDK
  (Expo Router, EAS Build, Reanimated, FlashList, native permissions, offline storage). Use when
  building, optimizing, or debugging cross-platform iOS/Android apps with React Native or Expo.
---

# React Native & Expo Engineering

## 1. Architecture & Navigation

- **Expo Managed / Prebuild (CNG)**: Prefer Continuous Native Generation (`app.config.ts` + Config Plugins) over hand-editing `ios/` and `android/` unless a custom native integration requires bare workflow.
- **Expo Router (File-Based Routing)**:
  - Keep route groups clean: `(auth)/`, `(tabs)/`, `(modals)/`.
  - Co-locate screen-specific components outside `app/` (e.g., `src/features/<feature>/`) so `app/` only contains thin route wrappers.
- **Typed Environment & Secrets**: Only prefix truly public keys with `EXPO_PUBLIC_`. Never bundle API secrets in the mobile binary—proxy sensitive calls through your backend.

## 2. Performance (60/120 FPS)

- **Lists**: Use `@shopify/flash-list` (with `estimatedItemSize`) or tuned `FlatList` (`keyExtractor`, memoized `renderItem`, `removeClippedSubviews`). Never render dynamic lists inside a `ScrollView` with `.map()`.
- **Animations & Gestures**: Run animations on the UI thread using `react-native-reanimated` worklets and `react-native-gesture-handler`—avoid driving layout animations with JS-thread `setState`.
- **Images**: Use `expo-image` with disk/memory caching, blurhash placeholders, and appropriately sized remote assets.
- **Re-renders**: Avoid inline object/function allocations in hot list items; profile with React DevTools / Flipper / Radon when scrolling drops frames.

## 3. Native Platform Polish

- **Safe Areas & Keyboard**: Wrap screens properly with `react-native-safe-area-context` (`useSafeAreaInsets`) and handle keyboard occlusion (`KeyboardAvoidingView` or `react-native-keyboard-controller`).
- **Permissions**: Request permissions **just-in-time** with a clear pre-prompt explaining value, and gracefully handle `"denied"` / `"blocked"` states with a direct link to OS Settings (`Linking.openSettings()`).
- **Platform Parity**: Respect iOS vs Android conventions (back gestures, haptics via `expo-haptics`, status bar style, font scaling / `allowFontScaling`).

## 4. Storage, Networking & Releases

- **Storage**: Use `expo-secure-store` (Keychain/Keystore) for tokens, `react-native-mmkv` for fast synchronous key-value state, and SQLite (`expo-sqlite` / Drizzle) for structured offline data.
- **Server State**: Use TanStack Query with `NetInfo` online manager and `AppState` focus refetching.
- **EAS Build & Updates**: Maintain `development`, `preview`, and `production` profiles in `eas.json`. Remember `expo-updates` OTA only ships JS/asset changes—any native dependency change requires a new binary build (`runtimeVersion` policy).

## 5. Verification Checklist

1. `npx tsc --noEmit` and `npx expo-doctor` pass with zero errors.
2. Test on **both** iOS and Android (simulator + real device for camera/haptics/push).
3. Verify cold start, offline launch, background/foreground resume, and deep link handling.
