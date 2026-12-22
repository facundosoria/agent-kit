# 0013 — Contra qué se mide el tamaño del cambio

Fecha: 2026-12-22. Decidido por Facundo. Estado: adoptada en el kit (0.6.1). Probada en repos
descartables; sin correr todavía en el piloto.

## Qué problema resuelve

Desde la 0.6.0 el gate anota cuántas líneas tiene el cambio y si toca los controles
([0011](0011-charlas-ai-engineer.md)). Para eso busca la rama base (`BASE`, o la primera de
`solo_por_merge`). La buscaba en `origin/<base>` y, si no estaba, en la rama local. Dos fallos:

1. **Base que no existe: silencio.** Con la base mal escrita, o en un clon sin esa rama, el gate
   quedaba verde, las columnas `lineas` y `controles` quedaban en `-` y no avisaba nada. Se
   apagaba también el aviso de "toca los controles". Visto al probar un pendiente del traspaso
   del piloto (`docs/casos/aulaquest/traspaso-2026-12-21.md`).
2. **Base atrasada: números inflados.** Observado en el piloto el 2026-12-22. El remoto no se
   llama `origin`, así que el gate usaba la rama local, que estaba 22 commits atrás del remoto.
   Todo lo que otros habían mergeado en ese tramo se contaba como parte de cada tarea: una tarea
   de 73 líneas quedó anotada con 12.406. El aviso de 400 líneas saltaba en todas las corridas y
   la mediana de `gate-medidas` no medía nada.

## Qué se decidió

| Qué | Cómo |
|---|---|
| Dónde se busca la base | En la rama local y en la de todos los remotos, se llamen como se llamen |
| Cuál vale si hay varias copias | Ninguna en particular: se mide desde el punto más cercano al cambio entre todas (`git merge-base HEAD <copias>`) |
| Base configurada que no se encuentra | Aviso visible al final del gate, sin rojo. Las columnas siguen en `-` |
| Sin base configurada, o repo sin commits | Como antes: `-`, sin aviso |
| `gate-medidas` | Dice cuántas tareas quedaron sin tamaño medido |

## Por qué así

- Una copia atrasada solo puede inflar el número. Tomar el punto más cercano entre todas las
  copias nunca cuenta como propio algo que ya está en alguna copia de la base.
- Aviso y no rojo: es una medida, no un control ([0009](0009-commit-y-push-automaticos.md), "el
  tamaño no es el riesgo"). Un rojo rompería el primer push de un repo nuevo y los clones de un
  solo commit.
- No agrega configuración: no hay que decirle al gate cómo se llama el remoto.

## Límites conocidos

- El gate no hace `fetch`. Si la copia del remoto también está atrasada y la tarea no trajo la
  base nueva, mide de más. Traer la base antes de abrir el pull request lo corrige.
- Si otro remoto tiene una rama con el mismo nombre y más adelantada (un fork que ya mergeó el
  cambio), mide de menos. No se vio.
- Las filas ya anotadas con la base atrasada quedan infladas en el registro. No se corrigen
  solas: para usarlas hay que recalcularlas o descartarlas.
- En un clon de un solo commit no hay con qué medir: queda el aviso. La plantilla de Actions usa
  la historia completa.

## Qué se descartó

- **Rojo si no se encuentra la base:** frena por una medida, no por un fallo del cambio.
- **Que el gate haga `fetch` de la base:** el gate no toca la red; tiene que alcanzar solo y ser
  rápido.
- **Usar el remoto que sigue la rama actual:** una rama de tarea sin subir no sigue a ninguno.
- **Una variable para el nombre del remoto:** otra línea que cada proyecto puede olvidar, que es
  justo el fallo 1.
- **Preferir siempre el remoto sobre la local:** falla al revés cuando la local tiene commits sin
  subir.
