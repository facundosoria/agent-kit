# 0012 — Trabajar con dos ramas: `develop` y `main`

Fecha: 2026-12-21. Decidido por Facundo. Estado: adoptada en el kit (0.6.0). La protección de
GitHub con las ramas nuevas no se probó todavía.

## Qué problema resuelve

El kit hablaba de una sola "rama principal". Un proyecto que integra en `develop` y publica desde
`main` no tenía dicho de dónde salen las tareas ni quién pasa de una rama a la otra. Además,
`proteger-rama.json` solo protegía la rama por defecto del repo: la otra quedaba sin protección
del lado de GitHub. El gate local sí frenaba el push a las dos, si estaban en `solo_por_merge`.

## Qué se decidió

| Qué | Cómo |
|---|---|
| De dónde sale una tarea | De `develop`. Su pull request vuelve a `develop` |
| Quién mergea a `develop` | La persona, igual que antes ([0009](0009-commit-y-push-automaticos.md)) |
| Cómo se llega a `main` | Un pull request de `develop` a `main`. Lo pide y lo mergea la persona |
| Un arreglo urgente sobre `main` | Rama desde `main`, pull request a `main`, y después se trae `main` a `develop` con un merge |
| Gate local | `solo_por_merge main develop` y `BASE=develop` en `scripts/gate.pasos` |
| GitHub | `proteger-rama.json` cubre la rama por defecto, `main` y `develop`. Una rama que no existe no molesta |

Nada se acepta solo. El agente no mergea a ninguna de las dos: lo bloquean la guardia y la
protección de la rama.

`BASE=develop` hay que ponerlo a mano: sin `BASE`, el gate toma la primera rama de
`solo_por_merge`, que sería `main`, y mediría el tamaño del cambio contra la rama equivocada.

## Por qué así

- Es lo mínimo que hace falta para que el flujo de la 0009 valga con dos ramas. No agrega piezas:
  cambia una lista en la plantilla de GitHub y dos líneas de configuración.
- El paso a `main` es el cambio menos reversible del proyecto. Por el criterio de riesgo de la
  [0011](0011-charlas-ai-engineer.md), es de riesgo alto y lo decide la persona.

## Qué dicen las fuentes

Nada. En las 118 transcripciones del análisis de la 0011 no aparece GitFlow ni un flujo con rama
de integración. Lo que hay es sobre una sola rama:

- Korlam (Sonar, caso Uber): una cola que prueba los cambios combinados antes de dejarlos entrar.
- Carson, Sankar y Debois nombran la cola de merge.
- Slack (Amp) y Meijer trabajan sin pull requests obligatorios, en equipos chicos.

Esta decisión no tiene respaldo externo: sale de cómo trabaja Facundo.

## Límites conocidos

- La protección con `main` y `develop` no se probó en GitHub. La de la rama por defecto sí
  (0009).
- Un proyecto que ya aplicó el ruleset viejo tiene que actualizarlo a mano.
- Un proyecto con otros nombres de rama tiene que editar la lista.
- Las tareas y la revisión se hacen contra `develop`. El pull request a `main` no tiene tarea ni
  revisión por agente: lo que lo cubre es la segunda corrida del gate en Actions y la persona.

## Qué se descartó

- **GitFlow completo** (ramas `release/` y `hotfix/` con su ceremonia): más reglas que nadie
  pidió. Alcanza con dos ramas y un arreglo urgente descrito en una línea.
- **Que el agente abra solo el pull request a `main`:** publicar no es una tarea. Si la persona
  se lo pide, puede abrirlo; nunca mergearlo.
- **Una sola rama, sin `develop`:** es lo que usan casi todas las fuentes, pero el proyecto ya
  trabaja con dos.
- **Un archivo de protección aparte para dos ramas:** dos plantillas para lo mismo. Las ramas de
  más en la lista no hacen daño.
