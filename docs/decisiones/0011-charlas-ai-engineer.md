# 0011 — Cambios a partir de las charlas de AI Engineer (0.6.0)

Fecha: 2026-12-21. Decidido por Facundo. Estado: adoptada en el kit (0.6.0). Sin usar todavía en
un proyecto real.

## De dónde sale

Un análisis de 119 piezas: 57 charlas del último mes, 61 de una selección de 6 meses y un video
en español. El informe completo, con las fichas por video, está en
`docs/fuentes/charlas-ai-engineer-2026-12.md`. Propone 15 cambios; se aplicaron los 15.

**Lo que hay que saber del material** (detalle en el informe):

- Son subtítulos automáticos, sin marcas de tiempo: hay nombres y cifras rotos.
- Una charla no se pudo leer (transcripción vacía) y 20 se leyeron en parte.
- Los estudios de Cisco, METR, Carnegie Mellon, Wharton, Faros, DX y Stanford llegan citados por
  oradores, varios de ellos vendedores. Antes de citarlos en la tesis hay que ir a la fuente.
- Ninguna charla trae un experimento sobre spec contra prototipo, ni sobre revisor del mismo
  proveedor contra otro, ni sobre el costo de armar un arnés. Las tres preguntas abiertas del
  método siguen sin dato externo.

## Una excepción consciente a la regla del repo

La regla dice: no se agrega una pieza sin un fallo observado. **La 0.6.0 no la cumple, a
propósito.** Ningún cambio responde a un fallo del piloto, porque todavía no hay piloto. Cada uno
responde a una capa del método, a un pendiente ya escrito, o a un fallo que otros midieron. Lo
pidió Facundo el 2026-12-21.

Dentro de esa excepción hay dos grados:

- **Los cambios 8 y 9** (corte vertical y criterio de spec) solo tienen opinión detrás. Son los
  primeros a evaluar o a revertir.
- **El resto** tiene al menos una fuente con práctica propia o una medición, o cierra un hueco
  del propio kit.

## Los 15 cambios

Las citas son literales del subtítulo, tal como las trae el informe. "Responde a" dice si hay un
fallo observado en el kit o solo una capa o un pendiente.

| # | Qué cambió | Dónde | Fuente | Responde a |
|---|---|---|---|---|
| 1 | Evidencia como recibo: el motor anota si el árbol estaba limpio, y `git gate --recibo` imprime la línea para el pull request. El revisor comprueba que sea del commit que revisa | `scripts/gate`, `AGENTS.md` (punto 9), `docs/revision.md`, `tareas.md` | Chin: "it hallucinates on the testing". Govindarajan (OpenAI): "A transcript tells you what the agent said". Korlam (Sonar): "a save test report, not just a status" | Capa 2. Pariente de la fila 2 de la [0006](0006-gate-en-dos-archivos-y-version.md); ver el hueco de abajo |
| 2 | Revisor: primero corre, después lee; lista fija de preguntas de sí o no; cada hallazgo, bloqueante o no | `docs/revision.md` | Kennedy (ZoomInfo): "the judge was right 65% of the time". Clauson (Kiro): "blocking and non-blocking issues". Gallon: "no history, no drafts, and no conclusions to agree with" | Pregunta abierta 2. Sin fallo propio |
| 3 | Medir al revisor: todo hallazgo se anota en `docs/fallos.md`, aceptado o descartado | `docs/fallos.md`, [0004](0004-registro-de-fallos.md) | Bond y Ketkar (Uber): "the overall addressal rate was around 67%". Lebedev (PostHog): "we just took 33 incidents" | Pregunta abierta 2 y sección 8 del método |
| 4 | Riesgo por tarea y muestreo dirigido: campo "Riesgo", zonas de lectura completa, sin dato es alto | `tareas.md`, `AGENTS.md`, `metodo.md` (paso 10) | Pocock: "You really don't need to review every single two-way door". Friedman (Qodo): "Do not allow unknown. That's high risk". Volkov: "What proof does this specific change need?" | El paso 10 dice "por muestreo" sin definirlo. Ocho charlas coinciden, es opinión; un solo caso con números (Robinhood: "our miss rate was about 2%") |
| 5 | Primer eval: protocolo con receta mínima y diseño de cuatro brazos | `docs/metodo/evals.md` | Schmid (DeepMind): "always run three to six trials per case". Poehnelt: "skills and rules alone aren't good enough. They're better together." | El mecanismo "Evals", pendiente en el `README.md` |
| 6 | Medidas de resultado y comando que las calcula; marca cuando el cambio toca los controles; bloqueos de la guardia | `scripts/gate`, guardia, `scripts/gate-medidas`, `metodo.md` (sección 8), `README.md` | Alvoeiro (Factory): "the regret-free merge rate". Lloyd (Warp): "how many human interactions per PR". Reock (DX): "around 44 lines on average per PR up to 72" | Sección 8 del método. La [0009](0009-commit-y-push-automaticos.md) espera "cuántos pull requests se aceptan sin cambios" y nada lo medía |
| 7 | Criterio de baja de reglas: cada regla con su origen; al cambiar de modelo o de versión del kit se revisan | `metodo.md` (sección 7), `AGENTS.md` (tabla) | Katz: "whenever a shim stops firing". Yegge: "It's called over fencing". Ronacher: "very few of them are still necessary" | Capa 3: el método tenía criterio de entrada y no de salida. Anécdotas |
| 8 | Tareas por corte vertical: la primera deja algo que funciona; el detalle solo para las próximas; al cerrar, decir si las que quedan valen | `tareas.md`, `plan.md`, `AGENTS.md` | HolaMundo: "no hay nada funcionando hasta el final". Cooke (WorkOS), Hanchett (AWS), Horthy | Pregunta abierta 1. **Solo opinión** |
| 9 | Cuándo hace falta spec: se reemplaza "no trivial" por un criterio de costo de equivocarse | `AGENTS.md` (punto 1), `metodo.md` (sección 5) | Horthy: "I think about this in terms of expected pain" | "Trivial" no estaba definido. **Solo opinión** |
| 10 | Tests y criterios fuera del alcance de quien implementa; el revisor responde si se modificaron tests previos | `tareas.md`, `revision.md`, `AGENTS.md` | Agrawal (Duolingo): "We saw agents editing production code to make a failing test pass". Sumner: "the agent couldn't have messed with it" | Hueco 3 de la [0010](0010-guardia-y-permisos-sin-supervision.md), en versión mínima: detectar, no prohibir |
| 11 | Límites para la primera noche: tope de pull requests abiertos, tope de tres vueltas de revisión, aviso si el cambio pasa de 400 líneas | `AGENTS.md`, `revision.md`, `scripts/gate`, [0009](0009-commit-y-push-automaticos.md) | Mistele: "exactly one PR at most open per loop at a time". Carson: "loop about three times with reviews". Voss, citando un estudio de Cisco: "more than 400 lines" | Pendiente del `README.md`: la primera noche. Fallos observados por otros |
| 12 | Estado de cada criterio en la evidencia: `comprobado`, `no hecho` o `no pude comprobar` | `tareas.md`, `AGENTS.md` (punto 3) | Buykin (Maersk): "only about a quarter could really be closed". Konda (Microsoft) | Dato nuevo sobre el archivo de progreso de la 0010, en versión mínima |
| 13 | Regla dura con su instrucción al lado: cada paso del gate dice cómo arreglarlo | `gate.pasos`, `scripts/gate` (`como_arreglar`), `metodo.md` (sección 2) | Poehnelt: "It will try to comment things out or say make exceptions to rules". Tan, Huntley | Capas 2 y 3. Un benchmark chico, propio, juzgado por un modelo |
| 14 | El gate verifica el largo de `AGENTS.md` | `scripts/gate` (`largo_maximo`), `gate.pasos` | Dodds: "fail the build if it's more than 21 lines long" | Regla propia del kit: si se puede verificar con código, va al gate |
| 15 | Amenazas a la validez y fuentes para la tesis | `metodo.md` (secciones 9 y 10), `guia-metodo.html` | Buykin: "Ours copies whoever corrects it". Arcolano (Jellyfish): "there's no quality metric here" | Solidez de la tesis |

## El hueco propio del cambio 1

No lo trae ninguna charla: lo encontró la lectura del motor. El control de cambios sin commitear
solo corría cuando el origen era el push. En una corrida a mano con el árbol sucio, la línea del
registro llevaba el commit de HEAD y el resultado `verde`, aunque lo probado fuera otra cosa. Para
el push no había problema; para usar el registro como evidencia, sí.

Desde la 0.6.0 el registro lleva la columna `arbol` (`limpio` o `con-cambios`). El recibo solo
sale de una corrida verde con el árbol limpio y del commit que está en HEAD. Una corrida verde
con cambios sin commitear se anota, se cuenta como medida y avisa que no prueba el commit.

## Qué se decidió también

- **Qué cuenta como controles:** `scripts/gate`, `gate.pasos`, `gate-ci`, `gate-medidas`,
  `.claude/` y `.github/workflows/`, más lo que el proyecto sume en `CONTROLES`. Un cambio que los
  toca queda marcado en el registro y el gate lo avisa. No pone rojo: la 0010 decidió que eso "se
  ve en el diff"; ahora se ve sin leerlo.
- **La regla "no agregar piezas sin fallo" habla del kit.** Las reglas de lint y de arquitectura
  son del proyecto y pueden empezar estrictas. Lo dice ahora `metodo.md`.
- **Por qué `AGENTS.md` sigue corto.** Ya no por capacidad del modelo: según Voss el límite de
  instrucciones simultáneas pasó de unas 200 a unas 2.000, con una tarea sustituta y ella misma lo
  llama un techo. Sigue corto por los conflictos entre reglas y porque lo que no se puede
  verificar se olvida igual ("capacity went up but reliability is still a problem").
- **Riesgo por tarea:** `bajo` o `alto`, con el motivo. Es `alto` si no se deshace con un revert o
  si toca una zona de lectura completa. Sin dato, `alto`. La persona lee entero lo de riesgo alto;
  del resto mira la evidencia y lee una muestra.
- **Hallazgos de revisión:** `bloqueante` o `no bloqueante`. Solo los bloqueantes devuelven el
  cambio. A la tercera vuelta sin cerrar, se escala a la persona.

## Límites conocidos

- **El registro es local y lo declara quien corre.** Las columnas, `GATE_AGENTE` y `GATE_TAREA`
  no se comprueban. El recibo prueba que hubo una corrida verde de ese commit en esa máquina, no
  que el contenido de la corrida sea honesto.
- **Los avisos no ponen rojo.** Un cambio puede tocar los controles o ser muy grande y pasar.
- **Un cambio puede seguir aflojando su propio `gate.pasos`.** El push y Actions corren el
  `gate.pasos` de la propia rama. Ahora queda marcado en el registro y en la medida "cambios que
  tocan los controles"; no queda impedido.
- **"Tareas aceptadas sin corrección humana" es una aproximación** de "pull requests aceptados
  sin cambios": cuenta tareas sin filas `persona` ni `despues-del-merge` en `docs/fallos.md`.
- **Todo depende de que se anote en `docs/fallos.md`.** Si no se anota, las medidas salen mejores
  de lo que son. Es el límite de la [0004](0004-registro-de-fallos.md), ahora con más medidas
  colgadas.
- **Medidas de cantidad, no de calidad.** Que un hallazgo se acepte no dice que fuera correcto.
- **Las reglas salen de las correcciones de una sola persona.** Buykin: "Ours copies whoever
  corrects it". Es una amenaza a la validez de la tesis.
- **Las cifras de terceros no se verificaron en su origen.** Valen como pista, no para citar.
- **No se probó nada de esto en un proyecto real.**

## Qué se descartó

Del informe, sección 6. Cada idea suena bien pero no pasa la regla del repo o ya había sido
evaluada sin un dato nuevo suficiente.

| Idea | Por qué no entra |
|---|---|
| Merge automático | Ya descartado en la 0009. El dato nuevo (Robinhood) es de una clase de cambios con fuente de verdad consultable. Dos fuentes lo probaron y volvieron atrás. Se revisa con las medidas del cambio 6 |
| Revisor de otro proveedor | Ya descartado en la 0007. Nadie lo midió; un caso (Kanazawa) lo tenía y no alcanzó |
| "Jardinero" que lee sesiones y propone reglas | Ya descartado en la 0008. Sin medición de eficacia y con dos contraejemplos (Kanazawa, Yegge) |
| Contenedor o agentes en la nube | La 0010 lo deja como paso siguiente si las noches son rutina |
| Índice o grafo del código; detector de duplicados; barridos nocturnos | Ya descartados en la 0001 y la 0008. Sin dato nuevo |
| Panel de revisores o varias pasadas con consenso | Sin fallo observado y caro. Primero medir un revisor |
| Que el revisor arregle con commits | Rompe la medida: el kit pide que nada se arregle en silencio para poder contar |
| Sacar los estándares del implementador y dárselos al revisor | Opinión sin datos. Buen candidato a eval, no a cambio |
| Hook al terminar el turno que corre un gate corto | Responde a "dijo listo sin probar", todavía no observado. Si entra, el hook tiene que salir con código 2 |
| "Puede tocar" como control del gate | Exige tareas legibles por máquina. Esperar el fallo "tocó fuera de lo permitido" |
| Prohibir editar tests | Se detecta, no se prohíbe (cambio 10). Buykin: hay tests que conviene borrar |
| Archivo de progreso para corridas largas | Queda la versión mínima (cambio 12) |
| Pedirle al agente que pregunte antes de empezar | Ya descartado en la 0008. Con varios agentes, las preguntas agotan a la persona (Tolinski) |
| Revisión humana de cada paso (HolaMundo) | Va contra el objetivo del kit. Se toma el corte vertical (cambio 8) |
| Dejar los pull requests o pushear directo | El pull request es la unidad de decisión de la 0009 |
| Coordinador con 20 agentes y cola de merge | Escala que el kit no tiene. La protección de GitHub ya exige el gate al día |
| Puntaje completo de carga de revisión (eBay) | Datos débiles y una señal es el trailer de autoría, que el kit no usa. Se toma solo el tamaño |
| Verificación formal, lint de calidad, prohibir comentarios, catálogo YAML | Son del proyecto, o sin fallo que los pida |
| Escáner de seguridad para skills | El kit no instala skills de terceros. Regla gratis para cuando las haya: nada de textos ni scripts remotos |
| Entrenar un modelo revisor; verificar después del merge | Piezas grandes o especulativas, sin medición |
| Estrictez máxima desde el primer día, como regla del kit | Es una decisión del proyecto. Se aclara en `metodo.md` que la regla del kit no la impide |

**Tampoco cambia:** el orden de las capas, el gate local como control principal, la guardia, el
merge manual, solo Claude y la preferencia de no atribuir commits a Claude.
