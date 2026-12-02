-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L69-L220 | PRE99FORM
DEFAULT_VALUE('','GLOBAL.USUARIO');
DEFAULT_VALUE('','GLOBAL.PRS_NMRO_IDNTFCCION');
DEFAULT_VALUE('','GLOBAL.PRS_TPO_IDNTFCCION');
DEFAULT_VALUE('','GLOBAL.PRS_NMBRE');
DEFAULT_VALUE('','GLOBAL.DAR_TPO_ARRNDTRIO');
DEFAULT_VALUE('','GLOBAL.SEQ_INVESA');
DEFAULT_VALUE('42','GLOBAL.CDGO_CIA_INVSA');
DEFAULT_VALUE('N','GLOBAL.CG$QUERY_MODE');
DEFAULT_VALUE('','GLOBAL.P_IMPRESORA_I');
DEFAULT_VALUE('','GLOBAL.P_OFICINA'); 
DEFAULT_VALUE('','GLOBAL.P_CIUDAD');
DEFAULT_VALUE('','GLOBAL.P_CUENTA');
DEFAULT_VALUE('','GLOBAL.P_BANCO');
DEFAULT_VALUE('','GLOBAL.P_CTABCO');
:GLOBAL.CDGO_CIA_INVSA := '42';


BEGIN
    SELECT CNT_CMPNIA_TRNDOR
      INTO :PARAMETER.P_CIA_TRO42
      FROM CNVRSION_TRNDOR
     WHERE CNT_CMPNIA     = :GLOBAL.CDGO_CIA_INVSA
       AND CNT_SCRSAL     = :PARAMETER.P_CODIGO_SUCURSAL 
       AND CNT_CLSE_ASNTO = 'RAR';
   EXCEPTION 
      WHEN OTHERS THEN 
         MOSTRAR_MENSAJE('Error al Recuperar el Parametro Agencia en la tabla<<CNVRSION_TRNDOR>> para la compañia LIBERTADOR.','I',TRUE);
END ;


/*BEGIN

  DECLARE
    curr_value VARCHAR2(50) := :PARAMETER.P_CODIGO_SUCURSAL || :GLOBAL.CDGO_CIA_INVSA;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value                   
     ,:GLOBAL.SEQ_INVESA   
     ,'SECUENCIA'        ); 
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
       MOSTRAR_MENSAJE('No existe la secuencia para recibos de caja INVESA. ','I',TRUE);
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;  

BEGIN
  DECLARE
    curr_value VARCHAR2(50) := :PARAMETER.P_CODIGO_SUCURSAL || :GLOBAL.CDGO_CIA_INVSA;
BEGIN
    tool_env.getvar('IMPRESORA',:GLOBAL.P_IMPRESORA_I);    
    IF :GLOBAL.P_IMPRESORA_I IS NULL THEN
       BEGIN
          CGDV$CHK_CHAR_REF_CODES(
             curr_value                   
             ,:GLOBAL.P_IMPRESORA_I   
             ,'IMPRESORAS'        ); 
       EXCEPTION
       WHEN NO_DATA_FOUND THEN
          :GLOBAL.P_IMPRESORA_I  := NULL;
          MOSTRAR_MENSAJE('Error al Recuperar la impresora de INVESA. ','I',TRUE);
       WHEN OTHERS THEN
          CGTE$OTHER_EXCEPTIONS;
       END;
    ELSE
       :GLOBAL.P_IMPRESORA_I := SUBSTR(:GLOBAL.P_IMPRESORA_I,1,INSTR(:GLOBAL.P_IMPRESORA_I,';',1,1) - 1);
       IF NVL(LENGTH(:GLOBAL.P_IMPRESORA_I),0) = 0 THEN
          MOSTRAR_MENSAJE('Error al Recuperar la impresora de INVESA. ','I',TRUE);
       END IF;
    END IF;
END;
END;  

BEGIN
   SELECT PAR_RFRNCIA  INTO :GLOBAL.P_OFICINA    
      FROM PRMTROS
      WHERE PAR_MDLO = '6'
         AND PAR_CDGO = '2'
         AND PAR_SUC_CDGO     = :PARAMETER.P_CODIGO_SUCURSAL
         AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA;
EXCEPTION
   WHEN Others THEN
      MOSTRAR_MENSAJE('No Se Encontro el Parametro de Oficina Principal','E',TRUE);
END;

BEGIN
   SELECT PAR_RFRNCIA  INTO :GLOBAL.P_CIUDAD
      FROM PRMTROS
      WHERE PAR_MDLO = '6'
         AND PAR_CDGO = '3'
         AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
         AND PAR_SUC_CIA_CDGO =:PARAMETER.P_CODIGO_COMPAñIA;
EXCEPTION
   WHEN OTHERS THEN
      MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);                 
END;
BEGIN
   DECLARE
      curr_value VARCHAR2(50) := :PARAMETER.P_CODIGO_SUCURSAL || 'CTA';
   BEGIN
          CGDV$CHK_CHAR_REF_CODES(
             curr_value                   
             ,:GLOBAL.P_CUENTA   
             ,'RECIBOESTUDIOS'); 
   EXCEPTION
       WHEN NO_DATA_FOUND THEN
          :GLOBAL.P_CUENTA := NULL;
          --MOSTRAR_MENSAJE('No existe la cuenta de consignacion de pago de solicitudes. ','I',TRUE);
       WHEN OTHERS THEN
          CGTE$OTHER_EXCEPTIONS;
    
   END;  
END;

BEGIN
   DECLARE
      curr_value VARCHAR2(50) := :PARAMETER.P_CODIGO_SUCURSAL || 'BCO';
   BEGIN
          CGDV$CHK_CHAR_REF_CODES(
             curr_value                   
             ,:GLOBAL.P_BANCO   
             ,'RECIBOESTUDIOS'        ); 
   EXCEPTION
       WHEN NO_DATA_FOUND THEN
          :GLOBAL.P_BANCO := NULL;
          MOSTRAR_MENSAJE('No existe el banco donde pertenece la cuenta de pago solitud. ','I',TRUE);
       WHEN OTHERS THEN
          CGTE$OTHER_EXCEPTIONS;
    
   END;  
END;

BEGIN
   DECLARE
      curr_value VARCHAR2(50) := :PARAMETER.P_CODIGO_SUCURSAL || 'CIA';
   BEGIN
          CGDV$CHK_CHAR_REF_CODES(
             curr_value                   
             ,:GLOBAL.P_CTABCO   
             ,'RECIBOESTUDIOS'        ); 
   EXCEPTION
       WHEN NO_DATA_FOUND THEN
          :GLOBAL.P_CTABCO := NULL;
          MOSTRAR_MENSAJE('No existe la compañia a la cual pertenece la cuenta pago de consignacion. ','I',TRUE);
       WHEN OTHERS THEN
          CGTE$OTHER_EXCEPTIONS;
    
   END;  
END;
*/
