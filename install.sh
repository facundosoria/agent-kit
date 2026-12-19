#!/bin/sh
# Instala el contrato de agent-kit en un repo git.
# Uso: sh install.sh [ruta-del-repo]   (por defecto, la carpeta actual)
# Nunca pisa un archivo que ya existe.
set -eu

KIT=$(cd "$(dirname "$0")" && pwd)
DEST=${1:-$PWD}

if ! git -C "$DEST" rev-parse --show-toplevel >/dev/null 2>&1; then
  echo "error: $DEST no es un repo git" >&2
  exit 1
fi
DEST=$(git -C "$DEST" rev-parse --show-toplevel)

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

echo "Instalando agent-kit en $DEST"

copiar AGENTS.md                      AGENTS.md
copiar CLAUDE.md                      CLAUDE.md
copiar scripts/gate                   scripts/gate
copiar githooks/pre-push              .githooks/pre-push
copiar docs/mapa-funcionalidades/README.md     docs/mapa-funcionalidades/README.md
copiar docs/mapa-funcionalidades/_plantilla.md docs/mapa-funcionalidades/_plantilla.md
copiar docs/fallos.md                  docs/fallos.md
copiar docs/specs/_plantilla/spec.md   docs/specs/_plantilla/spec.md
copiar docs/specs/_plantilla/plan.md   docs/specs/_plantilla/plan.md
copiar docs/specs/_plantilla/tareas.md docs/specs/_plantilla/tareas.md

chmod +x "$DEST/scripts/gate" "$DEST/.githooks/pre-push" 2>/dev/null || true

# Los scripts de shell se rompen con finales de línea CRLF.
# docs/fallos.md: varios agentes agregan filas a la vez; "union" junta las de ambos sin conflicto.
for regla in "scripts/gate text eol=lf" ".githooks/* text eol=lf" "docs/fallos.md merge=union"; do
  if ! grep -qxF "$regla" "$DEST/.gitattributes" 2>/dev/null; then
    echo "$regla" >> "$DEST/.gitattributes"
    echo "  .gitattributes: + $regla"
  fi
done

# Hooks versionados en el repo; la ruta relativa vale también en cada worktree.
actual=$(git -C "$DEST" config --get core.hooksPath || true)
if [ -z "$actual" ]; then
  git -C "$DEST" config core.hooksPath .githooks
  echo "  core.hooksPath = .githooks"
elif [ "$actual" != ".githooks" ]; then
  echo "  AVISO: core.hooksPath ya apunta a '$actual'; no se cambió. El pre-push no va a correr hasta que lo unifiques."
fi

echo
echo "Listo. Falta:"
echo "  1. Completar AGENTS.md"
echo "  2. Configurar scripts/gate (recién instalado falla a propósito)"
echo "  3. Completar docs/mapa-funcionalidades/ (un archivo por funcionalidad)"
echo "Y desde el primer trabajo: anotar en docs/fallos.md cada corrección a un agente."
