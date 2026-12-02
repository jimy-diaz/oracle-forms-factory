-- Packages/PKG_DETALLE_OPERACION.pkb, líneas 5674-5846
  5674|   PROCEDURE CREAR_DATOS_CONTRATO(P_SOLICITUD     RSGOS_VGNTES.RVI_NMRO_ITEM%TYPE,
  5675|                                  P_POLIZA        RSGOS_VGNTES.RVI_NMRO_PLZA%TYPE,
  5676|                                  P_CLASE         RSGOS_VGNTES.RVI_CLSE_PLZA%TYPE,
  5677|                                  P_RAMO          RSGOS_VGNTES.RVI_RAM_CDGO%TYPE,
  5678|                                  P_CONCEPTO      RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR%TYPE,
  5679|                                  P_DESTINO       SLCTDES_ESTDIOS.SES_DSTNO_INMBLE%TYPE,
  5680|                                  P_FECHA_INICIO  DATE,
  5681|                                  P_TIPO_AUMENTO  VARCHAR2,
  5682|                                  P_PORCENTAJE    NUMBER,
  5683|                                  P_IVA_COMERCIAL VARCHAR2) IS
  5684| 
  5685|     V_AUMENTO       NUMBER;
  5686|     V_VALOR_CANON   NUMBER;
  5687|     V_VALOR_CUOTA   NUMBER;
  5688|     V_SECUENCIA_CON NUMBER;
  5689|     V_PORCENTAJE    NUMBER;
  5690|     V_FECHA_INICIO  DATE;
  5691| 
  5692|   BEGIN
  5693| 
  5694|     IF P_DESTINO = 'C' THEN
  5695| 
  5696|       IF NVL(P_PORCENTAJE, 0) = 0 THEN
  5697|         V_PORCENTAJE := 100;
  5698|       ELSE
  5699|         V_PORCENTAJE := P_PORCENTAJE;
  5700|       END IF;
  5701| 
  5702|       IF P_CONCEPTO = '01' THEN
  5703| 
  5704|         V_FECHA_INICIO := FECHA_INGRESO_SEG(P_SOLICITUD,
  5705|                                             P_POLIZA,
  5706|                                             P_CLASE,
  5707|                                             P_RAMO,
  5708|                                             '01');
  5709|         V_VALOR_CANON  := NVL(FUN_VALOR_INGRESO(P_SOLICITUD, '01', '01'), 0);
  5710|         SELECT SEQ_CONTRATOS.NEXTVAL INTO V_SECUENCIA_CON FROM DUAL;
  5711| 
  5712|         INSERT INTO DATOS_CONTRATOS
  5713|           (secuencia_contrato,
  5714|            solicitud,
  5715|            poliza,
  5716|            clase,
  5717|            ramo,
  5718|            fecha_inicio_contrato,
  5719|            periodo_inicial,
  5720|            periodo_porroga,
  5721|            canon_inicial,
  5722|            tipo_aumento_canon,
  5723|            monto_aumento_canon,
  5724|            usuario_creacion,
  5725|            fecha_creacion,
  5726|            cuota_inicial,
  5727|            tipo_aumento_cuota,
  5728|            monto_aumento_cuota,
  5729|            fecha_inicio_cuota,
  5730|            usuario_modificacion,
  5731|            fecha_modificacion,
  5732|            INCLUYE_IVA_COMERCIAL,
  5733|            DATOS_REALES)
  5734|         VALUES
  5735|           (V_SECUENCIA_CON,
  5736|            P_SOLICITUD,
  5737|            P_POLIZA,
  5738|            P_CLASE,
  5739|            P_RAMO,
  5740|            V_FECHA_INICIO,
  5741|            12,
  5742|            12,
  5743|            V_VALOR_CANON,
  5744|            P_TIPO_AUMENTO,
  5745|            V_PORCENTAJE,
  5746|            USER,
  5747|            SYSDATE,
  5748|            0,
  5749|            P_TIPO_AUMENTO,
  5750|            V_PORCENTAJE,
  5751|            V_FECHA_INICIO,
  5752|            NULL,
  5753|            NULL,
  5754|            P_IVA_COMERCIAL,
  5755|            'S');
  5756| 
  5757|         METODO_AUMENTOS_CONTRATO(P_SOLICITUD, P_CONCEPTO);
  5758|       ELSE
  5759| 
  5760|         V_VALOR_CUOTA := NVL(FUN_VALOR_INGRESO(P_SOLICITUD, '01', '02'), 0);
  5761|         UPDATE DATOS_CONTRATOS D
  5762|            SET CUOTA_INICIAL = V_VALOR_CUOTA
  5763|          WHERE D.SOLICITUD = P_SOLICITUD;
  5764|         METODO_AUMENTOS_CONTRATO(P_SOLICITUD, P_CONCEPTO);
  5765| 
  5766|       END IF;
  5767| 
  5768|     ELSE
  5769| 
  5770|       IF P_CONCEPTO = '01' THEN
  5771| 
  5772|         SELECT SEQ_CONTRATOS.NEXTVAL INTO V_SECUENCIA_CON FROM DUAL;
  5773| 
  5774|         V_FECHA_INICIO := FECHA_INGRESO_SEG(P_SOLICITUD,
  5775|                                             P_POLIZA,
  5776|                                             P_CLASE,
  5777|                                             P_RAMO,
  5778|                                             '01');
  5779|         V_VALOR_CANON  := NVL(FUN_VALOR_INGRESO(P_SOLICITUD, '01', '01'), 0);
  5780|         V_VALOR_CUOTA  := NVL(FUN_VALOR_INGRESO(P_SOLICITUD, '01', '02'), 0);
  5781| 
  5782|         INSERT INTO DATOS_CONTRATOS
  5783|           (secuencia_contrato,
  5784|            solicitud,
  5785|            poliza,
  5786|            clase,
  5787|            ramo,
  5788|            fecha_inicio_contrato,
  5789|            periodo_inicial,
  5790|            periodo_porroga,
  5791|            canon_inicial,
  5792|            tipo_aumento_canon,
  5793|            monto_aumento_canon,
  5794|            usuario_creacion,
  5795|            fecha_creacion,
  5796|            cuota_inicial,
  5797|            tipo_aumento_cuota,
  5798|            monto_aumento_cuota,
  5799|            fecha_inicio_cuota,
  5800|            usuario_modificacion,
  5801|            fecha_modificacion,
  5802|            INCLUYE_IVA_COMERCIAL,
  5803|            DATOS_REALES)
  5804|         VALUES
  5805|           (V_SECUENCIA_CON,
  5806|            P_SOLICITUD,
  5807|            P_POLIZA,
  5808|            P_CLASE,
  5809|            P_RAMO,
  5810|            V_FECHA_INICIO,
  5811|            12,
  5812|            12,
  5813|            V_VALOR_CANON,
  5814|            1,
  5815|            100,
  5816|            USER,
  5817|            SYSDATE,
  5818|            0,
  5819|            1,
  5820|            100,
  5821|            V_FECHA_INICIO,
  5822|            NULL,
  5823|            NULL,
  5824|            'N',
  5825|            'S');
  5826| 
  5827|         METODO_AUMENTOS_CONTRATO(P_SOLICITUD, P_CONCEPTO);
  5828| 
  5829|       ELSE
  5830| 
  5831|         V_VALOR_CUOTA := NVL(FUN_VALOR_INGRESO(P_SOLICITUD, '01', '02'), 0);
  5832|         UPDATE DATOS_CONTRATOS D
  5833|            SET CUOTA_INICIAL = V_VALOR_CUOTA
  5834|          WHERE D.SOLICITUD = P_SOLICITUD;
  5835| 
  5836|         METODO_AUMENTOS_CONTRATO(P_SOLICITUD, P_CONCEPTO);
  5837| 
  5838|       END IF;
  5839| 
  5840|     END IF;
  5841|   EXCEPTION
  5842|     WHEN OTHERS THEN
  5843|       RAISE_APPLICATION_ERROR(-20501,
  5844|                               'Error en el ingreso de datos del contrato ' ||
  5845|                               SQLERRM);
  5846|   END;
