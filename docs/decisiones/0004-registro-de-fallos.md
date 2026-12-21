# 0004 — Registro de fallos y quién corrió el gate

Fecha: 2026-12-19. Estado: adoptado en las plantillas. Sin usar todavía en un proyecto real.

## Qué problema resuelve

Quedaban dos huecos después de [0002](0002-medicion-en-el-gate.md):

1. El método dice "si un fallo pasa dos veces, se convierte en regla", pero no había dónde contar
   las veces. Sin un lugar donde anotar, la regla depende de la memoria de la persona.
2. Dos medidas candidatas de la tesis no salen del gate: intervenciones humanas por tarea y
   comentarios de revisión convertidos en regla.

## Qué se decidió

**Un solo archivo por proyecto, `docs/fallos.md`.** Una fila cada vez que una persona o la
revisión corrigen a un agente: fecha, tarea, clase de fallo, qué pasó, quién lo vio y qué se hizo
(`corregido` o `regla: <dónde quedó>`). Con ese archivo salen las dos medidas:

| Medida | Cómo se calcula |
|---|---|
| Intervenciones humanas por tarea | Filas con `persona`, agrupadas por tarea |
| Comentarios de revisión convertidos en regla | Filas con `revision` que terminan en `regla:` sobre el total de filas con `revision` |
| Fallos que se repiten | Clases que aparecen dos veces o más |

**El gate anota quién lo corrió y para qué tarea**, con dos variables opcionales: `GATE_AGENTE` y
`GATE_TAREA`. Son dos columnas más en el registro. Si no se pasan, queda `-`.

El identificador de tarea es el mismo en los dos lados: `<carpeta de la spec>/T<n>`.

## Por qué así

- El archivo está versionado: a diferencia del registro del gate, no se pierde y queda en la
  historia del proyecto.
- Lo escriben pocas veces (una por corrección, no una por corrida), así que versionarlo no molesta.
- Varios agentes pueden agregar filas a la vez: `install.sh` le pone `merge=union` en
  `.gitattributes`, y git junta las filas de las dos ramas sin conflicto. Probado.
- Lo que frena el gate no se anota a mano: ya queda en el registro del gate.

## Límites conocidos

- **Es una instrucción (capa 3).** Nada obliga a anotar. Si no se anota, la medida queda baja y
  parece que el método funciona mejor de lo que funciona. En el piloto la persona tiene que
  anotar ella misma lo que corrige, sin depender del agente.
- La clase de fallo es texto libre. Si dos personas nombran distinto el mismo fallo, no se ve la
  repetición. Por eso la plantilla pide buscar antes de anotar.
- `GATE_AGENTE` y `GATE_TAREA` las declara quien corre el gate. No se comprueban.
- Con `merge=union` el orden de las filas puede cambiar al juntar ramas. Las fechas lo resuelven.

## Qué se descartó

- **Un campo "intervenciones" en cada tarea de `tareas.md`:** da el número pero no la clase de
  fallo, y no sirve para ver repeticiones entre tareas.
- **Guardarlo junto al registro del gate (dentro de `.git`):** no queda versionado ni respaldado,
  y es justo el dato que la tesis necesita conservar.
- **Detectar las correcciones automáticamente leyendo las conversaciones:** depende del agente
  que se use y de dónde guarda sus sesiones.
- **Un script que calcule las medidas:** todavía no hay datos. Se hace cuando el piloto los tenga.

## Actualización 2026-12-21 (0.6.0)

Los valores de `docs/fallos.md` cambian. "Quién lo vio" suma `despues-del-merge` (el fallo
apareció con el cambio ya mergeado). "Qué se hizo" suma `descartado: <motivo>` para un hallazgo de
la revisión que no se aceptó. Ahora se anota todo hallazgo que entrega la revisión, no solo los
confirmados: así se mide cuántos se aceptan. El script de medidas que esta decisión dejaba para
después ya existe: `scripts/gate-medidas`. Motivo: [0011](0011-charlas-ai-engineer.md).
