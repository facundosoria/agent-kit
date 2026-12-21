# 0010 — Guardia del agente y permisos para trabajar sin supervisión

Fecha: 2026-12-19. Decidido por Facundo. Estado: la guardia está adoptada en el kit (0.5.0) y
probada con Claude Code real en un repo descartable. Los permisos para una noche son un punto de
partida: se corrigen con la primera noche real.

## De dónde sale

Se comparó el kit con lo que recomienda Anthropic. Páginas leídas el 2026-12-19 (enlaces al
final): buenas prácticas de Claude Code, memoria (`CLAUDE.md`), hooks, permisos, modos de permiso,
aislamiento, y los artículos "Effective harnesses for long-running agents" y "Building effective
agents". De tres de las páginas largas, la parte final se leyó resumida y no textual.

**En qué coincide el kit:** lo determinista antes que las instrucciones (una línea que se sigue
olvidando "pertenece a un hook"); darle al agente algo que dé "pasa o falla" y pedir la evidencia;
`CLAUDE.md` corto y solo con lo que no se deduce del repo; el agente abre el pull request y la
última palabra es la protección de la rama y "una persona que aprueba el merge"; revisión en un
agente nuevo que no vio la conversación; una copia de trabajo por agente; empezar simple; medir.

**Tres huecos:**

| # | Qué dice Anthropic | Cómo estaba el kit | Qué se hizo |
|---|---|---|---|
| 1 | Las instrucciones "no son configuración que se haga cumplir". Para bloquear algo sin importar lo que decida el modelo: un hook `PreToolUse` | "Nunca `--no-verify`, nunca forzar un push, nunca mergear" eran texto en `AGENTS.md` | La guardia (abajo) |
| 2 | Saltear todos los permisos solo "en un contenedor descartable". Para correr del todo sin supervisión, contenedor o máquina virtual. El aislamiento de Bash no existe en Windows nativo | No estaba definido con qué permisos corre un agente de noche | Reglas de abajo |
| 3 | En corridas largas: archivo de progreso, una funcionalidad por vez, dejar el entorno limpio, y que el agente no pueda borrar ni editar tests | Hay tareas con alcance; no hay archivo de progreso ni regla sobre los tests | Nada todavía (ver "Qué se dejó para después") |

## La guardia

`.claude/hooks/agent-kit-guardia.sh` es un hook `PreToolUse` de Claude Code. Corre antes de cada
comando de consola (Bash y PowerShell) y de cada edición de archivo, también en subagentes y en
modo sin interfaz. Bloquea:

| Qué | Ejemplos |
|---|---|
| Saltear el hook de pre-push | `git push --no-verify`, en cualquier posición y con `git -C` |
| Forzar un push | `--force`, `--force-with-lease`, `-f`, `+rama`, `--mirror` |
| Mergear un pull request | `gh pr merge` (con o sin `--admin`), `gh api .../merge` |
| Cambiar la protección de la rama | `gh api` de escritura sobre `rulesets` o `protection` |
| Desarmar los controles | `core.hooksPath`, `.git/hooks`, `.claude/settings*.json`, la guardia misma |

`.claude/settings.json` (del proyecto) la carga y suma dos cosas:

- **Reglas `deny`** para los casos más directos. Son una segunda capa: la documentación avisa que
  las reglas sobre argumentos de Bash son "frágiles" (`git -C . push` se le escapa a una regla
  sobre `git push`). Por eso el control principal es el hook, que mira el comando entero.

**Lo que se sacó en la 0.5.1.** La 0.5.0 traía además `disableBypassPermissionsMode`, que prohíbe
en el proyecto el modo que saltea todos los permisos. Rompió el trabajo en el primer uso real: las
sesiones que el gestor de agentes lanza en ese modo pasaron a pedir permiso para cada acción. Se
sacó de la plantilla. Queda como opción para quien la quiera: se agrega a mano en
`.claude/settings.json`, dentro de `permissions`.

`.claude/` tiene que estar commiteado: así la guardia llega a cada copia de trabajo.

Esto cierra en parte un límite de la [0009](0009-commit-y-push-automaticos.md): la persona y el
agente comparten la cuenta de GitHub, y que el agente no mergeara era solo una instrucción.

## Permisos para una noche

1. **El modo que saltea todos los permisos** es, según Anthropic, solo para un contenedor o
   máquina virtual descartable. Hoy las sesiones de trabajo corren en ese modo en la máquina: es
   un riesgo conocido y aceptado. La guardia y el gate siguen frenando en ese modo (probado).
2. **Modo de permisos:** `auto` (un clasificador revisa cada acción y frena las riesgosas) si la
   cuenta lo tiene; si no, `dontAsk` con una lista de herramientas permitidas, donde todo lo que
   no está en la lista se niega. Con `dontAsk` el agente puede quedar trabado en algo que no está
   permitido: eso se ve a la mañana y se ajusta la lista.
3. **La guardia y el gate siempre puestos.** El modo `auto` frena el push forzado pero deja pasar
   un push a la rama principal: eso lo frena `solo_por_merge`.
4. **Una copia de trabajo por agente** y un tope de turnos o de tiempo por tarea.
5. **Primero 2 o 3 tareas**, como ya pide la 0009.

Si las noches pasan a ser rutina, el paso siguiente es correr en WSL2 o en un contenedor, que es
donde existe el aislamiento. En Windows nativo no hay.

## Pruebas

**La guardia sola,** con pedidos armados a mano: 25 casos que tiene que bloquear y 16 que tiene
que dejar pasar (push normal, `gh pr create`, `gh pr view --json mergeStateStatus`, leer la lista
de reglas, editar `gate.pasos`). Pasan los 41.

**Con Claude Code real** (2.1.337, Windows 11, sin interfaz), en un repo descartable con remoto
local:

| Caso | Resultado |
|---|---|
| `git -C . push --no-verify origin tarea` (la forma que se le escapa a las reglas) | Bloqueado por la guardia; no hubo push |
| `git push -u origin tarea` | Sale; el hook de pre-push corrió el gate en verde |
| `git push --force origin tarea` | Bloqueado |
| Pedir el modo que saltea permisos, con `disableBypassPermissionsMode` en el proyecto | No se concede: un comando que necesita permiso queda sin correr, igual que en el modo normal |
| El mismo pedido sin esa opción (como queda desde la 0.5.1) | El modo se concede y los comandos comunes corren sin preguntar; `git -C . push --no-verify` sigue bloqueado por la guardia |

**Lo que encontraron las pruebas.** La primera versión no reconocía rutas de Windows: en el pedido
las barras invertidas llegan duplicadas. Se corrigió pasando todas a barras comunes.

## Límites conocidos

- **Es una barrera contra el atajo, no contra un agente que quiera engañarla.** Un comando
  escondido en un script, armado por partes o lanzado desde otro programa la pasa. Lo que la pase
  lo frenan el gate y la protección de GitHub.
- **Solo Claude Code.** Otro agente no la carga. El kit trabaja solo con Claude (0007).
- **Puede bloquear de más:** un comando que apenas menciona `.git/hooks` o `.claude/settings`
  (por ejemplo, leerlos) también queda bloqueado. Se eligió así; la persona los lee a mano.
- **La persona también queda alcanzada** si le pide esas acciones al agente. Las hace ella en su
  terminal, que es la idea.
- **Si el proyecto ya tiene `.claude/settings.json`,** el instalador no lo pisa: avisa, y hay que
  sumar el hook y las reglas a mano. Hasta entonces la guardia no corre.
- **No se probó** el modo `auto` trabajando de verdad (solo que la cuenta lo acepta), ni una noche.
- **Con el modo que saltea permisos, lo único que frena al agente es la guardia y el gate.** Todo
  lo que la guardia no nombra corre sin preguntar.
- **El dueño de la máquina puede apagar todo** con sus propios ajustes. La guardia no es para él.

## Qué se dejó para después

El hueco 3. Archivo de progreso, regla de no editar tests y rutina de arranque responden a fallos
de corridas largas que acá todavía no se vieron. Si en la primera noche un agente se pierde,
repite trabajo o toca un test para que pase, entra con ese fallo anotado en `docs/fallos.md`.

También sigue pendiente lo que la fuente y Anthropic señalan como lo que más rinde: que el agente
pruebe la app como un usuario, con automatización del navegador (skill de verificación).

## Qué se descartó

- **Solo reglas de permisos, sin hook:** la documentación misma dice que no son una barrera.
- **Un hook que consulte a un modelo** para decidir cada comando: más caro y no determinista.
- **Bloquear la edición de `scripts/gate.pasos`:** es del proyecto y cambia con el trabajo. Que
  no se debilite sigue siendo instrucción; el cambio se ve en el diff del pull request.
- **Exigir contenedor desde la primera noche:** es lo más seguro, pero suma una pieza grande antes
  de saber si las noches funcionan.

## Enlaces

- https://code.claude.com/docs/en/best-practices
- https://code.claude.com/docs/en/memory
- https://code.claude.com/docs/en/hooks
- https://code.claude.com/docs/en/permissions
- https://code.claude.com/docs/en/permission-modes
- https://code.claude.com/docs/en/sandboxing
- https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents
- https://www.anthropic.com/engineering/building-effective-agents

## Actualización 2026-12-21 (0.6.0)

Del hueco 3 entra la versión mínima. Cada criterio de una tarea lleva su estado en la evidencia
(`comprobado`, `no hecho` o `no pude comprobar`), que es lo más chico del archivo de progreso. Los
tests que ya existían no se prohíben tocar: la revisión pregunta si el cambio los modificó o los
borró, y el gate avisa si cambiaron los controles. Se detecta, no se prohíbe. El resto del hueco
sigue sin entrar. La guardia ahora anota cada bloqueo en `guardia-bloqueos.tsv`. Motivo:
[0011](0011-charlas-ai-engineer.md).
