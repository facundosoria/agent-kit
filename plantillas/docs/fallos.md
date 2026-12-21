# Fallos observados

Acá se anota cada vez que una persona o la revisión tienen que corregir a un agente. Sirve para
dos cosas: saber cuándo un fallo se repite (y toca convertirlo en regla) y medir cuánta ayuda
humana necesita cada tarea. Sirve también para medir a la revisión (cuántos de sus hallazgos se
aceptan) y los merges que después necesitaron arreglo.

Lo que frena el gate no se anota acá: el gate ya lleva su propio registro.

## Cómo se anota

1. Buscá en la tabla si la clase de fallo ya existe. Si existe, usá el mismo nombre.
2. Agregá una fila al final. Una fila por corrección, no por tarea. Todo hallazgo de la revisión
   se anota, aceptado o no.
3. Si la clase ya aparecía una vez, esta es la segunda: se convierte en regla, en la capa más alta
   que se pueda (arquitectura, después gate, después `AGENTS.md`), y se anota dónde quedó.

| Columna | Qué va |
|---|---|
| Fecha | `AAAA-MM-DD` |
| Tarea | `<carpeta de la spec>/T<n>`, o `-` si fue un cambio sin spec |
| Clase | Nombre corto y repetible del tipo de fallo. Ej.: `dijo-listo-sin-probar` |
| Qué pasó | Una frase |
| Quién lo vio | `persona`, `revision` o `despues-del-merge` (el fallo apareció con el cambio ya mergeado) |
| Qué se hizo | `corregido`, `regla: <dónde quedó>` o `descartado: <motivo>` (hallazgo de la revisión que no se aceptó) |

## Registro

| Fecha | Tarea | Clase | Qué pasó | Quién lo vio | Qué se hizo |
|---|---|---|---|---|---|
