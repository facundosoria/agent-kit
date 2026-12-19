# 0003 — pstack: se adoptan ideas, no se instala entero

Estado: **adoptada en parte** (2026-12-19). La prueba de instalación queda para después del piloto.

## Qué es

pstack es el plugin de Lauren Tan (licencia MIT), la misma persona de la entrevista en
`docs/fuentes/`. Vive en `cursor/plugins`, carpeta `pstack`. Versión leída: 0.15.51, commit
`37a77f7` del 2026-12-18.

Trae unas 60 skills, 22 guías de trabajo por tipo de tarea ("playbooks") y 24 principios. Se
instala en Claude Code con `/plugin marketplace add cursor/plugins` y
`/plugin install pstack@cursor-plugins`, y trae un adaptador que traduce los nombres de Cursor.

Todo pstack es capa blanda: son instrucciones. Varias de sus skills sirven justamente para pasar
reglas a la capa dura.

## Qué se leyó

Leído entero: el README, la guía (capítulos 1, 2, 4, 6, 7, 9 y 10), el adaptador de Claude Code,
las skills `poteto-mode`, `create-verification-skill`, `maintain-verification-skill`, `correct`,
`no-prose`, `show-me-your-work` e `interrogate`, y los playbooks `eval`, `feature` y `shipping`.

No leído: los capítulos 3, 5 y 8 de la guía, las demás skills (los principios solo por su índice),
los otros 19 playbooks, la automatización "benny" y los scripts.

## Qué confirma del kit

- **El orden de las capas.** La skill `correct` arregla cada error repetido en el nivel más alto
  que funcione: arquitectura, después tipos o lint o CI, después un test, y documentación al
  final, "porque nada falla cuando un agente se la salta". Es el modelo de capas de `AGENTS.md`.
- **Crecer por fallos.** Un error cuenta como clase cuando pasó dos veces. La guía dice: empezá
  con menos de lo que creés y agregá una skill o un control cuando el mismo fallo aparezca dos
  veces.
- **Quien verifica no es quien escribió.** El playbook `shipping` solo acepta el veredicto de un
  agente que no escribió el código, y ese agente tiene que correr el cambio como un usuario. Un
  CI verde o un bot que aprueba no cuentan como veredicto.

## Qué se adopta (como idea, escrita por nosotros y en español)

| Idea | De dónde sale | Dónde iría en el kit |
|---|---|---|
| Tabla "regla → qué la hace cumplir". Una regla sin nada que la haga cumplir queda a la vista | `correct` | `plantillas/AGENTS.md`, sección de reglas |
| Cada control nuevo se prueba contra un error real del pasado: tiene que fallar | `correct`, `no-prose` | Cómo se agrega un paso al gate |
| Mapa de funcionalidades con un archivo por funcionalidad: qué es, cómo se llega, cómo se maneja y qué resultado prueba que funciona | `create-verification-skill` | `docs/mapa-funcionalidades.md` (hoy es una sola tabla) |
| Skill de verificación con cinco partes: levantar, chequear que la instancia sirve, manejar, evidencia y limpieza. Se prueba una vez de punta a punta antes de darla por buena | `create-verification-skill` | Skill de verificación del proyecto |
| Un pedido lleva cinco cosas: objetivo, condición de terminado que pueda pasar o fallar, la prueba que se quiere ver, lo que ya se sabe y las restricciones | Guía, capítulo 2 | `spec.md` y `tareas.md` ("Listo cuando") |
| La evidencia es un artefacto que se puede mirar (salida del comando, captura, valor guardado), no una explicación | Guía, capítulo 6 | Flujo de spec a merge |
| En una revisión solo cuenta el hallazgo que se demuestra corriendo algo | `interrogate` | Skill de revisión |
| Evals a ciegas: grupo de control, criterio fijado antes de correr, controles deterministas antes que un juez, y se lee el registro real del agente en vez de lo que el agente dice | Playbook `eval` | Evals del kit y método de la tesis |
| Podar instrucciones: si un texto no mejora el resultado en una prueba a ciegas, se borra | `no-prose` | Mantenimiento de `AGENTS.md` y skills |
| Registro de decisiones de una corrida larga: una fila por decisión con motivo, evidencia y resultado | `show-me-your-work` | Candidato para anotar las métricas que no salen del gate |
| Cuatro condiciones antes de dejar un agente solo: la tarea se hizo una vez a mano, el agente tiene las herramientas, cada etapa puede frenar y los fallos repetidos ya son controles | Guía, capítulo 7 | Criterio para pasar de un agente a varios |

## Por qué no se instala entero

- **Va contra la regla del repo.** Son 60 skills de una vez, sin un fallo observado detrás.
- **No trae planificación, a propósito.** El README dice: "no creo en planificar, la mejor spec es
  el código". Propone decidir con prototipos y escribir el plan al final. El kit pide spec, plan y
  tareas para todo trabajo no trivial. Es una diferencia de fondo y queda como pregunta abierta.
- **Supone la infraestructura de Cursor.** PRs en GitHub, agentes en la nube, Bugbot y
  automatizaciones. En Claude Code esos pasos se saltean. El kit no depende de la nube.
- **Supone varios proveedores de modelos.** Los jueces y revisores "de otro proveedor" usan Gemini.
  En Claude Code ese asiento cae al modelo de la sesión, y se pierde la independencia.
- **Es caro.** Por defecto usa el modelo grande con el esfuerzo más alto y paneles de varios
  agentes. La autora dijo en la entrevista que trabaja con tokens ilimitados.
- **Su autonomía choca con la forma de trabajo de Facundo.** `poteto-mode` indica avanzar sin
  preguntar en todo lo reversible, incluidas acciones externas. Acá no se commitea ni se publica
  sin pedido. (Cambió en parte con la [0009](0009-commit-y-push-automaticos.md): el agente hace
  commit y push de su rama; el merge sigue siendo de la persona.)
- **Fricción en Claude Code.** El adaptador avisa que la herramienta de skills rechaza la mayoría
  de las skills de pstack y hay que leer los archivos a mano. Algunos scripts necesitan Bun.
- **Está en inglés** y el kit es en español.

## Qué se descartó

- **Instalarlo y usarlo como base del kit:** por los motivos de arriba.
- **Copiar sus skills traducidas:** se heredan sus supuestos (PRs, nube, paneles) y hay que
  mantenerlas a mano contra una fuente que cambia seguido.
- **Ignorarlo y escribir todo de cero:** se perdería trabajo ya hecho por la fuente del método.

## Prueba prevista

Después del piloto, con una app corriendo: usar `create-verification-skill` de pstack en un repo
descartable y comparar su resultado con el mapa de funcionalidades del kit. Si gana, se usa esa
skill en vez de escribir una propia. Se instala solo esa skill, no el paquete.

## Preguntas abiertas para medir

1. ¿Spec, plan y tareas antes del código (kit) o prototipos primero y plan al final (pstack)?
2. ¿Cuánto aporta la verificación por otro agente cuando no se puede usar un modelo de otro
   proveedor?
