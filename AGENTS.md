# agent-kit

Método y kit personal de Facundo para trabajar con agentes de IA de la misma forma en todos sus
proyectos. Es muy probable que sea su tesis: tiene que ser sólido, conciso y medible.

## Qué es

Un "arnés" alrededor de los agentes para poder confiar en su trabajo sin revisar cada paso.
Se apoya en capas de control, de más fuerte a más débil:

1. **Arquitectura**: estructura estricta; el camino más corto tiene que ser el correcto.
2. **Análisis estático y gate**: reglas que ponen el build en rojo (ArchUnit, lint, tests).
3. **Instrucciones**: `AGENTS.md`, skills, revisión por otro agente. Son blandas: se olvidan.

Y en tres mecanismos: feedback loop (el agente verifica su trabajo), evals (se comprueba que las
skills se cumplen) y guardrails (reglas que no se pueden saltar).

## Estructura

- `plantillas/` + `install.sh`: el contrato que se instala en cada proyecto (ver `README.md`).
- `docs/fuentes/`: material de referencia.
- `docs/metodo/`, `docs/casos/<proyecto>/`, `docs/decisiones/`: a crear cuando haga falta.

## Reglas de este repo

- Las plantillas y skills nunca nombran un proyecto concreto.
- No se agrega una pieza si no responde a un fallo observado o a una de las capas de arriba.
- Cada decisión de diseño queda registrada con su motivo y lo que se descartó.
- El gate local tiene que alcanzar solo. GitHub Actions se usa como segunda corrida del mismo gate,
  nunca como único control (`docs/decisiones/0007-github-actions-y-solo-claude.md`).
- Textos en español. Sin atribución a Claude en commits.
- Probar `install.sh` en un repo descartable antes de dar por bueno un cambio.
