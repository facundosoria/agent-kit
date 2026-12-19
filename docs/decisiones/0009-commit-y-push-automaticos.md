# 0009 — Commit y push automáticos, merge manual

Fecha: 2026-12-19. Decidido por Facundo. Estado: adoptada en cuatro pasos. El paso 1 está hecho y
probado en repos descartables. Los pasos 2 a 4 están pendientes: hasta entonces sigue valiendo que
commit y push los decide la persona ([0003](0003-pstack.md), [0005](0005-roles-gestor-y-modelos.md)).

## Qué cambia

Hoy la persona decide commit, push y merge. Pasa a decidir solo el merge:

| Acción | Antes | Después |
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
nunca se mergee. Por eso el paso 1 va antes que todo lo demás.

## Los cuatro pasos, en orden

| # | Paso | Estado |
|---|---|---|
| 1 | Control de secretos y de datos sin anonimizar en el gate | Hecho en el kit (0.3.0) |
| 2 | Rama principal protegida en GitHub: sin push directo y con el gate de Actions obligatorio para mergear | Pendiente, por proyecto |
| 3 | Cambiar la regla en `plantillas/AGENTS.md`, en `docs/metodo/metodo.md` y en la tabla de roles de la 0005 | Pendiente |
| 4 | Probar una noche con 2 o 3 tareas independientes antes de subir el número | Pendiente |

Reglas que van a quedar escritas en el paso 3:

- El agente nunca pushea a la rama principal, nunca usa `git push --no-verify` y nunca fuerza un
  push. Lo primero lo hace cumplir GitHub (paso 2); lo demás es instrucción.
- Con el gate en rojo no hay pull request: la tarea queda sin subir y anotada.
- Cada pull request trae la evidencia que pide la tarea. Si la persona tiene que leer cada diff,
  el método no ahorró nada.

## Cómo se arma una noche

- **Tareas independientes:** una rama por tarea, todas desde la rama principal. Se mergean en
  cualquier orden. Después de cada merge, las que quedan traen la rama principal con un merge
  (no con rebase, que obligaría a forzar el push) y el gate corre de nuevo.
- **Tareas que dependen entre sí:** van juntas en un solo pull request con un commit por tarea.
  Una cadena de pull requests se rompe si se rechaza uno del medio.

La plantilla de tareas ya pide que dos tareas sin dependencia no toquen los mismos archivos.

## Paso 1: qué se hizo

Los dos controles eran ejemplos comentados en `gate.pasos`: nada obligaba a tenerlos. Ahora son
funciones del motor (`scripts/gate`), y llegan a cada proyecto con `--actualizar`.

- **`secretos`**: corre gitleaks sobre los commits que salen, incluidos los merges, y sobre los
  cambios sin commitear. Si gitleaks no está instalado, falla.
- **`sin_terminos <lista>`**: falla si lo que sale contiene un término de una lista privada
  (nombres, documentos, correos). Mira las líneas agregadas, los nombres de archivo y los mensajes
  de commit. Un dato agregado en un commit y borrado en el siguiente también cuenta: sigue en la
  historia.
- **`PASOS_OBLIGATORIOS`**: lista de pasos sin los que el gate no puede quedar verde. Por defecto,
  `secretos`. Saltear un paso obligatorio no cuenta. El proyecto la cambia en `gate.pasos`, donde
  el cambio se ve en el diff.

Ninguno de los dos controles muestra lo que encontró, solo dónde está: la salida de un control
rojo termina en el registro de Actions, que en un repo público lee cualquiera
([0007](0007-github-actions-y-solo-claude.md)).

## Lo que las pruebas encontraron

| Fallo | Qué se hizo |
|---|---|
| En un push, el ejemplo de gitleaks de la 0.2 revisaba cero commits y el gate quedaba verde con un secreto adentro. El hook armaba `GATE_RANGO` con un espacio adelante y gitleaks recibía un argumento vacío. A mano funcionaba; en el push, no. | El hook ya no pone el espacio y el motor limpia `GATE_RANGO` antes de usarlo. Probado también con el hook viejo. |
| Un secreto agregado al resolver un merge no se veía: gitleaks no mira los merges si no se le pide. | `secretos` y `sin_terminos` miran cada merge contra su primer padre. |

Probado: commit limpio, secreto en un commit, en un merge y sin commitear; término en una línea,
en un mensaje, en un nombre de archivo, borrado en un commit posterior y sin commitear; lista
ausente y lista vacía; gitleaks ausente; paso obligatorio salteado; push bloqueado por el hook;
merge de la rama principal en la rama y push; actualización de un proyecto en 0.2.1.

## Límites conocidos

- **`sin_terminos` vale lo que vale la lista.** Un dato real que no está en la lista pasa.
- **No ve dentro de binarios:** una planilla, un PDF o una captura con datos reales pasan.
- **Mayúsculas con acento:** en Linux puede no igualar `PÉREZ` con `Pérez`. Conviene cargar las
  dos formas en la lista si hace falta.
- **gitleaks usa sus reglas por defecto.** Una clave con un formato que no conoce puede pasar.
- **No se probó en GitHub Actions.** La plantilla trae el paso para instalar gitleaks ahí, sin
  correr todavía.
- **Rompe al actualizar:** un proyecto en 0.2 queda con el gate rojo hasta sumar el paso
  `secretos`. Es a propósito.
- Quien acepta varios pull requests seguidos tiene que actualizar los que quedan. No es automático.

## Qué se descartó

- **Push automático sin pull request, directo a la rama principal:** deja a la persona sin ningún
  punto de decisión.
- **Merge automático con gate verde:** es lo que hace la fuente, pero con un arnés ya probado.
  Acá el gate todavía no ve todo, la pregunta de cuánto aporta la revisión sigue abierta, y el
  merge es hoy el único lugar donde se mira por muestreo. Se revisa cuando el piloto muestre
  cuántos pull requests se aceptan sin cambios.
- **Activar la regla antes de tener el control de publicación:** un secreto en una rama pública no
  se arregla rechazando el pull request.
- **Un script aparte para la anonimización:** sería otro archivo del kit para instalar y
  actualizar. Como función del motor llega con lo que ya se actualiza.
- **`anonimizacion` obligatoria para todos:** un repo privado o sin datos reales no la necesita.
  Cada proyecto la suma a `PASOS_OBLIGATORIOS`.
- **Cadenas de pull requests para tareas dependientes:** frágiles ante un rechazo en el medio.
