# 0002 — El gate mide y registra cada corrida

Estado: **adoptada** (2026-12-19). Implementada en `plantillas/scripts/gate`.

## Qué hace

1. **Muestra solo lo que falló.** Una línea por paso (`ok` o `FALLO` y su duración). Si un paso
   falla, se muestran las últimas 150 líneas de la salida de ese paso; la salida completa queda
   en `gate-ultima-falla.log`.
2. **Registra cada corrida** en `gate-corridas.tsv`, una línea por corrida, con: fecha, origen
   (`manual` o `pre-push`), rama, commit, resultado (`verde`, `rojo`, `sin-configurar`), duración
   total, paso que falló y duración de cada paso.
3. **Límite de tiempo opcional** (`LIMITE_S`). Si el gate entero tarda más, queda rojo.
4. **Sin pasos, no pasa.** Un gate al que le borraron la línea `sin_configurar` sin agregar
   ningún paso sigue fallando.

## Por qué

- Sin registro no hay datos para la tesis ni forma de saber si el gate cumple su tiempo.
- La salida corta es para el agente: la salida larga de tests le llena el contexto (artículos de
  ingeniería de Anthropic) y le esconde el error.
- El caso "sin pasos" apareció al probar: el gate salía verde sin verificar nada.

## Dónde queda el registro

En `<carpeta .git común>/agent-kit/`. Se cambia con la variable `GATE_DIR_REGISTRO`.

- Lo comparten todos los worktrees del repo, que es como trabajan los agentes en paralelo.
- No ensucia el árbol de trabajo ni hace falta tocar `.gitignore`.
- No se pierde al borrar un worktree.

**Límite conocido:** no está versionado ni respaldado. Si se borra el repo, se pierde. Para la
tesis hay que copiarlo a un lugar seguro al cerrar cada etapa.

## Qué se descartó

- **Registro dentro del árbol de trabajo** (`.gate/`): cada worktree tendría el suyo y se pierde
  al borrarlo.
- **Registro versionado en git:** cada corrida generaría un cambio y conflictos entre agentes.
- **Una carpeta central fuera del repo:** mezcla proyectos y depende de la máquina.
- **Milisegundos:** `date` no los da de forma portable en `sh`. Alcanza con segundos.

## Qué no mide todavía

Esto se resolvió después en [0004](0004-registro-de-fallos.md):

- Quién corrió el gate y para qué tarea: variables `GATE_AGENTE` y `GATE_TAREA`.
- Intervenciones humanas por tarea y comentarios de revisión convertidos en regla: `docs/fallos.md`.

## Actualización 2026-12-21 (0.6.0)

El registro suma tres columnas al final: `arbol` (`limpio` o `con-cambios`), `lineas` (líneas
agregadas más borradas contra la rama base) y `controles` (si el cambio toca los controles: el gate,
la guardia, `.claude/` y los flujos de Actions). Con ellas el registro sirve de evidencia: `git gate --recibo` solo da la línea de una
corrida verde, con el árbol limpio y del commit que está en HEAD. Un registro con el encabezado
viejo sigue sirviendo: las filas anteriores quedan con menos columnas. Motivo y límites:
[0011](0011-charlas-ai-engineer.md).
