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
| `scripts/gate` | El motor del gate: un único comando (`git gate`) que dice si el cambio está bien. Muestra solo lo que falló y registra cada corrida, con el árbol limpio o no, el tamaño del cambio y si toca los controles. `git gate --recibo` da la línea para el pull request. Es del kit: no se edita |
| `scripts/gate.pasos` | Los pasos del gate de ese proyecto. Es del proyecto: el kit nunca lo pisa |
| Hook `pre-push` (en `.git/hooks`) | Corre el gate antes de cada push, sobre lo que sale; si está rojo, no sale |
| `.claude/hooks/agent-kit-guardia.sh` | La guardia: bloquea lo que el agente no decide (saltear o forzar un push, mergear, tocar los hooks) y anota cada bloqueo. Es del kit |
| `scripts/gate-medidas` | `sh scripts/gate-medidas` calcula las medidas a partir del registro del gate, de los bloqueos de la guardia y de `docs/fallos.md`. Solo lee. Es del kit |
| `.claude/settings.json` | Carga la guardia y suma reglas de permisos. Es del proyecto |
| `.agent-kit-version` | Qué versión del kit tiene instalada |
| `docs/specs/<trabajo>/` | `spec.md`, `plan.md` y `tareas.md` de cada trabajo |
| `docs/revision.md` | Cómo revisa un agente el cambio de otro: lo corre y demuestra cada hallazgo |
| `docs/fallos.md` | Una fila por cada corrección a un agente y por cada hallazgo de la revisión, aceptado o no. Dice cuándo un fallo se repite, mide la ayuda humana por tarea y cuánto aporta la revisión |
| `docs/mapa-funcionalidades/` | Un archivo por funcionalidad: cómo se llega, cómo se prueba y qué prueba que funciona |

Los tres mecanismos quedan así:

- **Guardrails:** el gate + `pre-push` + reglas de arquitectura ejecutables dentro del gate, y la
  guardia, que frena al agente antes de que corra un comando que no le toca.
- **Feedback loop:** el agente corre el gate y prueba la app (con el mapa) antes de decir "listo".
- **Evals:** solo para las skills de este kit, que son las que se usan en todos lados. El protocolo
  está en `docs/metodo/evals.md`.

## Instalar en un proyecto

Desde Git Bash:

```sh
sh D:/agent-kit/install.sh D:/ruta/al/repo
```

El instalador copia las plantillas que falten y **nunca pisa un archivo que ya existe**.
Después hay que completar `AGENTS.md` y configurar `scripts/gate.pasos`: recién instalado, el gate
falla a propósito, porque un gate que pasa sin verificar nada es peor que no tenerlo.

El gate no queda verde sin el paso `secretos` (necesita [gitleaks](https://github.com/gitleaks/gitleaks)
instalado). En un repo público con datos reales se suma `anonimizacion`, contra una lista privada
de términos.

## Quién hace commit, push y merge

El agente hace commit y push de la rama de su tarea y abre el pull request. La persona decide solo
el merge. Para que eso sea seguro, el proyecto necesita:

1. Los pasos `secretos` y, si tiene datos reales, `anonimizacion` en `scripts/gate.pasos`.
2. `solo_por_merge <rama principal>` al principio de `scripts/gate.pasos`. Con dos ramas:
   `solo_por_merge main develop` y `BASE=develop` (`docs/decisiones/0012-dos-ramas.md`).
3. Del lado de GitHub, una vez subido el flujo de Actions:
   `gh api -X POST repos/<dueño>/<repo>/rulesets --input D:/agent-kit/plantillas/github/proteger-rama.json`

Motivo, pruebas y límites: `docs/decisiones/0009-commit-y-push-automaticos.md`.

Con qué permisos corre un agente sin nadie mirando, y qué bloquea la guardia:
`docs/decisiones/0010-guardia-y-permisos-sin-supervision.md`. `.claude/` tiene que estar
commiteado para que la guardia llegue a cada copia de trabajo.

## Actualizar un proyecto

```sh
sh D:/agent-kit/install.sh --actualizar D:/ruta/al/repo
```

Reemplaza solo los archivos del kit (el motor del gate, `gate-medidas`, el hook y la guardia). `AGENTS.md`, los pasos del gate
y `docs/` no se tocan. Qué cambió en cada versión: `CHANGELOG.md`.

Una mejora que aparece en un proyecto se corrige acá, nunca solo en el proyecto, y después se
lleva con `--actualizar`.

## GitHub Actions (opcional)

```sh
sh D:/agent-kit/install.sh --con-actions D:/ruta/al/repo
```

Suma una segunda corrida del mismo gate en GitHub, para cuando el hook no corrió. El gate local
sigue siendo el control principal. Hay que completar la sección "Preparar" de
`.github/workflows/gate.yml` con lo que necesitan los pasos del proyecto.

## Qué hay acá

- `install.sh`: instala el contrato en un repo.
- `plantillas/`: los archivos que se copian al proyecto.

## Pendiente

Esto no se puede cerrar sin haber usado el kit en un proyecto real:

- Evals: el protocolo está escrito (`docs/metodo/evals.md`) y falta correr el primero: probar con
  un grupo de control si `docs/revision.md` y las plantillas de specs mejoran el resultado, y
  borrar lo que no.
- Convertir en skill lo que se repita igual en varios proyectos.
- La primera noche con 2 o 3 tareas independientes y un pull request por tarea.

Ideas evaluadas que no entran todavía: `docs/decisiones/0008-ideas-evaluadas.md`.
