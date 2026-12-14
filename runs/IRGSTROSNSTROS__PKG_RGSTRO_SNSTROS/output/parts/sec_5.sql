  /* ==========================================================================
     SECCION 5: persistencia (ningun procedimiento hace COMMIT ni ROLLBACK)
     ========================================================================== */

  /*
   * RN-013
   * Borra la cabecera de la deuda vigente de la mora cuando no tiene aviso asociado.
   * Se ejecuta en persistencia, no en validacion.
   * Origen: FU_VALIDA_SOLICITUD
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ELIMINAR_DEUDA_HUERFANA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
  BEGIN
    DELETE FROM DDAS_VGNTES_ARRNDMNTOS D
     WHERE D.DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND D.DVA_FCHA_MRA    = P_CTX.FCHA_MRA
       AND D.DVA_ESTDO       = C_ESTDO_DEUDA_VIGENTE
       AND NOT EXISTS (SELECT 1
                         FROM AVSOS_SNSTROS A
                        WHERE A.SNA_NMRO_ITEM   = D.DVA_NMRO_SLCTUD
                          AND A.SNA_FCHA_SNSTRO = D.DVA_FCHA_MRA);
    IF SQL%ROWCOUNT > 0 THEN
      P_CTX.EXISTE_DEUDA := 'N';
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ELIMINAR_DEUDA_HUERFANA;

  /*
   * RN-NEW-37
   * Inserta la cabecera de la deuda con estado 01, desfase en 0, reportado a cobranza N y usuario de entrada.
   * La fecha de desocupacion queda nula: la escribe otra forma (DA-03). Las columnas nulas no se listan.
   * Origen: Commit implicito del bloque DVA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                               P_RES IN OUT T_RESULTADO) IS
    V_NO CONSTANT VARCHAR2(1) := 'N';
  BEGIN
    INSERT INTO DDAS_VGNTES_ARRNDMNTOS
      (DVA_NMRO_SLCTUD, DVA_FCHA_MRA, DVA_ESTDO, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE,
       DVA_RPRTDO_CBRNZA, DVA_USRIO, DVA_FCHA_MDFCCION)
    VALUES
      (P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, C_ESTDO_DEUDA_VIGENTE, 0, 0,
       V_NO, P_ENTRADA.P_USUARIO, SYSDATE);
    P_CTX.EXISTE_DEUDA  := 'S';
    P_CTX.DEUDA_CREADA  := 'S';
    P_CTX.DVA_ESTDO     := C_ESTDO_DEUDA_VIGENTE;
    P_CTX.DVA_REPORTADO := V_NO;
    P_CTX.DVA_USRIO     := P_ENTRADA.P_USUARIO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_DEUDA;

  /*
   * RN-NEW-38, RN-268
   * Actualiza la fecha de mora de la deuda ubicando la fila por la mora anterior (D-15).
   * Advierte la actualizacion. No hace nada si la mora no cambio.
   * Origen: Commit implicito del bloque DVA, POST-UPDATE (DVA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_DEUDA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_CTX.ANT_FCHA_MRA IS NULL OR P_CTX.ANT_FCHA_MRA = P_CTX.FCHA_MRA THEN
      RETURN;
    END IF;
    PRC_AGREGAR_ADVERTENCIA(C_NTF_ACTUALIZA_MORA, 'VA A ACTUALIZAR LA FECHA DE MORA', P_CTX);
    UPDATE DDAS_VGNTES_ARRNDMNTOS
       SET DVA_FCHA_MRA = P_CTX.FCHA_MRA
     WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_CTX.ANT_FCHA_MRA;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_VALORES, 'No se encontro la deuda para actualizar la fecha de mora',
                    'RN-NEW-38', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_DEUDA_MORA;

  /*
   * RN-NEW-87
   * Actualiza los dias y el valor de desfase de la deuda por la clave solicitud y mora.
   * Origen: Commit implicito del bloque DVA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_DESFASE_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE DDAS_VGNTES_ARRNDMNTOS
       SET DVA_DIAS_DSFSE = NVL(P_CTX.DVA_DIAS_DSFSE, 0),
           DVA_VLOR_DSFSE = NVL(P_CTX.DVA_VLOR_DSFSE, 0)
     WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_CTX.FCHA_MRA;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_DESFASE, 'No se pudo guardar el desfase de la deuda',
                    'RN-NEW-87', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_DESFASE_DEUDA;

  /*
   * RN-NEW-51, RN-NEW-46
   * Inserta el aviso del siniestro con lista de columnas. Una llave duplicada se traduce por constraint;
   * cualquier otro error devuelve un mensaje generico y el detalle solo va al log.
   * Origen: Commit implicito del bloque SNA, PRE-INSERT (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                               P_RES IN OUT T_RESULTADO) IS
  BEGIN
    INSERT INTO AVSOS_SNSTROS
      (SNA_NMRO_SNSTRO, SNA_RAM_CDGO, SNA_CLSE_PLZA, SNA_NMRO_PLZA, SNA_NMRO_ITEM, SNA_FCHA_SNSTRO,
       SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_PGDO, SNA_VLOR_GSTOS,
       SNA_VLOR_SLVMNTO_RCBRO, SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_FCHA_ESTDO, SNA_DSCRPCION_ESTDO,
       SNA_TPO_CBRNZA, SNA_NMRO_CRTFCDO, SNA_USRIO, SNA_FCHA_MDFCCION, SNA_MARCA_POLIZA,
       SNA_MARCA_OPERA_SNSTRO, SNA_POLIZA_SIMON)
    VALUES
      (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, P_CTX.SNA_CLSE_PLZA, P_CTX.SNA_NMRO_PLZA,
       P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, P_CTX.SNA_FCHA_AVSO,
       NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO), NVL(P_CTX.SNA_VLOR_AVSDO, 0),
       NVL(P_CTX.SNA_VLOR_CNSTTDO, 0), 0, 0, NVL(P_CTX.SNA_VLOR_SLVMNTO_RCBRO, 0),
       NVL(P_CTX.SNA_ESTDO_SNSTRO, C_ESTDO_SNSTRO_INICIAL), NVL(P_CTX.SNA_ESTDO_PGO, C_ESTDO_PGO_INICIAL),
       P_CTX.SNA_FCHA_AVSO, P_CTX.SNA_DSCRPCION_ESTDO, NVL(P_CTX.SNA_TPO_CBRNZA, C_TPO_CBRNZA_INICIAL),
       NVL(P_CTX.SNA_NMRO_CRTFCDO, P_CTX.NMRO_CRTFCDO), P_ENTRADA.P_USUARIO, SYSDATE,
       P_CTX.SNA_MARCA_POLIZA, P_CTX.SNA_MARCA_OPERA_SNSTRO, P_CTX.SNA_POLIZA_SIMON);
    P_CTX.EXISTE_AVISO := 'S';
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_LOG('INSERTAR_AVISO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA, 'Error al registrar el aviso del siniestro',
                    'RN-NEW-46', P_RES);
  END PRC_INSERTAR_AVISO;

  /*
   * RN-NEW-52
   * Modifica el aviso por SNA_PK. Solo cambia fecha de aviso, causa, valores, salvamento o recobro,
   * poliza SIMON y fecha de modificacion: la poliza y el ramo no se tocan (DA-04).
   * Origen: Commit implicito del bloque SNA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                 P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE AVSOS_SNSTROS
       SET SNA_FCHA_AVSO          = P_CTX.SNA_FCHA_AVSO,
           SNA_CAUSA_SNSTRO       = NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO),
           SNA_VLOR_AVSDO         = NVL(P_CTX.SNA_VLOR_AVSDO, 0),
           SNA_VLOR_CNSTTDO       = NVL(P_CTX.SNA_VLOR_CNSTTDO, 0),
           SNA_VLOR_SLVMNTO_RCBRO = NVL(P_CTX.SNA_VLOR_SLVMNTO_RCBRO, 0),
           SNA_POLIZA_SIMON       = P_CTX.SNA_POLIZA_SIMON,
           SNA_FCHA_MDFCCION      = SYSDATE
     WHERE SNA_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND SNA_RAM_CDGO    = P_CTX.SNA_RAM_CDGO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_SINIESTRO_NO_EXISTE, 'El siniestro no existe', 'RN-NEW-52', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_AVISO;

  /*
   * RN-NEW-59
   * Inserta el amparo del siniestro. No lleva columnas de poliza (DA-02) y fija AMS_VLOR_PGDO en 0.
   * Origen: Commit implicito del bloque AMS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                P_RES IN OUT T_RESULTADO) IS
  BEGIN
    INSERT INTO AMPROS_SNSTROS
      (AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_NMRO_CRTFCDO, AMS_CDGO_CAUSA, AMS_NMRO_ITEM, AMS_USRIO,
       AMS_FCHA_MDFCCION, AMS_FCHA_MRA, AMS_CDGO_AMPRO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO,
       AMS_VLOR_PGDO, AMS_ESTDO)
    VALUES
      (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, NVL(P_CTX.SNA_NMRO_CRTFCDO, P_CTX.NMRO_CRTFCDO),
       NVL(P_CTX.AMS_CAUSA_SNSTRO, NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO)),
       P_ENTRADA.P_NMRO_SLCTUD, P_ENTRADA.P_USUARIO, SYSDATE, P_CTX.FCHA_MRA, P_CTX.AMS_CDGO_AMPRO,
       NVL(P_CTX.AMS_VLOR_AVSDO, 0), NVL(P_CTX.AMS_VLOR_CNSTTDO, 0), 0,
       NVL(P_CTX.AMS_ESTDO, C_ESTDO_AMPARO_INICIAL));
    P_CTX.AMS_EXISTE := 'S';
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_AMPARO;

  /*
   * RN-NEW-60
   * Actualiza valor avisado, valor constituido y estado del amparo por siniestro, ramo y amparo.
   * Origen: Commit implicito del bloque AMS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                  P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE AMPROS_SNSTROS
       SET AMS_VLOR_AVSDO   = NVL(P_CTX.AMS_VLOR_AVSDO, 0),
           AMS_VLOR_CNSTTDO = NVL(P_CTX.AMS_VLOR_CNSTTDO, 0),
           AMS_ESTDO        = NVL(P_CTX.AMS_ESTDO, C_ESTDO_AMPARO_INICIAL)
     WHERE AMS_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND AMS_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND AMS_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_AMPARO_NO_EXISTE, 'El amparo no existe en el siniestro', 'RN-NEW-60', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_AMPARO;

  /*
   * RN-NEW-93
   * Inserta el concepto de valor actual del contexto con lista de columnas y totales del concepto.
   * VSN_FCHA_DSDE y VSN_FCHA_HSTA no se escriben hasta que el aprobador lo confirme (D-09).
   * Origen: Commit implicito del bloque VSN
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON T_CONCEPTO_CTX;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-NEW-93', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    INSERT INTO VLRES_SNSTROS
      (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_PRDOS,
       VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION)
    VALUES
      (V_CON.CNCPTO_VLOR, P_CTX.SNA_NMRO_SNSTRO, P_CTX.AMS_CDGO_AMPRO, P_CTX.SNA_RAM_CDGO,
       C_LQDCION_VALOR, V_CON.PRDOS, NVL(V_CON.VSN_VLOR_AVSDO, 0), NVL(V_CON.VSN_VLOR_CNSTTDO, 0),
       P_CTX.SNA_FCHA_AVSO, C_ESTDO_VALOR_INICIAL, P_ENTRADA.P_USUARIO, SYSDATE);
    P_CTX.CONCEPTOS(V_IDX).EXISTE := 'S';
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_CONCEPTO_VALOR;

  /*
   * RN-NEW-94
   * Actualiza periodos, valor avisado, valor constituido y fecha de modificacion del concepto actual.
   * Origen: Commit implicito del bloque VSN
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON T_CONCEPTO_CTX;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-NEW-94', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    UPDATE VLRES_SNSTROS
       SET VSN_PRDOS         = V_CON.PRDOS,
           VSN_VLOR_AVSDO    = NVL(V_CON.VSN_VLOR_AVSDO, 0),
           VSN_VLOR_CNSTTDO  = NVL(V_CON.VSN_VLOR_CNSTTDO, 0),
           VSN_FCHA_MDFCCION = SYSDATE
     WHERE VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND VSN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
       AND VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = V_CON.CNCPTO_VLOR;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE, 'El concepto no existe en el siniestro', 'RN-NEW-94', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_CONCEPTO_VALOR;

  /*
   * RN-NEW-95
   * Borra la fila del concepto en VLRES_SNSTROS por ramo, amparo, siniestro y concepto de la entrada.
   * Origen: Commit implicito del bloque VSN, KEY-DELREC (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ELIMINAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
  BEGIN
    DELETE FROM VLRES_SNSTROS
     WHERE VSN_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO
       AND VSN_CDGO_AMPRO  = P_ENTRADA.P_CDGO_AMPRO
       AND VSN_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = P_ENTRADA.P_CNCPTO_VLOR;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE, 'El concepto no existe en el siniestro', 'RN-NEW-95', P_RES);
      RETURN;
    END IF;
    P_CTX.CONCEPTO_BORRADO := P_ENTRADA.P_CNCPTO_VLOR;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ELIMINAR_CONCEPTO_VALOR;

  /*
   * RN-183-A
   * Borra la deuda del concepto con FU_BORRA_CONCEPTO_DEUDA (si devuelve FALSE rechaza). Con RE01 reinicia
   * el desfase de la deuda. Resta avisado y constituido del concepto en el amparo y en el aviso.
   * Los valores previos se leen de VLRES_SNSTROS si la fila existe; si no, se usan los salvados en SVE_*.
   * Origen: KEY-DELREC (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                P_RES IN OUT T_RESULTADO) IS
    V_AVSDO   NUMBER;
    V_CNSTTDO NUMBER;
  BEGIN
    BEGIN
      SELECT VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO
        INTO V_AVSDO, V_CNSTTDO
        FROM VLRES_SNSTROS
       WHERE VSN_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO
         AND VSN_CDGO_AMPRO  = P_ENTRADA.P_CDGO_AMPRO
         AND VSN_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
         AND VSN_CNCPTO_VLOR = P_ENTRADA.P_CNCPTO_VLOR;
      P_CTX.SVE_VSN_VLOR_AVSDO   := V_AVSDO;
      P_CTX.SVE_VSN_VLOR_CNSTTDO := V_CNSTTDO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_LOG('BORRAR_CONCEPTO', 'fila ya borrada, se usan los valores salvados');
    END;
    IF NOT FU_BORRA_CONCEPTO_DEUDA(P_ENTRADA.P_RAM_CDGO, P_ENTRADA.P_CDGO_AMPRO, P_ENTRADA.P_NMRO_SNSTRO,
                                   P_ENTRADA.P_NMRO_SLCTUD, P_ENTRADA.P_CNCPTO_VLOR) THEN
      PRC_SET_ERROR(C_ERR_BORRAR_DEUDA_CONCEPTO, 'No se Pudo Borrar la Deuda', 'RN-183-A', P_RES);
      RETURN;
    END IF;
    IF P_ENTRADA.P_CNCPTO_VLOR = C_CONCEPTO_RECUP_CANON THEN
      UPDATE DDAS_VGNTES_ARRNDMNTOS
         SET DVA_DIAS_DSFSE = 0,
             DVA_VLOR_DSFSE = 0
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_FCHA_MRA    = P_ENTRADA.P_FCHA_MRA;
      P_CTX.DVA_DIAS_DSFSE := 0;
      P_CTX.DVA_VLOR_DSFSE := 0;
    END IF;
    UPDATE AMPROS_SNSTROS
       SET AMS_VLOR_AVSDO   = AMS_VLOR_AVSDO - NVL(P_CTX.SVE_VSN_VLOR_AVSDO, 0),
           AMS_VLOR_CNSTTDO = AMS_VLOR_CNSTTDO - NVL(P_CTX.SVE_VSN_VLOR_CNSTTDO, 0)
     WHERE AMS_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND AMS_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO
       AND AMS_CDGO_AMPRO  = P_ENTRADA.P_CDGO_AMPRO;
    UPDATE AVSOS_SNSTROS
       SET SNA_VLOR_AVSDO   = SNA_VLOR_AVSDO - NVL(P_CTX.SVE_VSN_VLOR_AVSDO, 0),
           SNA_VLOR_CNSTTDO = SNA_VLOR_CNSTTDO - NVL(P_CTX.SVE_VSN_VLOR_CNSTTDO, 0)
     WHERE SNA_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND SNA_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO;
    P_CTX.AMS_VLOR_AVSDO   := NVL(P_CTX.AMS_VLOR_AVSDO, 0) - NVL(P_CTX.SVE_VSN_VLOR_AVSDO, 0);
    P_CTX.AMS_VLOR_CNSTTDO := NVL(P_CTX.AMS_VLOR_CNSTTDO, 0) - NVL(P_CTX.SVE_VSN_VLOR_CNSTTDO, 0);
    P_CTX.SNA_VLOR_AVSDO   := NVL(P_CTX.SNA_VLOR_AVSDO, 0) - NVL(P_CTX.SVE_VSN_VLOR_AVSDO, 0);
    P_CTX.SNA_VLOR_CNSTTDO := NVL(P_CTX.SNA_VLOR_CNSTTDO, 0) - NVL(P_CTX.SVE_VSN_VLOR_CNSTTDO, 0);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES;

  /*
   * RN-041, RN-234-A, RN-234-B
   * Anulacion logica: el aviso pasa a estado 06 y pago 02; la deuda pasa a estado 04 con usuario y fecha.
   * Si un UPDATE no afecta filas se corta con error.
   * Origen: ON-DELETE (SNA), ANULAR_SINIESTRO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ANULAR_AVISO_Y_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE AVSOS_SNSTROS
       SET SNA_ESTDO_SNSTRO = C_ESTDO_SNSTRO_ANULADO,
           SNA_ESTDO_PGO    = C_ESTDO_PGO_ANULADO
     WHERE SNA_NMRO_ITEM   = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND SNA_NMRO_PLZA   = NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA)
       AND SNA_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_ANULACION_FALLIDA, 'Error al anular el siniestro', 'RN-234-A', P_RES);
      RETURN;
    END IF;
    P_CTX.SNA_ESTDO_SNSTRO := C_ESTDO_SNSTRO_ANULADO;
    P_CTX.SNA_ESTDO_PGO    := C_ESTDO_PGO_ANULADO;
    UPDATE DDAS_VGNTES_ARRNDMNTOS
       SET DVA_ESTDO         = C_ESTDO_DEUDA_ANULADA,
           DVA_USRIO         = P_ENTRADA.P_USUARIO,
           DVA_FCHA_MDFCCION = SYSDATE
     WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_ENTRADA.P_FCHA_MRA;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_ANULACION_FALLIDA, 'Error al anular la deuda', 'RN-234-B', P_RES);
      RETURN;
    END IF;
    P_CTX.DVA_ESTDO := C_ESTDO_DEUDA_ANULADA;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ANULAR_AVISO_Y_DEUDA;

  /*
   * RN-234-C, RN-234-D, RN-047
   * Anulacion en cascada: el caso de cobranza pasa a 03 y las liquidaciones del siniestro a 02.
   * Sin fila de cobranza se corta con error; las liquidaciones no validan filas afectadas.
   * Los pasos previos se deshacen con el ROLLBACK de la operacion.
   * Origen: ANULAR_SINIESTRO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE CASOS_CBRNZA
       SET CSC_ESTDO_CBRANZA = C_ESTDO_COBRANZA_ANULADA,
           CSC_USRIO         = P_ENTRADA.P_USUARIO,
           CSC_FCHA_MDFCCION = SYSDATE
     WHERE CSC_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND CSC_FCHA_MRA    = P_ENTRADA.P_FCHA_MRA;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(C_ERR_ANULACION_FALLIDA, 'Error al anular el caso en cobranza', 'RN-234-C', P_RES);
      RETURN;
    END IF;
    UPDATE LQDCNES_DTLLE
       SET LQT_ESTDO_LQDCION = C_ESTDO_LQDCION_ANULADA,
           LQT_USER          = P_ENTRADA.P_USUARIO,
           LQT_FCHA_MDFCCION = SYSDATE
     WHERE LQT_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND LQT_FCHA_MRA    = P_ENTRADA.P_FCHA_MRA
       AND LQT_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND LQT_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES;

  /*
   * RN-078-B, RN-202
   * Upsert del concepto RE01 del amparo 01: avisado = DVA_VLOR_DSFSE y periodos = dias/30 sin redondeo,
   * tanto en el UPDATE como en el INSERT (D-14). Asigna el consecutivo si el siniestro aun no lo tiene.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE), INSERTAR_RECUPERACION
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_UPSERT_RE01_DESDE_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_PRDOS NUMBER := NVL(P_CTX.DVA_DIAS_DSFSE, 0) / C_DIAS_MES_COMERCIAL;
  BEGIN
    IF P_CTX.SNA_NMRO_SNSTRO IS NULL THEN
      PRC_ASIGNAR_CONSECUTIVO(P_ENTRADA, P_CTX, P_RES);
      IF P_RES.CODIGO <> C_OK THEN
        RETURN;
      END IF;
    END IF;
    UPDATE VLRES_SNSTROS
       SET VSN_VLOR_AVSDO    = NVL(P_CTX.DVA_VLOR_DSFSE, 0),
           VSN_PRDOS         = V_PRDOS,
           VSN_USRIO         = P_ENTRADA.P_USUARIO,
           VSN_FCHA_MDFCCION = SYSDATE
     WHERE VSN_CNCPTO_VLOR = C_CONCEPTO_RECUP_CANON
       AND VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND VSN_CDGO_AMPRO  = C_AMPARO_BASICO
       AND VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO;
    IF SQL%ROWCOUNT = 0 THEN
      INSERT INTO VLRES_SNSTROS
        (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO,
         VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS)
      VALUES
        (C_CONCEPTO_RECUP_CANON, P_CTX.SNA_NMRO_SNSTRO, C_AMPARO_BASICO, P_CTX.SNA_RAM_CDGO,
         C_LQDCION_VALOR, NVL(P_CTX.DVA_VLOR_DSFSE, 0), 0, SYSDATE, C_ESTDO_VALOR_INICIAL,
         P_ENTRADA.P_USUARIO, SYSDATE, V_PRDOS);
      IF SQL%ROWCOUNT = 0 THEN
        PRC_SET_ERROR(C_ERR_PERSISTENCIA_DESFASE, 'No se pudo ingresar el valor por recuperacion.',
                      'RN-078-B', P_RES);
      END IF;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_UPSERT_RE01_DESDE_DESFASE;

  /*
   * RN-079-B
   * Upsert de RE01 y RE02 en VLRES_SNSTROS del amparo 01: valor avisado = (dias/30) * valor del canon o la cuota
   * del riesgo vigente y periodos = dias/30. UPDATE y, si no hay fila, INSERT con la fila completa.
   * Origen: CALCULAR_DESFASE
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_UPSERT_RECUPERACION_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    CURSOR C_BASE IS
      SELECT R.RVL_CNCPTO_VLOR, R.RVL_VLOR
        FROM RSGOS_VGNTES_AVLOR R
       WHERE R.RVL_NMRO_ITEM    = P_ENTRADA.P_NMRO_SLCTUD
         AND R.RVL_CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)
         AND R.RVL_CDGO_AMPRO   = C_AMPARO_BASICO
         AND R.RVL_RAM_CDGO     = P_CTX.SNA_RAM_CDGO;
    V_PRDOS NUMBER := NVL(P_CTX.DVA_DIAS_DSFSE, 0) / C_DIAS_MES_COMERCIAL;
    V_VALOR NUMBER;
    V_REC   VARCHAR2(4);
  BEGIN
    FOR V_FILA IN C_BASE LOOP
      V_REC   := CASE V_FILA.RVL_CNCPTO_VLOR WHEN C_CONCEPTO_CANON THEN C_CONCEPTO_RECUP_CANON
                                             ELSE C_CONCEPTO_RECUP_CUOTA END;
      V_VALOR := V_PRDOS * V_FILA.RVL_VLOR;
      UPDATE VLRES_SNSTROS
         SET VSN_VLOR_AVSDO    = V_VALOR,
             VSN_PRDOS         = V_PRDOS,
             VSN_USRIO         = P_ENTRADA.P_USUARIO,
             VSN_FCHA_MDFCCION = SYSDATE
       WHERE VSN_CNCPTO_VLOR = V_REC
         AND VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND VSN_CDGO_AMPRO  = C_AMPARO_BASICO
         AND VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO;
      IF SQL%ROWCOUNT = 0 THEN
        INSERT INTO VLRES_SNSTROS
          (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO,
           VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS)
        VALUES
          (V_REC, P_CTX.SNA_NMRO_SNSTRO, C_AMPARO_BASICO, P_CTX.SNA_RAM_CDGO, C_LQDCION_VALOR, V_VALOR,
           0, SYSDATE, C_ESTDO_VALOR_INICIAL, P_ENTRADA.P_USUARIO, SYSDATE, V_PRDOS);
        IF SQL%ROWCOUNT = 0 THEN
          PRC_SET_ERROR(C_ERR_PERSISTENCIA_DESFASE, 'No se pudo ingresar el valor por recuperacion.',
                        'RN-079-B', P_RES);
          RETURN;
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_UPSERT_RECUPERACION_CONCEPTOS;

  /*
   * RN-080
   * Refleja RE01 y RE02 del siniestro en VLRES_DDAS para que el recibo de caja los despliegue.
   * UPDATE por solicitud, mora, concepto, siniestro y amparo 01; si no hay fila inserta con origen G y pagos 0.
   * Origen: CALCULAR_DESFASE
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_REFLEJAR_RECUPERACION_EN_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                               P_RES IN OUT T_RESULTADO) IS
    CURSOR C_REC IS
      SELECT V.VSN_CNCPTO_VLOR, V.VSN_VLOR_AVSDO
        FROM VLRES_SNSTROS V
       WHERE V.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND V.VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
         AND V.VSN_CDGO_AMPRO  = C_AMPARO_BASICO
         AND V.VSN_CNCPTO_VLOR IN (C_CONCEPTO_RECUP_CANON, C_CONCEPTO_RECUP_CUOTA);
  BEGIN
    FOR V_FILA IN C_REC LOOP
      UPDATE VLRES_DDAS
         SET VLD_VLOR_CNSTTDO  = V_FILA.VSN_VLOR_AVSDO,
             VLD_USRIO         = P_ENTRADA.P_USUARIO,
             VLD_FCHA_MDFCCION = SYSDATE
       WHERE VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND VLD_FCHA_MRA    = P_CTX.FCHA_MRA
         AND VLD_CNCPTO_VLOR = V_FILA.VSN_CNCPTO_VLOR
         AND VLD_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND VLD_CDGO_AMPRO  = C_AMPARO_BASICO;
      IF SQL%ROWCOUNT = 0 THEN
        INSERT INTO VLRES_DDAS
          (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO,
           VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION,
           VLD_ORGEN, VLD_NMRO_PGOS)
        VALUES
          (P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, P_CTX.SNA_RAM_CDGO, V_FILA.VSN_CNCPTO_VLOR,
           P_CTX.SNA_NMRO_SNSTRO, C_AMPARO_BASICO, 0, V_FILA.VSN_VLOR_AVSDO, 0, P_ENTRADA.P_USUARIO,
           SYSDATE, C_ORIGEN_DEUDA_GENERADA, C_NMRO_PGOS_RECUPERACION);
        IF SQL%ROWCOUNT = 0 THEN
          PRC_SET_ERROR(C_ERR_PERSISTENCIA_DESFASE, 'No se pudo ingresar el valor por recuperacion.',
                        'RN-080', P_RES);
          RETURN;
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_REFLEJAR_RECUPERACION_EN_DEUDA;

  /*
   * RN-148, RN-149
   * Inserta en AMNTOS_SNSTROS el ajuste del canon (01) y de la cuota (02) del ramo de configuracion,
   * amparo 01, cuando la validacion marco diferencia. La fecha del aumento es la mora a las 09:08:06.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_AJUSTE_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_FECHA DATE;
    V_OBS_CANON CONSTANT VARCHAR2(200) :=
      'Se inserta este registro para que el valor indemnizado por canon quede igual al asegurado.';
    V_OBS_CUOTA CONSTANT VARCHAR2(200) :=
      'Se inserta este registro para que el valor indemnizado de la cuota quede igual a la asegurada.';
  BEGIN
    IF P_CTX.HAY_AJUSTE_CANON <> 'S' AND P_CTX.HAY_AJUSTE_CUOTA <> 'S' THEN
      RETURN;
    END IF;
    V_FECHA := TO_DATE(TO_CHAR(P_CTX.FCHA_MRA, 'DD/MM/YYYY') || ' 09:08:06', 'DD/MM/YYYY HH24:MI:SS');
    IF P_CTX.HAY_AJUSTE_CANON = 'S' THEN
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR,
         AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION)
      VALUES
        (P_CTX.SNA_NMRO_SNSTRO, C_CNF_RAMO, C_AMPARO_BASICO, V_FECHA, C_CONCEPTO_CANON,
         P_CTX.AJUSTE_CANON_DIF, 0, P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, P_ENTRADA.P_USUARIO,
         V_FECHA, V_OBS_CANON);
    END IF;
    IF P_CTX.HAY_AJUSTE_CUOTA = 'S' THEN
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR,
         AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION)
      VALUES
        (P_CTX.SNA_NMRO_SNSTRO, C_CNF_RAMO, C_AMPARO_BASICO, V_FECHA, C_CONCEPTO_CUOTA,
         P_CTX.AJUSTE_CUOTA_DIF, 0, P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, P_ENTRADA.P_USUARIO,
         V_FECHA, V_OBS_CUOTA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_AJUSTE_CANON_CUOTA;

  /*
   * RN-154
   * Si se inserto ajuste de canon o de cuota, suma a VLD_VLOR_CNSTTDO del concepto 01 o 02 la diferencia
   * multiplicada por los periodos del concepto en VLRES_SNSTROS.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_AJUSTAR_DEUDA_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_CTX.HAY_AJUSTE_CANON = 'S' THEN
      UPDATE VLRES_DDAS D
         SET D.VLD_VLOR_CNSTTDO = D.VLD_VLOR_CNSTTDO
                                + (NVL(P_CTX.AJUSTE_CANON_DIF, 0)
                                   * NVL((SELECT S.VSN_PRDOS
                                            FROM VLRES_SNSTROS S
                                           WHERE S.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
                                             AND S.VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
                                             AND S.VSN_CDGO_AMPRO  = C_AMPARO_BASICO
                                             AND S.VSN_CNCPTO_VLOR = C_CONCEPTO_CANON), 0))
       WHERE D.VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND D.VLD_FCHA_MRA    = P_CTX.FCHA_MRA
         AND D.VLD_CNCPTO_VLOR = C_CONCEPTO_CANON;
    END IF;
    IF P_CTX.HAY_AJUSTE_CUOTA = 'S' THEN
      UPDATE VLRES_DDAS D
         SET D.VLD_VLOR_CNSTTDO = D.VLD_VLOR_CNSTTDO
                                + (NVL(P_CTX.AJUSTE_CUOTA_DIF, 0)
                                   * NVL((SELECT S.VSN_PRDOS
                                            FROM VLRES_SNSTROS S
                                           WHERE S.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
                                             AND S.VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
                                             AND S.VSN_CDGO_AMPRO  = C_AMPARO_BASICO
                                             AND S.VSN_CNCPTO_VLOR = C_CONCEPTO_CUOTA), 0))
       WHERE D.VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND D.VLD_FCHA_MRA    = P_CTX.FCHA_MRA
         AND D.VLD_CNCPTO_VLOR = C_CONCEPTO_CUOTA;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_AJUSTAR_DEUDA_CANON_CUOTA;

  /*
   * RN-NEW-96, RN-NEW-99
   * Reconstruye la deuda de valores (FU_ACTUALIZA_DEUDA): suma lo pagado por el afianzado, borra de VLRES_DDAS
   * los conceptos sin recibo (cuyo estado de cuenta no es D) y hace upsert por concepto del siniestro.
   * El valor de la deuda de cada concepto sigue las reglas de la forma (D-17). Usa el usuario de entrada.
   * Origen: FU_ACTUALIZA_DEUDA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_RECONSTRUIR_DEUDA_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    CURSOR C_VALORES IS
      SELECT V.VSN_NMRO_SNSTRO, V.VSN_CNCPTO_VLOR, V.VSN_CDGO_AMPRO, V.VSN_RAM_CDGO,
             V.VSN_VLOR_CNSTTDO, V.VSN_VLOR_AVSDO, P.VPR_TPO_VLOR
        FROM AVSOS_SNSTROS A
       INNER JOIN VLRES_SNSTROS V ON V.VSN_NMRO_SNSTRO = A.SNA_NMRO_SNSTRO
       INNER JOIN VLRES_PRDCTO P ON P.VPR_RAM_CDGO = V.VSN_RAM_CDGO AND P.VPR_CDGO = V.VSN_CNCPTO_VLOR
       WHERE A.SNA_NMRO_ITEM   = P_ENTRADA.P_NMRO_SLCTUD
         AND A.SNA_FCHA_SNSTRO = P_CTX.FCHA_MRA
         AND NOT EXISTS (SELECT 1
                           FROM ESTADO_CTA_RCBOS E
                          INNER JOIN PRDCTO_RCDO R ON R.PRC_CNCPTO_RCDO = E.EST_CDGO_CNCPTO
                          WHERE E.EST_SLCTUD    = A.SNA_NMRO_ITEM
                            AND E.EST_FCHA_MRA  = A.SNA_FCHA_SNSTRO
                            AND R.PRC_CNCPTO_VLOR = V.VSN_CNCPTO_VLOR)
       ORDER BY P.VPR_TPO_VLOR DESC, V.VSN_CNCPTO_VLOR;
    V_ESTDO_CNTA_D CONSTANT VARCHAR2(1) := 'D';
    V_TOTAL_PGDO   NUMBER := 0;
    V_VALOR        NUMBER;
    V_PGDO         NUMBER;
  BEGIN
    SELECT NVL(SUM(VLD_VLOR_PGDO_AFNZDO), 0)
      INTO V_TOTAL_PGDO
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND VLD_FCHA_MRA    = P_CTX.FCHA_MRA;
    DELETE FROM VLRES_DDAS D
     WHERE D.VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND D.VLD_FCHA_MRA    = P_CTX.FCHA_MRA
       AND D.VLD_CNCPTO_VLOR NOT IN (SELECT P.VPR_CDGO FROM VLRES_PRDCTO P
                                      WHERE P.VPR_ESTDO_CNTA = V_ESTDO_CNTA_D)
       AND NOT EXISTS (SELECT 1
                         FROM ESTADO_CTA_RCBOS E
                        INNER JOIN PRDCTO_RCDO R ON R.PRC_CNCPTO_RCDO = E.EST_CDGO_CNCPTO
                        WHERE E.EST_SLCTUD    = D.VLD_NMRO_SLCTUD
                          AND E.EST_FCHA_MRA  = D.VLD_FCHA_MRA
                          AND R.PRC_CNCPTO_VLOR = D.VLD_CNCPTO_VLOR);
    FOR V_FILA IN C_VALORES LOOP
      IF V_FILA.VSN_VLOR_CNSTTDO <> 0 THEN
        IF V_FILA.VSN_CDGO_AMPRO <> C_AMPARO_BASICO THEN
          V_VALOR := LEAST(V_FILA.VSN_VLOR_AVSDO, V_FILA.VSN_VLOR_CNSTTDO);
        ELSIF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
          V_VALOR := V_FILA.VSN_VLOR_AVSDO;
        ELSE
          V_VALOR := V_FILA.VSN_VLOR_CNSTTDO;
        END IF;
      ELSIF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
        V_VALOR := V_FILA.VSN_VLOR_AVSDO;
      ELSE
        V_VALOR := 0;
      END IF;
      V_PGDO := LEAST(V_TOTAL_PGDO, V_VALOR);
      V_TOTAL_PGDO := V_TOTAL_PGDO - V_PGDO;
      IF V_VALOR > 0 THEN
        UPDATE VLRES_DDAS
           SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + V_VALOR
         WHERE VLD_RAM_CDGO    = V_FILA.VSN_RAM_CDGO
           AND VLD_CDGO_AMPRO  = V_FILA.VSN_CDGO_AMPRO
           AND VLD_NMRO_SNSTRO = V_FILA.VSN_NMRO_SNSTRO
           AND VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
           AND VLD_CNCPTO_VLOR = V_FILA.VSN_CNCPTO_VLOR;
        IF SQL%ROWCOUNT = 0 THEN
          INSERT INTO VLRES_DDAS
            (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO,
             VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION,
             VLD_ORGEN, VLD_NMRO_PGOS)
          VALUES
            (P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_FILA.VSN_RAM_CDGO, V_FILA.VSN_CNCPTO_VLOR,
             V_FILA.VSN_NMRO_SNSTRO, V_FILA.VSN_CDGO_AMPRO, 0, V_VALOR, V_PGDO, P_ENTRADA.P_USUARIO,
             SYSDATE, C_ORIGEN_DEUDA_GENERADA, C_NMRO_PGOS_CONCEPTO);
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_RECONSTRUIR_DEUDA_VALORES;

  /*
   * RN-NEW-100, RN-152, RN-151
   * Tras reconstruir la deuda debe existir al menos una fila en VLRES_DDAS de la solicitud y la mora
   * de la operacion (parametros, no items de pantalla).
   * Origen: FU_ACTUALIZA_DEUDA, KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VERIFICAR_DEUDA_GENERADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_NUMERO NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO V_NUMERO
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND VLD_FCHA_MRA    = P_CTX.FCHA_MRA;
    IF NVL(V_NUMERO, 0) = 0 THEN
      PRC_SET_ERROR(C_ERR_DEUDA_NO_GENERADA,
                    'No se creo la deuda del siniestro. Consulte al administrador del sistema.',
                    'RN-152', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_VERIFICAR_DEUDA_GENERADA;

  /*
   * RN-150
   * Tras persistir, la cabecera de la deuda y el aviso deben existir. Si falta alguno rechaza
   * con un mensaje sin texto del servidor.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VERIFICAR_AVISO_CREADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    V_DEUDA NUMBER;
    V_AVISO NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO V_DEUDA
      FROM DDAS_VGNTES_ARRNDMNTOS
     WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_CTX.FCHA_MRA;
    SELECT COUNT(*)
      INTO V_AVISO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM   = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_FCHA_SNSTRO = P_CTX.FCHA_MRA;
    IF V_DEUDA = 0 OR V_AVISO = 0 THEN
      P_CTX.AVISO_CREADO := 'N';
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA, 'Error creando el aviso del siniestro.', 'RN-150', P_RES);
    ELSE
      P_CTX.AVISO_CREADO := 'S';
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_VERIFICAR_AVISO_CREADO;

  /*
   * RN-178
   * Todo concepto del siniestro en VLRES_SNSTROS debe tener fila en VLRES_DDAS (solicitud, mora y concepto).
   * Si falta se inserta: valor constituido si el estado de cuenta del producto es S, avisado en los demas;
   * pagos en 0, origen G y VLD_NMRO_PGOS = 2.
   * Origen: POST-INSERT (VSN), KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_VALORES_DEUDA_FALTANTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                 P_RES IN OUT T_RESULTADO) IS
    V_ESTDO_CNTA_S CONSTANT VARCHAR2(1) := 'S';
  BEGIN
    INSERT INTO VLRES_DDAS
      (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO,
       VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION,
       VLD_ORGEN, VLD_NMRO_PGOS)
    SELECT P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V.VSN_RAM_CDGO, V.VSN_CNCPTO_VLOR, V.VSN_NMRO_SNSTRO,
           V.VSN_CDGO_AMPRO, 0,
           CASE WHEN EXISTS (SELECT 1 FROM VLRES_PRDCTO P
                              WHERE P.VPR_CDGO = V.VSN_CNCPTO_VLOR
                                AND P.VPR_ESTDO_CNTA = V_ESTDO_CNTA_S)
                THEN V.VSN_VLOR_CNSTTDO ELSE V.VSN_VLOR_AVSDO END,
           0, P_ENTRADA.P_USUARIO, SYSDATE, C_ORIGEN_DEUDA_GENERADA, C_NMRO_PGOS_FALTANTE
      FROM VLRES_SNSTROS V
     WHERE V.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND NOT EXISTS (SELECT 1 FROM VLRES_DDAS D
                        WHERE D.VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
                          AND D.VLD_FCHA_MRA    = P_CTX.FCHA_MRA
                          AND D.VLD_CNCPTO_VLOR = V.VSN_CNCPTO_VLOR);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_VALORES_DEUDA_FALTANTES;

  /*
   * RN-173-A, RN-173-B
   * Recuperacion mensual de un concepto tipo S con avisado mayor al constituido en aviso normal:
   * upsert del concepto base (VPR_VLOR_BSE) con liquidacion 02 y AMN_VLOR_FRA del aumento del concepto.
   * Si el concepto ya existia hace UPDATE y, si no hay fila, INSERT; si es nuevo hace INSERT directo.
   * Origen: POST-UPDATE (VSN), POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_UPSERT_RECUPERACION_MENSUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_IDX   PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON   T_CONCEPTO_CTX;
    V_DIF   NUMBER;
    V_FILAS PLS_INTEGER := 0;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-173-A', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    IF V_CON.TPO_VLOR <> C_TPO_VLOR_SINIESTRO OR NVL(V_CON.DRV_VLOR_AVSDO, 0) <= NVL(V_CON.DRV_VLOR_CNSTTDO, 0)
       OR P_CTX.AVISO_AUMENTO = 'S' OR P_CTX.SNA_DSCRPCION_ESTDO IS NOT NULL THEN
      RETURN;
    END IF;
    IF V_CON.VLOR_BSE IS NULL THEN
      PRC_SET_ERROR(C_ERR_SIN_RECUPERACION_MENSUAL,
                    'No Existe el Concepto de Recuperacion Mensual para ' || V_CON.DSCRPCION, 'RN-173-A', P_RES);
      RETURN;
    ELSIF NVL(V_CON.PRDOS, 0) <= 0 THEN
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'Los periodos deben ser mayores que cero', 'RN-173-B', P_RES);
      RETURN;
    END IF;
    V_DIF := NVL(V_CON.VSN_VLOR_AVSDO, 0) - NVL(V_CON.VSN_VLOR_CNSTTDO, 0);
    IF V_CON.EXISTE = 'S' THEN
      UPDATE VLRES_SNSTROS
         SET VSN_VLOR_AVSDO   = V_DIF,
             VSN_VLOR_CNSTTDO = V_DIF
       WHERE VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND VSN_CNCPTO_VLOR = V_CON.VLOR_BSE
         AND VSN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
         AND VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
         AND VSN_LQDCION     = C_LQDCION_VALOR;
      V_FILAS := SQL%ROWCOUNT;
    END IF;
    IF V_FILAS = 0 THEN
      INSERT INTO VLRES_SNSTROS
        (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO,
         VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS)
      VALUES
        (V_CON.VLOR_BSE, P_CTX.SNA_NMRO_SNSTRO, P_CTX.AMS_CDGO_AMPRO, P_CTX.SNA_RAM_CDGO, C_LQDCION_VALOR,
         V_DIF, V_DIF / V_CON.PRDOS, P_CTX.SNA_FCHA_AVSO, C_ESTDO_VALOR_INICIAL, P_ENTRADA.P_USUARIO,
         SYSDATE, V_CON.PRDOS);
    END IF;
    UPDATE AMNTOS_SNSTROS
       SET AMN_VLOR_FRA = V_DIF / V_CON.PRDOS
     WHERE AMN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND AMN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND AMN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
       AND AMN_FCHA_AMNTO  = P_CTX.FCHA_MRA
       AND AMN_CNCPTO      = V_CON.CNCPTO_VLOR;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_UPSERT_RECUPERACION_MENSUAL;

  /*
   * RN-174-A, RN-175
   * Los conceptos 01 y 02 se registran en AMNTOS_SNSTROS. Si hay dos valores distintos y distintos de cero
   * (VLOR1 y VLOR2) el aviso se marca de aumento y se inserta el aumento del mes 1 con VLOR2; con 2 periodos se
   * inserta tambien el mes 2 con VLOR1 - VLOR2. En otro caso se inserta una fila con constituido / periodos.
   * Origen: POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_AUMENTOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON T_CONCEPTO_CTX;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-174-A', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    IF V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
      RETURN;
    ELSIF NVL(V_CON.PRDOS, 0) <= 0 THEN
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'Los periodos deben ser mayores que cero', 'RN-175', P_RES);
      RETURN;
    END IF;
    IF V_CON.VLOR1 IS NOT NULL AND V_CON.VLOR2 IS NOT NULL AND V_CON.VLOR1 <> V_CON.VLOR2
       AND V_CON.VLOR1 <> 0 AND V_CON.VLOR2 <> 0 THEN
      P_CTX.SNA_DSCRPCION_ESTDO := C_DSCRPCION_AUMENTO;
      P_CTX.AVISO_AUMENTO       := 'S';
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA,
         AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)
      VALUES
        (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, P_CTX.AMS_CDGO_AMPRO, P_CTX.FCHA_MRA,
         P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_CON.CNCPTO_VLOR, V_CON.VLOR2, 0,
         P_ENTRADA.P_USUARIO, P_CTX.FCHA_MRA);
      IF V_CON.PRDOS = C_MAX_PERIODOS_INDEMNIZABLES THEN
        INSERT INTO AMNTOS_SNSTROS
          (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA,
           AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)
        VALUES
          (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, P_CTX.AMS_CDGO_AMPRO, ADD_MONTHS(P_CTX.FCHA_MRA, 1),
           P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_CON.CNCPTO_VLOR, V_CON.VLOR1 - V_CON.VLOR2, 0,
           P_ENTRADA.P_USUARIO, ADD_MONTHS(P_CTX.FCHA_MRA, 1));
      END IF;
    ELSE
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA,
         AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)
      VALUES
        (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, P_CTX.AMS_CDGO_AMPRO, P_CTX.FCHA_MRA,
         P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_CON.CNCPTO_VLOR,
         NVL(V_CON.VSN_VLOR_CNSTTDO, 0) / V_CON.PRDOS, 0, P_ENTRADA.P_USUARIO, P_CTX.FCHA_MRA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_AUMENTOS_CONCEPTO;

  /*
   * RN-176-A, RN-176-B
   * Cambio de avisado de un concepto 01 o 02: AMN_VLOR del aumento inicial = menor entre avisado y constituido
   * dividido por los periodos. Con aviso de aumento (marca A) borra ademas el aumento del mes siguiente.
   * No verifica filas afectadas (replica la forma).
   * Origen: POST-UPDATE (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                               P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON T_CONCEPTO_CTX;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-176-A', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    IF V_CON.CAMBIO_AVSDO <> 'S' OR V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
      RETURN;
    ELSIF NVL(V_CON.PRDOS, 0) <= 0 THEN
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'Los periodos deben ser mayores que cero', 'RN-176-B', P_RES);
      RETURN;
    END IF;
    UPDATE AMNTOS_SNSTROS
       SET AMN_VLOR = LEAST(NVL(V_CON.VSN_VLOR_AVSDO, 0), NVL(V_CON.VSN_VLOR_CNSTTDO, 0)) / V_CON.PRDOS
     WHERE AMN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND AMN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND AMN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
       AND AMN_FCHA_AMNTO  = P_CTX.FCHA_MRA
       AND AMN_CNCPTO      = V_CON.CNCPTO_VLOR;
    IF P_CTX.AVISO_AUMENTO = 'S' OR P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO THEN
      DELETE FROM AMNTOS_SNSTROS
       WHERE AMN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND AMN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
         AND AMN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
         AND AMN_FCHA_AMNTO  = ADD_MONTHS(P_CTX.FCHA_MRA, 1)
         AND AMN_CNCPTO      = V_CON.CNCPTO_VLOR;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO;

  /*
   * RN-177
   * Los conceptos RM01 y RM02 actualizan AMN_VLOR_FRA del aumento del canon (01) o de la cuota (02) en aviso normal.
   * Concepto existente: valor avisado. Concepto nuevo: avisado menos constituido.
   * Origen: POST-UPDATE (VSN), POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_RECUPERACION_RM(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_IDX   PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON   T_CONCEPTO_CTX;
    V_AUM   VARCHAR2(4);
    V_VALOR NUMBER;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-177', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    V_AUM := CASE V_CON.CNCPTO_VLOR WHEN C_CONCEPTO_RECUP_MENSUAL_CANON THEN C_CONCEPTO_CANON
                                    WHEN C_CONCEPTO_RECUP_MENSUAL_CUOTA THEN C_CONCEPTO_CUOTA END;
    IF V_AUM IS NULL OR P_CTX.AVISO_AUMENTO = 'S' OR P_CTX.SNA_DSCRPCION_ESTDO IS NOT NULL THEN
      RETURN;
    END IF;
    V_VALOR := CASE WHEN V_CON.EXISTE = 'S' THEN NVL(V_CON.VSN_VLOR_AVSDO, 0)
                    ELSE NVL(V_CON.VSN_VLOR_AVSDO, 0) - NVL(V_CON.VSN_VLOR_CNSTTDO, 0) END;
    UPDATE AMNTOS_SNSTROS
       SET AMN_VLOR_FRA = V_VALOR
     WHERE AMN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND AMN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND AMN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
       AND AMN_FCHA_AMNTO  = P_CTX.FCHA_MRA
       AND AMN_CNCPTO      = V_AUM;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_RECUPERACION_RM;

  /*
   * RN-179, RN-180
   * Registra el siniestro nuevo en SNSTROS_NUEVOS (un duplicado se ignora). Si el siniestro ya no tiene
   * conceptos 01 en VLRES_SNSTROS marca el registro como tipo R (recuperacion).
   * Origen: POST-INSERT (VSN), POST-UPDATE (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_REGISTRAR_SINIESTRO_NUEVO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_TIPO_NORMAL CONSTANT VARCHAR2(1) := 'S';
    V_TIPO_RECUP  CONSTANT VARCHAR2(1) := 'R';
    V_CONCEPTOS_01 NUMBER;
  BEGIN
    BEGIN
      INSERT INTO SNSTROS_NUEVOS
        (SNV_FCHA_PGO, SNA_NMRO_PLZA, SNV_NMRO_ITEM, SNV_FCHA_MRA, SNV_NMRO_SNSTRO, SNV_RAM_CDGO,
         SNV_CDGO_AMPRO, SNV_TIPO_SNSTRO, SNV_USRIO_CREACION, SNV_FCHA_CREACION)
      VALUES
        (P_CTX.FCHA_PGO, P_CTX.SNA_NMRO_PLZA, P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA,
         P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, C_AMPARO_BASICO, V_TIPO_NORMAL,
         P_ENTRADA.P_USUARIO, SYSDATE);
    EXCEPTION
      WHEN DUP_VAL_ON_INDEX THEN
        PRC_LOG('SNSTROS_NUEVOS', 'registro duplicado ignorado');
    END;
    SELECT COUNT(*)
      INTO V_CONCEPTOS_01
      FROM VLRES_SNSTROS
     WHERE VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = C_CONCEPTO_CANON;
    IF NVL(V_CONCEPTOS_01, 0) = 0 THEN
      UPDATE SNSTROS_NUEVOS
         SET SNV_TIPO_SNSTRO = V_TIPO_RECUP
       WHERE SNV_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_REGISTRAR_SINIESTRO_NUEVO;

  /*
   * RN-155-A, RN-155-B
   * Lee el responsable de cobro del aviso y el numero de alistamiento (tablas remotas) y actualiza
   * CARPETA_UBICACION con el usuario de entrada. Escribe en otra base dentro de la misma transaccion (D-06).
   * -- PENDIENTE: las columnas de las tablas remotas salen solo del codigo de la forma; un DBA debe confirmarlas.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_COPIAR_RESPONSABLE_COBRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_ID_RESPONSABLE   AVSOS_SNSTROS.SNA_NMROID_CBRDOR%TYPE;
    V_TIPO_RESPONSABLE AVSOS_SNSTROS.SNA_TPOID_CBRDOR%TYPE;
    V_ALISTAMIENTO     NUMBER;
  BEGIN
    SELECT A.SNA_NMROID_CBRDOR, A.SNA_TPOID_CBRDOR, OA.NUMERO_ALISTAMIENTO
      INTO V_ID_RESPONSABLE, V_TIPO_RESPONSABLE, V_ALISTAMIENTO
      FROM AVSOS_SNSTROS A
     INNER JOIN ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD DE
        ON DE.NUMERO_OBLIGACION = A.SNA_NMRO_ITEM
       AND DE.FECHA_INICIO_SINIESTRO = A.SNA_FCHA_SNSTRO
     INNER JOIN ADMSISA.OBLIGACIONES_ALISTAMIENTO@PSAI_PSAIJ.WORLD OA
        ON DE.SECUENCIA_DEUDA = OA.SECUENCIA_DEUDA
     WHERE A.SNA_NMRO_ITEM   = P_ENTRADA.P_NMRO_SLCTUD
       AND A.SNA_FCHA_SNSTRO = P_CTX.FCHA_MRA;
    UPDATE ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD
       SET TIPO_ID_RESPONSABLE  = V_TIPO_RESPONSABLE,
           ID_RESPONSABLE       = V_ID_RESPONSABLE,
           USUARIO_MODIFICACION = P_ENTRADA.P_USUARIO,
           FECHA_MODIFICACION   = SYSDATE
     WHERE NUMERO_ALISTAMIENTO = V_ALISTAMIENTO;
    PRC_AGREGAR_ADVERTENCIA(C_NTF_RESPONSABLE_COBRO_ACTUALIZADO, 'INFORMACION ACTUALIZADA', P_CTX);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(C_ERR_SINIESTRO_NO_EXISTE, 'No existe el siniestro', 'RN-155-A', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_LOG('RESPONSABLE_COBRO', 'mas de un alistamiento para la deuda');
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA, 'Error actualizando la ubicacion del siniestro',
                    'RN-155-B', P_RES);
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_COPIAR_RESPONSABLE_COBRO;

  /*
   * RN-237-A, RN-237-B, RN-238-A, RN-238-B
   * Lee la ciudad principal de PRMTROS e inserta la direccion de riesgo (tipo R) en DIRECCIONES con el primer
   * arrendatario principal; si no hay principal, con el primer inquilino. Principal usa los 6 primeros caracteres
   * de la referencia; inquilino usa la referencia completa. Un duplicado se ignora.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_TPO_NIT VARCHAR2(1);
    V_REGLA   VARCHAR2(10);
    V_REF     PRMTROS.PAR_RFRNCIA%TYPE;
    V_CODIGO  NUMBER;
    V_I       PLS_INTEGER;
  BEGIN
    IF P_CTX.REQUIERE_DIRECCION <> 'S' OR P_ENTRADA.P_DIRECCION_INMUEBLE IS NULL THEN
      RETURN;
    END IF;
    V_I := P_CTX.ARRENDATARIOS.FIRST;
    WHILE V_I IS NOT NULL AND V_TPO_NIT IS NULL LOOP
      IF P_CTX.ARRENDATARIOS(V_I).TPO_NIT = C_TPO_NIT_PRINCIPAL THEN
        V_TPO_NIT := C_TPO_NIT_PRINCIPAL;
      END IF;
      V_I := P_CTX.ARRENDATARIOS.NEXT(V_I);
    END LOOP;
    V_I := P_CTX.ARRENDATARIOS.FIRST;
    WHILE V_I IS NOT NULL AND V_TPO_NIT IS NULL LOOP
      IF P_CTX.ARRENDATARIOS(V_I).TPO_NIT = C_TPO_NIT_INQUILINO THEN
        V_TPO_NIT := C_TPO_NIT_INQUILINO;
      END IF;
      V_I := P_CTX.ARRENDATARIOS.NEXT(V_I);
    END LOOP;
    IF V_TPO_NIT IS NULL THEN
      RETURN;
    END IF;
    V_REGLA := CASE V_TPO_NIT WHEN C_TPO_NIT_PRINCIPAL THEN 'RN-237-A' ELSE 'RN-237-B' END;
    SELECT PAR_RFRNCIA
      INTO V_REF
      FROM PRMTROS
     WHERE PAR_MDLO         = C_PARAM_MODULO_CIUDAD
       AND PAR_CDGO         = C_PARAM_CODIGO_CIUDAD
       AND PAR_SUC_CDGO     = P_ENTRADA.P_CDGO_SUCURSAL
       AND PAR_SUC_CIA_CDGO = P_ENTRADA.P_CDGO_COMPANIA;
    V_CODIGO := CASE V_TPO_NIT WHEN C_TPO_NIT_PRINCIPAL THEN TO_NUMBER(RTRIM(SUBSTR(V_REF, 1, 6)))
                               ELSE TO_NUMBER(V_REF) END;
    INSERT INTO DIRECCIONES
      (DI_SOLICITUD, DI_TPO_DRCCION, DI_DIRECCION, DI_DIVPOL_CODIGO, DI_USRIO, DI_FCHA_MDFCCION)
    VALUES
      (P_ENTRADA.P_NMRO_SLCTUD, C_TPO_DIRECCION_RIESGO, P_ENTRADA.P_DIRECCION_INMUEBLE, V_CODIGO,
       P_ENTRADA.P_USUARIO, SYSDATE);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(C_ERR_PARAMETRO_CIUDAD, 'No Se Encontro el Parametro de Ciudad Principal',
                    V_REGLA, P_RES);
    WHEN DUP_VAL_ON_INDEX THEN
      PRC_LOG('DIRECCION_RIESGO', 'direccion duplicada ignorada');
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_DIRECCION_RIESGO;

  /*
   * RN-NEW-55, RN-239-B, RN-NEW-50
   * Asocia cada arrendatario del contexto a la deuda con INSERT en DDAS_ARRNDTRIOS (lista de columnas).
   * Si ningun arrendatario queda asociado, el siniestro no puede grabarse.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ASOCIAR_ARRENDATARIOS_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_I      PLS_INTEGER;
    V_NUMERO NUMBER;
    V_ARR    T_ARRENDATARIO_CONSULTA;
  BEGIN
    V_I := P_CTX.ARRENDATARIOS.FIRST;
    WHILE V_I IS NOT NULL LOOP
      V_ARR := P_CTX.ARRENDATARIOS(V_I);
      INSERT INTO DDAS_ARRNDTRIOS
        (DAR_NMRO_SLCTUD, DAR_FCHA_MRA, DAR_TPO_ARRNDTRIO, DAR_TPO_IDNTFCCION, DAR_NMRO_IDNTFCCION,
         DAR_NMRO_PLZA, DAR_CLSE_PLZA, DAR_RAM_CDGO)
      VALUES
        (P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_ARR.TPO_NIT, V_ARR.TPO_IDNTFCCION,
         V_ARR.NMRO_IDNTFCCION, P_CTX.SNA_NMRO_PLZA, P_CTX.SNA_CLSE_PLZA, P_CTX.SNA_RAM_CDGO);
      IF SQL%ROWCOUNT = 0 THEN
        PRC_SET_ERROR(C_ERR_PERSISTENCIA_ARRENDATARIOS, 'Error asociando los arrendatarios a la deuda',
                      'RN-NEW-55', P_RES);
        RETURN;
      END IF;
      P_CTX.ARRENDATARIOS_INSERTADOS := NVL(P_CTX.ARRENDATARIOS_INSERTADOS, 0) + 1;
      V_I := P_CTX.ARRENDATARIOS.NEXT(V_I);
    END LOOP;
    SELECT COUNT(*)
      INTO V_NUMERO
      FROM DDAS_ARRNDTRIOS
     WHERE DAR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DAR_FCHA_MRA    = P_CTX.FCHA_MRA;
    IF NVL(V_NUMERO, 0) = 0 THEN
      PRC_SET_ERROR(C_ERR_SIN_ARRENDATARIOS_DEUDA,
                    'No inserto registros en la tabla deudas de arrendatarios. Verificar Cargue.',
                    'RN-239-B', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ASOCIAR_ARRENDATARIOS_DEUDA;

  /*
   * RN-240-A, RN-240-B, RN-240-C
   * Pide la solicitud a archivo (area 14) en SLCTDES_ENVIAR_AREAS por cada arrendatario. Para arrendatarios
   * vigentes y de retiro solo si el numero de solicitud del arrendatario no es nulo; para los demas
   * (aprobados) se inserta sin comprobarlo, como la forma. Un duplicado se ignora.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_SOLICITAR_ARCHIVO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_ORIGEN_VIGENTE CONSTANT VARCHAR2(1) := 'V';
    V_ORIGEN_RETIRO  CONSTANT VARCHAR2(1) := 'R';
    V_I   PLS_INTEGER;
    V_ARR T_ARRENDATARIO_CONSULTA;
  BEGIN
    V_I := P_CTX.ARRENDATARIOS.FIRST;
    WHILE V_I IS NOT NULL LOOP
      V_ARR := P_CTX.ARRENDATARIOS(V_I);
      IF P_CTX.NMRO_SLCTUD_ARR IS NOT NULL OR NVL(V_ARR.ORIGEN, 'X') NOT IN (V_ORIGEN_VIGENTE, V_ORIGEN_RETIRO) THEN
        BEGIN
          INSERT INTO SLCTDES_ENVIAR_AREAS
            (SEA_CDGO_AREA, SEA_CIA_CDGO, SEA_NMRO_SLCTUD, SEA_USRIO_PIDE, SEA_USRIO, SEA_FCHA_ACTLZCION)
          VALUES
            (C_AREA_ARCHIVO, P_ENTRADA.P_CDGO_COMPANIA, P_CTX.NMRO_SLCTUD_ARR, P_ENTRADA.P_USUARIO,
             P_ENTRADA.P_USUARIO, SYSDATE);
        EXCEPTION
          WHEN DUP_VAL_ON_INDEX THEN
            PRC_LOG('ARCHIVO_SOLICITUD', 'peticion duplicada ignorada');
        END;
      END IF;
      V_I := P_CTX.ARRENDATARIOS.NEXT(V_I);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('ARCHIVO_SOLICITUD', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_ARRENDATARIOS,
                    'Error al hacer la peticion de la solicitud a archivo.', 'RN-240-A', P_RES);
  END PRC_SOLICITAR_ARCHIVO_SOLICITUD;

  /*
   * RN-162, RN-163
   * Si el vencimiento del limite de cobertura es menor o igual a la mora agrega la advertencia y objeta el
   * siniestro con PKG_OBJETAR_SUBSANAR.PRC_OBJETAR. Un mensaje de salida no nulo rechaza la operacion.
   * Origen: KEY-COMMIT (limites de cobertura)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_OBJETAR_POR_LIMITE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                   P_RES IN OUT T_RESULTADO) IS
    V_MENSAJE VARCHAR2(500);
  BEGIN
    IF P_CTX.FCHA_VNCMNTO_LIMITE IS NULL OR TRUNC(P_CTX.FCHA_VNCMNTO_LIMITE) > TRUNC(P_CTX.FCHA_MRA) THEN
      RETURN;
    END IF;
    PRC_AGREGAR_ADVERTENCIA(C_NTF_OBJETACION_COBERTURA,
                            'El siniestro quedara Objetado por Cobertura de Indemnizacion..  '
                            || TO_CHAR(P_CTX.FCHA_VNCMNTO_LIMITE, 'DD/MM/YYYY'), P_CTX);
    PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(P_ENTRADA.P_NMRO_SLCTUD, P_CTX.SNA_NMRO_SNSTRO, P_CTX.FCHA_MRA,
                                     C_AMPARO_BASICO, C_CNF_RAMO, P_CTX.SNA_ESTDO_SNSTRO, 0,
                                     C_PARAM_OBJECION_TIPO, C_PARAM_OBJECION_OBJETA, V_MENSAJE);
    IF V_MENSAJE IS NOT NULL THEN
      P_CTX.MSG_OBJECION := V_MENSAJE;
      PRC_LOG('OBJETAR', SUBSTR(V_MENSAJE, 1, 40));
      PRC_SET_ERROR(C_ERR_OBJECION, 'Error al Objetar el Siniestro.', 'RN-163', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('OBJETAR', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_OBJECION, 'Error al Objetar el Siniestro.', 'RN-163', P_RES);
  END PRC_OBJETAR_POR_LIMITE;

  /*
   * RN-167
   * Para polizas que generan reserva (tipo C) con valor de reserva distinto de cero invoca
   * PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA. Un mensaje de salida rechaza la operacion. Esa rutina hace
   * ROLLBACK propio: este paso va al final de la operacion (D-07).
   * Origen: KEY-COMMIT (reservas)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INGRESAR_RESERVA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                 P_RES IN OUT T_RESULTADO) IS
    V_MENSAJE VARCHAR2(500);
  BEGIN
    IF P_CTX.TIPO_POLIZA <> C_TPO_POLIZA_RESERVA OR NVL(P_CTX.VLOR_RESERVA, 0) = 0 THEN
      RETURN;
    END IF;
    PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO,
                                           P_CTX.VLOR_RESERVA, V_MENSAJE);
    IF V_MENSAJE IS NOT NULL THEN
      P_CTX.MSG_RESERVA := V_MENSAJE;
      PRC_LOG('RESERVA', SUBSTR(V_MENSAJE, 1, 40));
      PRC_SET_ERROR(C_ERR_RESERVA, 'Error al Ingresar Reserva del Siniestro. '
                    || SUBSTR(V_MENSAJE, 1, 300) || ' No Se Crea Siniestro.', 'RN-167', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('RESERVA', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_RESERVA, 'Error al Ingresar Reserva del Siniestro. No Se Crea Siniestro.',
                    'RN-167', P_RES);
  END PRC_INGRESAR_RESERVA;

  /*
   * RN-174-B
   * Tras insertar un concepto 01 o 02 invoca la generacion de liquidacion del paquete de liquidacion,
   * dueno de esa logica (DA-01), con P_CONFIRMAR FALSE. Cualquier rechazo o error se devuelve generico.
   * -- PENDIENTE: el brief no declara los campos de PKG_LQDCN_SNSTROS.T_ENTRADA; asignarlos cuando se publique su especificacion.
   * Origen: POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INVOCAR_LIQUIDACION_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_IDX    PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_ENT_LQ PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_RES_LQ PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-174-B', P_RES);
      RETURN;
    ELSIF P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
      RETURN;
    END IF;
    -- Como el POST-INSERT de VSN de la forma: solo se liquida un periodo con fecha desde y valor positivo.
    -- Un canon o cuota digitados sin periodos se registran sin liquidacion (DA-35, D-15).
    IF NOT ((P_CTX.CONCEPTOS(V_IDX).FCHA_DSDE1 IS NOT NULL AND NVL(P_CTX.CONCEPTOS(V_IDX).VLOR1, 0) > 0)
            OR (P_CTX.CONCEPTOS(V_IDX).FCHA_DSDE2 IS NOT NULL AND NVL(P_CTX.CONCEPTOS(V_IDX).VLOR2, 0) > 0)) THEN
      PRC_LOG('LIQ_ALTA', 'sin periodos: no se liquida ' || P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR);
      RETURN;
    END IF;
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    IF P_RES.CODIGO <> C_OK THEN
      RETURN;
    END IF;
    V_ENT_LQ := G_ENTRADA_LIQUIDACION; -- entrada armada (DA-30, D-9)
    PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                              P_RESULTADO => V_RES_LQ);
    IF V_RES_LQ.CODIGO <> C_OK THEN
      PRC_LOG('LIQ_ALTA', 'rechazo ' || V_RES_LQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en la generacion de la liquidacion', 'RN-174-B', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('LIQ_ALTA', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en la generacion de la liquidacion', 'RN-174-B', P_RES);
  END PRC_INVOCAR_LIQUIDACION_ALTA;

  /*
   * RN-NEW-91
   * Cambio de avisado de un concepto 01 o 02: con aviso de aumento invoca PRC_CAMBIAR_LIQUIDACION y luego
   * PRC_CAMBIAR_SEGURO (D-13); en otro caso invoca PRC_GENERAR_LIQUIDACION. Todas con P_CONFIRMAR FALSE.
   * Envia el valor avisado previo del concepto (D-19).
   * -- PENDIENTE: el brief no declara los demas campos de PKG_LQDCN_SNSTROS.T_ENTRADA.
   * Origen: POST-UPDATE (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INVOCAR_LIQUIDACION_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_IDX    PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON    T_CONCEPTO_CTX;
    V_ENT_LQ PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_RES_LQ PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-NEW-91', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    IF V_CON.CAMBIO_AVSDO <> 'S' OR V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
      RETURN;
    END IF;
    -- Igual que en el alta (DA-35): sin un periodo con fecha desde y valor positivo no se liquida (DA-37, D-21).
    IF NOT ((V_CON.FCHA_DSDE1 IS NOT NULL AND NVL(V_CON.VLOR1, 0) > 0)
            OR (V_CON.FCHA_DSDE2 IS NOT NULL AND NVL(V_CON.VLOR2, 0) > 0)) THEN
      PRC_LOG('LIQ_CAMBIO', 'sin periodos: no se liquida ' || V_CON.CNCPTO_VLOR);
      RETURN;
    END IF;
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    IF P_RES.CODIGO <> C_OK THEN
      RETURN;
    END IF;
    V_ENT_LQ := G_ENTRADA_LIQUIDACION; -- entrada armada (DA-30, D-9)
    V_ENT_LQ.P_VLOR_AVSDO_PREVIO := V_CON.VLOR_AVSDO_PREVIO;
    IF P_CTX.AVISO_AUMENTO = 'S' OR P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO THEN
      PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                                P_RESULTADO => V_RES_LQ);
      IF V_RES_LQ.CODIGO = C_OK THEN
        PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                             P_RESULTADO => V_RES_LQ);
      END IF;
    ELSE
      PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                                P_RESULTADO => V_RES_LQ);
    END IF;
    IF V_RES_LQ.CODIGO <> C_OK THEN
      PRC_LOG('LIQ_CAMBIO', 'rechazo ' || V_RES_LQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en el cambio de la liquidacion', 'RN-NEW-91', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('LIQ_CAMBIO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en el cambio de la liquidacion', 'RN-NEW-91', P_RES);
  END PRC_INVOCAR_LIQUIDACION_CAMBIO;

  /*
   * RN-NEW-102
   * Antes de generar la deuda invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA (P_CONFIRMAR FALSE).
   * VALIDA_CNCPTO_SIN no se invoca (DA-06).
   * -- PENDIENTE: el brief no declara los campos de PKG_LQDCN_SNSTROS.T_ENTRADA.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INVOCAR_VALIDAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_ENT_LQ PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_RES_LQ PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    IF P_RES.CODIGO <> C_OK THEN
      RETURN;
    END IF;
    V_ENT_LQ := G_ENTRADA_LIQUIDACION; -- entrada armada (DA-30, D-9)
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                        P_RESULTADO => V_RES_LQ);
    IF V_RES_LQ.CODIGO <> C_OK THEN
      PRC_LOG('VALIDAR_CUOTA', 'rechazo ' || V_RES_LQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en la validacion de la cuota', 'RN-NEW-102', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('VALIDAR_CUOTA', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en la validacion de la cuota', 'RN-NEW-102', P_RES);
  END PRC_INVOCAR_VALIDAR_CUOTA;

  /*
   * RN-229
   * Despues de borrar la fila del concepto invoca PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO, que
   * limpia aumentos, liquidaciones y el concepto base de recuperacion (P_CONFIRMAR FALSE).
   * -- PENDIENTE: el brief no declara los campos de PKG_LQDCN_SNSTROS.T_ENTRADA.
   * Origen: POST-DELETE (VSN), PR_BORRA_VALOR
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INVOCAR_BORRADO_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_ENT_LQ PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_RES_LQ PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    IF P_RES.CODIGO <> C_OK THEN
      RETURN;
    END IF;
    V_ENT_LQ := G_ENTRADA_LIQUIDACION; -- entrada armada (DA-30, D-9)
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                                      P_RESULTADO => V_RES_LQ);
    IF V_RES_LQ.CODIGO <> C_OK THEN
      PRC_LOG('BORRADO_LIQ', 'rechazo ' || V_RES_LQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error al borrar la liquidacion del concepto', 'RN-229', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('BORRADO_LIQ', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error al borrar la liquidacion del concepto', 'RN-229', P_RES);
  END PRC_INVOCAR_BORRADO_LIQUIDACION;
