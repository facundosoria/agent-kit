# Revisión de lo que AulaQuest ya tenía antes del kit

Fecha: 2026-12-19. La hizo la sesión de agent-kit, solo leyendo. Las pruebas se corrieron sobre una
copia del commit `4d278ef4` en una carpeta temporal: en el repo de AulaQuest no se tocó nada.

Pregunta: lo que se armó en las etapas 0 y 1, antes de que existiera el kit, ¿sigue sirviendo, hay
que rehacerlo o hay que reestructurarlo?

## Resultado

**Nada hay que rehacer.** La etapa 1 es chica (1.444 líneas entre código, tests y configuración) y
ya seguía el principio central del método: las reglas son tests que rompen el build. Lo que hay
son agregados, y una decisión pendiente que puede obligar a tocar la seguridad.

## Prueba: ¿las reglas de arquitectura frenan de verdad?

Se rompió cada regla a propósito, una por vez, y se corrió la suite de arquitectura.

| Regla | ¿Falló al romperla? |
|---|---|
| `sin_ciclos_entre_modulos` | Sí |
| `un_modulo_solo_alcanza_a_otro_por_su_spi` | Sí |
| `platform_no_depende_de_ningun_modulo` | Sí |
| `las_capas_respetan_su_direccion` | Sí |
| `application_y_domain_no_conocen_http` | Sí |
| `controllers_solo_en_api` | Sí |
| `entities_solo_en_domain` | Sí |
| `repositorios_solo_en_infrastructure` | Sí |
| `servicios_solo_en_application` | Sí |
| `configuracion_solo_en_infrastructure` | Sí |
| `las_entities_no_salen_del_modulo` | Sí |
| `sin_inyeccion_por_campo` | Sí |
| `un_solo_manejador_de_errores` | Sí |
| `las_excepciones_se_traducen_en_un_solo_lugar` | Sí |
| `nadie_mas_arma_respuestas_de_error` | Sí |
| `los_modulos_son_los_del_plan` | Sí |
| `cada_modulo_tiene_exactamente_sus_cinco_paquetes` | Sí |
| `ningun_codigo_vive_fuera_de_una_capa` | Sí |
| `cada_migracion_esta_en_la_carpeta_de_su_modulo` | Sí |

19 de 19. La suite de arquitectura sola tarda unos 9,5 segundos. Sin ninguna rotura, pasa.

No se probó así `SpringContextBudgetTest` ni las reglas de Maven Enforcer.

## Pieza por pieza

| Qué había | Veredicto | Qué hacer |
|---|---|---|
| Arquitectura: 16 módulos, cinco paquetes | Sirve | Nada |
| 15 reglas de ArchUnit y 4 de estructura | Sirven, comprobado | Sumar las que faltan (ver abajo) |
| Manejo único de errores (`ProblemType`, `GlobalExceptionHandler`) | Sirve | Nada |
| Infraestructura de tests y los tres comandos (`-Drapido`, `-Dmodulo`, completo) | Sirve | El gate envuelve el del medio |
| `SpringContextBudgetTest` | Sirve | Nada |
| Maven Enforcer | Sirve | Nada |
| Migraciones por módulo con fecha como versión | Sirve | Nada |
| `platform` | Sirve, incompleto | Agregar lo que `identity` necesita: usuario autenticado, rutas públicas, permisos y envío de correo |
| `SecurityConfig` | Depende de una decisión | Ver "La decisión que puede obligar a rehacer" |
| `PLAN.md` | Sirve | Sumar la etapa del arnés y achicar el piloto (lo está haciendo el agente de AulaQuest) |
| `backend/README.md` | Sirve | El `AGENTS.md` nuevo tiene que apuntar a él, no repetirlo |
| Bóveda de notas (`notas/`) | Sirve | Separar de `docs/fallos.md`: la fila corta va en `fallos.md`, la explicación larga en la bóveda |
| Referencia de Akine | Sirve | Nada |
| Código viejo (`services/`, `libs/`) | Sirve como referencia | Un paso del gate que impida modificarlo |
| Hook de pre-push | No existía | Lo trae el kit |

## Lo que el plan dice y ninguna máquina comprueba todavía

| Regla del plan | Estado |
|---|---|
| Cada tabla tiene un módulo dueño | A medias: se comprueba la carpeta de la migración, no que la tabla de una entity sea de su módulo |
| Todo endpoint declara un permiso o se marca público | No hay regla. La propuso el agente de AulaQuest |
| Aislamiento entre organizaciones | No hay regla ni test. Hoy dependería de que cada consulta filtre bien |
| No tocar el código viejo | No hay control |
| Sin claves ni datos reales en lo que se sube | No hay control; es lo que agrega el gate |
| Política de tests (sin mocks que repiten la implementación, sin tests de DTO) | Solo texto. Difícil de comprobar con una máquina |
| Fronteras del front | No existe nada todavía: es de la etapa 6 |

Las tres primeras conviene tenerlas antes de migrar el segundo módulo: después hay que
corregirlas en cada módulo ya migrado.

## La decisión que puede obligar a rehacer

`SecurityConfig` hoy es una API sin estado: desactiva la protección CSRF y no usa cookies de
sesión. Su propio comentario lo justifica así: "no hay nada que un sitio ajeno pueda reusar".

Una de las decisiones pendientes del piloto es pasar a una sesión guardada en la base y enviada
por cookie. Si se elige eso, esa justificación deja de valer: con cookies hay que volver a pensar
la protección CSRF y rehacer esa parte de `SecurityConfig`. No es mucho código, pero es de
seguridad y hay que decidirlo sabiéndolo.
