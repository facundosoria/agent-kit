# 0007 — GitHub Actions como segunda corrida, y solo Claude como agente

Fecha: 2026-12-19. Decidido por Facundo. La parte de Actions está armada y probada en GitHub, en
un repo privado descartable que ya se borró. Todavía no se usó en un proyecto real.

## GitHub Actions: sí, como segunda corrida del mismo gate

**Qué cambia.** La regla era "nada depende de CI en la nube". Pasa a ser: el gate local sigue
siendo el control principal y tiene que alcanzar solo; Actions corre **el mismo** `scripts/gate`
otra vez, del lado de GitHub.

**Para qué.** El hook se puede saltar con `git push --no-verify`, y no existe en un clon donde no
se corrió el instalador. Actions es la red para esos dos casos.

**Por qué ahora.** Hay cupo gratis: en repos públicos las máquinas estándar son gratis, y el plan
de estudiante (GitHub Pro) incluye 18 USD de uso por mes en repos privados, unos 3.000 minutos de
Linux. Leído el 2026-12-19 en la documentación de facturación de Actions y en la página de GitHub
Education. No se comprobó que la cuenta tenga el beneficio activo.

**Reglas para armarlo:**

- No se escriben validaciones distintas en el flujo de Actions. Una sola lista de pasos:
  `scripts/gate.pasos`.
- Si Actions no está disponible, se sigue trabajando: nada espera a que termine.
- En Actions, `GATE_RANGO` no puede ser el valor por defecto (ahí todo ya está en el remoto y el
  rango quedaría vacío). El flujo tiene que pasarle los commits del push o del pull request.
- Los datos privados del gate no están en el repo. En Actions van como secreto de GitHub; si
  faltan, el control queda rojo, igual que en la máquina.
- Repo personal, no organización: el uso se le cobra al dueño del repo, y una organización
  gratuita tiene menos cupo que la cuenta de estudiante.

**Cómo quedó.** `sh install.sh --con-actions <repo>` instala dos archivos:

- `.github/workflows/gate.yml`: el flujo. Es del proyecto; se le completa la preparación (Java,
  datos privados).
- `scripts/gate-ci`: del kit. Calcula qué commits revisar según el caso (pull request, push a una
  rama que ya existía, rama nueva o push forzado, primer push) y llama al mismo gate.

Probado en un clon limpio, sin hook ni alias, con los cinco casos y con el dato privado ausente.

**Prueba en GitHub (2026-12-19).** Cuatro corridas reales:

| Caso | Commits que revisó | Resultado |
|---|---|---|
| Primer push de la rama principal | Todos | Verde |
| Push a una rama que ya existía | Solo los nuevos | Verde |
| Rama nueva, subida con `--no-verify`, con un dato sin anonimizar | Los de la rama contra la principal | Rojo, como debía |
| Pull request de esa rama | Los que agrega sobre su base | Rojo, como debía |

El dato privado llegó como secreto del repo. Cada corrida tardó unos 12 segundos con pasos
triviales; con Java y tests va a tardar más y hay que medirlo en cada proyecto.

**Lo que la prueba encontró.** La plantilla usaba `actions/checkout@v4`, que GitHub ya marca como
obsoleta. Se corrigió a `v7`. Las versiones de las acciones hay que revisarlas cada tanto.

**Cuidado al escribir los pasos.** Cuando un control falla, su salida queda en el registro de la
corrida, y en un repo público ese registro lo ve cualquiera. Un control de anonimización no debe
imprimir el dato que encontró: solo el archivo y la línea.

**Límite.** El registro de corridas de Actions se pierde al terminar cada corrida: las medidas
salen del registro local.

**Qué se descartó.**

- Actions como único control: obliga a subir para enterarse de un error, y el agente necesita
  verificar antes de decir "listo".
- Runners propios: son gratis, pero suman una máquina que mantener. Se revisa si el cupo no alcanza.

## Agentes: solo Claude

No se usa Copilot, ni como segundo agente ni como revisor.

**Consecuencia.** El revisor es otro modelo de Claude, de la misma familia que el que escribe. La
fuente (pstack) pone al revisor en otra familia de modelos para que no comparta los mismos puntos
ciegos. Eso acá no se cumple y queda como límite conocido y como pregunta abierta: cuánto aporta
la revisión cuando los dos agentes son del mismo proveedor. `docs/fallos.md` permite verlo: qué
encontró la revisión y qué se le escapó.

## Actualización 2026-12-21: validadores de otro proyecto y una excepción

Se miraron los flujos de Actions de Akine, un proyecto con front y back en repos separados que
valida todo en GitHub: build y tests, contrato OpenAPI, cobertura, imagen Docker, vulnerabilidades,
CodeQL, ZAP, pruebas de punta a punta y contraste de color.

**Qué se decidió** (Facundo, 2026-12-21):

- **La regla no cambia.** Un validador que se quiera tomar entra como paso de `scripts/gate.pasos`
  del proyecto, no como job de Actions. El agente tiene que poder correrlo antes de abrir el pull
  request.
- **Al kit no entra ningún validador.** Son del proyecto y dependen de su stack.
- **Lo lento va solo camino a la rama que se publica.** Sigue en `gate.pasos`, condicionado al
  destino. Todavía no está armado: `docs/metodo/ruta.md`.
- **Una excepción: los avisos que no dependen de un cambio.** Dependabot y un escaneo periódico de
  vulnerabilidades pueden vivir solo en GitHub. No controlan un cambio: avisan de algo que aparece
  sin que nadie toque el código, y dependen de la red. No son un requisito para mergear y nada
  espera a que terminen.

**Qué se descartó.**

- Pisos de cobertura como control: cada proyecto decide; el del piloto ya decidió que no.
- SonarQube: en el proyecto de origen está armado y apagado.
- Copiar los jobs tal cual: dejaría dos listas de validaciones, una en la máquina y otra en GitHub.

Sin fallo observado: es una comparación con otro proyecto, no un dato del piloto.
