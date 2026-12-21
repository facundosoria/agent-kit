# 0008 — Ideas evaluadas que no entran todavía

Fecha: 2026-12-19. Para no volver a discutirlas: qué se decidió y qué las haría entrar.

Todas siguen la misma regla del kit: no se agrega una pieza hasta ver el fallo que resuelve.

| Idea | De dónde salió | Decisión | Qué la haría entrar |
|---|---|---|---|
| Indexar el código en nodos | `codebase-memory-mcp` | No se usa. Ver [0001](0001-codebase-memory-mcp.md) | Que un agente duplique código existente y un detector de copias no alcance |
| Detector de código copiado (CPD, jscpd) | Alternativa de la 0001 | No se usa todavía. Va antes que los nodos: es una barrera dura y gratis | El fallo "duplicó código que ya existía" en `docs/fallos.md` |
| Obsidian | Video de Maciej Dziuba; AulaQuest ya tiene una bóveda de notas | No es parte del kit. Es una herramienta de quien la quiera usar, para notas, ideas y diario | Nada. Los agentes leen el repo, no la bóveda |
| "Jardinero": un agente que lee los chats del día y detecta correcciones | Video de Maciej Dziuba ("Nightly Vault Gardener") | No se arma todavía. Si se arma, solo **propone** filas para `docs/fallos.md` y la persona aprueba; no escribe reglas solo | Que en el piloto queden correcciones sin anotar |
| `create-verification-skill` de pstack | Plugin de Lauren Tan. Ver [0003](0003-pstack.md) | Se prueba después | Tener el piloto hecho, para compararlo con el mapa de funcionalidades |
| Pedirle al agente que explique el pedido con sus palabras antes de empezar | pstack | No se agrega | El fallo "el agente entendió mal el pedido" |
| Copilot como segundo agente | Plan de estudiante de GitHub | Descartado. Ver [0007](0007-github-actions-y-solo-claude.md) | Querer un revisor de otra familia de modelos |

## Sobre el jardinero

En [0004](0004-registro-de-fallos.md) se descartó detectar las correcciones leyendo las
conversaciones porque dependía de dónde guarda las sesiones cada agente. Ese motivo pesa menos:
Orca permite leer y buscar en los chats de los agentes. Sigue sin armarse porque todavía no se
vio el fallo, y porque un agente que agrega reglas solo hace crecer la capa más débil.

## Fuentes que no se usan como fuente

Los videos de resumen sobre la entrevista de Lauren Tan (ConquerAI, Gumirov Brothers) tienen
errores frente a la entrevista o mezclan fuentes sin distinguirlas. Sirven como pista, no para
citar.

## Actualización 2026-12-21 (0.6.0)

El análisis de las charlas de AI Engineer volvió a mirar estas ideas y no trajo un dato nuevo
que las haga entrar. El jardinero sigue afuera: ninguna fuente midió si las reglas que propone
bajan el fallo, y hay dos contraejemplos (un agente de reflexión que corrió semanas con salida
vacía sin que nadie lo notara, y el exceso de reglas que paralizó a los agentes). La condición de
arriba sigue siendo la correcta. Lo barato que sí entró es un conteo, no un agente: las clases
repetidas sin regla, en `scripts/gate-medidas`. Detalle: [0011](0011-charlas-ai-engineer.md).
