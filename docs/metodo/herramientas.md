# Herramientas del kit

Estado al 2026-12-19. Cada fila dice la capa (ver `AGENTS.md`), si la herramienta es dura
(pone el gate en rojo) o blanda (se puede olvidar), y cuánto cuesta.

**Principio:** las capas duras usan solo herramientas gratuitas y locales. Lo único que puede
costar dinero es el agente y, si se quiere, un revisor automático. El gate local alcanza solo:
GitHub Actions es una segunda corrida del mismo gate (decisión 0007), no una dependencia.

## Capa 1 y 2: arquitectura, análisis estático y gate (duras)

| Regla o función | Herramienta | Costo | Estado en AulaQuest |
|---|---|---|---|
| Un módulo solo alcanza a otro por `spi`; sin ciclos; cada clase en su paquete | ArchUnit | Gratis | Ya está (`pom.xml`, tests de `architecture/`) |
| Entorno de build: Java 21, Maven 3.9 o más, sin dependencias duplicadas en el `pom.xml` | Maven Enforcer | Gratis | Ya está |
| Una feature no importa de otra; `core` no importa features | ESLint con `eslint-plugin-boundaries`, o `dependency-cruiser` | Gratis | Falta. Hay `eslint.config.mjs`; las reglas se agregan en la etapa 6 |
| Modelos solo del cliente generado; el cliente generado no se edita | ESLint (`no-restricted-imports`) más una comprobación en el gate | Gratis | Falta (etapa 6) |
| Tests unitarios y de integración | JUnit 5, Testcontainers (PostgreSQL), Surefire y Failsafe | Gratis | Ya está |
| Flujos punta a punta | Playwright | Gratis | Ya está en el front; falta elegir los 10 a 15 flujos |
| Código duplicado | CPD de PMD (Java), `jscpd` (TypeScript) | Gratis | Falta. Se agrega si aparece el fallo de duplicación (decisión 0001) |
| Secretos en lo que sale | gitleaks, con la función `secretos` del gate. Paso obligatorio (decisión 0009) | Gratis | Instalado en la máquina; falta sumar el paso a su `gate.pasos` |
| Datos reales o sin anonimizar en lo que sale | Función `sin_terminos` del gate, contra una lista privada (decisión 0009) | Gratis | Hecho en el kit; falta la lista de términos y sumar el paso |
| Límite de tiempo del gate y registro de cada corrida | `scripts/gate` del kit | Gratis | Hecho en el kit; falta instalarlo |
| Que el gate corra antes del push | Hook `pre-push` de Git | Gratis | Instalado (kit 0.4.0) |
| El agente no saltea ni fuerza un push, no mergea y no toca los hooks | La guardia: hook `PreToolUse` de Claude Code (decisión 0010) | Gratis | Falta instalar (kit 0.5.0) |
| A la rama principal se llega solo por pull request | `solo_por_merge` en el gate; protección de la rama en GitHub como segunda capa (decisión 0009) | Gratis | Falta: la rama de trabajo todavía no está subida |
| Cobertura | JaCoCo | Gratis | Solo se mide, no es gate (decisión del plan) |

## Capa 3: instrucciones (blandas)

| Pieza | Herramienta | Costo | Nota |
|---|---|---|---|
| Reglas del proyecto | `AGENTS.md` y `CLAUDE.md` | Gratis | Falta escribirlos para AulaQuest |
| Spec, plan y tareas | `docs/specs/<trabajo>/` | Gratis | Plantilla lista |
| Mapa de funcionalidades | `docs/mapa-funcionalidades/` | Gratis | Falta el de AulaQuest |
| Verificación de la app por el agente | Playwright o DevTools por MCP | Gratis | Se usa cuando haya una app corriendo |
| Revisión por un agente distinto del que escribió | Skill de revisión (generalizar `revisar-pr`) | Según el agente | Pendiente; ver pregunta abierta abajo |

## Agentes

| Uso | Opción | Costo |
|---|---|---|
| Escribir y revisar código | Claude Code | Pago (suscripción actual) |
| Segunda corrida del gate | GitHub Actions | Gratis en repos públicos; cupo de estudiante en privados. Armada en el kit (`--con-actions`) y probada en GitHub (decisiones 0007 y 0009) |
| GitHub Copilot | No se usa: se trabaja solo con Claude (decisión 0007) | — |
| Lanzar y seguir varios agentes | Orca (instalado). El kit no depende de él: alcanza con `git worktree` | Ya está en la máquina |

Roles, modelo y esfuerzo de cada agente: `docs/decisiones/0005-roles-gestor-y-modelos.md`.

## Beneficios de estudiante de GitHub

Leído el 2026-12-19 en la página de planes de Copilot y en el anuncio oficial de GitHub para
estudiantes (enlaces al final):

- **Existe un plan gratuito "Copilot Student"** para estudiantes verificados. Es un plan aparte,
  no es Copilot Pro.
- **Incluye 200 créditos de IA por mes** y autocompletado sin límite, según el anuncio. La página
  de planes confirma que hay una cuota de créditos pero no da el número.
- **No se elige el modelo:** solo funciona con selección automática de modelo.
- **Incluye agentes** (sin los de terceros) y Copilot en la nube.

Sin confirmar:

- Cuánto consume una revisión de PR. Esas páginas no lo dicen; el dato de "13 solicitudes por
  revisión" salió de un resumen de búsqueda.
- Si las altas nuevas están abiertas. El dato de la pausa desde abril de 2026 también salió de un
  resumen de búsqueda y no figura en esas páginas.
- Que GitHub Pro sea gratis para estudiantes. Es lo que resume la página del Student Developer
  Pack, pero no leí el texto literal.
- Si la cuenta de Facundo tiene el beneficio activo.

**Dónde sí los usamos:** el cupo de GitHub Actions en repos privados, para la segunda corrida del
gate, y GitHub Pro para lo que ya haga falta en la cuenta.

**Dónde no:** Copilot, ni como segundo agente ni como revisor (decisión 0007), y cualquier
revisión que corra en la nube. El control principal sigue siendo el gate en la máquina.

## Candidatas, no adoptadas

| Herramienta | Condición para probarla |
|---|---|
| codebase-memory-mcp | Que aparezca el fallo "el agente duplicó código existente". Ver `docs/decisiones/0001-codebase-memory-mcp.md` |
| pstack, solo su skill `create-verification-skill` | Después del piloto, con una app corriendo. Ver `docs/decisiones/0003-pstack.md` |
| Bugbot y agentes en la nube (Cursor) | No se usan: son de pago y dependen de la nube |

## Pregunta abierta

¿Cuánto aporta la revisión por otro agente? La regla "quien revisa no es quien escribió" viene de
los artículos de ingeniería de Anthropic (evaluador separado). En la entrevista, Lauren Tan cuenta
la revisión automática (Bugbot) como capa blanda. Su plugin pstack sí exige un verificador
distinto del autor antes de integrar, pero ese verificador corre el cambio como un usuario; no
alcanza con leer el diff (ver `docs/decisiones/0003-pstack.md`). Un video secundario dice que
redujo las revisiones pesadas entre modelos; esa cita no está verificada en su fuente original.
Hasta medirlo en el piloto, la regla se mantiene como instrucción, sin gastar cuota de un servicio
pago.

## Enlaces

- Planes de Copilot: https://docs.github.com/en/copilot/get-started/plans
- Anuncio para estudiantes: https://github.com/orgs/community/discussions/189268
- Student Developer Pack: https://education.github.com/pack
