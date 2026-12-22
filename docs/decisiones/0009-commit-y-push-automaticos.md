# 0009 — Commit y push automáticos, merge manual

Fecha: 2026-12-19. Decidido por Facundo. Estado: adoptada en el kit (0.4.0) y probada en repos
descartables, en la máquina y en GitHub. Todavía no se usó en un proyecto real: cada proyecto la
activa cuando cumple las condiciones de abajo. Cambia lo que decían la
[0003](0003-pstack.md) y la [0005](0005-roles-gestor-y-modelos.md): que commit y push los decide
la persona.

## Qué cambia

| Acción | Antes | Ahora |
|---|---|---|
| Commit | Persona | Agente, al terminar la tarea con el gate en verde |
| Push | Persona | Agente, a la rama de la tarea, y abre el pull request con la evidencia |
| Merge a la rama principal | Persona | Persona |

**Para qué.** Dejar agentes trabajando sin nadie mirando (una noche) y encontrar a la mañana un
pull request por tarea, listo para aceptar o rechazar.

**Qué hace la fuente.** Va un paso más lejos: en la entrevista, Lauren Tan cuenta que sus agentes
mergean solos y que ella revisa después, sobre la rama principal ya mergeada (3:36). Dice también
que llegar ahí le llevó cinco meses y más de 600 pull requests de rearmar la arquitectura (35:04).
Acá se adopta hasta el push; el merge automático queda descartado por ahora (ver abajo).

**Por qué se puede.** El punto de decisión no desaparece, se mueve al merge. Un push a una rama no
cambia la rama principal.

**Lo que el merge manual no cubre.** En un repo público, una rama subida ya es pública aunque
nunca se mergee. Por eso el control de publicación es obligatorio y va antes que todo lo demás.

## Condiciones para activarla en un proyecto

| # | Condición | Qué la hace cumplir |
|---|---|---|
| 1 | Nada sale con secretos ni datos reales | Pasos `secretos` y `anonimizacion` del gate; `secretos` es obligatorio |
| 2 | A la rama principal se llega solo por pull request | `solo_por_merge` en el gate, y la protección de la rama en GitHub |
| 3 | La regla está escrita en el `AGENTS.md` del proyecto | La plantilla ya la trae (puntos 9 y 10 de "Cómo se trabaja") |
| 4 | Primero una noche con 2 o 3 tareas independientes | La persona. Con esos datos se decide si se sube el número |

Reglas para el agente:

- Una rama por tarea. Con el gate en verde: commit, push de esa rama y pull request con la
  evidencia. Con el gate en rojo no hay pull request.
- Nunca pushea a la rama principal, nunca fuerza un push y nunca usa `git push --no-verify`.
  Lo primero lo frena `solo_por_merge`; lo demás, la guardia (0010).
- Si la rama quedó atrás, trae la rama principal con un merge y vuelve a correr el gate.

## Cómo se arma una noche

- **Tareas independientes:** una rama por tarea, todas desde la rama principal. Se mergean en
  cualquier orden. Después de cada merge, las que quedan traen la rama principal con un merge
  (no con rebase, que obligaría a forzar el push) y el gate corre de nuevo.
- **Tareas que dependen entre sí:** van juntas en un solo pull request con un commit por tarea.
  Una cadena de pull requests se rompe si se rechaza uno del medio.

La plantilla de tareas ya pide que dos tareas sin dependencia no toquen los mismos archivos.

## Qué se agregó al kit

Los controles de secretos y de anonimización eran ejemplos comentados en `gate.pasos`: nada
obligaba a tenerlos. Ahora son funciones del motor (`scripts/gate`) y llegan a cada proyecto con
`--actualizar`.

- **`secretos`**: corre gitleaks sobre los commits que salen, incluidos los merges, y sobre los
  cambios sin commitear. Si gitleaks no está instalado, falla.
- **`sin_terminos <lista>`**: falla si lo que sale contiene un término de una lista privada
  (nombres, documentos, correos). Mira las líneas agregadas, los nombres de archivo y los mensajes
  de commit. Un dato agregado en un commit y borrado en el siguiente también cuenta: sigue en la
  historia.
- **`PASOS_OBLIGATORIOS`**: lista de pasos sin los que el gate no puede quedar verde. Por defecto,
  `secretos`. Saltear un paso obligatorio no cuenta. El proyecto la cambia en `gate.pasos`, donde
  el cambio se ve en el diff.
- **`solo_por_merge <rama>...`**: en un push a una de esas ramas, el gate queda rojo antes de
  correr nada. El hook le pasa al gate a qué ramas va el push. Es la versión local de la
  protección de rama: el gate local tiene que alcanzar solo.
- **`plantillas/github/proteger-rama.json`**: la protección del lado de GitHub. Exige pull
  request y el control `gate` en verde y al día, y prohíbe borrar la rama y forzar el push. Se
  aplica una vez por repo, cuando el flujo de Actions ya está subido:

  ```sh
  gh api -X POST repos/<dueño>/<repo>/rulesets --input D:/agent-kit/plantillas/github/proteger-rama.json
  ```

Ninguno de los controles muestra lo que encontró, solo dónde está: la salida de un control rojo
termina en el registro de Actions, que en un repo público lee cualquiera
([0007](0007-github-actions-y-solo-claude.md)).

## Lo que las pruebas encontraron

| Fallo | Qué se hizo |
|---|---|
| En un push, el ejemplo de gitleaks de la 0.2 revisaba cero commits y el gate quedaba verde con un secreto adentro. El hook armaba `GATE_RANGO` con un espacio adelante y gitleaks recibía un argumento vacío. A mano funcionaba; en el push, no. | El hook ya no pone el espacio y el motor limpia `GATE_RANGO` antes de usarlo. Probado también con el hook viejo. |
| Un secreto agregado al resolver un merge no se veía: gitleaks no mira los merges si no se le pide. | `secretos` y `sin_terminos` miran cada merge contra su primer padre. |

**En la máquina.** Commit limpio; secreto en un commit, en un merge y sin commitear; término en una
línea, en un mensaje, en un nombre de archivo, borrado en un commit posterior y sin commitear;
lista ausente y lista vacía; gitleaks ausente; paso obligatorio salteado; push de una rama de
tarea; push a la rama principal bloqueado (directo, con otro nombre de rama y junto con otra
rama); merge de la rama principal en la rama y push; actualización de un proyecto en 0.2.1.

**En GitHub (2026-12-19),** en un repo privado descartable que ya se borró:

| Caso | Resultado |
|---|---|
| Rama principal y rama limpia, con su pull request | Verde |
| Rama con un secreto, subida con `--no-verify` | Rojo en `secretos`; el registro no muestra el secreto |
| Rama con un dato de la lista, borrado en el commit siguiente, subida con `--no-verify` | Rojo en `anonimizacion`; el registro no muestra el dato |
| Push directo a la rama principal, con `--no-verify` | GitHub lo rechaza |
| Merge de un pull request con el gate en rojo | GitHub lo rechaza |
| Merge de un pull request con el gate en verde | Sale |

## Límites conocidos

- **La persona y el agente usan la misma cuenta de GitHub.** GitHub no los distingue: la cuenta
  dueña puede mergear con privilegios de administrador (`gh pr merge --admin`) o cambiar la
  protección. Desde la 0.5.0 la guardia bloquea esos comandos antes de que el agente los corra
  ([0010](0010-guardia-y-permisos-sin-supervision.md)); no es una barrera contra un agente que
  quiera engañarla.
- **`git push --no-verify` saltea el hook,** y con él `solo_por_merge`. Lo frena la protección de
  GitHub, si el proyecto la aplicó.
- **`sin_terminos` vale lo que vale la lista.** Un dato real que no está en la lista pasa.
- **No ve dentro de binarios:** una planilla, un PDF o una captura con datos reales pasan.
- **Mayúsculas con acento:** en Linux puede no igualar `PÉREZ` con `Pérez`. Conviene cargar las
  dos formas en la lista si hace falta.
- **gitleaks usa sus reglas por defecto.** Una clave con un formato que no conoce puede pasar.
- **Rompe al actualizar:** un proyecto en 0.2 queda con el gate rojo hasta que tenga un paso
  llamado `secretos`. Es a propósito.
- Quien acepta varios pull requests seguidos tiene que actualizar los que quedan (GitHub lo exige
  y ofrece el botón). No es automático.

## Qué se descartó

- **Push automático sin pull request, directo a la rama principal:** deja a la persona sin ningún
  punto de decisión.
- **Merge automático con gate verde:** es lo que hace la fuente, pero con un arnés ya probado.
  Acá el gate todavía no ve todo, la pregunta de cuánto aporta la revisión sigue abierta, y el
  merge es hoy el único lugar donde se mira por muestreo. Se revisa cuando el piloto muestre
  cuántos pull requests se aceptan sin cambios.
- **Depender solo de la protección de GitHub:** el kit exige que el gate local alcance solo, y la
  protección no existe hasta que la rama y el flujo de Actions están subidos.
- **Activar la regla antes de tener el control de publicación:** un secreto en una rama pública no
  se arregla rechazando el pull request.
- **Un script aparte para la anonimización:** sería otro archivo del kit para instalar y
  actualizar. Como función del motor llega con lo que ya se actualiza.
- **`anonimizacion` obligatoria para todos:** un repo privado o sin datos reales no la necesita.
  Cada proyecto la suma a `PASOS_OBLIGATORIOS`.
- **Cadenas de pull requests para tareas dependientes:** frágiles ante un rechazo en el medio.

## Actualización 2026-12-21 (0.6.0)

**Topes para armar una noche.** Un tope de pull requests abiertos esperando decisión (lo fija
cada proyecto en su `AGENTS.md`; la plantilla propone 2): con el tope lleno no se empieza otra
tarea. Tres vueltas entre revisor y autor y, si no se cierra, se escala a la persona. Un aviso del
gate, sin rojo, cuando el cambio pasa de 400 líneas: el propio material dice que el tamaño no es
el riesgo.

**El merge automático sigue descartado.** Lo que lo reabriría ahora se mide: tareas aceptadas sin
corrección humana y merges que después necesitaron arreglo (`scripts/gate-medidas`). Si se
reabre, por clase de cambio (documentación primero) y con una lista de lo que nunca se mergea
solo. Motivo: [0011](0011-charlas-ai-engineer.md).

**Cuándo se prueba el merge automático** (decidido por Facundo el 2026-12-21). No ahora: no hay
ni un pull request del piloto. Se prueba cuando se cumplan las tres cosas:

1. Al menos 30 tareas cerradas con el flujo completo (rama, pull request, revisión, merge).
2. De las últimas 20 de riesgo bajo, 18 o más aceptadas sin corrección humana y ninguna con
   arreglo después del merge (`sh scripts/gate-medidas`).
3. `docs/fallos.md` al día: sin eso los dos números de arriba mienten.

Entonces se abre solo para tareas de riesgo `bajo`, empezando por las que tocan solo
documentación, con el gate en verde y la revisión sin hallazgos bloqueantes. Nunca para lo que
toca una zona de lectura completa ni los controles. Se apaga si un merge automático necesita
arreglo.

Los números son un punto de partida, no un dato: ninguna fuente midió un umbral (Friedman
propone 100 pull requests sin comentario humano, como opinión). Activarlo es otra decisión, con
su cambio en la guardia.

**Punto de control** (decidido por Facundo el 2026-12-21). Las tres condiciones no avisan solas:
hay que ir a mirarlas. Cada 10 tareas cerradas:

1. Se corre `sh scripts/gate-medidas` en el proyecto.
2. Se anota una fila en `docs/casos/<proyecto>/medidas.md` de este kit: fecha, tareas cerradas,
   tareas aceptadas sin corrección humana, merges que después necesitaron arreglo, duración
   mediana del gate y si `docs/fallos.md` está al día.
3. Con la fila a la vista se comparan las tres condiciones y se dice en qué etapa de
   `docs/metodo/ruta.md` queda el proyecto.

Lo pide la persona; el agente corre el script y anota. Límites:

- Nada cuenta las tareas ni avisa al llegar a 10. Es una instrucción, la capa más débil: si se
  saltea dos veces, pasa a ser un aviso de `gate-medidas`.
- `gate-medidas` no separa por riesgo ni toma "las últimas 20". La cuenta de la condición 2 se
  hace a mano, con el campo "Riesgo" de cada `tareas.md` y las filas de `docs/fallos.md`.
- El registro del gate es de cada máquina: las tareas corridas en otra no entran en la cuenta.

**El auto-merge de GitHub no es el merge automático** (aclarado el 2026-12-21, con el piloto ya
abriendo pull requests). Son dos cosas distintas:

| | Auto-merge de GitHub | Merge automático (etapa 4 de la ruta) |
|---|---|---|
| Quién decide cada pull request | La persona: lo prende uno por uno | Nadie: entra con el gate en verde |
| Qué ahorra | Esperar a que Actions termine y volver a mergear | La decisión de la persona |
| Estado | Permitido | Descartado hasta cumplir las tres condiciones |

El auto-merge se puede usar desde la etapa 1, con estas condiciones:

1. La protección de la rama exige el check `gate` y que la rama esté al día. Sin un check
   obligatorio, prenderlo mergea al instante. `proteger-rama.json` ya trae las dos cosas.
2. La persona lo prende después de mirar el pull request, nunca antes. Lo de riesgo alto se lee
   entero igual.
3. El agente trae la rama principal y resuelve los conflictos antes de esa lectura. Si aparece un
   conflicto después, avisa qué archivos tocó y la persona mira ese commit de merge.
4. Lo prende la persona. Al agente, la guardia le bloquea `gh pr merge`.

Para qué sirve: con varios pull requests abiertos y la rama obligada a estar al día, cada merge
deja atrás a los demás. Sin auto-merge, la persona tiene que volver por cada uno.

Límite: después de prenderlo, un commit nuevo del agente entra sin lectura si nadie lo mira. La
persona y el agente comparten la cuenta, así que GitHub no lo apaga solo. La condición 3 es una
instrucción, no un control.
