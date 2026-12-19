# El método

Versión del 2026-12-19. Es la referencia corta. La guía con diagramas está en `guia-metodo.pdf`.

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
  app antes de decir "listo". Para llegar a cada funcionalidad usa el mapa de funcionalidades.
- **Guardrails.** Reglas que no se pueden saltar: el gate y el hook que bloquea el push, el
  control de secretos y de datos reales sobre todo lo que sale, y la guardia, que frena al agente
  antes de que corra un comando que no le toca (saltear o forzar un push, mergear).
- **Evals.** Pruebas para las instrucciones. Comprueban que una skill o una regla escrita mejora
  el resultado. Si no mejora, se borra.

## 5. El flujo, del pedido al merge

| Paso | Quién | Qué sale |
|---|---|---|
| 1. Pedido | Persona | Objetivo, condición de terminado, evidencia que quiere ver, lo que ya sabe y restricciones |
| 2. Spec | Persona y agente | `spec.md`: problema y criterios de aceptación comprobables |
| 3. Dudas | Agente | Un prototipo descartable que responde la duda. No se discute en abstracto |
| 4. Plan | Agente, aprueba la persona | `plan.md`: contratos, qué se toca y cómo se verifica |
| 5. Tareas | Agente | `tareas.md`: qué puede tocar cada una, cuándo está lista y qué evidencia entrega |
| 6. Implementación | Un agente por tarea, cada uno en su copia de trabajo | El cambio |
| 7. Verificación propia | El mismo agente | Gate en verde y la evidencia |
| 8. Push y pull request | El mismo agente | Commit y push de la rama de la tarea; el hook corre el gate y con rojo no sale. El pull request lleva la evidencia |
| 9. Revisión | Otro agente | Corre el cambio. Solo cuenta el hallazgo que se demuestra corriendo algo |
| 10. Control y merge | Persona | Mira la evidencia, revisa por muestreo y acepta o rechaza el pull request |

Un cambio trivial no lleva spec: va directo a los pasos 6, 7, 8 y 10.

El agente nunca pushea a la rama principal: se llega solo por pull request, y el merge es de la
persona. Motivo y condiciones: `docs/decisiones/0009-commit-y-push-automaticos.md`.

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
6. Queda en la tabla "regla → qué la hace cumplir" del `AGENTS.md`.

Un comentario de revisión que se repite es una regla que falta.

## 8. Qué se mide

| Medida | De dónde sale | Estado |
|---|---|---|
| Corridas del gate, cuántas en rojo, qué paso falla y cuánto tarda | Registro del gate | Listo |
| Quién corrió el gate y para qué tarea | Registro del gate (`GATE_AGENTE`, `GATE_TAREA`) | Listo |
| Intervenciones humanas por tarea | `docs/fallos.md` | Listo, sin datos todavía |
| Comentarios de revisión convertidos en regla | `docs/fallos.md` | Listo, sin datos todavía |
| Fallos que se repiten | `docs/fallos.md` | Listo, sin datos todavía |

`docs/fallos.md` se llena a mano: si no se anota, la medida miente. Ver
`docs/decisiones/0004-registro-de-fallos.md`.

Cómo llega una mejora del kit a un proyecto ya instalado: `docs/decisiones/0006-gate-en-dos-archivos-y-version.md`.

Quién hace cada paso, con qué gestor y con qué modelo: `docs/decisiones/0005-roles-gestor-y-modelos.md`.

## 9. Preguntas abiertas

1. ¿Spec, plan y tareas antes del código, o prototipos primero y plan al final?
2. ¿Cuánto aporta la revisión por otro agente cuando es del mismo proveedor de modelos?
3. ¿Cuánto cuesta armar el arnés frente a lo que ahorra después?

## 10. Fuentes

- Entrevista a Lauren Tan: `docs/fuentes/entrevista-lauren-tan-transcripcion.txt`.
- pstack, su plugin: `docs/decisiones/0003-pstack.md`.
- Documentación de Claude Code y artículos de ingeniería de Anthropic. Comparación con el kit:
  `docs/decisiones/0010-guardia-y-permisos-sin-supervision.md`.
- Martin Fowler y Thoughtworks: "harness engineering", guías y sensores.
- Herramientas y costos: `docs/metodo/herramientas.md`.
