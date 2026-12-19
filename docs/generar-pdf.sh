#!/bin/sh
# Genera los PDF de las guías a partir de sus HTML. Necesita Edge o Chrome y corre en Git Bash.
# Uso: sh docs/generar-pdf.sh
set -eu
cd "$(dirname "$0")"

nav=""
for candidato in \
  "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" \
  "/c/Program Files/Microsoft/Edge/Application/msedge.exe" \
  "/c/Program Files/Google/Chrome/Application/chrome.exe"; do
  if [ -x "$candidato" ]; then nav=$candidato; break; fi
done
if [ -z "$nav" ]; then
  echo "error: no encontré Edge ni Chrome" >&2
  exit 1
fi

generar() {
  html=$1
  pdf=${html%.html}.pdf
  if [ ! -f "$html" ]; then
    echo "  falta: $html"
    return 0
  fi
  "$nav" --headless --disable-gpu --no-pdf-header-footer \
    --print-to-pdf="$(cygpath -w "$PWD/$pdf")" \
    "file:///$(cygpath -m "$PWD/$html")" >/dev/null 2>&1
  echo "  generado: docs/$pdf"
}

generar metodo/guia-metodo.html
generar casos/aulaquest/guia-aulaquest.html
