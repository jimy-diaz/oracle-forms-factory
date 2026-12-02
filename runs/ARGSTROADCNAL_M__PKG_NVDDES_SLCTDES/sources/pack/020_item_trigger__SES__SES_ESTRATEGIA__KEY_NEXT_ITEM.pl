-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L2181-L2190 | KEY-NEXT-ITEM (SES.SES_ESTRATEGIA)
/* Req. 17094 */
-- INICIO
SELECT substr(rv_meaning,1,30)
  INTO :ses.destrategia
  FROM CG_REF_CODES
 WHERE rv_domain = 'ESTRATEGIA'
   AND rv_low_value = :ses.ses_estrategia;
NEXT_ITEM;
-- FIN
