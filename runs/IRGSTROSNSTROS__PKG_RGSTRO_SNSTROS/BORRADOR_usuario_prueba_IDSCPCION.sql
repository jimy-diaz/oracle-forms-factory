-- Usuario de prueba con permiso de desocupacion (IDSCPCION) para RN-067 (caso TC-RN-067-1, esperado 5017).
-- Lo ejecuta la persona en DEV (10.1.2.76) con un usuario que pueda escribir en ADMSISA.USRIOS y ADMSISA.ROLES_USRIOS.
-- La fabrica no lo ejecuta (regla compilacion-solo-objetos-nuevos). Revisado contra DEV el 2026-12-11.
--
-- Por que hace falta:
--  * PRC_VALIDAR_DESOCUPACION llama FUN_PERMISO_USUARIO(P_USUARIO, 'IDSCPCION'). La funcion devuelve 'N' si el usuario no tiene
--    ninguna fila en ROLES_USRIOS -> PRMSOS_X_SUBMDLOS -> SBMDLOS para esa forma; con 'N' el paquete emite 5018 y no llega a 5017.
--  * QA_EXITO_CTRL y UTPLSQL no existen en USRIOS. Los usuarios que tienen el permiso son cedulas de personas.
--  * Este es el unico de los 22 casos "sin dato" que depende de un usuario; los otros 21 dependen de datos que no existen en DEV.
--
-- Valores elegidos (comprobados en DEV):
--  * USR_CDGO_AREA '01', USR_CIA_CDGO '40': la combinacion mas comun de los usuarios con roles de indemnizaciones (FK USR_ACO_FK a AREA_CMPNIAS).
--  * USR_SUC_CDGO '2501': FK USR_SUC_FK a SCRSL con la compania 40. USR_OFI_CDGO nulo (FK opcional a OFCNAS).
--  * USR_ESTDO 'V': el check USRIOS_CHK1 solo admite 'V' o 'R'.
--  * USR_PASSWORD es NOT NULL y sin formato verificado por la base: se pone un marcador que no es una clave. No uses una clave real.
--  * Rol 78 (SOPORTE DE LA APLICACION): permiso '1' sobre IDSCPCION y 0 usuarios asignados, asi no cambia los permisos de nadie.
--  * Triggers: los de INSERT en USRIOS y ROLES_USRIOS estan DISABLED; ACTLZA_PRDO de USRIOS es solo de UPDATE.

-- Paso 1 (comprobacion previa): debe devolver 0 y 0.
SELECT (SELECT COUNT(*) FROM USRIOS WHERE USR_CDGO_USRIO = 'QA_DESOCUPACION') AS usuario,
       (SELECT COUNT(*) FROM ROLES_USRIOS WHERE RUS_CDGO_USRIO = 'QA_DESOCUPACION') AS roles
  FROM DUAL;

-- Paso 2: crear el usuario y asignarle el rol.
INSERT INTO USRIOS (USR_CDGO_USRIO, USR_CDGO_AREA, USR_CIA_CDGO, USR_NMBRE, USR_PASSWORD, USR_USRIO, USR_FCHA_ACTLZCION, USR_SUC_CDGO, USR_ESTDO)
VALUES ('QA_DESOCUPACION', '01', '40', 'USUARIO PRUEBA QA DESOCUPACION', 'NO_ES_UNA_CLAVE_QA', USER, SYSDATE, '2501', 'V');

INSERT INTO ROLES_USRIOS (RUS_CDGO_ROL, RUS_CDGO_USRIO, RUS_USRIO, RUS_FCHA_ACTLZCION)
VALUES ('78', 'QA_DESOCUPACION', USER, SYSDATE);

-- Paso 3 (antes de confirmar): debe devolver '1'. Si devuelve 'N', ROLLBACK y avisa.
SELECT FUN_PERMISO_USUARIO('QA_DESOCUPACION', 'IDSCPCION') AS permiso FROM DUAL;

COMMIT;

-- Reversa (cuando terminen las pruebas):
-- DELETE FROM ROLES_USRIOS WHERE RUS_CDGO_USRIO = 'QA_DESOCUPACION' AND RUS_CDGO_ROL = '78';
-- DELETE FROM USRIOS WHERE USR_CDGO_USRIO = 'QA_DESOCUPACION';
-- COMMIT;

-- Despues, desde la fabrica (solo lectura, ROLLBACK en cada llamada):
--   python -X utf8 tools/barrer_consulta.py --extra --reanudar --usuario QA_DESOCUPACION --grupos desocupada
--   python -X utf8 tools/armar_escenario_consulta.py

-- RESULTADO 2026-12-17: ejecutado con COMMIT por la persona. Comprobado desde otra sesion: 1 usuario, 1 rol 78 y
--   FUN_PERMISO_USUARIO('QA_DESOCUPACION', 'IDSCPCION') = '1'. Barrido desocupada (12 solicitudes): 5017 solo en 12402741, que tiene
--   fecha de desocupacion por la semilla 2 de PEDIDOS_DESBLOQUEO/BORRADOR_semillas_2026-12-17.sql. TC-RN-067-1 ejecutado (102 de 102 OK).
--   Si se revierte este usuario o la semilla 2, el caso vuelve a quedar sin dato.
