---
name: flutter-architecture
description: >-
  Production guidelines for Flutter 3.x and Dart 3: feature-first clean architecture, Riverpod or
  BLoC state management, GoRouter navigation, Impeller rendering performance, null-safety, and
  automated widget/integration testing. Use when building, refactoring, or debugging Flutter apps.
---

# Flutter & Dart 3 Engineering

## 1. Project Structure (Feature-First)

Organize by vertical feature rather than giant global `models/` or `screens/` folders:
```text
lib/
├── app/                # MaterialApp, theme, GoRouter, DI bootstrap
├── core/               # Shared networking, storage, errors, UI design tokens
└── features/
    └── <feature>/
        ├── data/       # Repositories, DTOs, remote/local data sources
        ├── domain/     # Entities, use cases, abstract repository contracts
        └── presentation/ # Screens, widgets, Riverpod providers / BLoC cubits
```

## 2. Dart 3 & State Management

- **Modern Dart 3**: Leverage `sealed class` for exhaustive state/result unions (`Loading | Data | Error`), `final class`, pattern matching (`switch` expressions), and records.
- **State Management**:
  - **Riverpod** (`riverpod_annotation` + `AsyncNotifier`): Default for concise, compile-safe DI and async state. Always `ref.watch` inside `build` and `ref.read` inside callbacks.
  - **BLoC / Cubit**: Ideal for strict event-driven flows, auditability, and large teams. Keep Blocs free of `BuildContext`.
- **Immutability**: Use `freezed` or `@immutable` value classes with `copyWith` and value equality so widget rebuilds stay predictable.

## 3. UI & Impeller Performance

- **Const & Granular Rebuilds**: Mark constructors `const` wherever possible. Split large `build()` methods into small `StatelessWidget` classes (not helper methods returning `Widget`) so Flutter can short-circuit rebuilds.
- **Lists & Slivers**: Use `ListView.builder` / `SliverList.builder` for long lists. Never nest unbounded `ListView` inside `Column` without `Expanded` or `CustomScrollView`.
- **Avoid Expensive Effects in Scrolls**: Minimize `Opacity` widgets over large subtrees (prefer animated color/fade transitions), `saveLayer()` calls, and heavy `BackdropFilter` inside scrolling items.
- **Navigation**: Use `GoRouter` with typed routes, declarative auth redirects, and shell routes for persistent bottom navigation bars.

## 4. Platform & Reliability

- **Async Safety**: Always check `if (!context.mounted) return;` before using `BuildContext` across `await` gaps.
- **Dispose Resources**: Dispose every `TextEditingController`, `AnimationController`, `ScrollController`, `FocusNode`, and `StreamSubscription`.
- **Responsive Design**: Use `LayoutBuilder`, `MediaQuery.sizeOf(context)` (not `MediaQuery.of(context)` which triggers extra rebuilds), and `SafeArea`.

## 5. Verification Gate

1. `dart analyze` passes with zero warnings (`flutter_lints` / `very_good_analysis`).
2. `dart format --output=none --set-exit-if-changed .` passes.
3. Run unit tests (repositories/notifiers/cubits) and widget tests (`flutter test`).
4. Profile release/profile mode (`flutter run --profile`) with Flutter DevTools to confirm zero frame jank (<16.6ms / <8.3ms on 120Hz).
