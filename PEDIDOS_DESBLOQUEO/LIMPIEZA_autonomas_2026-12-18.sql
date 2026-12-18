-- LIMPIEZA DE FILAS AUTONOMAS DE LOS ENSAYOS DE LA FABRICA EN DEV (preparada el 2026-12-18). La ejecuta la persona con rol de DBA en
-- DEV (10.1.2.76, esquema ADMSISA), nunca la fabrica. Solo DELETE de filas de bitacora que dejaron ensayos con ROLLBACK de la fabrica.
--
-- Por que existen: CO532_TR_SINCRONIZA_SINIESTRO (trigger de AVSOS_SNSTROS) escribe en CO532_AUD_INTEGR_SINIESTRO_SAI con una transaccion
-- autonoma, que el ROLLBACK del ensayo no deshace. Todas las filas llevan el numero de un siniestro PROPIO de la fabrica, no de uno real.
-- Comprobado desde otra sesion el 2026-12-18 11:1x: son las 15 filas de abajo y no hay otras con id mayor que 1658676. CO532_AUD_DIST: 0 filas hoy.
--
-- Como ejecutarlo:
--   1. Corre el conteo previo de cada bloque. Si no da exactamente lo indicado, NO borres ese bloque y avisa a la fabrica.
--   2. Corre el DELETE. Debe decir el mismo numero de filas.
--   3. Corre el conteo posterior: debe dar 0.
--   4. COMMIT al final si todo coincidio; si algo no coincide, ROLLBACK.
-- =====================================================================================================================================

-- 0. Verifica que estas en DEV (debe devolver PSAI y ADMSISA).
SELECT SYS_CONTEXT('USERENV', 'DB_NAME') AS base, SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') AS esquema FROM DUAL;

-- =====================================================================================================================================
-- BLOQUE A. 9 filas de los ensayos y campanas del 2026-12-17 (seccion "OPCIONAL. Limpieza de las 9 filas" de BORRADOR_semillas_2026-12-17.sql).
--   1658677 a 1658679 (2026101519), 1658680 a 1658683 (2026101524), 1658684 (2026101518, campana CS-41), 1658685 (2026101525, campana CS-42).
-- =====================================================================================================================================
-- A.1 Conteo previo: debe devolver 9.
SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI
 WHERE ID_INT_SIN_SAI BETWEEN 1658677 AND 1658685 AND SINIESTRO_SAI IN (2026101518, 2026101519, 2026101524, 2026101525);
-- A.2 Borrado: debe decir "9 filas suprimidas".
DELETE FROM CO532_AUD_INTEGR_SINIESTRO_SAI
 WHERE ID_INT_SIN_SAI BETWEEN 1658677 AND 1658685 AND SINIESTRO_SAI IN (2026101518, 2026101519, 2026101524, 2026101525);
-- A.3 Conteo posterior: debe devolver 0 (repite A.1).

-- =====================================================================================================================================
-- BLOQUE B. 6 filas de los ensayos del 2026-12-18 (regresion de DA-44 y DA-46, revision de RN-148) sobre el siniestro propio 2026101524
--   (solicitud 12389545). 1658699 a 1658702 (09:45 a 09:46, ensayo de DA-44 y tres trazas), 1658703 (10:21, ensayo de DA-46) y
--   1658704 (11:07, traza de RN-148). Proceso: actualizar_siniestros.
--   Reemplaza la seccion L2 de BORRADOR_semillas_2026-12-17.sql, que solo tenia las 4 primeras.
-- =====================================================================================================================================
-- B.1 Conteo previo: debe devolver 6.
SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI WHERE ID_INT_SIN_SAI BETWEEN 1658699 AND 1658704 AND SINIESTRO_SAI = 2026101524;
-- B.2 Borrado: debe decir "6 filas suprimidas".
DELETE FROM CO532_AUD_INTEGR_SINIESTRO_SAI WHERE ID_INT_SIN_SAI BETWEEN 1658699 AND 1658704 AND SINIESTRO_SAI = 2026101524;
-- B.3 Conteo posterior: debe devolver 0 (repite B.1).

-- =====================================================================================================================================
-- Comprobacion final: debe devolver 0 (no quedan filas de los ensayos de la fabrica con id mayor que 1658676).
SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI
 WHERE (ID_INT_SIN_SAI BETWEEN 1658677 AND 1658685 OR ID_INT_SIN_SAI BETWEEN 1658699 AND 1658704)
   AND SINIESTRO_SAI IN (2026101518, 2026101519, 2026101524, 2026101525);

-- COMMIT;   -- solo si los conteos coincidieron; si no, ROLLBACK;

-- Despues avisa a la fabrica: lo comprueba desde otra sesion y lo anota en ESTADO.md.
-- NO incluye las reversas de las semillas 1-bis a 6 (BORRADOR_semillas_2026-12-17.sql): esos datos sostienen casos ejecutados de la guia y
-- se revierten solo cuando se decida dejar de conservarlos.
