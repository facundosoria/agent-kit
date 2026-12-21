# <Nombre del proyecto>

<Una o dos frases: qué es y para quién.>

Mantené este archivo en una página. Si una regla se puede verificar con código, va al gate
(`scripts/gate.pasos`) y no acá.

## Arquitectura

<Stack, cómo se divide el código (módulos, capas) y cuál es la única forma permitida de que una
parte hable con otra.>

## Comandos

| Para | Comando |
|---|---|
| Verificar un cambio (gate) | `git gate` |
| Levantar la app | `<comando>` |
| Tests de una sola parte | `<comando>` |

## Reglas que no se rompen

Cada regla dice qué la hace cumplir. Una regla que solo vive en este archivo se puede olvidar: si
se rompe dos veces, pasa a ser un control del gate.

| Regla | Qué la hace cumplir | Origen |
|---|---|---|
| <Ej.: un módulo solo entra a otro por su paquete `spi`.> | <Ej.: test de arquitectura, paso "arquitectura" del gate> | <AAAA-MM-DD y fallo, o `kit`> |
| A <rama principal> se llega solo por pull request. | `solo_por_merge` en el gate y la protección de la rama en GitHub | kit |
| El agente no saltea ni fuerza un push, no mergea y no toca los hooks. | La guardia (`.claude/hooks/agent-kit-guardia.sh`) | kit |
| <Regla 2.> | <solo este archivo> | <AAAA-MM-DD y fallo> |

Al cambiar de modelo o de versión del kit, revisá las reglas que solo viven en este archivo: la
que no tuvo ningún fallo desde entonces se borra.

## Zonas de lectura completa

Un cambio que toca una de estas zonas es de riesgo alto: la persona lo lee entero.

- <Ej.: autenticación, permisos, dinero, migraciones de datos.>

## Cómo se trabaja

1. Lo que sale caro si sale mal tiene su carpeta en `docs/specs/<trabajo>/` con `spec.md`,
   `plan.md` y `tareas.md` (plantillas en `docs/specs/_plantilla/`): toca más de una
   funcionalidad, cambia un contrato o datos, o no se deshace con un revert. Lo demás va directo
   a implementar.
2. Cada tarea dice qué puede tocar. No toques nada fuera de eso; si hace falta, avisá.
3. Antes de decir que algo está listo: corré `git gate`, probá el cambio (en la app, o contra el endpoint si no hay pantalla) y
   mostrá la evidencia que pide la tarea, con el estado de cada criterio: `comprobado`,
   `no hecho` o `no pude comprobar`. Para encontrar una funcionalidad, mirá
   `docs/mapa-funcionalidades/`.
4. Si el gate está rojo, se arregla el código. No se debilita el gate ni se usa
   `git push --no-verify`. Si la guardia te bloquea un comando, no busques otra forma: avisá.
5. Si agregás o movés una funcionalidad, actualizá el mapa en el mismo cambio.
6. Si te toca revisar el cambio de otro, seguí `docs/revision.md`.
7. Si una persona o la revisión te corrigen algo, agregá una fila en `docs/fallos.md` en el mismo
   cambio. Si esa clase de fallo ya estaba anotada, avisá: toca convertirla en regla.
8. Al correr el gate para una tarea, indicá quién sos y cuál es:
   `git gate --agente=<nombre> --tarea=<spec>/T<n>`.
9. Cada tarea va en su rama, creada desde <rama principal>. Con el gate en verde: commit, push de
   esa rama y pull request que enlaza la spec y lleva la evidencia de la tarea y el recibo
   (`git gate --recibo`, con todo commiteado). Con el gate en rojo no hay pull request.
10. Nunca pushees a <rama principal> ni fuerces un push. El merge lo hace la persona. Si la rama
    quedó atrás, traé <rama principal> con un merge y volvé a correr el gate.
    <Con dos ramas: las tareas salen de `develop` y vuelven a `develop`. El pull request de
    `develop` a `main` lo pide y lo mergea la persona.>
11. No modifiques ni borres tests que ya existían, ni los criterios de "Listo cuando", para llegar
    al verde. Si están mal, avisá.
12. Tope: <2> pull requests abiertos esperando decisión. Con el tope lleno no empezás otra tarea.
13. Al cerrar una tarea, decí si las tareas que quedan siguen valiendo.
