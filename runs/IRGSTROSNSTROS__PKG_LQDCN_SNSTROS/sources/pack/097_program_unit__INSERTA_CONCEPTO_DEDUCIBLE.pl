-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13033-L13092 | INSERTA_CONCEPTO_DEDUCIBLE
PROCEDURE INSERTA_CONCEPTO_DEDUCIBLE (NMRO_SLCTUD NUMBER,
                                      FCHA_MRA    DATE,
                                      RAM_CDGO    VARCHAR2,
                                      SNSTRO      NUMBER,
				                              CDGO_AMPRO  VARCHAR2,
				                              USUARIO     VARCHAR2,
				                              CONCEPTO    VARCHAR2,
				                              DEDUCIBLE   NUMBER)IS

  CURSOR 	C_VLRES_PRDCTO IS
	  SELECT VPR_CDGO,VPR_DSCRPCION
	    FROM VLRES_PRDCTO
	   WHERE VPR_RAM_CDGO  = RAM_CDGO
	     AND VPR_TPO_VLOR  = 'D'
	     AND VPR_VLOR_BASE = CONCEPTO;

  CODIGO  		VARCHAR2(4);
  DESCRIPCION	VARCHAR2(50);


  BEGIN
  OPEN C_VLRES_PRDCTO;
  LOOP
    FETCH C_VLRES_PRDCTO INTO CODIGO, DESCRIPCION;
    IF C_VLRES_PRDCTO%NOTFOUND THEN
      EXIT;
    ELSE
      BEGIN
        UPDATE VLRES_DDAS
           SET VLD_VLOR_CNSTTDO = DEDUCIBLE
         WHERE VLD_CNCPTO_VLOR = CODIGO
           AND VLD_NMRO_SNSTRO  = SNSTRO
           AND VLD_RAM_CDGO     = RAM_CDGO
           AND VLD_FCHA_MRA     = FCHA_MRA
           AND VLD_CDGO_AMPRO   = CDGO_AMPRO;
        IF SQL%NOTFOUND THEN
        	BEGIN
  	        INSERT INTO VLRES_DDAS
	            VALUES(NMRO_SLCTUD, FCHA_MRA, RAM_CDGO,CODIGO, SNSTRO, CDGO_AMPRO, 0, 
	                   DEDUCIBLE, 0, USUARIO,SYSDATE,'G',0);
            if sql%notfound then
              mostrar_mensaje('No inserto en valores deudas', 'e',false);
            end if;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error insertando valores deudas. '||sqlerrm, 'E', FALSE);
          END;            
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error Actualizando en valores deudas. '||sqlerrm, 'E', FALSE);
      END;
    END IF;
  END LOOP;
  CLOSE C_VLRES_PRDCTO;
END;
