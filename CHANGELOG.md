# Cambios

Cada versión dice qué agrega y qué fallo la motivó. El detalle está en `docs/decisiones/`.

## 0.2.0 — 2026-12-19

Primer cambio que nace del uso: el agente de AulaQuest leyó el kit, intentó instalarlo y reportó
ocho problemas. Decisión [0006](docs/decisiones/0006-gate-en-dos-archivos-y-version.md).

- El gate se separa en motor del kit (`scripts/gate`) y pasos del proyecto (`scripts/gate.pasos`).
- `install.sh --actualizar` y archivo de versión por proyecto.
- El hook pasa el rango de commits que salen (`GATE_RANGO`) y vive en `.git/hooks`: cubre todas
  las ramas y worktrees.
- Un push con cambios sin commitear queda rojo.
- Datos privados del gate fuera del repo (`$PRIVADO`, `requiere_privado`).
- `git gate`, que corre también desde PowerShell, con `--agente=` y `--tarea=`.
- `saltear`, `archivos_que_salen` y `archivos_en_trabajo` para los pasos.
- La plantilla del mapa sirve también para funcionalidades sin pantalla.
- `docs/revision.md`: instrucciones para el agente que revisa. El rol estaba definido (0005) pero
  no tenía nada escrito.
- `--con-actions`: segunda corrida del gate en GitHub Actions
  ([0007](docs/decisiones/0007-github-actions-y-solo-claude.md)). Probada en la máquina, no en GitHub.

Cómo pasar de 0.1 a 0.2: mover los pasos de `scripts/gate` a `scripts/gate.pasos`, borrar
`scripts/gate` y `.githooks/`, quitar `core.hooksPath` y correr el instalador.

## 0.1.0 — 2026-12-19

Primera versión. Tres partes, probadas solo en repos descartables:

1. **El contrato:** `AGENTS.md` con la tabla "regla → qué la hace cumplir", gate único, hook de
   pre-push e instalador que no pisa nada.
2. **El flujo:** plantillas de spec, plan y tareas con evidencia; mapa de funcionalidades.
3. **La medición:** registro de cada corrida del gate
   ([0002](docs/decisiones/0002-medicion-en-el-gate.md)) y `docs/fallos.md`
   ([0004](docs/decisiones/0004-registro-de-fallos.md)).

Además: método escrito, las dos guías en PDF, y las decisiones sobre herramientas, roles y modelos.
