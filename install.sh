#!/bin/sh
# Instala o actualiza el contrato de agent-kit en un repo git.
#
# Uso: sh install.sh [--actualizar] [--con-actions] [ruta-del-repo]   (por defecto, la carpeta actual)
#
# Sin opciones: copia lo que falte y nunca pisa un archivo que ya existe.
# Con --actualizar: además reemplaza los archivos del kit (el motor del gate, el script de medidas, el
# hook y la guardia) por la versión nueva. Los archivos del proyecto (AGENTS.md, scripts/gate.pasos,
# docs/) no se tocan.
# Con --con-actions: además instala la segunda corrida del gate en GitHub Actions.
set -eu

KIT=$(cd "$(dirname "$0")" && pwd)
VERSION=$(cat "$KIT/VERSION")
ACTUALIZAR=no
CON_ACTIONS=no
DEST=""
for arg in "$@"; do
  case $arg in
    --actualizar) ACTUALIZAR=si ;;
    --con-actions) CON_ACTIONS=si ;;
    -*) echo "error: opción desconocida: $arg" >&2; exit 2 ;;
    *) DEST=$arg ;;
  esac
done
DEST=${DEST:-$PWD}

if ! git -C "$DEST" rev-parse --show-toplevel >/dev/null 2>&1; then
  echo "error: $DEST no es un repo git" >&2
  exit 1
fi
DEST=$(git -C "$DEST" rev-parse --show-toplevel)

# Archivo del proyecto: se crea si falta y nunca se pisa.
copiar() {
  origen="$KIT/plantillas/$1"
  destino="$DEST/$2"
  if [ -e "$destino" ]; then
    echo "  ya existe, no se toca: $2"
  else
    mkdir -p "$(dirname "$destino")"
    cp "$origen" "$destino"
    echo "  creado: $2"
  fi
}

# Archivo del kit: se crea si falta; con --actualizar se reemplaza por la versión nueva.
# <marca> es el texto que identifica al archivo como del kit. Si el archivo que hay no la tiene,
# alguien lo editó o es de una versión vieja con los pasos adentro: no se pisa.
del_kit() {
  origen="$KIT/plantillas/$1"
  destino="$DEST/$2"
  marca=$3
  if [ ! -e "$destino" ]; then
    mkdir -p "$(dirname "$destino")"
    cp "$origen" "$destino"
    echo "  creado: $2"
  elif cmp -s "$origen" "$destino"; then
    echo "  al día: $2"
  elif ! grep -q "$marca" "$destino"; then
    echo "  AVISO: $2 no es el archivo del kit (fue editado o es anterior a la 0.2)."
    echo "         No se pisa. Pasá sus pasos a scripts/gate.pasos, borralo y volvé a correr."
    PENDIENTE=si
  elif [ "$ACTUALIZAR" = no ]; then
    echo "  hay versión nueva de $2 (usar --actualizar)"
    PENDIENTE=si
  else
    cp "$origen" "$destino"
    echo "  actualizado: $2"
  fi
}

PENDIENTE=no
anterior=$(cat "$DEST/.agent-kit-version" 2>/dev/null || echo "sin instalar")
echo "agent-kit $VERSION en $DEST (antes: $anterior)"

del_kit scripts/gate                  scripts/gate          'agent-kit:motor'
del_kit scripts/gate-medidas          scripts/gate-medidas  'agent-kit:medidas'

# El hook va a la carpeta de hooks de .git: la comparten todos los worktrees y no depende de la
# rama. Así un push desde una rama sin el kit también queda frenado.
HOOKS=$(git -C "$DEST" rev-parse --path-format=absolute --git-common-dir)/hooks
hooks_propio=$(git -C "$DEST" config --get core.hooksPath || true)
if [ -n "$hooks_propio" ]; then
  echo "  AVISO: core.hooksPath apunta a '$hooks_propio'. git usa esa carpeta y no la de .git:"
  echo "         el pre-push del kit no va a correr hasta que lo quites (git config --unset core.hooksPath)."
  PENDIENTE=si
fi
origen="$KIT/plantillas/githooks/pre-push"
if [ ! -e "$HOOKS/pre-push" ]; then
  mkdir -p "$HOOKS"; cp "$origen" "$HOOKS/pre-push"; echo "  creado: hook pre-push (en .git/hooks)"
elif cmp -s "$origen" "$HOOKS/pre-push"; then
  echo "  al día: hook pre-push"
elif ! grep -q 'agent-kit:hook' "$HOOKS/pre-push"; then
  echo "  AVISO: ya hay un pre-push que no es del kit en .git/hooks. No se pisa: el gate no corre al hacer push."
  PENDIENTE=si
elif [ "$ACTUALIZAR" = no ]; then
  echo "  hay versión nueva del hook pre-push (usar --actualizar)"; PENDIENTE=si
else
  cp "$origen" "$HOOKS/pre-push"; echo "  actualizado: hook pre-push"
fi
chmod +x "$HOOKS/pre-push" 2>/dev/null || true

# Guardia de Claude Code: bloquea lo que el agente no decide (saltear o forzar un push, mergear,
# desarmar los controles). El script es del kit; .claude/settings.json, que lo carga, es del proyecto.
del_kit claude/hooks/agent-kit-guardia.sh .claude/hooks/agent-kit-guardia.sh 'agent-kit:guardia'
if [ ! -e "$DEST/.claude/settings.json" ]; then
  copiar claude/settings.json         .claude/settings.json
elif ! grep -q 'agent-kit-guardia' "$DEST/.claude/settings.json"; then
  echo "  AVISO: .claude/settings.json ya existe y no carga la guardia. No se pisa."
  echo "         Sumale a mano el hook PreToolUse y las reglas de $KIT/plantillas/claude/settings.json"
fi

copiar AGENTS.md                      AGENTS.md
copiar CLAUDE.md                      CLAUDE.md
copiar scripts/gate.pasos             scripts/gate.pasos
copiar docs/mapa-funcionalidades/README.md     docs/mapa-funcionalidades/README.md
copiar docs/mapa-funcionalidades/_plantilla.md docs/mapa-funcionalidades/_plantilla.md
copiar docs/fallos.md                  docs/fallos.md
copiar docs/revision.md                docs/revision.md
copiar docs/specs/_plantilla/spec.md   docs/specs/_plantilla/spec.md
copiar docs/specs/_plantilla/plan.md   docs/specs/_plantilla/plan.md
copiar docs/specs/_plantilla/tareas.md docs/specs/_plantilla/tareas.md

# GitHub Actions: se instala si se pide, y se mantiene al día si ya estaba.
if [ "$CON_ACTIONS" = si ] || [ -e "$DEST/scripts/gate-ci" ]; then
  del_kit scripts/gate-ci             scripts/gate-ci       'agent-kit:ci'
  copiar github/workflows/gate.yml    .github/workflows/gate.yml
fi

chmod +x "$DEST/scripts/gate" "$DEST/scripts/gate-medidas" 2>/dev/null || true

# Los scripts de shell se rompen con finales de línea CRLF.
# docs/fallos.md: varios agentes agregan filas a la vez; "union" junta las de ambos sin conflicto.
for regla in "scripts/gate text eol=lf" "scripts/gate.pasos text eol=lf" "scripts/gate-ci text eol=lf" "scripts/gate-medidas text eol=lf" ".claude/hooks/agent-kit-guardia.sh text eol=lf" "docs/fallos.md merge=union"; do
  if ! grep -qxF "$regla" "$DEST/.gitattributes" 2>/dev/null; then
    echo "$regla" >> "$DEST/.gitattributes"
    echo "  .gitattributes: + $regla"
  fi
done

# "git gate" corre el gate con el sh que trae git: sirve igual en PowerShell, cmd y Git Bash.
alias_actual=$(git -C "$DEST" config --get alias.gate || true)
if [ -z "$alias_actual" ]; then
  git -C "$DEST" config alias.gate '!sh scripts/gate'
  echo "  alias: git gate"
elif [ "$alias_actual" != '!sh scripts/gate' ]; then
  echo "  AVISO: ya hay un alias 'git gate' distinto; no se cambió."
fi

if [ "$PENDIENTE" = no ]; then
  echo "$VERSION" > "$DEST/.agent-kit-version"
fi

echo
if [ "$PENDIENTE" = si ]; then
  echo "Quedó algo sin actualizar (ver arriba). La versión instalada sigue siendo: $anterior"
elif [ "$anterior" = "sin instalar" ]; then
  echo "Listo. Falta:"
  echo "  1. Completar AGENTS.md"
  echo "  2. Configurar scripts/gate.pasos (recién instalado, el gate falla a propósito)"
  echo "  3. Completar docs/mapa-funcionalidades/ (un archivo por funcionalidad)"
  echo "Y desde el primer trabajo: anotar en docs/fallos.md cada corrección a un agente."
  echo "El hook y el alias 'git gate' son de este clon: en un clon nuevo, volver a correr install.sh."
else
  echo "Listo. Versión instalada: $VERSION"
fi
