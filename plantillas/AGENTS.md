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

| Regla | Qué la hace cumplir |
|---|---|
| <Ej.: un módulo solo entra a otro por su paquete `spi`.> | <Ej.: test de arquitectura, paso "arquitectura" del gate> |
| A <rama principal> se llega solo por pull request. | `solo_por_merge` en el gate y la protección de la rama en GitHub |
| El agente no saltea ni fuerza un push, no mergea y no toca los hooks. | La guardia (`.claude/hooks/agent-kit-guardia.sh`) |
| <Regla 2.> | <solo este archivo> |

## Cómo se trabaja

1. Todo trabajo que no sea trivial tiene su carpeta en `docs/specs/<trabajo>/` con `spec.md`,
   `plan.md` y `tareas.md` (plantillas en `docs/specs/_plantilla/`).
2. Cada tarea dice qué puede tocar. No toques nada fuera de eso; si hace falta, avisá.
3. Antes de decir que algo está listo: corré `git gate`, probá el cambio (en la app, o contra el endpoint si no hay pantalla) y
   mostrá la evidencia que pide la tarea. Para encontrar una funcionalidad, mirá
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
   esa rama y pull request con la evidencia de la tarea. Con el gate en rojo no hay pull request.
10. Nunca pushees a <rama principal> ni fuerces un push. El merge lo hace la persona. Si la rama
    quedó atrás, traé <rama principal> con un merge y volvé a correr el gate.
