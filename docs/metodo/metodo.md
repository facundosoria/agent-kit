# El método

Versión del 2026-12-21. Es la referencia corta. La guía con diagramas está en `guia-metodo.pdf`.

## 1. El problema

Un agente escribe código rápido, pero a veces adivina, toma atajos o dice "listo" sin haber
probado. Si no se puede confiar en uno, hay que revisar cada paso, y entonces no se puede trabajar
con varios a la vez.

El objetivo es poder confiar en el trabajo de varios agentes sin revisar cada paso. Eso no se
logra pidiéndole al agente que se porte bien: se logra armando alrededor un arnés que no lo deje
equivocarse en lo que importa.

## 2. Las capas de control

De la más fuerte a la más débil. Una regla siempre se pone en la capa más alta que se pueda.

| Capa | Qué es | Qué pasa si se rompe |
|---|---|---|
| 1. Arquitectura | La estructura del código hace que la forma correcta sea la más fácil | No se puede escribir, o no compila |
| 2. Análisis estático y gate | Reglas que corre una máquina: tests de arquitectura, lint, tests, secretos | El gate queda rojo y el push no sale |
| 3. Instrucciones | `AGENTS.md`, specs, skills, revisión por otro agente | Nada. El agente se las puede olvidar |

Las capas 1 y 2 son duras. La capa 3 es blanda: sirve para lo que una máquina no puede comprobar.

Una regla dura lleva al lado una instrucción corta que dice cómo cumplirla (`como_arreglar`, en
el gate). Sin ella, el agente tiende a comentar el código o a agregar excepciones (Poehnelt; un
benchmark chico, a evaluar: `evals.md`).

"No agregar piezas sin un fallo observado" habla del kit. Las reglas de lint y de arquitectura son
del proyecto y pueden empezar estrictas.

`AGENTS.md` se mantiene corto, pero no por capacidad del modelo: por los conflictos entre reglas y
porque lo que no se puede verificar se olvida igual.

## 3. Principios de arquitectura

Tomados de la arquitectura "Dune" que describe Lauren Tan y adaptados. Valen para cualquier stack.

1. **El camino más corto es el correcto.** Un agente busca el atajo. La estructura tiene que hacer
   que el atajo sea la forma buena.
2. **Una funcionalidad, una carpeta.** Todo su código vive junto. El agente trabaja ahí y no tiene
   que buscar por el resto del repo.
3. **Una sola entrada por parte.** Cada módulo tiene una única puerta para que otro lo use. Lo
   demás queda escondido.
4. **Una sola forma de hacer cada cosa.** Los agentes copian el ejemplo más cercano. Si hay dos
   formas, se copia también la mala. Lo viejo se borra.
5. **Los límites los comprueba una máquina.** Qué puede importar qué se verifica con código, no
   con una revisión.
6. **El stack también es una barrera.** Un compilador y tipos estrictos frenan errores gratis.

## 4. Los tres mecanismos

- **Feedback loop.** El agente comprueba su propio trabajo: corre el gate y prueba el cambio en la
  app antes de decir "listo". Para llegar a cada funcionalidad usa el mapa de funcionalidades. La
  evidencia es el recibo del gate (`git gate --recibo`), no el relato del agente.
- **Guardrails.** Reglas que no se pueden saltar: el gate y el hook que bloquea el push, el
  control de secretos y de datos reales sobre todo lo que sale, y la guardia, que frena al agente
  antes de que corra un comando que no le toca (saltear o forzar un push, mergear).
- **Evals.** Pruebas para las instrucciones. Comprueban que una skill o una regla escrita mejora
  el resultado. Si no mejora, se borra. Protocolo del primer eval: `docs/metodo/evals.md`.

## 5. El flujo, del pedido al merge

| Paso | Quién | Qué sale |
|---|---|---|
| 1. Pedido | Persona | Objetivo, condición de terminado, evidencia que quiere ver, lo que ya sabe y restricciones |
| 2. Spec | Persona y agente | `spec.md`: problema y criterios de aceptación comprobables |
| 3. Dudas | Agente | Un prototipo descartable que responde la duda. No se discute en abstracto |
| 4. Plan | Agente, aprueba la persona | `plan.md`: contratos, qué se toca y cómo se verifica |
| 5. Tareas | Agente | `tareas.md`: cortadas por funcionalidad de punta a punta, no por capa. Qué puede tocar cada una, cuándo está lista, qué evidencia entrega y qué riesgo tiene |
| 6. Implementación | Un agente por tarea, cada uno en su copia de trabajo | El cambio |
| 7. Verificación propia | El mismo agente | Gate en verde y la evidencia |
| 8. Push y pull request | El mismo agente | Commit y push de la rama de la tarea; el hook corre el gate y con rojo no sale. El pull request enlaza la spec y lleva el recibo del gate y la evidencia |
| 9. Revisión | Otro agente | Primero corre el cambio, después lee al autor. Solo cuenta el hallazgo que se demuestra corriendo algo, y es bloqueante o no |
| 10. Control y merge | Persona | Lee entero lo de riesgo alto; del resto, mira la evidencia y lee una muestra. Acepta o rechaza el pull request |

Lleva spec lo que sale caro si sale mal: toca más de una funcionalidad, cambia un contrato o
datos, o no se deshace con un revert. Lo demás va directo a los pasos 6, 7, 8 y 10.

- **Riesgo de una tarea:** `bajo` o `alto`, con el motivo. Es `alto` si no se deshace con un
  revert (datos, borrados, contratos que otros ya usan) o si toca una zona de lectura completa del
  `AGENTS.md`. Sin dato es `alto`.
- **Hallazgo de revisión:** `bloqueante` (no cumple un criterio, rompe algo o falta evidencia) o
  `no bloqueante`. Solo los bloqueantes devuelven el cambio. Tres vueltas entre revisor y autor y,
  si no se cierra, se escala a la persona.

El agente nunca pushea a la rama principal: se llega solo por pull request, y el merge es de la
persona. Motivo y condiciones: `docs/decisiones/0009-commit-y-push-automaticos.md`.

Con dos ramas (`develop` y `main`), las tareas salen de `develop` y vuelven a `develop`, y las dos
están protegidas. El paso de `develop` a `main` es un pull request que pide y mergea la persona.
Ver `docs/decisiones/0012-dos-ramas.md`.

## 6. Qué va en cada lugar

| Lugar | Qué guarda | Ejemplo |
|---|---|---|
| Global (la máquina de cada uno) | Preferencias personales | No atribuir commits a Claude |
| Kit (`agent-kit`) | El método y las plantillas. Nunca nombra un proyecto | `install.sh`, plantilla del gate |
| Proyecto (su repo) | Los hechos del proyecto | Su `AGENTS.md`, los pasos de su gate, sus specs, su mapa |

## 7. Cómo crece

El método no se arma entero por adelantado. Crece con cada fallo real.

1. Se observa un fallo.
2. Si pasó una sola vez, se corrige y se anota en `docs/fallos.md`.
3. Si pasó dos veces, es una clase de error y se convierte en regla.
4. La regla va en la capa más alta posible: arquitectura, después gate, después instrucción.
5. Un control nuevo se prueba contra el error real: tiene que fallar.
6. Queda en la tabla "regla → qué la hace cumplir" del `AGENTS.md`, con su fecha y su fallo de
   origen.
7. Las reglas también salen. Al cambiar de modelo o de versión del kit se revisan, primero las
   instrucciones. La que no tuvo ningún fallo desde entonces se borra, y el
   commit que la borra dice por qué.

Un comentario de revisión que se repite es una regla que falta.

En qué orden se le da más autonomía al agente y con qué dato se abre cada etapa:
`docs/metodo/ruta.md`.

## 8. Qué se mide

| Medida | De dónde sale | Estado |
|---|---|---|
| Corridas del gate, cuántas en rojo, qué paso falla y cuánto tarda | Registro del gate | Listo |
| Quién corrió el gate y para qué tarea | Registro del gate (`GATE_AGENTE`, `GATE_TAREA`) | Listo |
| Intervenciones humanas por tarea | `docs/fallos.md` | Listo, sin datos todavía |
| Comentarios de revisión convertidos en regla | `docs/fallos.md` | Listo, sin datos todavía |
| Fallos que se repiten | `docs/fallos.md` | Listo, sin datos todavía |
| Hallazgos de revisión aceptados | `docs/fallos.md`: filas `revision` que no son `descartado:` sobre todas las `revision` | Listo, sin datos todavía |
| Tareas aceptadas sin corrección humana | Tareas del registro del gate sin filas `persona` ni `despues-del-merge`. Es una aproximación de "pull requests aceptados sin cambios" | Listo, sin datos todavía |
| Merges que después necesitaron arreglo | Tareas con alguna fila `despues-del-merge` | Listo, sin datos todavía |
| Tamaño del cambio | Columna `lineas` del registro, última corrida verde de cada tarea | Listo, sin datos todavía |
| Verdes que no prueban su commit | Corridas `verde` con `arbol=con-cambios` | Listo, sin datos todavía |
| Cambios que tocan los controles | Corridas con `controles=si` | Listo, sin datos todavía |
| Bloqueos de la guardia | `guardia-bloqueos.tsv`, por motivo | Listo, sin datos todavía |
| Clases repetidas sin regla | `docs/fallos.md`: clases con dos filas o más y ninguna `regla:` | Listo, sin datos todavía |

`sh scripts/gate-medidas` las calcula a partir del registro del gate, de `guardia-bloqueos.tsv` y
de `docs/fallos.md`. Solo lee.

`docs/fallos.md` se llena a mano: si no se anota, la medida miente. Desde la 0.6.0 se anota todo
hallazgo de la revisión, aceptado o no. Ver `docs/decisiones/0004-registro-de-fallos.md`.

Cómo llega una mejora del kit a un proyecto ya instalado: `docs/decisiones/0006-gate-en-dos-archivos-y-version.md`.

Quién hace cada paso, con qué gestor y con qué modelo: `docs/decisiones/0005-roles-gestor-y-modelos.md`.

## 9. Preguntas abiertas

1. ¿Spec, plan y tareas antes del código, o prototipos primero y plan al final?
   Las charlas no traen ningún experimento que la responda; solo coinciden en fijar antes los
   criterios de aceptación. El kit la va a medir con el tamaño del cambio y con evals sobre el
   corte vertical y el criterio de spec (`evals.md`).
2. ¿Cuánto aporta la revisión por otro agente cuando es del mismo proveedor de modelos?
   Ninguna charla midió mismo proveedor contra otro. El kit la va a medir con la tasa de hallazgos
   aceptados y con cuántos fallos ya anotados habría encontrado el revisor.
3. ¿Cuánto cuesta armar el arnés frente a lo que ahorra después?
   Ninguna charla lo midió. El kit la va a medir con la duración del gate, el costo y el tiempo de
   cada corrida de eval y las medidas de la sección 8.

**Amenazas a la validez**, a declarar en la tesis:

- Las reglas salen de las correcciones de una sola persona.
- Las medidas son de cantidad, no de calidad: que un hallazgo se acepte no dice que fuera correcto.
- El registro lo declara quien corre el gate: no se comprueba.

## 10. Fuentes

- Entrevista a Lauren Tan: `docs/fuentes/entrevista-lauren-tan-transcripcion.txt`.
- pstack, su plugin: `docs/decisiones/0003-pstack.md`.
- Documentación de Claude Code y artículos de ingeniería de Anthropic. Comparación con el kit:
  `docs/decisiones/0010-guardia-y-permisos-sin-supervision.md`.
- Martin Fowler y Thoughtworks: "harness engineering", guías y sensores.
- Análisis de 119 charlas de AI Engineer: `docs/fuentes/charlas-ai-engineer-2026-12.md`. Qué se
  tomó y qué no: `docs/decisiones/0011-charlas-ai-engineer.md`. Las cifras de estudios de terceros
  que citan los oradores hay que verificarlas en su origen antes de usarlas en la tesis.
- Herramientas y costos: `docs/metodo/herramientas.md`.
