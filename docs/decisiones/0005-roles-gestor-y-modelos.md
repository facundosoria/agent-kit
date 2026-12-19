# 0005 — Roles, gestor de agentes, modelo y esfuerzo

Fecha: 2026-12-19. Estado: punto de partida para el piloto. Nada de esto está medido todavía.

## Qué problema resuelve

El método decía qué pasos hay, pero no quién hace cada uno, con qué programa se manejan varios
agentes a la vez ni con qué modelo trabaja cada uno. Sin eso escrito, cada sesión lo decide
distinto y no se puede comparar.

## Roles

| Rol | Quién | Qué hace | Qué no hace |
|---|---|---|---|
| Persona | Facundo | Pide, aprueba la spec, mira la evidencia por muestreo y decide el merge | No revisa cada paso |
| Planificador | Un agente | Escribe spec, plan y tareas | No escribe el código |
| Implementador | Un agente por tarea, en su copia de trabajo y en su rama | Escribe el código, corre el gate y, en verde, hace commit, push y abre el pull request con la evidencia | No toca fuera de lo que dice la tarea. No pushea a la rama principal ni fuerza un push |
| Revisor | Un agente distinto del implementador | Corre el cambio y demuestra cada hallazgo | No arregla en silencio: lo que corrige se anota en `docs/fallos.md` |
| Coordinador | Un agente, solo cuando hay varios implementadores | Reparte tareas, espera resultados y los junta | No escribe código |
| Gate y hook | La máquina | Bloquea lo que rompe una regla | No opina: verde o rojo |

Commit y push pasaron de la persona al implementador con la decisión
[0009](0009-commit-y-push-automaticos.md).

Con un solo agente, una misma sesión puede ser planificador e implementador. El revisor siempre
es otra sesión.

## Gestor de agentes

**Se usa Orca** para lanzar y seguir varios agentes: crea una copia de trabajo por agente, abre
cada uno en su terminal y permite leerlos y mandarles mensajes. Está instalado (1.4.299).

**El kit no depende de Orca.** Lo único que el método exige es una copia de trabajo (`git
worktree`) por agente y el gate. Por eso ni las plantillas ni las skills nombran a Orca.

Sin gestor, para dos o tres agentes alcanza con Claude Code, sus subagentes y `git worktree`.

## Modelo y esfuerzo

La entrevista no dice qué modelo ni qué nivel de esfuerzo usa Lauren Tan. Dice tres cosas:
el juez tiene que ser de un modelo distinto del que escribió (22:02), no hace falta el modelo más
grande sino el punto justo entre costo e inteligencia (53:10), y con el arnés armado los modelos
más chicos también escriben buen código (51:56).

Punto de partida propio, a corregir con los datos del piloto:

| Rol | Modelo | Esfuerzo |
|---|---|---|
| Planificador | El más capaz disponible (Fable u Opus) | Alto |
| Revisor | El más capaz disponible, distinto del implementador | Alto |
| Implementador, tarea ya definida | Sonnet | Medio |
| Implementador, cambio mecánico (renombrar, mover) | Haiku o Sonnet | Bajo |
| Coordinador | Sonnet | Medio |

**Si un proyecto ya fijó modelo y esfuerzo en su plan, manda el plan del proyecto.** Esta tabla
es solo el punto de partida cuando no hay nada decidido. Migrar un módulo entero no es una "tarea
ya definida": es trabajo de diseño y va con el modelo más capaz.

Motivo: un error en la spec o en la revisión se paga en todas las tareas; un error en una tarea
bien acotada lo frena el gate.

## Cómo se mide

El gate anota `GATE_AGENTE` y `GATE_TAREA`. En `GATE_AGENTE` va el modelo y el esfuerzo, por
ejemplo `sonnet-medio`. Con eso y `docs/fallos.md` se compara, por modelo: corridas en rojo y
correcciones humanas por tarea.

## Límites conocidos

- **Hoy en la máquina solo está Claude Code.** No hay otro proveedor instalado (ni Codex, ni
  Gemini, ni Copilot en terminal). El revisor puede ser otro modelo, pero de la misma familia.
  Sigue abierta la pregunta de cuánto aporta esa revisión.
- Los nombres de los modelos cambian. La tabla habla de niveles; el nombre concreto se anota en
  el registro del gate.
- No se probó todavía el kit con varios agentes en Orca.

## Qué se descartó

- **Ventana de agentes, agentes en la nube y revisor de Cursor:** son lo que usa la fuente, pero
  son de pago y dependen de la nube.
- **El modelo más capaz para todo:** es más caro y no se sabe si mejora el resultado en tareas
  acotadas. Es justo lo que el piloto puede medir.
- **Nombrar a Orca en las plantillas:** ataría el kit a un gestor.
