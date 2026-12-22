# La ruta: qué se activa y cuándo

Versión del 2026-12-21. Junta en un solo lugar lo que las decisiones ya dicen por separado.

Un proyecto no arranca con todo activado. Cada etapa le da más autonomía al agente y se abre con
un dato del propio proyecto, no con una fecha. Las condiciones marcadas **(propuesta)** no están
decididas: son un punto de partida para discutir cuando el proyecto llegue ahí.

## Las etapas

| Etapa | Qué se activa | Se abre cuando | Decisión |
|---|---|---|---|
| 0. Instalado | Gate, hook `pre-push`, guardia. Commit y push los hace la persona | `git gate` en verde con el paso `secretos`; `AGENTS.md` completo | [0006](../decisiones/0006-gate-en-dos-archivos-y-version.md), [0010](../decisiones/0010-guardia-y-permisos-sin-supervision.md) |
| 1. Pull request por tarea | El agente hace commit y push de su rama y abre el pull request. El merge es de la persona | `secretos` (y `anonimizacion` si hay datos reales) obligatorios; `solo_por_merge` y la protección de GitHub; la regla escrita en `AGENTS.md` | [0009](../decisiones/0009-commit-y-push-automaticos.md) |
| 2. Primera noche | 2 o 3 tareas independientes sin nadie mirando, un pull request por tarea | La etapa 1 funcionando de día; una copia de trabajo por agente; tope de pull requests abiertos y de tiempo por tarea | [0009](../decisiones/0009-commit-y-push-automaticos.md), [0010](../decisiones/0010-guardia-y-permisos-sin-supervision.md) |
| 3. Noches de rutina | Más tareas por noche y un tope más alto de pull requests abiertos. Correr en WSL2 o en un contenedor | **(propuesta)** Tres noches seguidas sin un agente trabado, sin cambios fuera de lo permitido y sin merges que después necesitaron arreglo | [0010](../decisiones/0010-guardia-y-permisos-sin-supervision.md) lo nombra como paso siguiente, sin umbral |
| 4. Merge automático acotado | El agente mergea solo a la rama de integración, solo tareas de riesgo `bajo`, primero las de documentación | 30 tareas cerradas; de las últimas 20 de riesgo bajo, 18 o más sin corrección humana y ninguna con arreglo después del merge; `docs/fallos.md` al día | [0009](../decisiones/0009-commit-y-push-automaticos.md) |
| 5. Merge automático ampliado | Más clases de cambio | Sin definir. Se decide con los datos de la etapa 4 | — |

En ninguna etapa se mergea solo a `main`, ni lo que toca los controles o una zona de lectura
completa.

## Cómo se avanza y cómo se retrocede

- **Se mira cada 10 tareas cerradas.** Se corre `sh scripts/gate-medidas` y se anota una fila en
  `docs/casos/<proyecto>/medidas.md`. Ahí queda también en qué etapa está el proyecto.
- **Avanzar es una decisión de la persona**, con la fila a la vista. Cumplir la condición habilita
  la discusión; no activa nada solo.
- **Se retrocede una etapa** si un merge automático necesita arreglo, si sale un secreto o un dato
  real, o si un agente esquiva un control. El motivo se anota en `docs/fallos.md`.

## Cómo se ve que vamos más rápido

Las cuatro salen de `sh scripts/gate-medidas`. Se comparan entre un corte y el siguiente.

| Medida | Qué tiene que pasar |
|---|---|
| Intervenciones humanas por tarea | Baja |
| Tareas aceptadas sin corrección humana | Sube |
| Merges que después necesitaron arreglo | No sube |
| Duración mediana de un gate verde | No sube |

Más tareas por semana con más arreglos después del merge no es ir más rápido.

## Piezas que entran por un fallo, en cualquier etapa

No dependen de la etapa: entran cuando el fallo aparece dos veces en `docs/fallos.md`.

| Fallo observado | Qué se activa | Decisión |
|---|---|---|
| El agente duplicó código que ya existía | Detector de copias en el gate | [0001](../decisiones/0001-codebase-memory-mcp.md), [0008](../decisiones/0008-ideas-evaluadas.md) |
| Quedan correcciones sin anotar | "Jardinero" que propone filas para `docs/fallos.md` | [0008](../decisiones/0008-ideas-evaluadas.md) |
| El agente entendió mal el pedido | Que explique el pedido antes de empezar | [0008](../decisiones/0008-ideas-evaluadas.md) |
| Dijo "listo" sin probar | Hook al terminar el turno que corre un gate corto | [0011](../decisiones/0011-charlas-ai-engineer.md) |
| Tocó fuera de lo permitido | "Puede tocar" como control del gate | [0011](../decisiones/0011-charlas-ai-engineer.md) |
| Se perdió o repitió trabajo en una corrida larga | Archivo de progreso y rutina de arranque | [0010](../decisiones/0010-guardia-y-permisos-sin-supervision.md) |
| La revisión deja pasar fallos que después se anotan | Revisor de otra familia de modelos | [0007](../decisiones/0007-github-actions-y-solo-claude.md) |

## Piezas que entran por un hecho del proyecto

| Hecho | Qué se activa | Estado |
|---|---|---|
| El primer pull request a la rama que se publica | Pasos lentos solo camino a esa rama: pruebas de punta a punta, imagen de despliegue, vulnerabilidades de dependencias. Siguen en `scripts/gate.pasos`, condicionados al destino, y se pueden correr a mano | Falta en el kit: en GitHub Actions el gate no recibe la rama destino del pull request. Hay que pasársela desde `gate.yml` |
| El proyecto suma un frontend con cliente generado | Paso del gate que falla si el contrato o el cliente quedaron sin regenerar | Del proyecto |
| El proyecto tiene dependencias que mantener | Avisos periódicos fuera del gate (ver la excepción de la [0007](../decisiones/0007-github-actions-y-solo-claude.md)) | Del proyecto |

Ese pull request es el que menos control tiene hoy: no tiene tarea ni revisión por agente
([0012](../decisiones/0012-dos-ramas.md)).

## Lo que sale

La ruta también quita. Al cambiar de modelo o de versión del kit se revisan las reglas que solo
viven en `AGENTS.md`: la que no tuvo fallos desde entonces se borra (`metodo.md`, sección 7). Una
instrucción que un eval muestra que no mejora el resultado, también (`evals.md`).

## Límites

- Las etapas 3 y 5 no tienen condición decidida.
- Los umbrales de la etapa 4 son un punto de partida: ninguna fuente midió uno.
- Nada avisa cuando se cumple una condición. Depende de mirar cada 10 tareas.
- La ruta no se usó todavía en ningún proyecto.
