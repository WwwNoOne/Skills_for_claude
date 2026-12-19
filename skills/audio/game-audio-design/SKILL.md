---
name: game-audio-design
description: >-
  Engine-agnostic Game Audio & Sound Design guidelines for Roblox, Godot, Unity, FMOD, and Wwise:
  mixer bus architecture (Master/SFX/Music/VO/UI), spatial 2D/3D audio, voice stealing and pooling,
  pitch/volume randomization, adaptive music layers, and loudness mixing (LUFS). Use when designing
  a game's sound architecture, fixing audio clipping/fatigue, or building an AudioManager.
---

# Game Audio & Sound Design Architecture

## 1. Mixer & Bus Hierarchy

Always route audio through explicit buses—never play raw sounds directly at full gain without mix control:

```text
Master (Limiter at -1.0 dBTP, target -14 to -16 LUFS integrated)
├── Music       (Dynamic/adaptive stems; ducked -3 to -6 dB during VO or big impacts)
├── SFX         (Gameplay feedback; highest priority in combat)
│   ├── Combat  (Impacts, weapons, abilities)
│   ├── Foley   (Footsteps, cloth, pickups)
│   └── Ambience (Bed loops, weather, room tone)
├── UI          (Non-spatial 2D clicks, hovers, rewards, alerts)
└── VO          (Dialogue, announcer, callouts)
```

Expose **Master, Music, SFX, and VO** volume sliders in Settings using a **logarithmic (dB) curve** (`dB = 20 * log10(linear)`), never linear amplitude mapping.

## 2. Eliminating Ear Fatigue & Audio Clipping

- **Variation on Every Repeated Sound**: For footsteps, gunshots, coin pickups, and hits:
  - Maintain **3–5 audio variants** (round-robin or shuffle-without-immediate-repeat).
  - Randomize pitch (`±5%` to `±10%`, i.e., `0.93–1.07`) and volume (`±1.5 dB`).
- **Voice Limiting & Cooldowns**:
  - Cap simultaneous instances of the same sound (e.g., max 3–4 concurrent coin or explosion sounds) with a short retrigger cooldown (`30–60ms`) to prevent phase cancellation and ear-piercing clipping.
  - Use **audio pooling** (pre-allocated `AudioSource` / `AudioStreamPlayer` / pooled `Sound` instances) instead of instantiating/destroying nodes per shot.
- **Frequency Separation**: Carve space so music, ambience, and SFX don't fight in the same band—high-pass footsteps/UI clicks (`100–200 Hz`) so sub-bass stays reserved for heavy impacts and basslines.

## 3. Spatial 2D/3D Audio & Feedback

- **3D Attenuation**: Use logarithmic/inverse-square rolloff with realistic `MinDistance` (full volume radius) and `MaxDistance` (inaudible cutoff).
- **Mono for 3D, Stereo for 2D**: Always export positional 3D SFX as **Mono** (stereo files break panning/attenuation in most engines). Keep Music, Ambience beds, and UI in **Stereo**.
- **Format Standards**:
  - Short, frequent SFX (hits, UI, footsteps): uncompressed WAV/PCM in memory for zero decode latency.
  - Long loops (music, ambience): OGG Vorbis (or compressed streaming) to save RAM.

## 4. Adaptive Music & Emotional Pacing

- **Vertical Layering**: Keep synced stems (e.g., `Explore`, `Tension`, `Combat`) playing on the same clock and crossfade volumes over `1–2s` on state changes.
- **Horizontal Transitions**: Transition between sections on musical bar/beat boundaries (quantized stingers/bridges) rather than abrupt mid-bar cuts.

## 5. Audio Verification Checklist

- [ ] Playtest with **headphones and laptop speakers** (confirm bass/impacts still read on small speakers).
- [ ] Trigger 20 simultaneous hits/pickups: zero clipping, zero distortion, voice cap holds.
- [ ] Mute Music → gameplay remains 100% readable via SFX alone.
- [ ] Pause/minimize game → audio pauses or ducks cleanly; scene reload leaves zero stuck looping sounds.
