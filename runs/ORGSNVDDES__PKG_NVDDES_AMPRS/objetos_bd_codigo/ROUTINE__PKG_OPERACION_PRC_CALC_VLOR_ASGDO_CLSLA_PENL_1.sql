-- Packages/PKG_OPERACION.pkb, líneas 16840-16919
 16840|   PROCEDURE PRC_CALC_VLOR_ASGDO_CLSLA_PENL(L_AMPARO         IN AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE,
 16841|                                            L_DSTNO_INMBLE   IN SLCTDES_ESTDIOS.SES_DSTNO_INMBLE%TYPE,
 16842|                                            L_PARAMETRO_IVA  IN PLZAS.POL_TPOPLZA%TYPE,
 16843|                                            L_SOLICITUD      IN RSGOS_VGNTES_AVLOR.RVL_NMRO_ITEM%TYPE,
 16844|                                            L_RAMO           IN RSGOS_VGNTES_AVLOR.RVL_RAM_CDGO%TYPE,
 16845|                                            L_VLOR_ASEGURADO OUT RSGOS_VGNTES_AVLOR.RVL_VLOR%TYPE,
 16846|                                            L_MENSAJE        OUT VARCHAR2) IS
 16847| 
 16848|     V_VALOR_CANON       RSGOS_VGNTES_AVLOR.RVL_VLOR%TYPE;
 16849|     V_AMPARO            AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE;
 16850|     V_FACTOR            AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE;
 16851|     V_VALOR_NETO        RSGOS_VGNTES_AVLOR.RVL_VLOR%TYPE;
 16852| 
 16853| 
 16854|   BEGIN
 16855| 
 16856|     L_VLOR_ASEGURADO    := 0;
 16857|     V_VALOR_CANON       := 0;
 16858|     V_VALOR_NETO        := 0;
 16859|     V_FACTOR            := 2; --- Valor a Multiplicar el Canon
 16860|  
 16861|     
 16862| 
 16863|     -- CONFIRMA QUE LA TARIFACION SE REALICE POR SAI
 16864|     BEGIN
 16865|       SELECT APR_CDGO_AMPRO
 16866|         INTO V_AMPARO
 16867|         FROM AMPROS_PRDCTO
 16868|        WHERE APR_TRFCION_EXTRNA = 'N'
 16869|          AND APR_CDGO_AMPRO = L_AMPARO;
 16870|     EXCEPTION
 16871|       WHEN OTHERS THEN
 16872|         L_MENSAJE := 'Error en consulta del amparo..' || SQLERRM;
 16873|     END;
 16874| 
 16875|     BEGIN
 16876|       -- EXTRAE EL VALOR DEL CANON COMO REFERENCIA.
 16877|       SELECT SUM(R.RVL_VLOR)
 16878|         INTO V_VALOR_CANON
 16879|         FROM RSGOS_VGNTES_AVLOR R
 16880|        WHERE R.RVL_NMRO_ITEM = L_SOLICITUD
 16881|          AND R.RVL_CDGO_AMPRO = '01'
 16882|          AND R.RVL_RAM_CDGO = L_RAMO
 16883|          AND R.RVL_CNCPTO_VLOR = '01';
 16884|     EXCEPTION
 16885|       WHEN OTHERS THEN
 16886|         V_VALOR_CANON := 0;
 16887|     END;  
 16888|       
 16889|       
 16890| 
 16891| 
 16892|   
 16893| 
 16894|    
 16895| 
 16896|     -- SI EL DESTINO INMUEBLE ES "VIVIENDA" O "COMERCIAL"
 16897|     
 16898|     IF L_DSTNO_INMBLE = 'V' THEN
 16899|       -- Valor asegurado para destino Vivienda: Valor calculado en pesos: (valor del canon asegurado x 2)
 16900|       L_VLOR_ASEGURADO := V_VALOR_CANON * V_FACTOR;
 16901| 
 16902|     ELSIF L_DSTNO_INMBLE = 'C' THEN
 16903| 
 16904|       IF L_PARAMETRO_IVA = 'S' THEN
 16905|       
 16906|        -- Calcula y Retorna el valor sin iva
 16907|          PKG_OPERACION.PRC_CALC_VLR_NETO_SIN_IVA(L_IVA=>PKG_OPERACION.FUN_VALOR_IVA,L_VALOR=>V_VALOR_CANON,L_RESULTADO=>V_VALOR_NETO);   
 16908|         
 16909|       
 16910|        --  Valor asegurado para destino Comercio SI incluye IVA: Valor calculado en pesos: ((valor del canon asegurado / 1.(valor del IVA actual) X2)
 16911|         L_VLOR_ASEGURADO := ROUND((V_VALOR_NETO) * V_FACTOR,0);
 16912|       ELSE
 16913|         -- Valor asegurado para destino Comercio si NO incluye IVA: Valor calculado en pesos: (valor del canon asegurado x 2)
 16914|         L_VLOR_ASEGURADO := V_VALOR_CANON * V_FACTOR;
 16915|       END IF;
 16916| 
 16917|     END IF;
 16918|     
 16919|    END  PRC_CALC_VLOR_ASGDO_CLSLA_PENL;
