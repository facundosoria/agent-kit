> Informe de análisis de 119 piezas de AI Engineer (2026-12-20), copiado sin cambios de contenido. Sus propuestas se aplicaron en la versión 0.6.0: ver `docs/decisiones/0011-charlas-ai-engineer.md`.

# Qué adaptar de agent-kit a partir de las charlas de AI Engineer

Fecha: 2026-12-20. Kit leído en la versión 0.5.1 (commit `c050f32`). Informe para decidir con
Facundo: no se cambió ningún archivo del kit.

## Cómo se hizo y qué límites tiene

- **Material:** 57 charlas del último mes (19/11 al 17/12/2026), 61 de la selección de 6 meses y
  el video de HolaMundo. Total: 119 piezas.
- **Falta una:** `BT1Mo-fD-g0` ("Your Coding Agent Can't Undo Its Own Mistakes", Tanmay y Dolly
  Sah). La transcripción está vacía; no se analizó.
- **Lectura:** 98 completas y 20 parciales (demos de producto o temas ajenos: búsqueda, audio,
  inferencia, datos). Las parciales están marcadas en las fichas.
- **Quién leyó:** diez subagentes en paralelo, con la misma consigna. Yo leí el kit entero y
  volví a buscar en las transcripciones las citas en inglés que uso acá: todas aparecen literales.
  Las cifras y descripciones de cada charla vienen de esas lecturas; no las recomprobé una por
  una.
- **Las transcripciones no tienen marcas de tiempo.** Las citas no llevan minuto.
- **Son subtítulos automáticos.** Hay nombres y cifras rotos ("evolves" por evals, "cloud" por
  Claude). Donde una cifra era ambigua, lo digo o no la uso.
- **Cifras de segunda mano.** Los estudios de Cisco, METR, Carnegie Mellon, Wharton, Faros, DX y
  Stanford llegan citados por oradores, varios de ellos vendedores. Antes de citarlos en la tesis
  hay que ir a la fuente.
- **Lo que no apareció en ninguna charla:** un experimento controlado sobre spec antes del código
  contra prototipo, una comparación medida entre revisor del mismo proveedor y de otro, y una
  medición del costo de armar un arnés contra lo que ahorra. Las tres preguntas abiertas del
  método siguen sin dato externo.

En todo el informe, **"dice"** es lo que afirma el video e **"infiero"** es mío.

---

## 1. Resumen: los cinco cambios que más valen la pena

1. **Que la evidencia del pull request sea un recibo del gate, no un texto del agente.** Dos
   charlas muestran pull requests reales que afirmaban tests que no habían pasado, o que habían
   corrido antes del último cambio (Chin). Otra midió que un revisor que recibe el relato del
   autor junto con los resultados se queda con el relato (Kennedy: 65% de acierto). El kit ya
   registra cada corrida con su commit; falta que ese registro sea la evidencia y que el revisor
   compruebe que corresponde al commit que se revisa. Infiero además un hueco propio: a mano, un
   gate verde con cambios sin commitear queda anotado con el commit de HEAD, aunque probó otra
   cosa.

2. **Cambiar cómo trabaja el revisor y empezar a medirlo.** Tres ajustes a `docs/revision.md`:
   corre el cambio antes de leer la descripción del autor, responde una lista fija de preguntas
   de sí o no, y marca cada hallazgo como bloqueante o no. Y un dato nuevo en `docs/fallos.md`:
   si cada hallazgo se aceptó o se descartó. Con eso sale la medida que hoy falta para la
   pregunta abierta 2. Ninguna charla midió "mismo proveedor contra otro"; varias coinciden en
   que la independencia viene de qué contexto recibe el revisor (Gallon, Buykin, Kennedy).

3. **Definir el muestreo humano por riesgo.** El método dice "revisa por muestreo" y no dice
   cómo. Ocho charlas proponen lo mismo: lectura completa en zonas sensibles y en lo irreversible,
   muestra en el resto, y lo desconocido cuenta como riesgo alto. Es convergencia de opinión; el
   único caso con números es Robinhood (2% de aprobaciones malas en una clase acotada de cambios).
   Cuesta un campo en `tareas.md` y una lista en `AGENTS.md`.

4. **Hacer el primer eval con una receta barata.** Los evals son uno de los tres mecanismos y
   siguen pendientes. Hay receta concreta: 10 a 20 casos por instrucción, con y sin ella, 3 a 6
   intentos, comprobaciones por script (Schmid); y un diseño de cuatro brazos, sin nada, solo
   instrucción, solo regla y ambas, que además prueba el orden de capas del kit (Poehnelt). Dos
   costos declarados: 29 dólares (Voss) y 14 dólares por 29 skills (Petrov).

5. **Completar la medición y agregar un criterio de baja de reglas.** El kit dice cuándo entra
   una regla y no cuándo sale. Faltan además las medidas de resultado: pull requests aceptados
   sin cambios, merges que después necesitaron arreglo, tamaño de cada pull request y cuántas
   veces bloquea la guardia. Casi todo sale de registros que ya existen. Es lo que más sirve a la
   tesis y lo que permitiría reabrir con datos el merge automático.

Lo que **no** cambia: el orden de las capas, el gate local como control principal, la guardia, el
merge manual, solo Claude, y no armar el "jardinero". Las charlas confirman las primeras cuatro
y no traen evidencia suficiente contra las otras dos.

---

## 2. Qué confirma el kit

| Qué | Quién lo respalda | Tipo de evidencia |
|---|---|---|
| El orden de las capas: arquitectura, después análisis estático, después instrucciones | Lauren Tan (pirámide invertida), Blum de Figma, Sheikh, Pstrucha de Sentry, Hallie de Anthropic, Jones | Cifras propias de Tan sin metodología; el resto, opinión |
| Las instrucciones no garantizan nada; lo que tiene que cumplirse va en un hook | Hallie ("you can only enforce that in the harness"), Uber, Palma de Nubank, Konda | Un estudio de Anthropic: solo ~14% de las personas detectó un comando claramente peligroso |
| Un gate verde no alcanza: hace falta evidencia y alguien que corra el cambio | Voss (METR: mergeable la mitad de las veces), Pocock, Poehnelt, AlixPartners, Kanazawa | Estudios de terceros y casos propios |
| Quien revisa no escribió, y tiene que demostrar cada hallazgo | Meijer (mismo diseño, mismo motivo), Gallon, Buykin, Tížková, Hallie, Voss (Cursor va hacia ahí) | Casos propios; sin tasas de error |
| Un fallo repetido se convierte en regla, en la capa más alta | Tan, Duolingo, Robinhood, Jain, Buykin, Mistele | Duolingo y Jain con cifras propias |
| Un control nuevo tiene que fallar contra el error real | Buykin ("every new check has to fail once on purpose"), Sumner | Práctica propia |
| El mapa de funcionalidades | Tan ("we have this thing that we call a feature map"), Tížková (validador que usa la app) | Práctica propia |
| Una carpeta por funcionalidad y límites comprobados por máquina | Tan (imports prohibidos por analizador), Kanat-Alexander, Martinez | Opinión con práctica |
| El gate local primero y CI como segunda corrida del mismo gate | Palma (se vuelve a correr en CI porque no se puede asegurar que se corrió local), Korlam, Reock | Práctica propia |
| No pasar a merge automático sin base probada | Tan (base primero), Horthy (probó sin lectura humana y se retractó), PostHog (lo logró y lo apagó) | Casos propios |
| El merge de varios pull requests seguidos exige volver a correr el gate | Debois, Korlam (cambios verdes por separado rompen juntos, caso Uber) | El kit ya lo cubre: la protección de GitHub exige el gate "al día" |
| El arnés se construye, no se compra, y crece de a un fallo | Horthy, Yegge, Meijer, Shrabony, Pocock | Opinión |
| Revisar que el agente no pueda cambiar la vara con que se lo juzga | Factory (el juez lee su política desde la rama principal), Poehnelt (CODEOWNERS), Mahdid | Práctica propia |

Dos confirmaciones valen para la tesis porque traen número:

- **Tan:** 11.000 pull requests del equipo en un mes y reversiones estables en "about half a
  percent". Es autoinformado y sin método, pero es la fuente del kit con cifras de producción.
- **Duolingo:** 13,6% de los pull requests de agentes fallaban por lint y 62% de esos fallos
  venían de dos reglas. El arreglo real fue que el agente pudiera correr los controles antes de
  abrir el pull request. Es el argumento del gate local, con datos.

---

## 3. Qué contradice el kit, y quién tiene mejor argumento

| Punto | Postura contraria | Quién tiene mejor evidencia | Qué haría |
|---|---|---|---|
| **Confiar sin revisar cada paso** | Horthy: "for now we're stuck reading the code". HolaMundo: "si no revisas el código, ese código ya no es tuyo". | Nadie mide. Horthy trae un fracaso propio (dejó de leer en julio de 2025 y volvió atrás) y el mecanismo (el entrenamiento premia que pasen los tests, no el diseño). Del otro lado, Tan trae 0,5% de reversiones. | No cambiar el objetivo. Tomar la advertencia: el gate tiene que incluir reglas de estructura, porque el deterioro de diseño no rompe tests. Y medirlo (cambio 5). |
| **Muestreo humano** | Shaukat y Chatterjee citan un estudio: las personas siguen a la IA "four out of five times" cuando se equivoca. Gallon rechaza el muestreo humano. | El estudio no es sobre código y llega por un vendedor. El dato de Anthropic (14%) va en la misma dirección y es de primera mano. | El muestreo no puede ser sobre el resumen del agente: tiene que ser sobre evidencia que produce la máquina (cambio 1) y dirigido por riesgo (cambio 3). |
| **Spec, plan y tareas antes del código** | Jain: revisar specs en vez de diffs les falló porque la spec quedaba vieja. Factory abandonó el plan completo aprobado de entrada. HolaMundo: es cascada. Sumner: reescribió cinco veces y se queja del exceso de documentos. | Ninguno trae números. El mejor argumento es el de Jain, porque es un intento propio que fracasó por una causa concreta (la deriva). A favor de planificar: Blum, Horthy, Cooke, también sin números. | Ver debate 1. Ajustes chicos a las plantillas, no cambio de fondo. |
| **"Una regla va en la capa más alta posible"** | Poehnelt: la regla sola hace que el agente llegue con trampas (comenta código, agrega excepciones); regla más instrucción juntas completan casi sin atajos. | Poehnelt tiene un benchmark propio, chico y juzgado por un modelo; él mismo lo advierte. Es lo único experimental sobre el tema. | Matizar el principio: toda regla dura lleva al lado una instrucción corta que dice cómo cumplirla. Es candidato a primer eval (cambio 4). |
| **El revisor agrega control por sí solo** | Kennedy: su juez aprobó 118 pasos que debía devolver. Voss: código malo con mensaje inocente engañó al revisor en 88% de los intentos. Meijer: "No one seems to be very happy" con ningún flujo de revisión por agente. | Kennedy, con 500 casos etiquetados a mano y 37.000 decisiones en sombra. No es código, son agentes de ventas. | Cambio 2. |
| **`AGENTS.md` de una página** | Voss: el límite de instrucciones simultáneas pasó de ~200 a ~2.000; la brevedad ya no se justifica por capacidad. | Experimento propio de Voss, con una tarea sustituta (palabras sueltas). Ella aclara que es un techo. | Mantener la página, pero cambiar el motivo: conflictos entre reglas, sensibilidad al orden y que lo no verificable se olvida igual ("capacity went up but reliability is still a problem"). |
| **Solo se agregan reglas** | Yegge: "It's called over fencing", tantas reglas que los agentes dejaron de trabajar. Katz: registran cada disparo y retiran las que dejan de dispararse. Ronacher: de los trucos de arnés, "very few of them are still necessary". | Anécdotas propias. Duolingo aporta un caso con datos: podaron reglas de lint de baja señal. | Cambio 5: criterio de baja. |
| **Merge manual** | Robinhood, Tan, Factory, Kiro, Dodds, Anthropic lo automatizan por clase de riesgo. | Robinhood (60% sin revisión humana, 2% de aprobaciones malas, incidentes 30% abajo) en pull requests de datos con fuentes de verdad consultables. No generaliza. | Mantener la 0009. Ver "Descartado". |
| **Revisor de la misma familia** | Kiro, PostHog y Databricks cruzan proveedores; Sonar lo pide. | Nadie lo midió. Kanazawa lo tenía y no le evitó tres semanas de desvío. Anthropic, Factory y Duolingo revisan con la misma familia. | Mantener la 0007. |
| **Anotar fallos a mano** | Jain, Uber, Factory, Warp y Pocock lo automatizan. | Jain: de 200 candidatos, 64 reglas y 19 deterministas (vende la herramienta). Uber: clasifica respuestas a comentarios y encontró clases de fallos. Nadie midió si las reglas propuestas bajan el fallo. | Mantener la 0004 y la 0008. Ver debate 5. |
| **Sin atribución a Claude** | eBay usa el trailer `Co-authored-by` como señal de autoría; Osmani pide etiquetar. | No es una cuestión de evidencia: es una preferencia tuya. | No cambia. El kit ya guarda quién corrió cada tarea en `GATE_AGENTE`; alcanza para auditar. |
| **El agente escribe el pull request** | eBay: "The agent should not write the PR body". | Opinión. | No cambia. Que el pull request enlace la spec aprobada por la persona, que es donde está el porqué. |

Hay una contradicción que es solo aparente. Kanat-Alexander pide estrictez máxima desde el primer
día ("you set all your lint rules to maximum") y el kit dice "no se agrega una pieza sin un fallo
observado". La regla del kit habla de piezas del kit; las reglas de lint y de arquitectura son
del proyecto, y AulaQuest ya arrancó con 19 antes de tener fallos. Convendría decirlo en
`metodo.md` para que nadie lea la regla como "empezar sin reglas".

---

## 4. Tabla de cambios propuestos

Capa: arquitectura / gate / instrucciones / evals / flujo. Las citas son literales del subtítulo.
En "responde a" digo si hay un fallo observado **en el kit**, o solo una capa o un pendiente
escrito. Ningún cambio responde a un fallo del piloto, porque todavía no hay piloto.

| # | Cambio | Capa | Archivo que tocaría | Fuente | Responde a | Costo | Prioridad |
|---|---|---|---|---|---|---|---|
| 1 | **Evidencia como recibo.** El pull request lleva la línea del registro del gate (commit, resultado, pasos). El revisor comprueba que ese commit es el que revisa. El motor anota si la corrida fue con cambios sin commitear. | Gate | `plantillas/scripts/gate`, `plantillas/AGENTS.md` (punto 9), `plantillas/docs/revision.md`, `plantillas/docs/specs/_plantilla/tareas.md` | Chin, 8DEN90VhnRo: "it hallucinates on the testing". Govindarajan (OpenAI): "A transcript tells you what the agent said". Korlam (Sonar): "a save test report, not just a status" | Capa 2. Pariente de un fallo ya visto en la 0006 (fila 2): "un gate verde no prueba el commit que sale"; se arregló para el push, no para la corrida a mano (infiero, leyendo el motor) | Bajo | Alta |
| 2 | **Revisor: primero corre, después lee.** Lista fija de preguntas de sí o no; cada hallazgo, bloqueante o no bloqueante. | Instrucciones | `plantillas/docs/revision.md` | Kennedy (ZoomInfo): "the judge was right 65% of the time". Clauson (Kiro): "blocking and non-blocking issues". Gallon: "no history, no drafts, and no conclusions to agree with" | Pregunta abierta 2 del método. Sin fallo propio | Bajo | Alta |
| 3 | **Medir al revisor.** Anotar si cada hallazgo se aceptó o se descartó. Más adelante, probarlo contra fallos ya anotados. | Evals | `plantillas/docs/fallos.md`, `docs/decisiones/0004` | Bond y Ketkar (Uber): "the overall addressal rate was around 67%". Lebedev (PostHog): "we just took 33 incidents" | Pregunta abierta 2; sección 8 del método | Bajo | Alta |
| 4 | **Riesgo por tarea y muestreo dirigido.** Campo "Riesgo" (reversible o no, toca zona sensible o no). Lista de zonas de lectura completa en el `AGENTS.md` del proyecto. Sin dato, es alto. | Flujo | `tareas.md`, `plantillas/AGENTS.md`, `docs/metodo/metodo.md` (paso 10) | Pocock: "You really don't need to review every single two-way door". Friedman (Qodo): "Do not allow unknown. That's high risk". Volkov: "What proof does this specific change need?" | Flujo: el paso 10 dice "por muestreo" sin definirlo. Opinión convergente; un solo caso con números (Joshi, Robinhood: "our miss rate was about 2%") | Bajo | Alta |
| 5 | **Primer eval, receta mínima.** Casos con y sin la instrucción, 3 a 6 intentos, comprobación por script, corridas aisladas. Diseño de cuatro brazos para probar regla contra instrucción. | Evals | Decisión nueva; carpeta de evals del kit (a crear) | Schmid (DeepMind): "always run three to six trials per case". Poehnelt: "skills and rules alone aren't good enough. They're better together." | Mecanismo "Evals", pendiente en `README.md` | Medio | Alta |
| 6 | **Medidas de resultado.** Pull requests aceptados sin cambios; merges que después necesitaron arreglo o reversión; tamaño del diff por corrida; bloqueos de la guardia; marca cuando el cambio toca los controles. | Gate | `plantillas/scripts/gate`, `plantillas/claude/hooks/agent-kit-guardia.sh`, `docs/metodo/metodo.md` (sección 8), `README.md` (pendiente "comando de medidas") | Alvoeiro (Factory): "the regret-free merge rate". Lloyd (Warp): "how many human interactions per PR". Reock (DX): "around 44 lines on average per PR up to 72" | Sección 8 del método; la 0009 espera "cuántos pull requests se aceptan sin cambios" y nada lo mide | Bajo a medio | Alta |
| 7 | **Criterio de baja de reglas.** Cada regla con su fecha y su fallo de origen. Al cambiar de modelo o de versión del kit se revisan las que nunca dispararon. | Instrucciones | `docs/metodo/metodo.md` (sección 7), `plantillas/AGENTS.md` (tabla de reglas) | Katz: "whenever a shim stops firing". Yegge: "It's called over fencing". Ronacher: "very few of them are still necessary" | Capa 3: el método tiene criterio de entrada y no de salida. Sin fallo propio | Bajo | Media |
| 8 | **Tareas por corte vertical.** La primera tarea deja algo que funciona de punta a punta; el detalle técnico se escribe para las próximas tareas, no para todas; al cerrar cada tarea, el agente dice si faltan tareas. | Flujo | `tareas.md`, `plan.md` | HolaMundo: "no hay nada funcionando hasta el final". Cooke (WorkOS), Hanchett (AWS), Horthy | Pregunta abierta 1. Opinión sin datos | Bajo | Media |
| 9 | **Cuándo hace falta spec.** Reemplazar "no trivial" por un criterio: probabilidad de tener que cambiarlo por lo que cuesta cambiarlo. | Flujo | `plantillas/AGENTS.md` (punto 1), `metodo.md` (sección 5) | Horthy: "I think about this in terms of expected pain" | Flujo: "trivial" no está definido. Opinión | Bajo | Media |
| 10 | **Tests y criterios fuera del alcance de quien implementa.** "Listo cuando" lo fija el planificador; el revisor responde si el cambio modificó o borró tests que ya existían. | Instrucciones | `tareas.md`, `revision.md` | Agrawal (Duolingo): "We saw agents editing production code to make a failing test pass". Sumner: "the agent couldn't have messed with it" | Reabre el hueco 3 de la 0010 con dato nuevo, en versión mínima: detectar, no prohibir | Bajo | Media |
| 11 | **Límites de flujo para la primera noche.** Tope de pull requests abiertos esperando decisión; tope de tres vueltas entre revisor y autor antes de escalar; aviso si el diff pasa de ~400 líneas. | Flujo | `docs/decisiones/0009` ("cómo se arma una noche"), `revision.md`, `plantillas/AGENTS.md` | Mistele: "exactly one PR at most open per loop at a time". Carson: "loop about three times with reviews". Voss (estudio de Cisco): "more than 400 lines" | Pendiente del `README.md`: la primera noche. Fallos observados por otros, no propios | Bajo | Media |
| 12 | **Estado por ítem en el cierre de la tarea.** Hecho, no hecho, o no pude comprobar. | Instrucciones | `tareas.md` (Evidencia) | Buykin (Maersk): "only about a quarter could really be closed". Konda (Microsoft) | Dato nuevo sobre el "archivo de progreso" de la 0010, en versión mínima | Bajo | Media-baja |
| 13 | **Regla dura con su instrucción al lado.** Cada paso del gate que falla dice cómo arreglarlo bien, no solo que falló. | Gate | `plantillas/scripts/gate.pasos` (comentario), `metodo.md` (sección 2) | Poehnelt: "It will try to comment things out or say make exceptions to rules". Tan, Huntley | Capa 2 y 3. Un benchmark chico | Bajo | Media-baja |
| 14 | **Largo de `AGENTS.md` verificado por el gate.** | Gate | `plantillas/scripts/gate` o `gate.pasos` | Dodds: "fail the build if it's more than 21 lines long" | Regla propia del kit: "si se puede verificar con código, va al gate". Hoy "mantené este archivo en una página" es solo texto | Bajo | Baja |
| 15 | **Amenazas a la validez y fuentes para la tesis.** Corrector único; estudios a verificar en su fuente. | Flujo | `metodo.md` (secciones 9 y 10), `guia-metodo.html` | Buykin: "Ours copies whoever corrects it". Arcolano (Jellyfish): "there's no quality metric here" | Solidez de la tesis | Bajo | Baja |

Notas sobre la tabla:

- **Cambio 1, el hueco propio.** En `plantillas/scripts/gate`, el control de "cambios sin
  commitear" solo corre cuando el origen es el push. En una corrida a mano con el árbol sucio, la
  línea del registro lleva el commit de HEAD y el resultado "verde". Para el push no hay
  problema; para usar el registro como evidencia, sí. Alcanza con anotar "con cambios" en esa
  fila.
- **Cambio 2, el orden.** Hoy `revision.md` le da al revisor "la tarea, la spec, el plan y el
  cambio". No dice qué hacer con la descripción del pull request ni con la evidencia redactada
  por el autor. La lista de preguntas podría ser: ¿el gate corrió en este commit?, ¿cada "listo
  cuando" tiene una corrida que lo demuestra?, ¿algún comando de la evidencia falló?, ¿tocó
  fuera de "puede tocar"?, ¿modificó tests que ya existían o los controles del gate?
- **Cambio 6, los controles.** Infiero un límite ya conocido: el push y Actions corren el
  `gate.pasos` de la propia rama, así que un cambio puede aflojar el gate que lo juzga. La 0010
  decidió no bloquearlo ("se ve en el diff"). Marcarlo en el registro hace que se vea sin leer el
  diff.
- **Cambios 8 y 9** son los únicos que tocan la pregunta abierta 1 y no tienen ningún dato
  detrás. Si no querés mover las plantillas sin evidencia, son los primeros candidatos a eval.

---

## 5. Debates abiertos

### Debate 1. Spec, plan y tareas antes del código, o prototipos e historia chica

| Postura | Quién | Argumento o evidencia |
|---|---|---|
| Plan detallado antes, por fases | Blum (Figma) | Planes de una semana, ~20 pull requests de 10 a 100 líneas, "5x" en un caso propio. Anécdota |
| Planificar según el costo de equivocarse | Horthy | "Expected pain". Admite haber planificado de más. Agrega un nivel de diseño (tipos, firmas) y cortes verticales |
| Spec viva: se revisa tras cada tarea | Cooke (WorkOS) | Práctica propia. El agente infla el alcance del primer borrador |
| Definir "terminado" antes del código | Tížková (Factory), Hallie, Kanazawa | Kanazawa aprobó specs sin leer y obtuvo tres semanas de trabajo mal hecho: "I do not agree with this design at all and that I undoubtedly approved" |
| Spec chica por señal, no plan completo | Alvoeiro (Factory) | "The product assumed that you could plan everything up front". Feedback de clientes, sin cifras |
| Revisar la spec en vez del código falla | Jain (Aviator) | Intento propio: "if you stop reading the code there are drifts that nobody flags" |
| Prototipo y reescritura | Sumner, Pstrucha, Dey, McCarthy | Sumner reescribió cinco veces: "it just loves writing markdown docs". McCarthy: "most of the time we don't know what we want" |
| Historia de una línea, refinada al tomarla | HolaMundo | "Spec Driven Development no está hecho para programar". Experiencia propia y una demo de juguete |
| Verificar la spec antes de usarla | Kotyal (AWS) | Traducir cada regla varias veces y comparar. Él mismo dice que la evidencia es escasa |

**Recomendación.** Nadie trae datos, así que la pregunta sigue abierta y sigue siendo de la
tesis. Lo que las posturas tienen en común es más útil que lo que las separa:

- Todas, incluido HolaMundo, aceptan fijar antes los criterios de aceptación. El kit ya lo hace.
- Las críticas apuntan a tres cosas concretas: detallar todas las tareas de entrada, cortarlas
  por capa y que la spec quede vieja. El kit hoy no dice nada sobre ninguna de las tres.
- El kit ya tiene el prototipo descartable para las dudas y la salida para lo trivial.

Por eso propongo los cambios 8 y 9 y no más. HolaMundo critica un SDD que el kit no usa entero:
el kit corta por tarea con un pull request por tarea, no entrega un solo cambio de 3.000 líneas.
Conviene poder responderle con un número, el tamaño de pull request (cambio 6).

### Debate 2. Revisión humana de cada paso, o reglas automáticas y muestreo

| Postura | Quién | Argumento o evidencia |
|---|---|---|
| Leer todo el código | Horthy, Pstrucha, HolaMundo, Hanchett | Horthy: un fracaso propio y un mecanismo. Pstrucha: agregar verificadores no deterministas suma error |
| Leer todo, pero de a pull requests chicos | Duolingo, Mistele | Duolingo: "Every one of those PRs was reviewed and approved by a human", más de 700 |
| Reglas, agente y persona por riesgo | Robinhood, Hallie, Pocock, Dodds, Friedman, Finch, Debois, Volkov, Blum | Robinhood con métricas. Hallie: en cambios chicos, "they don't need a person" |
| Nadie lee; se mira evidencia o registro | Tan, Kiro, Dodds, Klaassen, Ramp | Tan: 0,5% de reversiones. Kiro: "we stopped reviewing code a long time ago", sin tasa de defectos |
| Sin revisión obligatoria | Amp (Slack), Meijer | Equipos chicos y senior. Slack dice que la mayoría de las empresas no podría trabajar así |
| El revisor agente, tal como suele armarse, aprueba de más | Kennedy, Voss, Shaukat, Mahdid | Kennedy con medición propia. Voss y Shaukat con estudios de terceros |
| La persona tampoco es un buen control | Hallie, Shaukat, Chatterjee | 14% (Anthropic); cuatro de cada cinco (estudio citado) |

Sobre **cuánto aporta un revisor del mismo proveedor**: no hay una sola medición. Lo que sí
aparece, en cuatro charlas independientes, es que lo que hace útil a un revisor es:

- que no reciba el razonamiento del autor (Buykin, Gallon, Konda: "Their agreement is one source
  counted three different times");
- que corra el cambio y pruebe cada hallazgo (Meijer, Gallon, Voss);
- que responda preguntas cerradas sobre evidencia (Kennedy);
- que se mida qué pasa con sus hallazgos (Uber, PostHog, Robinhood).

Y tiene costos medidos: Meijer ("It takes a lot of time and I hate it"), Factory (la revisión
adversarial en cada etapa llevó un trabajo "from something like 60 features to over 200") y Kiro
(un ciclo sin fin hasta que separaron bloqueante de no bloqueante).

**Recomendación.** Mantener la postura del kit, que queda en el medio, y cerrar sus dos puntos
flojos: el muestreo sin definir (cambio 4) y el revisor sin medir (cambios 2 y 3). Para la
pregunta abierta 2, el dato propio es barato: tasa de hallazgos aceptados, y cuántos fallos ya
anotados habría encontrado el revisor.

### Debate 3. Tamaño de pull request, cuántos abiertos, merge automático

| Tema | Quién | Qué dice |
|---|---|---|
| Tamaño | Voss y Jain (estudio de Cisco) | Pasadas ~400 líneas por sesión el revisor deja de encontrar defectos. De segunda mano |
| Tamaño | Blum | 10 a 100 líneas; si hace falta un café para revisarlo, es grande. Opinión |
| Tamaño | Reock (DX) | Con IA el pull request promedio pasó de 44 a 72 líneas y la confianza en el cambio bajó 6%. Correlación |
| Tamaño | Friedman, Gupta (eBay) | Tamaño no es complejidad: "complexity drives burden not authorship" |
| Tamaño | Sumner | Un pull request de millones de líneas, sostenido por tests previos. Caso extremo |
| Cuántos abiertos | Mistele | Uno por bucle: los apilados se duplicaban y chocaban. Fallo propio |
| Cuántos abiertos | Horthy y Cefalu | Dos abiertos, el resto en borrador, después de que el equipo de CI pidió parar |
| Cuántos abiertos | Sankar, Carson, Tolinski | El límite es la atención: ~10 tareas (Sankar), ~20 agentes con un coordinador (Carson). Tolinski: encuesta propia con más fatiga desde 4 agentes |
| Varios a la vez | Debois, Korlam | Dos cambios válidos se rompen juntos; hay que comprobar "whether the intent of the merging is still valid" |
| Merge automático | Robinhood | 60% de una clase de cambios, con lista de lo que el agente nunca aprueba |
| Merge automático | Factory | Se gana por tipo de trabajo, midiendo merges sin arrepentimiento contra los humanos. No publica los valores |
| Merge automático | Dodds, Pocock, Friedman, Hallie | Por reversibilidad: "If it's a one-way door, do not merge it" |
| Merge automático | Friedman | Criterio de entrada: "after 100 of these pull requests" sin comentario humano. Opinión |
| En contra | PostHog, Horthy | PostHog lo consiguió y lo frenó. Horthy volvió atrás |

**Recomendación.** Tres cosas:

1. Para la primera noche, fijar los topes del cambio 11. Son baratos y responden a fallos que
   otros ya tuvieron.
2. Registrar el tamaño de cada pull request (cambio 6) antes de poner un límite duro. Un aviso
   alcanza: el propio material dice que el tamaño no es el riesgo.
3. No reabrir el merge automático. Pero dejar escrito desde ya qué lo reabriría, con las medidas
   que hoy faltan: pull requests aceptados sin cambios y merges sin arrepentimiento. Si se
   reabre, por clase de cambio (documentación primero) y con una lista de lo que nunca se mergea
   solo. La decisión 0009 ya apunta ahí; le falta la medida.

### Debate 4. Cómo evaluar que las skills se cumplen y no se pisan

| Qué | Quién | Detalle |
|---|---|---|
| Receta de eval por skill | Schmid | Casos con `should_trigger`, mitad positivos y mitad negativos, comprobación por script, 3 a 6 intentos, corridas aisladas, con y sin la skill. El cambio a una skill no entra si no mejora los casos |
| Efecto medio de las skills | Schmid (cita SkillsBench) | ~15% de mejora; las escritas por IA pueden empeorar; menos de 500 líneas. De terceros |
| Qué parte ya sabe el modelo | Petrov (Intel) | Preguntas por ítem con y sin skill. El modelo sabe los conceptos y falla en los detalles exactos (de 70% a 22%). Sirve para skills de conocimiento, no de proceso |
| Regla contra instrucción | Poehnelt | Cuatro brazos. Juntas rinden más; una skill permanente desactualizada hace daño |
| Largo | Voss | El límite ya no es la capacidad. Cumplimiento sensible al orden y a la redacción |
| Que no se pisen | Kephart (Vercel), Shrivastava (Netflix) | Comprobar sobre la sesión qué skill se cargó; correr la batería completa al agregar una pieza. 20 a 50 casos sacados de fallos reales |
| Evitar el problema | Charla "Building Great Agent Skills" | Skills invocadas por la persona, no por el modelo; prueba de borrado: "What would happen if you just deleted that paragraph?" |
| Lo que debe cumplirse no es una skill | Uber, Dodds, Hallie | "We can't rely on teams hoping to run the skill" |
| Probar las instrucciones rompiéndolas | Buykin | Borrar una frase y ver si algún test se pone rojo. En su sistema, casi ninguno |
| Sin respuesta | Cefalu y Horthy (Factory), Ndukwe (Qodo) | Preguntados en público cómo evalúan un cambio a una skill, no tienen método |

**Recomendación.** El hueco es real en toda la industria, y eso le da valor a hacerlo bien en la
tesis. Para el kit:

- El kit todavía casi no tiene skills: tiene `revision.md` y las plantillas de specs. El
  `README.md` ya dice que son lo primero a evaluar. Empezaría por ahí, con la receta de Schmid.
- Las piezas del kit son de proceso. El método de Petrov no las cubre; lo que hay que medir es
  el resultado de la tarea con y sin la instrucción.
- La prueba de borrado es el eval más barato y coincide con algo que el kit ya adoptó de pstack
  ("podar instrucciones").
- Guardar los casos aunque se borre la instrucción, para detectar si el fallo vuelve.

### Debate 5. Detectar solos los fallos o comentarios que se repiten

| Variante | Quién | Evidencia |
|---|---|---|
| Minar comentarios de revisión viejos | Jain (Aviator) | 200 candidatos, 64 reglas, 19 deterministas. Vende la herramienta |
| Clasificar las respuestas a cada comentario | Uber | Encontraron clases enteras de fallos. Sin cifra del efecto |
| Minar solo los comentarios que provocaron un cambio | Factory | Semanal. Sin medición |
| Contar ocurrencias por fallo conocido | Lloyd (Warp) | "I saw this fail 37 times", en una demo |
| El agente declara su fricción al terminar | Dodds | "So make your agents complain". Práctica propia |
| Etiquetar el momento en que la persona corrige | Douglas | "a good signal that he has knowledge that the agent does not". Sin medición |
| Semanal y a mano | Robinhood, Duolingo | Lo hacen personas; les funciona |
| Esperar a la segunda aparición | Buykin, Meijer | Igual que el kit |
| En contra | Kanazawa | Su agente diario de reflexión corrió semanas con salida vacía y nadie lo notó |
| En contra | Yegge | Todo lo dicho se vuelve ley y nadie borra |

**Recomendación.** El "jardinero" sigue sin entrar: ninguna fuente midió si las reglas que
propone bajan el fallo, y hay dos contraejemplos. La condición de la 0008 ("que en el piloto
queden correcciones sin anotar") sigue siendo la correcta. Lo que sí vale tomar:

- **La forma barata ya está pendiente:** el comando que cuenta clases repetidas en
  `docs/fallos.md` y los pasos que más fallan en el registro del gate. No es un agente, es un
  conteo. Lo haría antes que cualquier otra cosa de este debate.
- **Dos detalles de diseño**, si algún día se arma: partir de comentarios de pull request y no
  de chats (Knox, Pocock, Factory), y que la propuesta sea un pull request que la persona acepta
  (Lloyd). Ambos son compatibles con lo que la 0008 ya exige.
- **Un riesgo a declarar en la tesis:** las reglas salen de las correcciones de una sola persona.

---

## 6. Descartado

Suena bien, pero no pasa la regla del repo o ya fue evaluado sin dato nuevo suficiente.

| Idea | Quién la propone | Por qué no entra |
|---|---|---|
| Merge automático | Robinhood, Tan, Factory, Kiro, Dodds, Sonar, Qodo | Ya descartado en la 0009. El dato nuevo (Robinhood) es de una clase de cambios con fuente de verdad consultable. Dos fuentes lo probaron y volvieron atrás. Se revisa con las medidas del cambio 6 |
| Revisor de otro proveedor | Kiro, PostHog, Databricks, Sonar | Ya descartado en la 0007. Nadie lo midió; un caso (Kanazawa) lo tenía y no alcanzó. Requiere instalar otro agente |
| "Jardinero" que lee sesiones y propone reglas | Warp, Factory, Qodo, WorkOS, LangChain | Ya descartado en la 0008. Sin medición de eficacia y con dos contraejemplos. Ver debate 5 |
| Contenedor o agentes en la nube | Hallie, Knox, Carson, Katz, Lloyd, Martin | La 0010 ya lo deja como paso siguiente si las noches son rutina. El argumento de Hallie (un permiso no limita lo que alcanza un comando ya permitido) es correcto y ya está aceptado como riesgo |
| Índice o grafo del código | Sourcegraph, Qodo | Ya descartado en la 0001. Solo argumentos de vendedor, para bases enormes |
| Detector de duplicados y barridos nocturnos | Finch, Knox | Ya descartado en la 0008 hasta ver el fallo. Sin dato nuevo |
| Panel de seis revisores o varias pasadas con consenso | Kiro, Voss (Cursor: 8 pasadas) | Sin fallo observado y caro. Primero medir un revisor (cambio 3) |
| Que el revisor arregle con commits en vez de informar | Pocock | Rompe la medida: el kit pide que nada se arregle en silencio para poder contar |
| Sacar los estándares del implementador y dárselos solo al revisor | Pocock | Opinión sin datos. Buen candidato a eval, no a cambio |
| Hook al terminar el turno que corre un gate corto | Sheikh, Hallie | Responde al fallo "dijo listo sin probar", todavía no observado en el piloto. Si entra, ojo con el detalle de Hallie: el hook tiene que salir con código 2 |
| "Puede tocar" como control del gate | Duolingo, Bhargava | Buena idea de capa 2, pero exige que la tarea sea legible por máquina. Esperar el fallo "tocó fuera de lo permitido" en `docs/fallos.md` |
| Prohibir editar tests | Duolingo, Sumner | La 0010 lo dejó para cuando aparezca el fallo. El dato nuevo justifica detectar (cambio 10), no prohibir. Buykin da un motivo en contra: hay tests que conviene borrar |
| Archivo de progreso para corridas largas | Buykin, Martin | Hueco 3 de la 0010. Queda la versión mínima (cambio 12) |
| Pedirle al agente que pregunte o reformule antes de empezar | Charla de skills, Kotyal, Leo | Ya descartado en la 0008. Tolinski aporta un costo: con varios agentes, las preguntas agotan a la persona |
| Par con revisión humana de cada paso | HolaMundo | Va contra el objetivo del kit. Se toma el corte vertical (cambio 8) |
| Dejar los pull requests o pushear directo | Amp, Meijer, Delta | El pull request es la unidad de decisión de la 0009 |
| Verificación formal y tests de propiedades | Tan, Hanchett, Osmani | Es del proyecto, no del kit. Tan lo llama experimental |
| Lint contra código de mala calidad y tendencia de complejidad | Horthy (cita un benchmark), Voss (caso Bun) | Es del proyecto. Puede ir como candidata en `herramientas.md` cuando haya un fallo |
| Prohibir casi todos los comentarios | Tan | Es del proyecto. Sirve como aviso: los agentes usan el texto para justificar atajos |
| Escáner de seguridad para skills | Palma (Nubank), Ben Chaim (Zenity) | El kit no instala skills de terceros. Queda una regla gratis para cuando haya skills: nada de textos ni scripts remotos |
| Coordinador con 20 agentes y cola de merge que prueba combinaciones | Carson, Korlam, Debois | Escala que el kit no tiene. La protección de GitHub ya exige el gate al día |
| Puntaje completo de carga de revisión | Gupta (eBay) | Sus datos son débiles y una de sus señales es el trailer de autoría, que el kit no usa. Se toma solo el tamaño (cambio 6) |
| Catálogo de piezas en YAML verificable | Dodds | El mapa de funcionalidades cubre el uso. Sin fallo que lo pida |
| Entrenar un modelo revisor con las correcciones propias | Douglas | Pieza grande, sin medición |
| Verificar después del merge en vez de antes | Mathur (Databricks) | Especulativo y para volúmenes ajenos |
| Estrictez máxima desde el primer día, como regla del kit | Kanat-Alexander | Es una decisión del proyecto. Vale aclarar en `metodo.md` que la regla del kit no la impide |

---

## 7. Fichas por video

Relevancia para el kit: alta, media, baja o nula. "Parcial" indica que no se leyó completa.
Dentro de cada bloque, en el orden del índice.

### Último mes (57)

**ENfIOhcxbWg — Build a Personal Agent with Exa Search — Jakub Hojsan, Exa.** Taller de producto
(parcial). Arma un agente personal con búsqueda. Relevancia nula. Nada a tomar.

**d9EXwn1Eshs — Hands-on Gitar — Taylor Luttrell-Williams, Sonar.** Taller de producto. Un agente
en CI revisa, arregla y mergea con CI verde. Relevancia media-baja, sin datos. Idea: contexto de
revisión en archivos cortos del repo y reglas "si el cambio toca X, comprobar Y".

**5jxA7FRxFso — Build Your First Kiro Crew App — Arundeep Nagaraj y Dan Kiuna, AWS.** Taller de
producto (parcial). El agente arregla y revisa en bucle; el merge lo hace la persona. Relevancia
baja. Idea: una sola cola de "necesita tu decisión".

**bQp756z71R0 — Our Agents Shipped 6,000 PRs — Alex Lebedev, PostHog.** Agentes que detectan
problemas y abren pull requests; revisión en tres capas aisladas, con otro proveedor para
validar. Relevancia alta. Las cifras de volumen salen rotas en el subtítulo. Idea: evaluar al
revisor con incidentes propios; descartan más del 90% de sus hallazgos.

**8DEN90VhnRo — Warning: This Pull Request Contains Graphic Content — Stephen y Cassandra
Chin.** Las descripciones de pull request escritas por el agente afirman pruebas que no
ocurrieron. Relevancia alta. Benchmark propio de 20 casos; venden la herramienta. Idea: derivar
la evidencia de las trazas y comprobar el orden temporal.

**jff02Et8VvA — Multiplayer Software Factories — Patrick Debois, Tessl.** Con varias personas y
agentes sobre un repo, dos cambios válidos se rompen entre sí. Relevancia media-alta, opinión.
Idea: revisión graduada por el riesgo de la carpeta tocada.

**G5HSZdJKzCQ — Do it All with Devin — Charlie Meyer y Giovanni D'Antonio, Cognition.** Demo de
producto (parcial). En las preguntas admiten mucha revisión humana interna. Relevancia baja.

**TqWEJhxcWzk — Agentic Code Review with Omnigent — Elise Gonzales y Bradford Chang,
Databricks.** Taller de producto. Dos arneses de distinto proveedor revisan el mismo cambio; una
política bloquea por hook. Relevancia media; un solo ejemplo armado. Idea: pedir al revisor que
omita lo que es solo estilo y proponga el test que lo habría detectado.

**8qaJcrhTraA — Keep the Harness, Own Your Inference — Francisco Javier Arceo, Baseten.** Demo de
producto (parcial). Inferencia propia detrás de arneses existentes. Relevancia nula.

**UexsaUJzmjg — What It Takes to Run a Company on Agent Swarms — Karan Vaidya, Composio.** Los
agentes de código funcionan porque el entorno es verificable; fuera del código no. Relevancia
media-baja. Idea: tratar como no confiable el texto externo que entra a una tarea.

**PEkRWqhBbl4 — Earning Autonomy — Luke Alvoeiro, Factory.** La autonomía se sube de a un punto
de control, medida por merges sin arrepentimiento contra los humanos. Relevancia alta; vende
producto y no publica los valores. Idea: esa medida, y que el juez lea sus reglas desde la rama
principal.

**-ZQHi-OiED0 — Forget AGI. You're Surrounded by Low-Hanging Fruit — Lucas Meijer.** Resolver
solo los problemas que ya se tienen; revisor en sesión nueva con prueba por hallazgo. Relevancia
alta, opinión. Idea: mirar el tamaño del diff separado en producción y tests; reconoce que esa
revisión es lenta y cara.

**dhlpFrzDyoU — Ship More as a Team of One with Kiro Crew — Doug Clauson, Kiro.** De 1 a más de
50 sesiones por persona quitando a la persona del circuito; seis revisores con voto. Relevancia
alta. Cifras de volumen propias, sin tasa de defectos. Idea: separar hallazgos bloqueantes de no
bloqueantes para cortar el ciclo de revisión.

**4P4T9fvAsmA — What Your AI Doesn't Know — Jeffrey Pinner, Exa.** Charla de producto (parcial)
sobre búsqueda web. Relevancia nula.

**c3Zw3I_aowU — Building a Safe Software Factory — Andrew Finch, Sonar.** Cuatro ciclos de
control; la decisión de merge depende de evidencia registrada y la persona entra por riesgo.
Relevancia alta, todo opinión de quien vende revisión. Idea: muestreo por riesgo y un barrido
periódico del repo entero.

**G1vNAkHrKIQ — AFK Engineering (Part 3): Gemini Audio & Live API — Thor Schaeff, DeepMind.**
Demo de producto (parcial) sobre audio. Relevancia nula.

**8y9S9nh60zQ — AFK Engineering (Part 2): Gemini Managed Agents — Philipp Schmid, DeepMind.**
Taller de producto (parcial). Agente revisor con credenciales que el modelo no ve. Relevancia
baja.

**GURwzKssTnk — AFK Engineering (Part 1) — Ivan Leo, DeepMind.** Las correcciones repetidas se
vuelven lints y hooks; auditoría diaria de en qué se corrige al agente. Relevancia media, sin
datos. Idea: contar correcciones por categoría.

**8ySD9XA19_Y — Build Your Own Agent Harness with eve and Vercel — Owen Kephart, Vercel.** Taller
de producto (parcial). Agregar una skill puede romper un flujo que andaba. Relevancia media por
ese tramo. Idea: comprobar sobre la sesión qué skill se cargó.

**1KedACPCONk — The Rise of the Agent Workforce — Ankit Mathur, Databricks.** Presentación de
producto. Propone verificar después del merge. Relevancia baja, especulativo.

**AnUH-wLTizU — I deleted 90% of my harness — Philipp Schmid, DeepMind.** Con modelos nuevos, un
arnés mínimo empata en acierto y cuesta casi la mitad. Relevancia media. ~350 tareas propias, una
sola corrida por tarea. Idea: medir costo además de acierto, y repetir corridas.

**BLXKd0IUqM8 — One Rule, One Throwaway Skill — Justin Poehnelt.** En migraciones, regla y skill
juntas completan sin atajos; por separado no. Relevancia alta. Benchmark propio, chico, juzgado
por un modelo. Idea: el diseño de cuatro brazos como primer eval.

**_uyN-ie7L9g — Machine Trust — CJ Avilla, Anthropic.** La supervisión no escala; la confianza se
arma con límites, observación y respuesta. Relevancia media. Idea: el concepto de "confianza
apropiada" como marco de la tesis, y quitar permisos que no se usan.

**u-Gy1PQ4dYw — Inference Engineering for Coding Agents — Philip Kiely, Baseten.** Charla técnica
de inferencia (parcial). Relevancia nula.

**QMtY2ZVLyUY — Agent Shapes — Yacine Mahdid.** Repaso de formas de arnés y tres casos propios
fuera del software. Relevancia media. Cita, sin precisión, agentes que se aprueban el trabajo
entre sí. Idea: mantener el evaluador fuera del alcance del evaluado.

**JNcLmpm7Gds — Judgement Is the Last Job — Ishaan Dey, DeepMind.** Construir es barato; lo
escaso es el juicio. Relevancia baja. Idea: las decisiones viejas caducan con cada modelo.

**jluFLznjXSo — The New Job of the Data Team — George Fraser, Fivetran.** Charla de datos
(parcial). Relevancia nula.

**OU0iA4Xo3Xw — Stop Prompting, Start Delegating — Ross Cefalu y Dex Horthy, Factory.** Taller de
producto. El cuello pasa a ser la revisión; regla de dos pull requests abiertos. Relevancia
media. Idea: ese tope y una lista de archivos críticos. No supieron responder cómo evalúan un
cambio a una skill.

**Hs6nyeN5-bw — Fighting Slop — Ankit Jain, Aviator.** Mover la revisión del diff a intención,
criterios, reglas y evidencia. Relevancia alta. Cifras propias de un año; vende la herramienta.
Idea: ficha de regla con dueño y origen, y modo sombra antes de promover una regla.

**u97zh6Rx8to — Should This Merge? — Itamar Friedman, Qodo.** El riesgo de merge se mide con tres
medidas separadas y decide el carril. Relevancia alta para el debate 3; opinión de vendedor.
Idea: lo desconocido es riesgo alto.

**hUCn9ZnXujQ — Build a Coding Agent Harness From an Empty Loop — Tejas Kumar, IBM.** Taller
(parcial). Un arnés son herramientas, contexto y barreras. Relevancia baja.

**5cLSqc4i3WY — What Will You Build When AI Is 10x Faster? — Natalie Serrino, Gimlet Labs.**
Charla de producto (parcial) sobre latencia. Relevancia nula.

**EQHbmhPT4oY — From Filesystems to Databases — Joe Zein, Soal Labs.** Charla de datos (parcial).
Relevancia baja. Patrón de bandas de confianza: automático con muestreo, persona, o aparte.

**Zo4hSRXD1Ww — Closing the Agentic Loop — Kent C. Dodds.** El agente gana confianza por niveles;
merge automático según reversibilidad. Relevancia alta. Una sola persona, sin datos de
incidentes; promociona su producto. Ideas: test que limita el largo de `AGENTS.md`, y que el
agente reporte qué le costó.

**L7hEflQAQeg — Your Automation Is Overthinking It — Chibi Vikram y Kevin Bernstein, UiPath.**
Demo de producto sobre automatización de procesos. Relevancia nula.

**TI9MiZJnFSg — Building World-Class GTM into an Agent — Mihail Eric, Monaco.** Agentes de ventas
(parcial). Relevancia baja.

**CPFzXqnxIfk — Scaling Enterprise AI — Utkarsh Shrivastava, Netflix.** Dos herramientas dan
respuestas distintas y ambas correctas. Relevancia baja-media. Idea: batería de 20 a 50 casos
sacados de fallos reales, corrida al agregar una pieza.

**cjiIvQqN5eI — Proactive Agent Engineering — Sydney Runkle, LangChain.** Agentes personales
(parcial). Relevancia baja. Las reglas compartidas pasan por revisión humana; las personales, no.

**6zJIyE-Wy_8 — "I'm more productive, but I've never felt so tired." — Scott Tolinski.** Fatiga
de decisión al supervisar agentes. Relevancia baja-media. Encuesta propia a más de 4.000
oyentes, con autoselección. Idea: un tope de tareas simultáneas por persona.

**438fSpJ-FjE — Ontologies as Guardrails for Agents — Frank Coyle, UC Berkeley.** Las barreras van
entre los pasos del bucle, en hooks. Relevancia baja, sin datos.

**5hhlNHRVxB4 — Autocomplete for Actions — Scott Roberts, Workday.** Charla de producto (parcial).
Relevancia nula.

**DQwcuXgAIA0 — Your LLM Judge Is Hallucinating Too — Brian Kennedy, ZoomInfo.** Un modelo que
juzga a otro aprueba el relato aunque los resultados lo contradigan. Relevancia alta. Medición
propia con 500 casos etiquetados a mano; agentes de ventas, no de código. Idea: preguntas
cerradas sobre evidencia y medir al juez antes de confiar en él.

**K5_ST-kMrvY — Stop Paying LLM Prices for Yes-or-No Answers — Chinmay Goyal, Glean.** Charla
técnica (parcial) sobre modelos de decisión. Relevancia nula.

**cYcYfM9Mvwo — Why Cloudflare Became a Neolab — Michelle Chen, Cloudflare.** Charla de producto
(parcial). Relevancia nula.

**bFcob2p6u3A — Execution Is Free. How Ambitious Are You? — Jason Liu, OpenAI.** Charla
motivacional. Relevancia baja.

**1S4hx3wgvBE — Stop Building Software Factories — Justin McCarthy, Diffusion.** No industrializar
lo que todavía no se sabe qué es. Relevancia media, opinión. Idea: separar modo descubrimiento de
modo fábrica.

**wrfbI5eyLAI — 1,000 Claude Agents Formalized Fermat's Last Theorem — Lance Martin,
Anthropic.** Mil agentes con git y una base de datos, y un verificador formal. Relevancia media.
Idea: consolidar las notas cada tanto; una nota errónea dejó a un agente en un bucle.

**Xyb1Bn_L2U4 — How 21 People Built a $100M+ Agent Company — Quinn Slack, Amp.** Sin pull
requests obligatorios; cambios muy chicos y seguidos. Relevancia media. Cifras de negocio, no de
calidad. Idea: sistema viejo y nuevo en paralelo para cambios riesgosos.

**TvsF67C2F54 — How to Ship Millions of Lines of Agent-Written Code — Jarred Sumner,
Anthropic.** La confianza sale de tests que existían antes y que el agente no pudo tocar.
Relevancia alta, caso propio. Idea: distinguir tests previos de tests escritos en la misma
tarea.

**SRhXgeNluIk — Software Factories: Escape from Trash Mountain — Steve Yegge.** Toda fábrica que
armó se degrada; el exceso de reglas la paralizó. Relevancia media, anecdótico. Idea: podar
reglas.

**-NFMsM2y0Vk — 12 Rules for a Software Factory That Doesn't Ship Slop — Dex Horthy, Factory.**
Buena ingeniería de siempre, con presión hacia adelante y controles que frenan. Relevancia alta.
Cita un benchmark de deterioro del código con resultados de ~15%. Idea: planificar según el
costo de equivocarse.

**JNexz3Tbiu8 — Build the Workshop Before the Software Factory — Armin Ronacher.** Los modelos
vuelven innecesarios muchos trucos de arnés; el límite es la atención. Relevancia alta, con datos
de sus propias sesiones. Idea: anotar el modelo en cada corrección para ver la curva.

**GKSQYbELDzw — What Runs Where? Local AI in Production — Ahmad Osman.** Modelos locales y
hardware (parcial). Relevancia nula.

**MDI81OaZAD4 — How to build an agent that builds the culture — Zach Bruggeman, Ramp.** Un solo
agente para toda la empresa, con sesiones públicas y evidencia junto al pull request. Relevancia
media. Idea: adjuntar la sesión y la prueba visual.

**0LeT996Hz3E — Engineer Your Coding Agents Like Any Other System — Zach Lloyd, Warp.** Una
fábrica es un sistema cerrado, definido en código, que se mide y se mejora. Relevancia alta, sin
cifras; vende producto. Idea: intervenciones humanas por pull request y un conjunto de tareas
propias repetibles.

**xRJMiaUoD_8 — The Sweet Side of the Bitter Lesson — Thariq Shihipar.** Separa una carpeta que
la persona lee de un motor que no lee. Relevancia media, sin datos.

**pZWPq_ZAmM4 — What it takes to set intelligence free — Fabian Hedin, Lovable.** Infraestructura
para agentes de larga duración (parcial). Relevancia baja. Un sistema de varios agentes les
empeoró el producto.

### Selección de 6 meses (61)

**MQiojLnK-E0 — 60% of Our Data PRs Now Merge With No Human Review — Chetas Joshi, Robinhood.**
Scripts para lo demostrable, agente para lo que pide contexto, persona para lo protegido.
Relevancia alta, con métricas propias. Idea: lista de lo que el agente nunca aprueba, y medir
aprobaciones malas y escaladas innecesarias.

**BTtyguoPvBU — How One Founder Manages 20 AI Coding Agents at Once — Ryan Carson.** Un agente
coordinador y ~20 constructores; la persona decide mirando un video. Relevancia alta, práctica
propia. Idea: tope de tres vueltas de revisión antes de escalar.

**nKjPBAw_N_0 — How to Build a Software Factory That Improves Itself — Zach Lloyd, Warp.** Demo
de producto. Agentes cuentan fallos y proponen cambios a la configuración. Relevancia alta para
el debate 5; un solo ejemplo. Idea: contar ocurrencias por fallo conocido.

**6TjFjHPjVH0 — I Let Agents Refactor My Codebase for 3 Weeks — Keiji Kanazawa, Microsoft.**
Aprobó specs sin leer y obtuvo nombres correctos con contenido equivocado. Relevancia alta, caso
propio. Ideas: tests que no puedan llamar a servicios reales; que una automatización falle si su
salida está vacía.

**u7fsyrXsPBE — Claude Code Looked Right but Missed $800K — Natalia Connolly y Kevin Madura,
AlixPartners.** Respuestas completas y bien presentadas, equivocadas en lo que importaba.
Relevancia media; análisis de contratos, no código. Idea: que un control que no pudo correr
falle con mensaje claro.

**BT1Mo-fD-g0 — Your Coding Agent Can't Undo Its Own Mistakes — Tanmay y Dolly Sah.** Sin
transcripción. No analizado.

**-X3yXTwGs9A — AI Writes Code Faster Than Your Team Can Review It — Andrew Norrish,
Sourcegraph.** Demo de producto. Relevancia baja-media; cifras de terceros sin fuente. Idea:
evaluar un revisor contra ramas históricas.

**wP3P89YB9fA — Catch the Bugs Your Code Review Misses — Killian Carlsen-Phelan y Taylor
Luttrell-Williams, Sonar.** Demo de producto. Relevancia baja, sin datos. El ejemplo sirve de
caso de prueba: un defecto en un archivo que el cambio no toca.

**Ve2bAarPA2I — Better AI Models Won't Fix Your Engineering Team — Nicholas Arcolano,
Jellyfish.** El modelo explica casi nada de la variación; el entorno y la persona, mucho.
Relevancia media-alta. ~50.000 ingenieros; mide cantidad, no calidad, y es correlación. Idea:
referencia externa de tamaño de efecto.

**bU5gDVyu_28 — Does Code Quality Still Matter? — Max Kanat-Alexander, Capital One.** El rigor se
aplica según cuán descartable es el software, y conviene abaratarlo. Relevancia alta como marco,
sin datos. Idea: aclarar que la regla del kit no impide empezar con reglas estrictas.

**7Y4sbZgBdnc — Is the Agent Harness Dead? — Jediah Katz.** El arnés ya no aporta inteligencia;
sigue vivo en ejecución, seguridad y costo. Relevancia alta. Cita dos estudios sin cifras. Idea:
registrar cada disparo de cada barrera y retirar las que dejan de dispararse.

**7b9tov5Uc5s — Rebuilding CI for AI-Scale Commit Volume — Gautam Korlam, Sonar.** CI y revisión
son colas pensadas para personas. Relevancia alta; datos propios y de Uber. Idea: registro atado
al commit, con el reporte guardado y no solo el estado.

**dYh7TQkuYFE — I Believe Everything My Agents Tell Me — Corey Gallon.** Tres niveles de revisión
hechos por agentes según el tipo de fallo. Relevancia alta; casos propios, sin tasa de errores.
Idea: cierre obligatorio "verificado" o "falta, y por qué", y que quien encarga vuelva a correr
la comprobación.

**6qkzlT962es — Generation Is Cheap, Review Is Expensive — Gabriel Martinez, G2i.** Generar es
barato y evaluar caro; convenciones y superficies de revisión chicas. Relevancia media-alta,
opinión.

**uuwDWRbxoYo — AI Writes More PRs. Who Validates Them? — Ali-Reza Adl-Tabatabai, Sonar.** Demo
de producto. Los usuarios habilitan más automatización a medida que confían. Relevancia media,
sin datos.

**X6l4lpA0_NY — Harness Engineering — Dru Knox, Tessl.** Tres bucles (antes del pull request,
después y fuera del desarrollo) y tres medidas. Relevancia alta, opinión. Idea: distinguir
autonomía de automatización; dejar las correcciones en un lugar que quede guardado.

**_mi3alkqy4s — The Death of the Code Review — Laurie Voss, Arize.** Revisión de evidencia de
terceros: la revisión humana no escala y se reconstruye como sistema. Relevancia alta. Es la
mejor reunión de cifras del material; todas de segunda mano. Idea: pedirle al revisor que
desconfíe por defecto.

**HvboD89DyQ8 — No, That's Not a Software Factory — Ryan Cooke, WorkOS.** Sandbox más agente más
pull request no rindió más que el trabajo local. Relevancia alta, práctica propia sin cifras.
Idea: replanificar tras cada tarea y medir resultados, no cantidad.

**vGCJ7diEtrw — What It Actually Takes to Build a Software Factory — Tereza Tížková, Factory.**
Lo difícil es definir "terminado" de forma verificable. Relevancia alta; vende producto. Idea: un
validador que mira el código y otro que solo usa el producto.

**LlgiOCmFG_w — Fixing the PR Bottleneck — Matt Pocock.** Tres frenos: controles automáticos,
revisión por agente y revisión humana. Relevancia alta, sin cifras. Idea: clasificar cada cambio
por reversibilidad y alcance; tres ejemplos de tests que no prueban nada.

**XzJD1bvXKjs — How long can your skills be before your agent forgets? — Laurie Voss, Arize.** El
límite de instrucciones simultáneas pasó de ~200 a ~2.000; el cumplimiento sigue sin garantía.
Relevancia alta. Experimento propio con una tarea sustituta. Idea: un eval de cumplimiento con
reglas contables es barato.

**5Bn0xro2ol8 — How to Get Your Org to Adopt Coding Agents — Eyal Blum, Figma.** Invertir en
verificación y mover cada control a lo determinista. Relevancia alta, anécdota. Idea: criterio
de aceptación por fase y tamaño revisable de una sentada.

**EL123UNokkI — Building uReview — Will Bond y Ameya Ketkar, Uber.** Revisión automática que
mejoró midiendo qué se hace con cada comentario. Relevancia alta, métricas internas. Idea: tasa
de hallazgos atendidos.

**_ehJyfHg1Vk — The Era of Compound Engineering — Kieran Klaassen, Every.** Cada corrección se
extrae al sistema para no repetirla. Relevancia alta, sin métricas de calidad. Idea: medir si la
funcionalidad siguiente costó menos que la anterior.

**s-aixZYJG4c — The Last Human Code Review — Itamar Friedman, Qodo.** La barrera para dejar la
revisión humana es el contexto. Relevancia media, postura de vendedor. Idea: comentarios humanos
por pull request como medida de confianza.

**YgEv7IQzGdM — How to Kill the Code Review — Ankit Jain, Aviator.** Versión anterior y más corta
de "Fighting Slop". Relevancia media. Idea: los criterios de aceptación salen de lo que dijo la
persona, no del código.

**03l29gJXpCE — Guide, Verify, Solve — Anirban Chatterjee, Sonar.** Charla de producto.
Relevancia media por los dos estudios que cita, de segunda mano.

**iKQ78wyJEXU — We Vetted 2000 AI Skills — Lucas Palma, Nubank.** Las skills son dependencias;
las escanean antes de distribuirlas. Relevancia alta para el debate 4; mide seguridad, no
cumplimiento. Idea: una confirmación pedida por texto puede confirmarse sola.

**BInpv7lGp1o — The Model Was Right. The Harness Failed. — Vinoth Govindarajan, OpenAI.** El
modelo propone, el arnés confirma y un recibo lo prueba. Relevancia media-alta, sin cifras. Idea:
evidencia como recibo.

**xIt_mTQp6mY — Loop Engineering from First Principles — Kyle Mistele, HumanLayer.** Bucles como
lazos de control, de a un pull request chico. Relevancia alta, caso propio. Idea: lista de
excepciones versionada que solo puede achicarse, para meter una regla en un repo con deuda.

**Ib5GBkD555M — Harness Engineering is not Enough — Dex Horthy, HumanLayer.** Ningún arnés evita
que los modelos deterioren el diseño. Relevancia alta. Un fracaso propio y un mecanismo; él
reconoce que no puede probarlo. Idea: las reglas de estructura son lo único del gate que apunta
a ese fallo.

**VrpEyglYgeU — In the Land of AI Agents, the Verifiers Are King — Tariq Shaukat, Sonar.**
Presentación de proveedor. Relevancia media; cifras propias o de clientes.

**0vphxNt4wyk — Don't Ship Skills Without Evals — Philipp Schmid, DeepMind.** Casi nadie evalúa
sus skills, y hacerlo es barato. Relevancia alta. Cita un benchmark de terceros y un caso propio
de 117 tests. Idea: la receta del cambio 5.

**TJPInBjhE4Q — ReviewDebt — Sachin Gupta, eBay.** Puntaje determinista de carga de revisión por
pull request. Relevancia alta para qué medir; datos propios débiles. Idea: el tamaño y la
dispersión como señales, sin juez.

**WLXxTaPagA8 — Every Solo Agent Builder Eventually Reinvents a Worse Version of CI/CD — Sumaiya
Shrabony.** Quien arma agentes solo termina reinventando controles de CI, fallo por fallo.
Relevancia alta, sin cifras. Cita útil: "A gate which logs only warnings is not a gate."

**MpZzWMdmQCE — Your coding agent doesn't always follow your rules — Talha Sheikh,
Checkout.com.** Verificación determinista al terminar la sesión. Relevancia alta, sin datos pese
al título. Idea: un control al cierre del turno.

**2e9ANoOEn28 — What if the harness mattered more than the model? — Aditya Bhargava, Etsy.** Demo
de su lenguaje. Relevancia media. Cita un benchmark donde solo cambia el arnés (52,4% a 76,2%),
sin referencia. Idea: restringir por construcción en vez de por permiso.

**UNzCG3lw6O0 — Building Great Agent Skills: The Missing Manual — orador no figura en el
índice.** Cuatro criterios para una skill: disparo, estructura, dirección y poda. Relevancia
alta, opinión. Idea: prueba de borrado.

**IddXPepIAS4 — Using Spec-Driven Development for Production Workflows — Erik Hanchett, AWS.**
Demo de producto. Requisitos, diseño y tareas antes del código; la persona revisa todo.
Relevancia media, sin datos. Idea: que las primeras tareas dejen algo funcionando.

**TlOAhw9t5DA — Merge Is the Bottleneck — Prasanna Sankar, Vorflux.** Cada cuello resuelto mueve
el problema al siguiente. Relevancia media, casi sin datos. Idea: pasadas ~10 tareas en paralelo
la persona no las sigue.

**Enn9dVrRXAo — Stop Doing Agent Archaeology on Your Team's Code — Richard Feldman, Delta.** Demo
de producto. El porqué se pierde en conversaciones. Relevancia baja-media. Idea: anotar qué se
intentó y se descartó.

**LQW_Wvqhp04 — Why Humans Can't Keep Up With AI-Written Code — Tariq Shaukat, Sonar.**
Presentación de proveedor. Relevancia alta como marco. Cita estudios: las personas siguen a la
IA cuando se equivoca; el veredicto de un juez cambia entre corridas iguales.

**AnsXWH2_EBU — How Anthropic Merges 30,000 Code Changes a Day — Manish Kapur (Sonar) y Addy
Osmani (Anthropic).** Primera revisión por Claude, hooks, y personas que revisan la evidencia.
Relevancia alta. La cifra del título la dice el entrevistador; Osmani no la confirma.

**-AKPRSYccJc — How to Build Quality Gates into Agentic Coding Workflows — Nnenna Ndukwe,
Qodo.** Taller. Flujo casi igual al del kit. Relevancia media-alta, poca evidencia. Admite que
su herramienta no evalúa skills.

**HLTa7Vcs4X0 — Why AI Didn't Actually Make You Ship Faster — Gabriel Spencer-Harper,
Meticulous.** Demo de producto. Compara el comportamiento antes y después. Relevancia media.

**Se8jHLliLXE — The State of AI in Software Development — Justin Reock, DX.** La velocidad sube
poco y la calidad se vuelve volátil. Relevancia alta para qué medir; datos propios,
correlación. Idea: comparar grupos sobre medidas de siempre.

**ZpK5PWX2YRM — Should AI Engineers Still Read Code in 2026? — Alex Volkov.** Leer o no leer
depende de la tarea, no de la persona. Relevancia alta; cifras de terceros. Idea: lista de zonas
de lectura completa.

**Kz4QJmNrVXU — Velocity Sickness — Matt Dailey, Ref.** Mucha salida sin impacto; propone
documentos de decisión compartidos. Relevancia media; vende la herramienta.

**c35YoMdnI78 — The Great Loops Debate — Horthy, Huntley, Livingstone, Pstrucha.** Panel.
Coinciden en controles deterministas; discrepan en si alcanza. Relevancia alta, opinión. Idea:
que el mensaje de un hook sea una instrucción de cómo corregir.

**ZD9-4fW2HhM — Build Systems, Not Code — Angie Jones.** Diseñar agentes es ingeniería de
software. Relevancia baja. Idea: prueba de arranque en frío para el mapa de funcionalidades.

**O_zcc6Xl12g — All Code Is Slop (Except Mine) — Lauren Tan.** Fuente principal del kit. Pirámide
invertida: arquitectura, análisis estático, verificación y, al final, texto. Relevancia alta.
Cifras propias sin metodología. Diferencias con el kit: convierte cada corrección en control, sin
esperar la segunda; mergea solo.

**vlfCjWuv4es — Rethinking Claude Code Best Practices — Lydia Hallie, Anthropic.** Lo que tiene
que estar garantizado solo se impone en el arnés. Relevancia alta. Un estudio propio de
Anthropic. Idea: el criterio para la guardia es si un error se puede deshacer.

**yzx4IuEh_tU — Your SKILL.md Is 70% Stuff the Model Already Knows — Nikolay Petrov, Intel.**
Medir qué parte de una skill el modelo ya sabe. Relevancia alta; método y costo propios. No
cubre skills de proceso.

**0EnLxIbAvYk — Your Spec Has Bugs — Rajath Mahendrappa Kotyal, AWS.** Encontrar contradicciones
y huecos en la spec antes de codificar. Relevancia media; él mismo dice que la evidencia es
escasa.

**D_4Rn6uLdQM — 225,000 Lines of Tests, Written and Merged by Agents — Kush Agrawal,
Duolingo.** Bucle que escribe tests, con controles deterministas, juez y aprobación humana de
cada pull request. Relevancia alta, el caso con mejores datos de control por capas. Ideas: tope
de reintentos, caducidad de pull requests, poda de reglas de baja señal.

**oeknLUsN_GE — Agents Made Code Free. Maintaining It Didn't Get Cheaper. — Dmitry Buykin,
Maersk.** Hay más cambio del que nadie puede revisar. Relevancia alta; muchos mecanismos y cifras
propias. Ideas: probar cada control en rojo, revisor sin el razonamiento del autor, y el sesgo
del corrector único.

**DxP5aW4VknQ — Your Sub-Agents Are a Distributed System — Girish Konda, Microsoft.** La salida
de un subagente es una entrada no confiable. Relevancia media-alta. Idea: distinguir "comprobé y
no hay problema" de "no pude comprobar".

**gbeuC0ud1p4 — Your PR Says the Tests Passed. Prove It. — Stephen y Cassandra Chin.** Mismo tema
que su charla del último mes. Relevancia alta para la evidencia. Benchmark propio con mejora
chica.

**vg3JdjGuJwM — Every Correction You Give Your Agent Is Data — Brian Douglas.** Etiquetar el
momento en que la persona corrige al agente. Relevancia alta para el debate 5, sin medición.

**_7P580m4kPY — You Can't Tell What an Agent Skill Will Do by Reading It — Roey Ben Chaim,
Zenity.** Una skill se evalúa ejecutándola, no leyéndola. Relevancia media; seguridad de skills
de terceros.

**fTUinMqA1XQ — Your Team's Agents Are All Shipping to the Same Code at Once — Patrick Debois,
Tessl.** Versión anterior de su charla del último mes. Relevancia media, sin datos propios.

### Video en español

**holamundo-sdd — Me equivoqué, NO uses Spec Driven Development — HolaMundo.** SDD es cascada:
planifica todo cuando menos se sabe, corta por capas, no deja nada funcionando hasta el final y
termina en un cambio que solo se puede revisar leyendo. Propone historias de una línea,
refinadas al tomarlas, y trabajo en par con la IA de a un test. Relevancia alta. Experiencia
propia y una demo de juguete; sin datos. Idea: cortar por funcionalidad de punta a punta. No se
toma la revisión humana de cada paso, que va contra el objetivo del kit.
