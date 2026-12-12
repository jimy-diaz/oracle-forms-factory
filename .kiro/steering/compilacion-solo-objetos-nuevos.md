---
inclusion: always
name: compilacion-solo-objetos-nuevos
description: Regla de seguridad para escribir en la base Oracle de desarrollo desde oracle-forms-factory. Usar al compilar, crear, reemplazar o borrar cualquier objeto de base de datos, o al tocar factory/compile_phase.py.
---

# Compilación: solo objetos nuevos (oracle-forms-factory)

La fábrica y el agente pueden **crear** objetos nuevos en el esquema de desarrollo. No pueden **modificar** nada que ya exista.

## Qué está permitido

- Crear el paquete de la corrida (`CREATE OR REPLACE PACKAGE` y `PACKAGE BODY`) cuando el nombre **no existe** en la base, con `python orchestrator.py ... --fase compilar --confirmar-compilar <HOST>`.
- Recompilar con `--reemplazar` **solo** un paquete que la fábrica creó (figura en `runs/<corrida>/objetos_creados_bd.json`) y que nadie cambió después (la fecha DDL de la base coincide con la anotada). Es iterar sobre algo propio, no tocar algo ajeno.
- Consultar con `oracle-sai::query` (solo lectura) y con la fase `compilar` sin `--confirmar-compilar` (solo verifica).

## Qué está prohibido

- `ALTER`, `DROP`, `TRUNCATE`, `RENAME`, `GRANT`, `REVOKE`, `COMMENT`, `INSERT`, `UPDATE`, `DELETE`, `MERGE` o cualquier DDL o DML sobre objetos que no sean el paquete de la corrida, tampoco con SQL*Plus ni con scripts propios.
- Reemplazar un paquete existente que no creó la fábrica (por ejemplo `PKG_NVDDES_SLCTDES`, `PKG_OPERACION`, `PKG_DETALLE_OPERACION`), un objeto de otro tipo con el mismo nombre, o uno que alguien modificó después.
- Cambiar triggers, tablas, sinónimos, secuencias o rutinas existentes, aunque la corrida las analice.
- Saltarse la regla editando `factory/compile_phase.py`, usando otra conexión o ejecutando SQL a mano. Si un cambio exige tocar un objeto existente, se detiene y se pide al DBA o al dueño del objeto.

## Cómo se aplica

1. `compile_phase.py` lo hace cumplir: el host se confirma, cada archivo debe tener una sola sentencia `CREATE OR REPLACE PACKAGE [BODY]` del paquete de la corrida, y se rechaza si el nombre existe (como paquete ajeno o como otro tipo de objeto) sin ser una creación propia sin cambios.
2. Las credenciales (`SAI_ORACLE_*`) nunca se imprimen ni se guardan.
3. Antes de recompilar un paquete propio se respalda su código en `runs/<corrida>/respaldos_bd/`.
4. No se compila en `STAGE` ni en producción: el único host autorizado para esta fase es el de desarrollo (`10.1.2.76`).
5. Si el paquete creado ya no sirve, no se borra desde la fábrica: se avisa a la persona para que decida (`DROP` es de ella).
