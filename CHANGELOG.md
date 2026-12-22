# Cambios

Cada versión dice qué agrega y qué fallo la motivó. El detalle está en `docs/decisiones/`.

## 0.6.1 — 2026-12-22

Dos fallos del tamaño del cambio, uno visto en AulaQuest. Decisión
[0013](docs/decisiones/0013-base-del-cambio.md).

- Corregido: el gate medía contra `origin/<base>` o, si no existía, contra la rama local. Con un
  remoto de otro nombre y la rama local atrasada, contaba como propio lo que otros ya habían
  mergeado (73 líneas anotadas como 12.406). Ahora busca la base local y en todos los remotos y
  mide desde el punto más cercano al cambio.
- Corregido: con la base configurada pero inexistente, las columnas quedaban en `-` sin avisar.
  Ahora el gate lo avisa, sin rojo.
- `gate-medidas` dice cuántas tareas quedaron sin tamaño medido.

**Al actualizar:** alcanza con `--actualizar`. Las filas del registro anotadas con la base
atrasada siguen infladas.

## 0.6.0 — 2026-12-21

Sale del análisis de 119 charlas de AI Engineer. Decisión
[0011](docs/decisiones/0011-charlas-ai-engineer.md). Ningún cambio responde todavía a un fallo
del piloto: es una excepción consciente a la regla de no agregar piezas sin un fallo observado.

- El gate anota si el árbol estaba limpio, cuántas líneas cambió y si el cambio toca los
  controles. `git gate --recibo` imprime la línea que va en el pull request.
- Avisos que no ponen rojo: el cambio toca los controles, o pasa de `AVISO_LINEAS` (400).
- `como_arreglar` y `largo_maximo` para los pasos de `gate.pasos`.
- La guardia anota cada bloqueo en `guardia-bloqueos.tsv`.
- `scripts/gate-medidas`: calcula las medidas a partir de los registros.
- Revisión: primero corre, después lee; lista fija de preguntas; hallazgos bloqueantes o no.
  Todo hallazgo se anota en `docs/fallos.md`, aceptado o no.
- Tareas: riesgo, estado de cada criterio, corte vertical. `AGENTS.md`: zonas de lectura
  completa, tope de pull requests abiertos, origen de cada regla.
- `docs/metodo/evals.md`: protocolo del primer eval. Todavía no se corrió ninguno.
- Dos ramas (`develop` y `main`): `proteger-rama.json` protege también `main` y `develop`, y el
  método dice cómo se trabaja. Decisión [0012](docs/decisiones/0012-dos-ramas.md). La protección
  nueva no se probó en GitHub.

**Al actualizar:** el motor, la guardia y `gate-medidas` llegan con `--actualizar`. `AGENTS.md`,
`gate.pasos` y `docs/` son del proyecto: hay que sumar a mano lo nuevo. El registro viejo sigue
sirviendo: las filas anteriores quedan con menos columnas.

## 0.5.1 — 2026-12-19

Primer fallo del kit visto en uso real, en AulaQuest.

- Corregido: `.claude/settings.json` prohibía el modo que saltea todos los permisos
  (`disableBypassPermissionsMode`). Las sesiones lanzadas en ese modo pasaron a pedir permiso para
  cada acción. Se sacó de la plantilla; queda como opción manual.
- Comprobado: con ese modo activo, la guardia sigue bloqueando.

**Al actualizar desde 0.5.0:** `.claude/settings.json` es del proyecto y el instalador no lo
toca. Hay que borrar a mano la línea `"disableBypassPermissionsMode": "disable"`.

## 0.5.0 — 2026-12-19

Sale de comparar el kit con lo que recomienda Anthropic. Decisión
[0010](docs/decisiones/0010-guardia-y-permisos-sin-supervision.md).

- La guardia: hook `PreToolUse` de Claude Code que bloquea saltear o forzar un push, mergear,
  cambiar la protección de la rama y tocar los hooks. Antes eran solo instrucciones.
- `.claude/settings.json`: carga la guardia, suma reglas `deny` y prohíbe el modo que saltea
  todos los permisos (esto último se sacó en la 0.5.1).
- Reglas para correr agentes sin supervisión.
- Probado con Claude Code real en Windows.

**Al actualizar:** si el proyecto ya tiene `.claude/settings.json`, el instalador avisa y hay que
sumarle el hook a mano. `.claude/` tiene que quedar commiteado.

## 0.4.0 — 2026-12-19

El agente hace commit, push y pull request; la persona decide solo el merge. Decisión
[0009](docs/decisiones/0009-commit-y-push-automaticos.md).

- `solo_por_merge <rama>...`: en un push a esas ramas el gate queda rojo. Se llega por pull request.
- El hook le pasa al gate a qué ramas va el push (`GATE_DESTINOS`).
- `plantillas/github/proteger-rama.json`: la misma regla del lado de GitHub.
- La plantilla de `AGENTS.md` trae la regla: una rama por tarea, pull request con la evidencia,
  nunca a la rama principal.
- Probado en GitHub: gitleaks y la anonimización en Actions, y la protección de la rama.
- Documentación al día: método, roles, herramientas y guía.

Un proyecto ya instalado no cambia de conducta al actualizar: tiene que sumar `solo_por_merge` a
su `gate.pasos` y la regla a su `AGENTS.md`.

## 0.3.0 — 2026-12-19

Controles de publicación en el motor del gate. Es el primer paso para que el agente haga commit y
push solo y la persona decida solo el merge. Decisión
[0009](docs/decisiones/0009-commit-y-push-automaticos.md).

- `secretos`: control listo para usar, con gitleaks. Mira los commits que salen, los merges y los
  cambios sin commitear. No muestra el secreto.
- `sin_terminos <lista>`: control de anonimización contra una lista privada. Mira líneas
  agregadas, nombres de archivo y mensajes de commit. No muestra el término.
- `PASOS_OBLIGATORIOS` (por defecto `secretos`): si un paso obligatorio no corrió, no hay verde.
- Corregido: en un push, el ejemplo de gitleaks de la 0.2 revisaba cero commits y quedaba verde.
  El hook armaba el rango con un espacio adelante. Se corrigió en el hook y en el motor.
- Corregido: un secreto agregado al resolver un merge no se veía.

**Al actualizar desde 0.2:** el gate queda rojo hasta que `scripts/gate.pasos` tenga
`paso "secretos" secretos`. Si el proyecto usaba el ejemplo anterior
(`gitleaks git ... --log-opts="$GATE_RANGO"`), reemplazarlo por esa línea.

## 0.2.1 — 2026-12-19

La segunda corrida del gate se probó en GitHub de verdad, en un repo privado descartable.

- Corregido: la plantilla usaba `actions/checkout@v4`, que GitHub marca como obsoleta. Pasa a
  `v7` (y `setup-java` a `v6`), las vigentes al 2026-12-19.
- Comprobado en GitHub: primer push, push a una rama que ya existía, rama nueva y pull request.
  Un push hecho con `--no-verify` que llevaba un dato sin anonimizar quedó en rojo.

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
