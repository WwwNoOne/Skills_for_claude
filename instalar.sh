#!/usr/bin/env bash
# Instala los skills de este repositorio para Claude Code, Codex y/o Google Antigravity.
#
#   ./instalar.sh                    instala en Claude Code (~/.claude/skills)
#   ./instalar.sh --antigravity      instala en Google Antigravity (~/.gemini/config/skills)
#   ./instalar.sh --codex            instala en Codex (~/.codex/skills)
#   ./instalar.sh --todos            instala en Claude Code, Codex y Antigravity
#   ./instalar.sh --proyecto [ruta]  instala en <ruta>/.agents/skills (por defecto: .)
#   ./instalar.sh --categoria <cat>  instala solo una categoría (ej. programacion/app, vfx)
#   ./instalar.sh --copiar           copia las carpetas en vez de enlazarlas
#   ./instalar.sh --forzar           reemplaza las instalaciones que ya existan
#   ./instalar.sh --dry-run          muestra qué se instalaría sin tocar el disco
#
# Destinos alternativos por variable de entorno:
#   DESTINO=/ruta ./instalar.sh
#   DESTINO_CODEX=/ruta ./instalar.sh --codex
#   DESTINO_ANTIGRAVITY=/ruta ./instalar.sh --antigravity

set -uo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DESTINO_CLAUDE="${DESTINO:-$HOME/.claude/skills}"
DESTINO_CODEX="${DESTINO_CODEX:-${CODEX_HOME:-$HOME/.codex}/skills}"
DESTINO_AGY="${DESTINO_ANTIGRAVITY:-$HOME/.gemini/config/skills}"

MODO="enlazar"
FORZAR=0
DRY_RUN=0
CATEGORIA=""
DESTINOS=()

while [ $# -gt 0 ]; do
  case "$1" in
    --claude) DESTINOS+=("$DESTINO_CLAUDE") ;;
    --codex) DESTINOS+=("$DESTINO_CODEX") ;;
    --antigravity|--agy) DESTINOS+=("$DESTINO_AGY") ;;
    --todos|--todo) DESTINOS=("$DESTINO_CLAUDE" "$DESTINO_CODEX" "$DESTINO_AGY") ;;
    --proyecto)
      if [ $# -ge 2 ] && [[ "$2" != -* ]]; then
        DESTINOS+=("$2/.agents/skills")
        shift
      else
        DESTINOS+=("$PWD/.agents/skills")
      fi
      ;;
    --categoria|-c)
      if [ $# -lt 2 ]; then
        echo "Falta el nombre de la categoría tras $1" >&2
        exit 2
      fi
      CATEGORIA="$2"
      shift
      ;;
    --copiar) MODO="copiar" ;;
    --forzar) FORZAR=1 ;;
    --dry-run|-n) DRY_RUN=1 ;;
    -h|--help) sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; exit 2 ;;
  esac
  shift
done

if [ ${#DESTINOS[@]} -eq 0 ]; then
  DESTINOS=("$DESTINO_CLAUDE")
fi

ORIGEN_BUSQUEDA="$RAIZ/skills"
if [ -n "$CATEGORIA" ]; then
  ORIGEN_BUSQUEDA="$RAIZ/skills/$CATEGORIA"
  if [ ! -d "$ORIGEN_BUSQUEDA" ]; then
    echo "Categoría no encontrada: skills/$CATEGORIA" >&2
    exit 1
  fi
fi

if [ "$DRY_RUN" -eq 0 ]; then
  for d in "${DESTINOS[@]}"; do
    mkdir -p "$d" || { echo "Error: no se pudo crear $d" >&2; exit 1; }
  done
fi

instalados=0
omitidos=0
errores=0

while IFS= read -r skill_md; do
  origen="$(dirname "$skill_md")"
  nombre="$(grep -m1 '^name:' "$skill_md" | sed 's/^name:[[:space:]]*//' | tr -d '"'"'"'')"
  [ -n "$nombre" ] || nombre="$(basename "$origen")"
  nombre="$(echo "$nombre" | tr ' ' '-' | tr -cd '[:alnum:]._-')"

  for destino_base in "${DESTINOS[@]}"; do
    destino="$destino_base/$nombre"
    destino_legible="${destino_base/#$HOME/~}"

    if [ -e "$destino" ] || [ -L "$destino" ]; then
      if [ "$FORZAR" -eq 1 ]; then
        [ "$DRY_RUN" -eq 0 ] && rm -rf "$destino"
      else
        echo "· ya existe: $nombre en $destino_legible (usa --forzar para reemplazarlo)"
        omitidos=$((omitidos + 1))
        continue
      fi
    fi

    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] $nombre  ->  $destino_legible ($MODO)"
      instalados=$((instalados + 1))
    else
      if [ "$MODO" = "copiar" ]; then
        if cp -a "$origen" "$destino"; then
          echo "✓ $nombre  ->  $destino_legible"
          instalados=$((instalados + 1))
        else
          errores=$((errores + 1))
        fi
      else
        if ln -s "$origen" "$destino"; then
          echo "✓ $nombre  ->  $destino_legible"
          instalados=$((instalados + 1))
        else
          errores=$((errores + 1))
        fi
      fi
    fi
  done
done < <(find "$ORIGEN_BUSQUEDA" -name SKILL.md -not -path '*/node_modules/*' | sort)

echo
if [ "$DRY_RUN" -eq 1 ]; then
  echo "[dry-run] Se instalarían: $instalados · Omitidos: $omitidos"
else
  echo "Instalados: $instalados · Omitidos: $omitidos · Errores: $errores"
fi
for d in "${DESTINOS[@]}"; do echo "  destino: ${d/#$HOME/~}"; done
echo "Herramientas sin SKILL.md en la raíz (openrig-studio) y el CLAUDE.md de claude-roblox-game-studio se configuran aparte; ver README.md."
[ "$errores" -eq 0 ] || exit 1
