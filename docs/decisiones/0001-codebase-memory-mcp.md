# 0001 — codebase-memory-mcp: candidata, no adoptada

Estado: **pendiente de revisar** (anotada el 2026-12-19).

## Qué es

[codebase-memory-mcp](https://github.com/DeusData/codebase-memory-mcp) indexa el código existente
en un grafo local (funciones, llamadas, imports, dependencias) y lo ofrece al agente por MCP.
No cambia cómo se escribe el código: es un **sensor y una guía**, no una barrera.

Incluye detección de casi-clones (`SIMILAR_TO`), código sin uso y análisis de impacto. Soporta Java
y TypeScript. Corre local, sin telemetría, licencia MIT.

## Decisión

No se adopta por adelantado. Queda como candidata.

**Condición para probarla:** que en AulaQuest se observe el fallo "el agente creó código que ya
existía". Antes de probarla se define la métrica: duplicados evitados por tarea.

## Por qué no ahora

- No obliga a nada: si el agente no la consulta, o la consulta y duplica igual, no pasa nada.
  Es una instrucción blanda; lo que frena el espagueti son las capas duras (ArchUnit, `spi`).
- El instalador toca mucho: configura hasta 47 clientes, instala hooks y un proceso en segundo
  plano. Se instala con un script bajado de internet (`install.ps1` en Windows).
- Su propio README avisa que Microsoft Defender puede marcar el binario como troyano; lo
  presentan como falso positivo. En esta máquina (Windows) hay que comprobarlo antes de instalar.
- Las cifras de ahorro (10× menos tokens) son del propio autor, en su preprint y con su setup.
- Regla del repo: no se suma una pieza sin un fallo observado.

## Alternativa más barata a probar primero

Un detector de duplicados dentro del gate (CPD de PMD para Java, jscpd para TypeScript). Bloquea
sin instalar nada nuevo.

## Si se prueba

Hacerlo primero en un repo descartable, con `--no-hooks`, y comparar contra una línea base sin
la herramienta.
