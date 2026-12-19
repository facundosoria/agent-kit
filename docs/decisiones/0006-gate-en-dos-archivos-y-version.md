# 0006 — Versión 0.2: gate en dos archivos, hook compartido y actualización

Fecha: 2026-12-19. Estado: adoptado y probado en repos descartables. Es el primer cambio al kit
que nace de un uso real: lo encontró el agente de AulaQuest al leer el kit e intentar instalarlo.

## Los fallos observados

| # | Fallo | Qué se hizo |
|---|---|---|
| 1 | El hook tiraba la lista de lo que se sube: el gate miraba la carpeta de trabajo y no los commits que salían. En un repo público, secretos y anonimización tienen que mirar lo que sale. | El hook arma el rango de commits que salen y lo pasa en `GATE_RANGO`. A mano, el rango son los commits locales que no están en ningún remoto. |
| 2 | Con cambios sin commitear, un gate verde no prueba el commit que sale. | En un push, si hay cambios sin commitear en archivos versionados, el gate queda rojo. |
| 3 | El control de anonimización necesita una lista de datos reales que no puede estar en un repo público, y los worktrees no la ven. | Carpeta de datos privados dentro de `.git` (`$PRIVADO`), compartida entre worktrees. `requiere_privado` deja el gate rojo si falta el dato. |
| 4 | `sh scripts/gate` no corre desde PowerShell: `sh` no está en el PATH. Reproducido. | Alias `git gate`, que usa el `sh` que trae git. Quién y para qué tarea se pasan con `--agente=` y `--tarea=`. |
| 5 | La plantilla del mapa hablaba solo de pantallas, y hay etapas que son solo backend. | La plantilla admite pantalla, endpoint o comando. |
| 6 | Un push desde una rama o worktree sin `.githooks/` salía sin gate, porque el hook viajaba con la rama. | El hook pasa a `.git/hooks`, que comparten todas las ramas y worktrees. Si la rama no tiene `scripts/gate`, el push queda bloqueado. |
| 7 | Un verde sin tests se veía igual que un verde con tests. | `saltear "<paso>" "<motivo>"` deja el salto anotado en pantalla y en el registro. Un gate donde todo se salteó cuenta como sin configurar. |
| 8 | Las mejoras del kit no llegaban a un proyecto ya instalado: el instalador no pisa nada y el gate mezclaba lógica del kit con pasos del proyecto. | Ver abajo. |

## Gate en dos archivos

- `scripts/gate`: el motor. Es del kit, no se edita y se reemplaza al actualizar.
- `scripts/gate.pasos`: los pasos, el límite de tiempo y las condiciones. Es del proyecto y el
  kit nunca lo toca.

El motor le ofrece a los pasos: `paso`, `saltear`, `requiere_privado`, `$PRIVADO`, `$GATE_RANGO`,
`archivos_que_salen` y `archivos_en_trabajo`. Las dos listas existen porque un archivo nuevo sin
seguimiento no sale en un push, pero sí importa para decidir qué probar.

## Actualización

- El kit tiene un archivo `VERSION`. Cada proyecto guarda la suya en `.agent-kit-version`.
- `sh install.sh --actualizar <repo>` reemplaza solo los archivos del kit (motor y hook).
- Sin `--actualizar`, el instalador avisa que hay versión nueva y no cambia nada.
- Si el archivo que hay no tiene la marca del kit (lo editaron, o es de la 0.1 con los pasos
  adentro), no se pisa y se avisa.

## Qué se descartó

- **Mantener el hook versionado en `.githooks/`:** es lo que dejaba el agujero del fallo 6.
- **Bloquear el push también por archivos sin seguimiento:** en un repo con archivos restaurados
  que nunca se van a commitear, el gate quedaría rojo para siempre.
- **Un límite de tiempo por alcance dentro del motor:** `gate.pasos` es un script; el proyecto
  cambia `LIMITE_S` con un `if` según lo que se tocó.
- **Que el instalador revise los finales de línea de todos los scripts del proyecto:** es propio
  de cada repo. Se resuelve en su `.gitattributes`.

## Límites conocidos

- El hook y el alias `git gate` son de cada clon: en un clon nuevo hay que correr el instalador.
  Lo mismo pasaba antes con `core.hooksPath`.
- Si el repo ya usa `core.hooksPath` u otro `pre-push`, el instalador avisa y no instala el hook.
- Un archivo nuevo sin seguimiento puede hacer pasar los tests sin estar en el commit que sale.
- `git push --no-verify` sigue saltando el hook. Es una decisión de la persona, no del agente.
- El instalador sigue necesitando Git Bash; solo el gate corre desde PowerShell.
