---
name: godot-engineering
description: >-
  Production Godot 4+ engineering guidelines (GDScript & C#): scene/node composition,
  call-down/signal-up architecture, typed GDScript, Autoloads, finite state machines, physics
  (CharacterBody2D/3D), shaders, resource-driven data, and memory safety. Use when building,
  architecting, optimizing, or debugging games in Godot 4.
---

# Godot 4+ Engineering

## 1. Core Architecture: Composition Over Inheritance

- **Call Down, Signal Up**: Parents call methods on direct children (`$HealthComponent.take_damage(10)`). Children emit typed signals (`signal died(killer: Node)`) upward and never hardcode `get_parent().get_parent()` paths.
- **Reusable Components as Child Nodes**: Build `HealthComponent`, `HitboxComponent`, `HurtboxComponent`, `VelocityComponent`, and `StateMachine` as modular child nodes attached to entities rather than deep inheritance trees.
- **Custom `Resource` for Data**: Define weapons, enemies, items, and stats as `class_name ItemData extends Resource` with `@export` fields (`.tres` files) instead of giant hardcoded dictionaries.
- **Autoloads Strictly for Cross-Scene Services**: Reserve Autoloads for `EventBus`, `AudioManager`, `SaveManager`, `SceneTransition`, and `Settings`. Never dump gameplay entity logic into Autoloads.

## 2. Typed GDScript & Memory Safety

- **Static Typing Everywhere**: Enable strict typing (`var speed: float = 200.0`, `func apply_hit(amount: int) -> void:`). Static typing catches bugs at parse time and significantly improves GDScript VM performance.
- **Guard Freed Instances**: Before accessing cached node references across frames or after `await`, check `if is_instance_valid(target):`.
- **Defer Physics Mutations**: Never enable/disable `CollisionShape2D/3D` or `add_child`/`reparent` during a physics collision callback—use `set_deferred("disabled", true)` or `call_deferred(...)`.
- **Clean Up Tweens & Timers**: Bind tweens to their owning node (`create_tween()`) and kill stale tweens before starting a conflicting one.

## 3. Physics, Input & State Machines

- **Frame Separation**:
  - `_physics_process(delta)`: movement (`move_and_slide()`), raycasts, collision logic, fixed-timestep mechanics.
  - `_process(delta)`: visual interpolation, UI updates, camera smoothing, shaders.
  - `_unhandled_input(event)`: gameplay input (so UI controls consume clicks first in `_gui_input`).
- **Character State Machine**: Keep each state (`Idle`, `Run`, `Jump`, `Attack`, `Hurt`) as a node or class with `enter()`, `exit()`, `physics_update(delta)`, and `handle_input(event)` to avoid nested boolean soup (`is_attacking and not is_dashing and is_on_floor()`).

## 4. Performance & Debugging

- **Avoid Allocations in Hot Loops**: Reuse `PhysicsRayQueryParameters2D/3D` or pre-allocate arrays where possible.
- **Object Pooling / MultiMesh**: Use `MultiMeshInstance2D/3D` for bullets, foliage, or crowds, and pool short-lived projectiles/VFX.
- **Profile Before Guessing**: Use Godot's built-in Profiler, Visual Profiler, and Monitors (draw calls, physics active objects, orphan nodes) to verify fixes.

## 5. Verification Checklist

- [ ] Zero orphan nodes leaked on scene reload (`print_orphan_nodes()`).
- [ ] Zero runtime debugger warnings/errors on startup, gameplay loop, and scene transitions.
- [ ] All physics changes deferred when triggered from `body_entered` / `area_entered`.
- [ ] Input actions mapped in Project Settings (no hardcoded `KEY_SPACE` checks).
