# agent-kit

Kit personal para trabajar con agentes de IA de la misma forma en todos los proyectos.

La idea: el **método** es uno solo y vive acá; los **hechos** de cada proyecto viven en su repo.
Las skills y plantillas de este kit nunca nombran un proyecto: solo piden "corré el gate" o
"leé `AGENTS.md`", y cada repo responde con sus propios comandos.

## El contrato de un proyecto

Un repo "habla agent-kit" cuando tiene esto:

| Pieza | Para qué sirve |
|---|---|
| `AGENTS.md` | Qué es el proyecto, arquitectura, comandos y reglas, en una página |
| `CLAUDE.md` | Solo importa `AGENTS.md`, para que Claude Code lo lea |
| `scripts/gate` | Un único comando que dice si el cambio está bien (guardrail y feedback loop). Muestra solo lo que falló y registra cada corrida |
| `.githooks/pre-push` | Corre el gate antes de cada push; si está rojo, no sale |
| `docs/specs/<trabajo>/` | `spec.md`, `plan.md` y `tareas.md` de cada trabajo |
| `docs/fallos.md` | Una fila por cada corrección a un agente. Dice cuándo un fallo se repite y mide la ayuda humana por tarea |
| `docs/mapa-funcionalidades/` | Un archivo por funcionalidad: cómo se llega, cómo se prueba y qué prueba que funciona |

Los tres mecanismos quedan así:

- **Guardrails:** `scripts/gate` + `pre-push` + reglas de arquitectura ejecutables dentro del gate.
- **Feedback loop:** el agente corre el gate y prueba la app (con el mapa) antes de decir "listo".
- **Evals:** solo para las skills de este kit, que son las que se usan en todos lados.

## Instalar en un proyecto

Desde Git Bash:

```sh
sh D:/agent-kit/install.sh D:/ruta/al/repo
```

El instalador copia las plantillas que falten y **nunca pisa un archivo que ya existe**.
Después hay que completar `AGENTS.md` y configurar `scripts/gate`: recién instalado, el gate
falla a propósito, porque un gate que pasa sin verificar nada es peor que no tenerlo.

## Qué hay acá

- `install.sh`: instala el contrato en un repo.
- `plantillas/`: los archivos que se copian al proyecto.

## Pendiente

- Skill global de SDD que lea el contrato del proyecto (generalizar `sdd-orca`).
- Skill global de revisión (generalizar `revisar-pr`).
- Evals de esas skills.
