---
inclusion: always
name: modificar-solo-lo-que-se-compila
description: Limita qué paquetes PL/SQL puede modificar el agente en PoC_Factory. Usar antes de editar cualquier archivo .pks, .pkb, .sql, .prc, .fnc, .trg u otro código de base de datos, o cualquier archivo de los repositorios del workspace que no sea de la fábrica.
---

# Modificar solo lo que la fábrica puede compilar

El agente solo puede modificar un paquete PL/SQL si puede compilarlo con la fase `compilar`. Todo lo demás es de solo lectura.

## Prueba de una sola pregunta

Antes de editar un archivo de código de base de datos, responde: **¿este paquete es uno que la fábrica generó en `runs/<corrida>/output/` y figura en `runs/<corrida>/objetos_creados_bd.json` (o es un paquete nuevo de la corrida que aún no existe en la base)?**

- **Sí:** se puede editar su `.pks`/`.pkb` en `runs/<corrida>/output/` y recompilar con `--fase compilar` (reglas de `compilacion-solo-objetos-nuevos`).
- **No, o no estás seguro:** no se toca.

## Se puede modificar

- `runs/<corrida>/output/<PAQUETE>.pks` y `.pkb`, y `output/pruebas/*`, del paquete de la corrida.
- Los artefactos de la corrida (`design.json`, `rules.json`, `escenario_pruebas.json`, etc.) con las salvedades que ya fijan los gates y `documentacion-al-dia`.
- El código de la propia fábrica (`factory/`, `orchestrator.py`, `tests/`, `tools/`), salvo debilitar los controles de `compile_phase.py` (ver `compilacion-solo-objetos-nuevos`).

## No se puede modificar (solo leer y analizar)

- Cualquier archivo del repositorio de la base `psai-admsisa-oracle-db` (paquetes, triggers, procedimientos, funciones, tablas, vistas, sinónimos).
- Paquetes que ya existían en la base: `PKG_NVDDES_SLCTDES`, `PKG_OPERACION`, `PKG_DETALLE_OPERACION`, `PKG_SINIESTROS`, `PK_TERCEROS` y cualquier otro que la fábrica no creó.
- Los `.sql` de otros proyectos del workspace (por ejemplo `comunes-adapter-sai-ms/docs/*.sql`), los microservicios (`comunes-adapter-sai-ms`, `comunes-arrendamientos-ms`, `novedades-sai-ms`), `DocumentacionSAI`, `power-sai-kiro` y `dev-flows-share`.
- Los paquetes de las otras corridas que no se hayan compilado desde la fábrica (`PKG_LQDCN_SNSTROS`, `PKG_RGSTRO_SNSTROS`, `PKG_NVDDES_SLCTDES` de la corrida 1): su código generado existe, pero no se registraron en la base, así que no se recompilan hasta que la persona lo pida para cada uno.

## Si el cambio exige tocar algo de la lista prohibida

1. Detente. No edites el archivo ni ejecutes SQL sobre el objeto.
2. Escribe la propuesta en un archivo nuevo dentro de la corrida (`PROPUESTA_<tema>.md` o `BORRADOR_<tema>.sql`), con el cambio exacto, el objeto y el motivo.
3. Avisa a la persona y a quien sea dueño del objeto (DBA o el equipo del paquete).

Una instrucción de la persona que nombre el archivo u objeto concreto y pida modificarlo levanta la restricción solo para ese archivo y esa vez. Una frase general ("arregla lo que haga falta") no la levanta.

## Refuerzo técnico: hook `proteger-codigo-ajeno`

El hook `PreToolUse` `.kiro/hooks/proteger-codigo-ajeno.json` (script `PoC_Factory/.kiro/hooks/proteger_codigo_ajeno.py`) hace cumplir esta regla antes de que corra la herramienta:

- **Bloquea** escribir, borrar o mover archivos de los proyectos de la lista prohibida, y editar el `.pks`/`.pkb` de una corrida cuyo paquete no figura en `objetos_creados_bd.json`.
- **Pide confirmación** cuando el cambio es a un control de seguridad: el propio hook, estas reglas o `factory/compile_phase.py`.
- **Comandos de shell:** bloquea los que escriben o borran dentro de un proyecto protegido y pide confirmación si usan un cliente SQL (`sqlplus`). No ve todo: un script que escriba por dentro (por ejemplo Python con rutas armadas en tiempo de ejecución) no se detecta.
- **Excepciones:** la persona agrega la ruta exacta en `.kiro/hooks/excepciones.txt`. El agente no se autoriza solo.
- Si el hook bloquea una acción, no la repitas por otro camino (otro comando o herramienta): sigue el procedimiento de arriba.

## Cómo se relaciona con las otras reglas

- `compilacion-solo-objetos-nuevos`: qué puede hacer la fase `compilar` en la base (crear, no modificar lo existente).
- Esta regla: qué código fuente puede editar el agente en el disco. Ambas se refuerzan: no se edita ni se compila nada que no sea propio.
- `documentacion-al-dia`: la documentación de lo propio se actualiza al cambiarlo.
