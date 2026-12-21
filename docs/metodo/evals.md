# Evals: protocolo del primer eval

Esto es el protocolo. **Todavía no se corrió ningún eval.** Sale del análisis de las charlas
(`docs/decisiones/0011-charlas-ai-engineer.md`); las cifras y los diseños son de sus oradores y no
se comprobaron.

## Qué se mide

Las piezas del kit son de proceso, no de conocimiento. No sirve medir qué parte de una instrucción
ya sabe el modelo. Se mide el resultado de la tarea **con y sin** la instrucción.

## Receta mínima

Tomada de Schmid (DeepMind):

1. **10 a 20 casos por instrucción.** Mitad donde la instrucción debería hacer una diferencia y
   mitad donde no.
2. **Cada caso, con y sin la instrucción.**
3. **De 3 a 6 intentos por caso.** Un modelo no da el mismo resultado dos veces.
4. **Comprobación por script.** Un test o un comando que dice pasa o falla. Un modelo que juzga
   solo entra donde ningún script alcanza, y se mide antes de confiar en él.
5. **Corridas aisladas.** Cada intento en una copia de trabajo limpia, sin memoria de los otros.
6. **Se guarda costo y tiempo, además de acierto.** Dos costos declarados: 29 dólares (Voss) y 14
   dólares por 29 skills (Petrov).

El cambio a una instrucción no entra si no mejora los casos.

## Cuatro brazos: regla contra instrucción

El principio del kit es "una regla va en la capa más alta posible". Poehnelt muestra que regla e
instrucción juntas rinden más que cualquiera sola. Es un benchmark chico, propio y juzgado por un
modelo; él mismo lo advierte. Se prueba así, sobre un fallo conocido:

| Brazo | Qué lleva |
|---|---|
| 1 | Nada |
| 2 | Solo la instrucción |
| 3 | Solo la regla (el paso del gate) |
| 4 | Las dos |

Si el brazo 3 rinde igual que el 4, la instrucción sobra. Si el 4 rinde más, la capa 3 aporta algo
a la capa 2 y el kit acierta al pedir `como_arreglar`.

## La prueba de borrado

Es el eval más barato y coincide con "podar instrucciones" (decisión 0003). Se borra una frase o
un párrafo y se corren los casos. Si ninguno cambia, la frase no hacía nada. Buykin lo hace con
sus tests; la charla "Building Great Agent Skills" lo pregunta así: "What would happen if you just
deleted that paragraph?".

## Primeros candidatos

1. `docs/revision.md`, con casos de fallos ya anotados en `docs/fallos.md`: cuántos habría
   encontrado el revisor.
2. Las plantillas de specs (`spec.md`, `plan.md`, `tareas.md`).
3. Los cambios 8 y 9 de la 0.6.0 (corte vertical y criterio de spec): solo tienen opinión detrás.

## Los casos se guardan

Los casos se guardan aunque se borre la instrucción. Si el fallo vuelve, se ve.

## Lo que falta

- Dónde viven los casos y quién corre las corridas.
- Nadie probó este protocolo. Cefalu, Horthy y Ndukwe, preguntados en público cómo evalúan un
  cambio a una skill, dijeron que no tienen método: el hueco es de toda la industria.
