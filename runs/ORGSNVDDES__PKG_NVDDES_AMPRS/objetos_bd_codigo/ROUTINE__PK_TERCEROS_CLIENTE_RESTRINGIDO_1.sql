-- Packages/PK_TERCEROS.pkb, líneas 818-919
   818|    procedure CLIENTE_RESTRINGIDO (P_TIPO_IDEN IN VARCHAR2,
   819|                                   P_IDENT IN NUMBER,
   820|                                   P_ESTA OUT VARCHAR2,
   821|                                   P_TIPO_RES  OUT GT_RESTRING.P_FUENTERES%TYPE,
   822|                                   P_MENSAJE_MOTIVO OUT VARCHAR2,
   823|                                   P_MODULO IN VARCHAR2,
   824|                                   P_OPERACION IN VARCHAR2,
   825|                                   P_INSERTAR IN VARCHAR2)
   826|    IS
   827|     ip_datostercero_w    PKG_WS_TERCEROS.T_WS_DATOSTERCERO_W; --el tercero a consultar
   828|     op_inf_respuesta_w   PKG_WS_TERCEROS.t_ws_inftercero_restrictivo_w; --rta
   829|     ip_proceso_w         PKG_WS_TERCEROS.sim_typ_proceso_w; --datos de la peticion
   830|     ex_error_prc_interno EXCEPTION;
   831|    BEGIN
   832|     P_ESTA := '0';
   833|     ip_datostercero_w.p_tipo_documento := P_TIPO_IDEN;
   834|     ip_datostercero_w.p_numero_documento := P_IDENT;
   835| 
   836|     ip_proceso_w.p_modulo := null;
   837|     ip_proceso_w.p_sistema_origen := 9050;
   838|     ip_proceso_w.p_info2 := 5;--tipo de movimiento
   839|     ip_proceso_w.p_cod_usr := user;
   840|     ip_proceso_w.p_info1 := 'N'; --es bancaseguros
   841|     ip_proceso_w.p_info3 := 'S';
   842| 
   843|     BEGIN
   844|         PKG_WS_TERCEROS.PRC_CONSULTABLES_WRAPPER(ip_datostercero_w, op_inf_respuesta_w, ip_proceso_w);
   845| 
   846|         --RTA: op_inf_respuesta_w
   847|         IF NVL(op_inf_respuesta_w.p_sqlerr,0) <> 0 THEN
   848|             --ERROR Y EL MSG ES: op_inf_respuesta_w.p_sqlerrm
   849|             RAISE ex_error_prc_interno;
   850|         ELSE    --OK
   851|            IF NVL(P_MODULO,'NULL') <> 'RSTDOS' THEN -- JRIO 13/06/2019 MANTIS-75295 Cliente Restringido Forma de Resultados 
   852|                --op_inf_respuesta_w.codigo : Es el tipo de decisi�n (1y2 bloqueo, 3 no bloqueo con advertencia y 4 no bloqueo)
   853|                --op_inf_respuesta_w.valor := descripcion del codigo de bloqueo
   854|                --op_inf_respuesta_w.p_msj_usuario := mensaje para el usuario
   855| 
   856|                -- GCHL para la salida de 032019, nada debe generar restricciones, solo mensajes informativos, entonces
   857|                -- por el momento el P_ESTA que es el que se devuelve a las formas se va a dejar = 2 para los bloqueos y listo.
   858|                IF op_inf_respuesta_w.codigo IN (1,2) THEN --Si hay un bloqueo
   859|                    --P_ESTA := '1'; nada se puede bloquear en la operaci�n.
   860|                    P_ESTA := '2';
   861|                    P_MENSAJE_MOTIVO := op_inf_respuesta_w.valor||' '||P_IDENT||': '||op_inf_respuesta_w.p_msj_usuario;
   862| 
   863|                    IF P_INSERTAR = 'S' THEN
   864|                        -- INSERTA EN EL LOG DE AUDITORIA
   865|                        BEGIN
   866|                            INSERT INTO AUDITORIA_RESTRING
   867|                            VALUES(P_IDENT,P_TIPO_IDEN,op_inf_respuesta_w.codigo,NVL(P_OPERACION,'P'),USER,SYSDATE);
   868|                            IF SQL%NOTFOUND THEN
   869|                                RAISE_APPLICATION_ERROR(-20503,'Error insertando la auditor�a de restringidos '||sqlerrm);
   870|                            END IF;
   871|                        EXCEPTION
   872|                            WHEN OTHERS THEN
   873|                                RAISE_APPLICATION_ERROR(-20507,'Error insertando la auditor�a de restringidos '||sqlerrm);
   874|                        END;
   875|                    END IF;
   876|                ELSIF op_inf_respuesta_w.codigo IN (3) THEN --no bloqueo pero msg informativo
   877|                    P_ESTA := '2';
   878|                    P_MENSAJE_MOTIVO := op_inf_respuesta_w.valor||' '||P_IDENT||': '||op_inf_respuesta_w.p_msj_usuario;
   879|                ELSE  -- si el codigo es 0, no genere bloqueo...
   880|                    P_ESTA := '5';
   881|                    P_MENSAJE_MOTIVO := null;--op_inf_respuesta_w.valor||' '||P_IDENT||': '||op_inf_respuesta_w.p_msj_usuario;                   
   882|                END IF;
   883|             ELSE
   884|                -- JRIO 13/06/2019 MANTIS-75295 Cliente Restringido Forma de Resultados
   885|                IF op_inf_respuesta_w.codigo IN (1,2) THEN --Si hay un bloqueo
   886|                    P_ESTA := '1'; 
   887|                    P_MENSAJE_MOTIVO := op_inf_respuesta_w.valor||' '||P_IDENT||': '||op_inf_respuesta_w.p_msj_usuario;
   888| 
   889|                    IF P_INSERTAR = 'S' THEN
   890|                        -- INSERTA EN EL LOG DE AUDITORIA
   891|                        BEGIN
   892|                            INSERT INTO AUDITORIA_RESTRING
   893|                            VALUES(P_IDENT,P_TIPO_IDEN,op_inf_respuesta_w.codigo,NVL(P_OPERACION,'P'),USER,SYSDATE);
   894|                            IF SQL%NOTFOUND THEN
   895|                                RAISE_APPLICATION_ERROR(-20503,'Error insertando la auditor�a de restringidos '||sqlerrm);
   896|                            END IF;
   897|                        EXCEPTION
   898|                            WHEN OTHERS THEN
   899|                                RAISE_APPLICATION_ERROR(-20507,'Error insertando la auditor�a de restringidos '||sqlerrm);
   900|                        END;
   901|                    END IF;
   902|                ELSIF op_inf_respuesta_w.codigo IN (3) THEN --no bloqueo pero msg informativo
   903|                    P_ESTA := '2';
   904|                    P_MENSAJE_MOTIVO := op_inf_respuesta_w.valor||' '||P_IDENT||': '||op_inf_respuesta_w.p_msj_usuario;
   905|                ELSE -- si el codigo es 0, no genere bloqueo...
   906|                  P_ESTA := '5';
   907|                  P_MENSAJE_MOTIVO := null;--op_inf_respuesta_w.valor||' '||P_IDENT||': '||op_inf_respuesta_w.p_msj_usuario;                 
   908|                END IF;
   909|                --FIN JRIO 13/06/2019 MANTIS-75295 Cliente Restringido Forma de Resultados
   910|             END IF;
   911|         END IF;
   912|         P_TIPO_RES := 0;
   913|     EXCEPTION
   914|         WHEN ex_error_prc_interno THEN
   915|             RAISE_APPLICATION_ERROR(-20502,'Error consultando si el cliente es cliente restringido '||SQLERRM);
   916|         WHEN OTHERS THEN
   917|             RAISE_APPLICATION_ERROR(-20501,'Error consultando si el cliente es cliente restringido '||SQLERRM);
   918|     END;
   919|   END CLIENTE_RESTRINGIDO;
