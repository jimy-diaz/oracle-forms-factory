# Propuesta: paquete delgado `PKG_RGSTRO_SNSTROS_API` y colección de Postman (2026-12-02)

> **Estado (2026-12-02, tarde):** la persona compiló el paquete delgado en dev (especificación `VALID` a las 10:53:09 y cuerpo `VALID` a las 10:53:38, sin errores). Se comprobó contra la base que el código del cuerpo es el del borrador y que todas las firmas usan solo `NUMBER` y `VARCHAR2`. Con `tools/probar_api_delgada.py` se corrieron por la API los 49 casos de las pruebas por regla más 6 casos propios de la capa (entradas mal formadas): **55 de 55 OK**, con las comprobaciones de campos y listas y la vigilancia de escritura en 0. **Falta el `GRANT EXECUTE` al adapter** (la consulta de `ALL_TAB_PRIVS` no muestra ningún permiso sobre el paquete; `PKG_NVDDES_SLCTDES` sí tiene `C_COMUNES`) y ejecutar la colección contra DEV. La compilación no pasó por la fase `compilar`, así que el paquete no figura en `objetos_creados_bd.json` y la fábrica no lo recompilaría por sí sola.

Qué hay listo, qué falta y qué necesita la persona. Nada de esto modifica `PKG_RGSTRO_SNSTROS`.

## Entregables

| Archivo | Estado |
|---|---|
| `BORRADOR_PKG_RGSTRO_SNSTROS_API.pks` y `.pkb` | Escritos, **sin compilar**. La especificación y el cuerpo tienen las mismas firmas (se comparó con un script) |
| `postman/PKG_RGSTRO_SNSTROS_API.postman_collection.json` | Generada con `tools/generar_postman_api.py`: 49 casos y 3 plantillas. Validada con newman contra el simulador local: 53 requests y 224 aserciones, 0 fallos |
| `postman/PKG_RGSTRO_SNSTROS_API.DEV.postman_environment.json` y `.STAGE....json` | Generados. STAGE omite los casos (sus datos son de DEV) |
| `postman/run-dev-newman.ps1` | Ejecuta la colección contra DEV con newman. Pide el secreto por pantalla |

Los nombres y el orden de los parámetros de cada request coinciden con los parámetros `IN` de la especificación.

**Qué valida el simulador y qué no.** Prueba los scripts de la colección (fechas relativas, lectura de listas, códigos y advertencias) con respuestas armadas desde `pruebas_ejecutadas.json`. No prueba el paquete delgado ni el adapter: eso solo se sabe ejecutando la colección contra DEV.

## Lo que falta, en orden

1. **(Hecho por la persona; queda opcional registrarlo.)** Para que la fábrica pueda recompilar el paquete delgado sin intervención, la corrida `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_API/` necesita `output/PKG_RGSTRO_SNSTROS_API.pks` y `.pkb` y un `objetos_creados_bd.json` con las fechas DDL actuales. Hoy no los tiene. Motivo de la restricción: la fase `compilar` solo maneja el paquete de su propia corrida y el hook `proteger-codigo-ajeno` no deja escribir en `output/` de una corrida cuyo paquete no figura en `objetos_creados_bd.json`. La corrida nueva sería `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_API/` (ya creada, vacía). Hace falta que **la persona agregue estas dos líneas a `.kiro/hooks/excepciones.txt`** (el agente no puede editarlo):

   ```
   C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_API\output\PKG_RGSTRO_SNSTROS_API.pks
   C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_API\output\PKG_RGSTRO_SNSTROS_API.pkb
   ```

   Con eso, el agente copia los borradores a `output/`, ejecuta `--fase compilar` (verifica) y, con confirmación del host `10.1.2.76`, `--fase compilar --confirmar-compilar 10.1.2.76`. Es un objeto nuevo, así que la regla `compilacion-solo-objetos-nuevos` lo permite. Después se borran las dos líneas.

2. **Permiso `EXECUTE` para el adapter (DBA).** `GRANT EXECUTE ON ADMSISA.PKG_RGSTRO_SNSTROS_API TO C_COMUNES;` Sin él, v3 responde `ADAP0001`. Con v2 no hace falta. La fábrica no puede ejecutar un `GRANT`.

3. **Verificar en dev que el adapter acepta el paquete.** El comentario que justifica los parámetros escalares habla del ejecutor v2. Hay que comprobar con la prueba de humo en v3, y revisar dos cosas que no se pueden saber sin ejecutar:
   - que una salida `VARCHAR2` de hasta 4.000 caracteres (las listas) no desborde el búfer del ejecutor;
   - que `NUMBER` sin decimales (códigos y solicitudes) vuelva como número y no como texto.

4. **Ejecutar la colección contra DEV** con `postman/run-dev-newman.ps1` (o desde Postman) y comparar con los 49 casos. Un caso que falle en el adapter y pase en `ejecutar_pruebas` apunta a la capa delgada o al adapter, no a las reglas.

5. **Copiar la colección al repositorio del adapter.** Lo hace la persona (o el equipo del adapter): `comunes-adapter-sai-ms/postmanCollections/` es de otro proyecto y la fábrica no lo modifica. Los tres archivos a copiar están en `postman/`.

## Decisiones y riesgos

- **`p_confirmar` nulo no confirma**, a diferencia del paquete original (`DEFAULT TRUE`). Es deliberado: una llamada sin el parámetro nunca escribe de forma permanente.
- **La colección solo tiene casos de rechazo** en registrar, anular y borrar concepto. Un caso de éxito del registro escribe de verdad. Con `"N"` el paquete no confirma, pero no se sabe si el adapter confirma al terminar la llamada (`PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` no hace COMMIT (se leyo su codigo el 2026-12-02): inserta en `MVNTOS_RSRVA` y `DTLLE_MVNTOS_RSRVA`, contabiliza con `INTERFAZ_CONTABLE` y solo hace ROLLBACK de todo lo pendiente cuando falla; `PKG_OPERACION.PRC_NOVEDADES` solo tiene ROLLBACK y el registro no la invoca). El caso de éxito controlado de `EXITO_CONTROLADO/PLAN_CASO_EXITO_CONTROLADO.md` lo averigua. Cada alta lleva el concepto `ZZ` como segunda barrera.
- **El usuario de la colección es `POSTMAN_QA`**, no `UTPLSQL` como en las pruebas por regla, así que la vigilancia de escritura (que cuenta filas de `UTPLSQL`) no ve estas llamadas. Si hace falta, agregar `POSTMAN_QA` a la vigilancia.
- **Fechas relativas** con la fecha del equipo; la base usa la suya. Cerca de la medianoche un caso con `hoy` puede dar otro resultado.
- **Paquete delgado sin pruebas propias en la base.** Cuando compile, correr primero la prueba de humo y la carpeta 1 (solo lectura).
