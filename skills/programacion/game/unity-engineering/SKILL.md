---
name: unity-engineering
description: >-
  Production Unity 6 LTS & C# game engineering guidelines: ScriptableObject data architecture,
  New Input System, URP rendering, Addressables asset loading, zero-GC hot paths, async/Awaitable
  patterns, and Profiler/Frame Debugger optimization. Use when building, refactoring, or profiling
  2D/3D games in Unity.
---

# Unity 6 LTS & C# Engineering

## 1. Architecture & Decoupling

- **Composition & Small `MonoBehaviour`s**: Keep each component focused on one responsibility. Prefer `[SerializeField] private` fields over `public` fields to preserve encapsulation while exposing tunables in the Inspector.
- **ScriptableObject Data & Event Channels**:
  - Store immutable config/stats (weapons, abilities, loot tables, wave definitions) in `ScriptableObject` assets so designers iterate without touching code.
  - Use `ScriptableObject` Event Channels or C# events (`event Action<int>`) to decouple UI, Audio, and Gameplay systems instead of `GameObject.Find` or sprawling Singletons.
- **Assembly Definitions (`.asmdef`)**: Split project code into logical assemblies (`Core`, `Gameplay`, `UI`, `Editor`, `Tests`) to keep compile times fast and enforce dependency boundaries.

## 2. Lifecycle, Physics & Input

- **Fixed vs Frame Updates**:
  - `FixedUpdate()`: `Rigidbody` forces/velocities and deterministic physics.
  - `Update()`: input sampling, timers, state transitions.
  - `LateUpdate()`: camera follow/aim after target movement finishes.
- **New Input System**: Always use `InputAction` / `PlayerInput` (generated C# wrapper class) rather than legacy `Input.GetKey`. Subscribe in `OnEnable()` and unsubscribe in `OnDisable()`.
- **Async with `Awaitable` (Unity 6) / UniTask**: Always pass `destroyCancellationToken` to async loops so destroyed objects never throw `MissingReferenceException` or leak tasks.

## 3. Zero-GC Hot Paths & Performance

- **No Per-Frame Allocations in `Update`/`FixedUpdate`**:
  - Never call `GetComponent`, `FindObjectOfType`, `Camera.main` (cache it!), LINQ queries, or string concatenation in hot loops.
  - Use non-allocating physics queries: `Physics.OverlapSphereNonAlloc`, `Physics.RaycastNonAlloc`, `Physics2D.OverlapCircle`.
  - Pre-cache shader property IDs (`Shader.PropertyToID("_BaseColor")`) and Animator hashes (`Animator.StringToHash("Speed")`).
- **Object Pooling**: Use `UnityEngine.Pool.ObjectPool<T>` for projectiles, enemies, damage numbers, and VFX.
- **Assets**: Use **Addressables** instead of `Resources.Load` so memory footprints stay controlled and unloadable.

## 4. Profiling & Verification Gate

1. **Zero Compiler Warnings** in project assemblies; run EditMode & PlayMode tests (`Unity Test Framework`).
2. **Unity Profiler**: Check CPU main thread, GC.Alloc column (target **0 B/frame** during steady gameplay), and Physics time.
3. **Frame Debugger / GPU Profiler**: Inspect draw calls, SRP Batcher compatibility, overdraw, and shadow caster count in URP.
4. **Memory Profiler**: Verify scene transitions unload unused textures, meshes, and Addressables cleanly.
