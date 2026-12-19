---
name: game-design-core
description: >-
  Engine-agnostic Game Design & GDD workflow: core gameplay loop (30-second test), design pillars,
  progression and economy balancing, game feel/juice, onboarding, level pacing, retention hooks, and
  playtest telemetry. Use when designing a new game concept, writing a GDD, fixing boring/unbalanced
  gameplay, designing progression or economies, or running playtest iterations.
---

# Game Design Core (GDD, Loops, Feel & Balancing)

## 1. Design Pillars & The 30-Second Core Loop

Before writing code or making final art, lock down two things:
1. **3 Design Pillars**: Short, opinionated rules that settle trade-offs (e.g., *"Movement is combat"*, *"Every mistake is readable in 0.2s"*, *"Zero mandatory text tutorials"*). If a feature contradicts a pillar, cut it.
2. **The 30-Second Test**: Write the core loop as:
   `Goal / Threat -> Player Action -> Immediate Feedback -> Meaningful Consequence / Reward -> Next Decision`
   - If the greybox version of this 30-second loop is not fun with cubes and placeholder sounds, **do not add content, skins, or meta-progression yet**—fix the loop first.

## 2. Concise GDD Template (Living Document)

Keep the GDD short, actionable, and verifiable (avoid 40-page novels):
- **Hook & Fantasy**: One sentence—who is the player, what do they do, why does it feel awesome?
- **Core Loop + Meta Loop**: Moment-to-moment (seconds), session loop (5–20 min), long-term progression (days/weeks).
- **Controls & Verbs**: List the 3–6 primary verbs (Move, Dash, Strike, Craft, Trade) and how they combine.
- **Win/Fail States & Stakes**: What tension drives decisions? What happens on failure (recovery time should be fast—<3s retry in action games)?
- **Scope Cut Line**: Explicit **MVP (playable)** vs **Post-MVP** list.

## 3. Game Feel ("Juice") & Readability

Every player verb should have 3 clear phases:
- **Anticipation** (wind-up pose, audio cue, telegraph indicator — gives fairness and weight).
- **Impact** (hitstop 30–80ms, directional knockback, micro camera shake, burst VFX, punchy transient SFX).
- **Recovery / Follow-Through** (cancel windows, coyote time 80–120ms, input buffering 100–150ms so controls feel forgiving and responsive).

## 4. Economy, Progression & Difficulty Curves

- **Faucets vs Sinks**: Document every currency/resource source (faucet) and drain (sink). Without meaningful sinks, economies inflate and rewards lose value.
- **Pacing Curve**: Alternate **Tension** (new mechanic, hard encounter, boss) with **Release** (safe zone, upgrade choice, exploration, loot reveal).
- **Onboarding (First 60 Seconds)**: Teach one verb at a time inside a safe space before combining them. Show through environment & affordances before pop-up modals.
- **Data-Driven Balancing**: Put all tunables (HP, damage, cooldowns, prices, drop weights, XP curves) in a single config table/JSON/ScriptableObject so balancing never requires code rewrites.

## 5. Playtest Loop & Anti-Patterns

- **Watch, Don't Explain**: During a playtest, stay silent. Note where players hesitate, misread UI, die unfairly, or stop smiling.
- **Avoid Common Traps**:
  - *Polish before fun*: spending days on shaders/menus before the greybox loop works.
  - *Feature creep*: adding a 2nd game mode before the 1st is retentive.
  - *Hidden math*: opaque stats or RNG drops with no pity/feedback.
