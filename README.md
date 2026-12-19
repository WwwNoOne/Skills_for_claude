# Skills for Claude, Antigravity & Codex

Almacén personal de **Agent Skills** en formato universal `SKILL.md`, compatible con **Google Antigravity**, **Claude Code** y **Codex**. Reúne skills unificados por dominio para desarrollo de videojuegos (**Roblox, Godot, Unity**), **Web**, **Apps móviles**, **Modelado 3D**, **Animación**, **VFX**, **Game Design**, **Audio**, **orquestación de agentes** y **creación de contenido**.

## Estructura por categorías

```text
skills/
├── programacion/
│   ├── web/            Full-stack React/Next.js, diseño frontend y API de Claude
│   ├── app/            React Native/Expo, Flutter/Dart 3 y arquitectura móvil
│   └── game/           Roblox Engineering (unificado), Godot 4, Unity 6 y setup
├── modelado/           Pipeline 3D + texturas IA para Roblox y artista Blender
├── animacion/          Roblox Animation Master (unificado) + OpenRig Studio
├── vfx/                Roblox VFX (simulador headless + harvester + Studio MCP)
├── game-design/        Game Design Core (GDD/Loops), UI/UX Master, mapas y packs
├── audio/              Diseño de audio para videojuegos + SFX de Roblox
├── agentes/            Antigravity Skills Architect, orquestación, planning y superpowers
└── contenido/
    ├── youtube/        Guiones, SEO, retención, Shorts y marketing
    └── video/          Vídeo generado con código (Canvas, Three.js, Remotion, FFmpeg)
```

- Índice detallado de cada skill: **[CATALOGO.md](CATALOGO.md)**
- Origen, unificaciones y licencias: **[CREDITOS.md](CREDITOS.md)**

## Instalación

Todos los skills siguen el estándar `SKILL.md` con frontmatter `name` y `description` y carga progresiva (`references/` + `scripts/`).

```bash
./instalar.sh                        # Claude Code  -> ~/.claude/skills
./instalar.sh --antigravity          # Antigravity  -> ~/.gemini/config/skills
./instalar.sh --codex                # Codex        -> ~/.codex/skills
./instalar.sh --todos                # los tres a la vez
./instalar.sh --proyecto             # proyecto actual -> ./.agents/skills
./instalar.sh --categoria audio      # solo una categoría (ej. programacion/app, vfx)
./instalar.sh --dry-run --todos      # previsualiza sin escribir en disco
./instalar.sh --copiar --forzar      # copia en vez de enlazar y reemplaza existentes
```

### Google Antigravity

Antigravity descubre skills automáticamente en:
- **Global**: `~/.gemini/config/skills/` (`./instalar.sh --antigravity`)
- **Por proyecto**: `.agents/skills/` (o `.agent/skills/`) en la raíz del workspace (`./instalar.sh --proyecto /ruta/al/proyecto`)

Usa **progressive disclosure**: solo inyecta `name` y `description` en el contexto inicial y lee el resto del `SKILL.md` y sus `references/` únicamente cuando decide activar el skill.

### Claude Code (y Herdr)

Claude Code lee `~/.claude/skills/` (global) y `.claude/skills/` (por proyecto). Si lo lanzas desde Herdr no hace falta nada especial: Herdr abre el CLI en un panel y usa la configuración global.

### Codex

Codex 0.150+ lee `$CODEX_HOME/skills` (`~/.codex/skills/`) y `.agents/skills/` por proyecto.
- No instales los mismos skills en `~/.codex/skills/` y `~/.agents/skills/` a la vez para evitar duplicados.

## Skills maestras unificadas

Para evitar solapamientos y ruido de contexto, las skills redundantes se han consolidado en **5 skills maestras** que conservan todos los scripts originales y organizan las guías secundarias en `references/`:

| Skill maestra | Qué unifica |
|---|---|
| `programacion/game/roblox-engineering` | `roblox-code` + `roblox-security`, `roblox-datastores`, `roblox-remote-events`, `roblox-performance`, `roblox-monetization` |
| `modelado/roblox-3d-pipeline` | `roblox-3d-model` + `roblox-texture-gen` |
| `animacion/roblox-animation-master` | `roblox-animation` + `roblox-animations` + `animate-roblox-characters` + animaciones de `vfxskill` |
| `vfx/roblox-vfx` | `roblox-vfx` + referencias Studio MCP de `vfxskill` |
| `game-design/roblox-ui-master` | `roblox-ui` + `roblox-ui-designer` + `figma-to-roblox-ui` + `roblox-gui` |

## Métricas en Herdr

Para ver contexto, tokens y cuota restante (5h / 7d) de los agentes que corren en Herdr:

```bash
./herdr/instalar-metricas-herdr.sh
```

Instala el recolector (`herdr-agent-usage`), un panel propio y los atajos `Ctrl+Shift+M` (escritorio) y `prefix+shift+m` (TUI). Detalles en [herdr/README.md](herdr/README.md).

## Requisitos habituales (Roblox / 3D)

Python 3, [Rojo](https://rojo.space), [Wally](https://wally.run), [Lune](https://lune-org.github.io/docs),
[Selene](https://github.com/Kampfkarren/selene), [StyLua](https://github.com/JohnnyMorganz/StyLua),
Blender y el MCP oficial de Roblox Studio. El skill `programacion/game/roblox-skills-setup` comprueba todo y guía la instalación de lo que falte.

## Aviso

Incluye skills propios y contenido de terceros recopilado con fines personales. Cada aportación conserva la licencia de su repositorio original; revisa [CREDITOS.md](CREDITOS.md) antes de redistribuirlo o usarlo comercialmente.
