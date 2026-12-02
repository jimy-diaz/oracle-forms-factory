-- fuente: ORGSNVDDES_CLEAN.fmt L154-L162 | POST-FORM
/* CGPR$SAVE_CTX_ON_EXIT */
/* This saves primary keys of current rows into globals upon leaving */
/*   form                                                            */
BEGIN

  :GLOBAL.CG$SES_SES_NMRO := :SES.SES_NMRO;
END;
