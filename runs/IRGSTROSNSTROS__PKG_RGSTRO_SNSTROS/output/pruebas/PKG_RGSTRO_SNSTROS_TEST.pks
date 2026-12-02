CREATE OR REPLACE PACKAGE PKG_RGSTRO_SNSTROS_TEST AS
  --%suite(Pruebas derivadas de las reglas de PKG_RGSTRO_SNSTROS)

  --%test(TC OP PRC_ANULAR_SINIESTRO en PRC_ANULAR_SINIESTRO  camino_feliz  Anula aviso y deuda  COMMIT inmediato sin confirmacion y mensaje de exito  El si)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_ANULAR_SINIESTRO)
  PROCEDURE t_0001;

  --%test(TC OP PRC_BORRAR_CONCEPTO en PRC_BORRAR_CONCEPTO  camino_feliz  Borra un concepto de valor y deja que liquidacion limpie aumentos y liquidacione)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_BORRAR_CONCEPTO)
  PROCEDURE t_0002;

  --%test(TC OP PRC_CONSULTAR_SOLICITUD en PRC_CONSULTAR_SOLICITUD  camino_feliz  Solo lectura  valida solicitud y poliza  calcula fechas y periodos  devuelve rie)
  PROCEDURE t_0003;

  --%test(TC OP PRC_REGISTRAR_SINIESTRO en PRC_REGISTRAR_SINIESTRO  camino_feliz  Alta o modificacion del aviso o alta de un amparo adicional en una transaccion  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_REGISTRAR_SINIESTRO)
  PROCEDURE t_0004;

  --%test(TC RN 013 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si la deuda  01  existente no tiene aviso asociado  NO_DATA_FOUND   FU_VALIDA_SO)
  --%disabled(Falta el escenario de datos: TC-RN-013-1)
  PROCEDURE t_0005;

  --%test(TC RN 015 1 en PRC_REGISTRAR_SINIESTRO  negativo  La p liza resuelta debe pertenecer a la sucursal y compa  a de los par metros de)
  --%disabled(Falta el escenario de datos: TC-RN-015-1)
  PROCEDURE t_0006;

  --%test(TC RN 018 1 en PRC_REGISTRAR_SINIESTRO  negativo  P liza de desempleo vigente  GGM 29 01 2018   marca POLIZA_DESEMPLEO    SI  y MA)
  --%disabled(Falta el escenario de datos: TC-RN-018-1)
  PROCEDURE t_0007;

  --%test(TC RN 019 1 en PRC_REGISTRAR_SINIESTRO  negativo  Per odo de carencia  marca PRDO_CARENCIA    SI  e informa  no bloquea  )
  --%disabled(Falta el escenario de datos: TC-RN-019-1)
  PROCEDURE t_0008;

  --%test(TC RN 020 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Marca 23788  MABO 21 03 2019   el arrendatario de referencia es el de tipo  P   )
  --%disabled(Falta el escenario de datos: TC-RN-020-A-1)
  PROCEDURE t_0009;

  --%test(TC RN 020 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Con arrendatario hallado se consulta PKG_POLIZA_DESEMPLEO prc_dat_plza_dsmpleo c)
  --%disabled(Falta el escenario de datos: TC-RN-020-B-1)
  PROCEDURE t_0010;

  --%test(TC RN 027 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  PR_VALIDA_PAGO_ANTERIOR recorre liquidaciones con estado  03  de la solicitud co)
  --%disabled(Falta el escenario de datos: TC-RN-027-B-1)
  PROCEDURE t_0011;

  --%test(TC RN 030 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si SNA_FCHA_PGO queda nula tras FUN_FCHA_PAGO se limpian DRV_FCHA_AVISO  DVA_FCH)
  --%disabled(Falta el escenario de datos: TC-RN-030-1)
  PROCEDURE t_0012;

  --%test(TC RN 033 1 en PRC_REGISTRAR_SINIESTRO  negativo  El n mero de siniestro se asigna por ramo con la funci n de numeraci n f_nmrcion)
  --%disabled(Falta el escenario de datos: TC-RN-033-1)
  PROCEDURE t_0013;

  --%test(TC RN 034 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  La causa del siniestro toma el valor por defecto  01  si viene nula )
  --%disabled(Falta el escenario de datos: TC-RN-034-1)
  PROCEDURE t_0014;

  --%test(TC RN 035 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Valores pagado  gastos y salvamento recobro inician en cero )
  --%disabled(Falta el escenario de datos: TC-RN-035-B-1)
  PROCEDURE t_0015;

  --%test(TC RN 036 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Marca de aumento de valor asegurado  SNA_DSCRPCION_ESTDO se pone  A  si DRV_VLOR)
  --%disabled(Falta el escenario de datos: TC-RN-036-1)
  PROCEDURE t_0016;

  --%test(TC RN 037 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  P liza de desempleo  GGM 29 01 2018   SNA_MARCA_POLIZA copia  MARCA_POLIZA  Se c)
  --%disabled(Falta el escenario de datos: TC-RN-037-A-1)
  PROCEDURE t_0017;

  --%test(TC RN 037 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  SNA_MARCA_OPERA_SNSTRO    S  solo si la p liza es de desempleo  el per odo de ca)
  --%disabled(Falta el escenario de datos: TC-RN-037-B-1)
  PROCEDURE t_0018;

  --%test(TC RN 041 1 en PRC_ANULAR_SINIESTRO  negativo  El borrado de un aviso SNA es l gico  ON DELETE reemplaza el DELETE por un UPDAT)
  --%disabled(Falta el escenario de datos: TC-RN-041-1)
  PROCEDURE t_0019;

  --%test(TC RN 042 C 1 en PRC_ANULAR_SINIESTRO  comportamiento  El bloque DVA tiene Delete Allowed   No  por lo que no se permite borrar deudas )
  --%disabled(Falta el escenario de datos: TC-RN-042-C-1)
  PROCEDURE t_0020;

  --%test(TC RN 048 1 en PRC_ANULAR_SINIESTRO  comportamiento  El bot n ANULAR no consulta FUN_PERMISO_USUARIO  Solo lo condiciona P_PERMISOS P)
  --%disabled(Falta el escenario de datos: TC-RN-048-1)
  PROCEDURE t_0021;

  --%test(TC RN 053 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  ARR_RET y ARR_VIG son de solo consulta  Insert  Update y Delete Allowed   No )
  --%disabled(Falta el escenario de datos: TC-RN-053-1)
  PROCEDURE t_0022;

  --%test(TC RN 068 1 en PRC_CONSULTAR_SOLICITUD  negativo  El bot n DESOCUPA exige permiso sobre la forma IDSCPCION  Sin permiso se restaur)
  --%disabled(Falta el escenario de datos: TC-RN-068-1)
  PROCEDURE t_0023;

  --%test(TC RN 074 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si la solicitud tiene filas en RSGOS_SGMNTO se informa que hubo cambios de arren)
  --%disabled(Falta el escenario de datos: TC-RN-074-1)
  PROCEDURE t_0024;

  --%test(TC RN 076 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Al validar los dias de desfase se calcula el valor de desfase como  DVA_DIAS_DSF)
  --%disabled(Falta el escenario de datos: TC-RN-076-1)
  PROCEDURE t_0025;

  --%test(TC RN 078 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Edicion manual de DVA_VLOR_DSFSE  se hace upsert solo del concepto RE01  amparo )
  --%disabled(Falta el escenario de datos: TC-RN-078-B-1)
  PROCEDURE t_0026;

  --%test(TC RN 079 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  CALCULAR_DESFASE recorre los valores asegurados vigentes  conceptos  01  y  02  )
  --%disabled(Falta el escenario de datos: TC-RN-079-A-1)
  PROCEDURE t_0027;

  --%test(TC RN 079 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  CALCULAR_DESFASE hace upsert de cada concepto de recuperacion en VLRES_SNSTROS  )
  --%disabled(Falta el escenario de datos: TC-RN-079-B-1)
  PROCEDURE t_0028;

  --%test(TC RN 080 1 en PRC_REGISTRAR_SINIESTRO  negativo  Mantis 67821  GGM 18 10 2018   CALCULAR_DESFASE tambien refleja cada concepto RE)
  --%disabled(Falta el escenario de datos: TC-RN-080-1)
  PROCEDURE t_0029;

  --%test(TC RN 085 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Al validar VSN_PRDOS  si el concepto es distinto de  01  los totales son valor m)
  --%disabled(Falta el escenario de datos: TC-RN-085-1)
  PROCEDURE t_0030;

  --%test(TC RN 087 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Con cambio de fecha de mora  CAMBIO_FECHA    S    un periodo  VSN_PRDOS   1  y V)
  --%disabled(Falta el escenario de datos: TC-RN-087-1)
  PROCEDURE t_0031;

  --%test(TC RN 092 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  En PRE INSERT  si el concepto es de recuperacion  VPR_TPO_VLOR    R   y existe e)
  --%disabled(Falta el escenario de datos: TC-RN-092-A-1)
  PROCEDURE t_0032;

  --%test(TC RN 092 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  En PRE UPDATE  con aviso de aumento  SNA_DSCRPCION_ESTDO    A   el aumento se bo)
  --%disabled(Falta el escenario de datos: TC-RN-092-B-1)
  PROCEDURE t_0033;

  --%test(TC RN 101 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si el amparo no tiene causa digitada  se usa la causa del aviso padre )
  --%disabled(Falta el escenario de datos: TC-RN-101-1)
  PROCEDURE t_0034;

  --%test(TC RN 105 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Despues de insertar el amparo  si GLOBAL INSERTAR_RECUPERACION    S   la activa )
  --%disabled(Falta el escenario de datos: TC-RN-105-A-1)
  PROCEDURE t_0035;

  --%test(TC RN 107 A 1 en PRC_ANULAR_SINIESTRO  negativo  Al borrar un amparo  ORA 02292 con codigo de forma 40510  la FK VSN_AMS_FK impid)
  --%disabled(Falta el escenario de datos: TC-RN-107-A-1)
  PROCEDURE t_0036;

  --%test(TC RN 107 B 1 en PRC_ANULAR_SINIESTRO  negativo  Al borrar un amparo  ORA 02292  codigo 40510  la FK VPE_AMS_FK impide el borrado)
  --%disabled(Falta el escenario de datos: TC-RN-107-B-1)
  PROCEDURE t_0037;

  --%test(TC RN 107 C 1 en PRC_ANULAR_SINIESTRO  negativo  Al borrar un amparo  ORA 02292  codigo 40510  la FK VLD_AMS_FK impide el borrado)
  --%disabled(Falta el escenario de datos: TC-RN-107-C-1)
  PROCEDURE t_0038;

  --%test(TC RN 107 D 1 en PRC_ANULAR_SINIESTRO  negativo  Al borrar un amparo  ORA 02292  codigo 40510  la FK VAJ_AMS_FK impide el borrado)
  --%disabled(Falta el escenario de datos: TC-RN-107-D-1)
  PROCEDURE t_0039;

  --%test(TC RN 111 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si existe riesgo vigente y la fecha de mora es mayor o igual al inicio de la vig)
  --%disabled(Falta el escenario de datos: TC-RN-111-1)
  PROCEDURE t_0040;

  --%test(TC RN 112 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si el riesgo vigente no tiene amparo b sico a la fecha de mora  ENCONTRO    NO  )
  --%disabled(Falta el escenario de datos: TC-RN-112-1)
  PROCEDURE t_0041;

  --%test(TC RN 113 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Mora anterior a la vigencia actual  con riesgo de recibos a la fecha de mora y p)
  --%disabled(Falta el escenario de datos: TC-RN-113-A-1)
  PROCEDURE t_0042;

  --%test(TC RN 113 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Mora anterior a la vigencia actual  con recibo a la fecha de mora y el mes sigui)
  --%disabled(Falta el escenario de datos: TC-RN-113-B-1)
  PROCEDURE t_0043;

  --%test(TC RN 114 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Mora anterior a la vigencia actual  sin recibo a la fecha de mora y con el prime)
  --%disabled(Falta el escenario de datos: TC-RN-114-1)
  PROCEDURE t_0044;

  --%test(TC RN 117 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  En el retiro  el n mero de per odos se calcula con TRAER_PERIODOS FECHA_RETIRO  )
  --%disabled(Falta el escenario de datos: TC-RN-117-A-1)
  PROCEDURE t_0045;

  --%test(TC RN 117 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Retiro con m s de un per odo  los conceptos pasan a recuperaci n  RETIRADA    R )
  --%disabled(Falta el escenario de datos: TC-RN-117-B-1)
  PROCEDURE t_0046;

  --%test(TC RN 119 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si la fecha de mora es menor al inicio del primer per odo calculado  DRV_FCHA_DS)
  --%disabled(Falta el escenario de datos: TC-RN-119-1)
  PROCEDURE t_0047;

  --%test(TC RN 120 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  C lculo del per odo 1 de cada concepto cargado desde el riesgo vigente  DRV_FCHA)
  --%disabled(Falta el escenario de datos: TC-RN-120-A-1)
  PROCEDURE t_0048;

  --%test(TC RN 120 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Per odo 2 y acumulados cuando el concepto ya existe en el registro VSN  carga de)
  --%disabled(Falta el escenario de datos: TC-RN-120-B-1)
  PROCEDURE t_0049;

  --%test(TC RN 126 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Per odo 1 de un concepto desde el vigente  DRV_FCHA_DSDE1   fecha  DRV_FCHA_HSTA)
  --%disabled(Falta el escenario de datos: TC-RN-126-A-1)
  PROCEDURE t_0050;

  --%test(TC RN 126 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Per odo 2 de un concepto desde recibos  modo mixto   DRV_VLOR_CNSTTDO se promedi)
  --%disabled(Falta el escenario de datos: TC-RN-126-B-1)
  PROCEDURE t_0051;

  --%test(TC RN 127 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  En el cambio de fecha de mora  modo actualizaci n  el n mero de per odos no es G)
  --%disabled(Falta el escenario de datos: TC-RN-127-1)
  PROCEDURE t_0052;

  --%test(TC RN 128 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  El m ximo indemnizable es de 2 per odos  Si PERIODOS    2 y el d a de la mora es)
  --%disabled(Falta el escenario de datos: TC-RN-128-A-1)
  PROCEDURE t_0053;

  --%test(TC RN 128 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Siniestro fraccionado cuyo vencimiento a 2 meses cae en o despu s del d a 15 del)
  --%disabled(Falta el escenario de datos: TC-RN-128-B-1)
  PROCEDURE t_0054;

  --%test(TC RN 128 C 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Ajuste de acumulados en el recorte del siniestro fraccionado  ambas ramas   si S)
  --%disabled(Falta el escenario de datos: TC-RN-128-C-1)
  PROCEDURE t_0055;

  --%test(TC RN 128 D 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Siniestro fraccionado cuyo vencimiento a 2 meses es anterior al d a 15 del mes s)
  --%disabled(Falta el escenario de datos: TC-RN-128-D-1)
  PROCEDURE t_0056;

  --%test(TC RN 128 E 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Siniestro no fraccionado  mora d a 1  con PERIODOS   2  se recortan a VSN_PRDOS )
  --%disabled(Falta el escenario de datos: TC-RN-128-E-1)
  PROCEDURE t_0057;

  --%test(TC RN 128 F 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Desfase del siniestro no fraccionado con PERIODOS   2  VALOR_DESFASE   DRV_VLOR_)
  --%disabled(Falta el escenario de datos: TC-RN-128-F-1)
  PROCEDURE t_0058;

  --%test(TC RN 129 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Excepci n hardcodeada  las solicitudes del rango configurado  CNF_SOLICITUD_EXCE)
  --%disabled(Falta el escenario de datos: TC-RN-129-1)
  PROCEDURE t_0059;

  --%test(TC RN 130 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Desfase del concepto  01  en el siniestro fraccionado  si la mora es anterior al)
  --%disabled(Falta el escenario de datos: TC-RN-130-1)
  PROCEDURE t_0060;

  --%test(TC RN 131 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si en el siniestro fraccionado la mora es menor o igual al mismo d a de hace dos)
  --%disabled(Falta el escenario de datos: TC-RN-131-1)
  PROCEDURE t_0061;

  --%test(TC RN 133 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  A o bisiesto  Mantis 42975  GGM 26 02 2016   si el fin del per odo 2  DRV_FCHA_H)
  --%disabled(Falta el escenario de datos: TC-RN-133-1)
  PROCEDURE t_0062;

  --%test(TC RN 148 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si el canon   01   indemnizado difiere del canon del seguro  ambos   0   se inse)
  --%disabled(Falta el escenario de datos: TC-RN-148-1)
  PROCEDURE t_0063;

  --%test(TC RN 149 1 en PRC_REGISTRAR_SINIESTRO  negativo   dem para la cuota administraci n  concepto  02    si VR_SINIADMON   0 y difiere)
  --%disabled(Falta el escenario de datos: TC-RN-149-1)
  PROCEDURE t_0064;

  --%test(TC RN 151 1 en PRC_REGISTRAR_SINIESTRO  negativo  Tras VALIDAR_CUOTA y VALIDA_CNCPTO_SIN  F13  la deuda debe generarse correctamen)
  --%disabled(Falta el escenario de datos: TC-RN-151-1)
  PROCEDURE t_0065;

  --%test(TC RN 154 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si se insert  ajuste de canon  la deuda del concepto  01  aumenta en VR_DIF_CANO)
  --%disabled(Falta el escenario de datos: TC-RN-154-1)
  PROCEDURE t_0066;

  --%test(TC RN 155 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Se obtiene el responsable de cobro del siniestro  SNA_NMROID_CBRDOR  SNA_TPOID_C)
  --%disabled(Falta el escenario de datos: TC-RN-155-A-1)
  PROCEDURE t_0067;

  --%test(TC RN 155 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  El responsable de cobro se copia a CARPETA_UBICACION  tipo e id responsable  usu)
  --%disabled(Falta el escenario de datos: TC-RN-155-B-1)
  PROCEDURE t_0068;

  --%test(TC RN 158 1 en PRC_REGISTRAR_SINIESTRO  comportamiento   nico COMMIT activo al final de KEY COMMIT  los internos fueron comentados por J)
  --%disabled(Falta el escenario de datos: TC-RN-158-1)
  PROCEDURE t_0069;

  --%test(TC RN 160 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Vencimiento del l mite de cobertura   TRUNC ADD_MONTHS FECHA_INGRESO_SEG HST_SOL)
  --%disabled(Falta el escenario de datos: TC-RN-160-1)
  PROCEDURE t_0070;

  --%test(TC RN 163 1 en PRC_REGISTRAR_SINIESTRO  negativo  La objeci n se hace con PKG_OBJETAR_SUBSANAR PRC_OBJETAR  solicitud  siniestro  )
  --%disabled(Falta el escenario de datos: TC-RN-163-1)
  PROCEDURE t_0071;

  --%test(TC RN 165 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  La reserva es la suma de DRV_ASGRDO  valor asegurado  de los conceptos  01  y  0)
  --%disabled(Falta el escenario de datos: TC-RN-165-1)
  PROCEDURE t_0072;

  --%test(TC RN 167 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si PKG_CNTROL_RESERVA PRC_INGRESO_RESERVA devuelve mensaje  el siniestro no se c)
  --%disabled(Falta el escenario de datos: TC-RN-167-1)
  PROCEDURE t_0073;

  --%test(TC RN 171 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Conceptos de recuperacion  VPR_TPO_VLOR    R    el valor constituido es el avisa)
  --%disabled(Falta el escenario de datos: TC-RN-171-1)
  PROCEDURE t_0074;

  --%test(TC RN 173 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Recuperacion mensual en POST UPDATE  para conceptos  S  con avisado mayor al con)
  --%disabled(Falta el escenario de datos: TC-RN-173-A-1)
  PROCEDURE t_0075;

  --%test(TC RN 173 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Recuperacion mensual en POST INSERT  el INSERT de VLRES_SNSTROS con VPR_VLOR_BSE)
  --%disabled(Falta el escenario de datos: TC-RN-173-B-1)
  PROCEDURE t_0076;

  --%test(TC RN 174 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Los conceptos de canon   01   y cuota   02   se registran en AMNTOS_SNSTROS  aum)
  --%disabled(Falta el escenario de datos: TC-RN-174-A-1)
  PROCEDURE t_0077;

  --%test(TC RN 174 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Despues de insertar un concepto  01  o  02  se invoca PR_ENVIA_LIQUIDACION  sin )
  --%disabled(Falta el escenario de datos: TC-RN-174-B-1)
  PROCEDURE t_0078;

  --%test(TC RN 175 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si DRV_VLOR1 y DRV_VLOR2 no son nulos  son distintos y ninguno es cero  el sinie)
  --%disabled(Falta el escenario de datos: TC-RN-175-1)
  PROCEDURE t_0079;

  --%test(TC RN 176 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  En POST UPDATE  si cambio el valor avisado  AMS SVE_VSN_VLOR_AVSDO    VSN_VLOR_A)
  --%disabled(Falta el escenario de datos: TC-RN-176-A-1)
  PROCEDURE t_0080;

  --%test(TC RN 176 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Rama sin aumento  SNA_DSCRPCION_ESTDO distinto de  A   de POST UPDATE para conce)
  --%disabled(Falta el escenario de datos: TC-RN-176-B-1)
  PROCEDURE t_0081;

  --%test(TC RN 177 1 en PRC_REGISTRAR_SINIESTRO  negativo  Los conceptos de recuperacion mensual RM01   RM02 actualizan AMN_VLOR_FRA del au)
  --%disabled(Falta el escenario de datos: TC-RN-177-1)
  PROCEDURE t_0082;

  --%test(TC RN 178 1 en PRC_REGISTRAR_SINIESTRO  negativo  Mantis 55286  GGM 13 06 2017   en POST INSERT  todo concepto del siniestro en VL)
  --%disabled(Falta el escenario de datos: TC-RN-178-1)
  PROCEDURE t_0083;

  --%test(TC RN 179 1 en PRC_REGISTRAR_SINIESTRO  negativo  Mantis 70916  GGM 02 01 2019   en POST INSERT el siniestro nuevo se registra en )
  --%disabled(Falta el escenario de datos: TC-RN-179-1)
  PROCEDURE t_0084;

  --%test(TC RN 180 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al final de POST UPDATE  si el siniestro ya no tiene ningun concepto  01  en VLR)
  --%disabled(Falta el escenario de datos: TC-RN-180-1)
  PROCEDURE t_0085;

  --%test(TC RN 183 A 1 en PRC_BORRAR_CONCEPTO  negativo  Borrado de concepto VSN  se salvan los valores previos  se llama FU_BORRA_CONCEP)
  --%disabled(Falta el escenario de datos: TC-RN-183-A-1)
  PROCEDURE t_0086;

  --%test(TC RN 200 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  El valor de recuperacion de cada concepto es  DVA_DIAS_DSFSE 30  por el valor as)
  --%disabled(Falta el escenario de datos: TC-RN-200-1)
  PROCEDURE t_0087;

  --%test(TC RN 201 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Mapeo de concepto asegurado a concepto de recuperacion   01  pasa a  RE01  y cua)
  --%disabled(Falta el escenario de datos: TC-RN-201-1)
  PROCEDURE t_0088;

  --%test(TC RN 202 1 en PRC_REGISTRAR_SINIESTRO  negativo  INSERTAR_RECUPERACION DIAS  VALOR   si el concepto RE01  amparo  01   ya existe )
  --%disabled(Falta el escenario de datos: TC-RN-202-1)
  PROCEDURE t_0089;

  --%test(TC RN 204 1 en PRC_REGISTRAR_SINIESTRO  negativo  INSERTAR_RECUPERACION genera el consecutivo del siniestro con ACT_CONSEC  que as)
  --%disabled(Falta el escenario de datos: TC-RN-204-1)
  PROCEDURE t_0090;

  --%test(TC RN 229 1 en PRC_BORRAR_CONCEPTO  negativo  POST DELETE de VSN llama PR_BORRA_VALOR  que elimina de VLRES_SNSTROS el concept)
  --%disabled(Falta el escenario de datos: TC-RN-229-1)
  PROCEDURE t_0091;

  --%test(TC RN 234 A 1 en PRC_ANULAR_SINIESTRO  negativo  Anulaci n en cascada  paso 1  el aviso pasa a estado de siniestro  06  y de pago)
  --%disabled(Falta el escenario de datos: TC-RN-234-A-1)
  PROCEDURE t_0092;

  --%test(TC RN 234 B 1 en PRC_ANULAR_SINIESTRO  negativo  Anulaci n en cascada  paso 2  la deuda queda con DVA_ESTDO  04   usuario y fecha)
  --%disabled(Falta el escenario de datos: TC-RN-234-B-1)
  PROCEDURE t_0093;

  --%test(TC RN 234 C 1 en PRC_ANULAR_SINIESTRO  negativo  Anulaci n en cascada  paso 3  el caso de cobranza pasa a CSC_ESTDO_CBRANZA  03  )
  --%disabled(Falta el escenario de datos: TC-RN-234-C-1)
  PROCEDURE t_0094;

  --%test(TC RN 234 D 1 en PRC_ANULAR_SINIESTRO  negativo  Anulaci n en cascada  paso 4  las liquidaciones del siniestro pasan a LQT_ESTDO_)
  --%disabled(Falta el escenario de datos: TC-RN-234-D-1)
  PROCEDURE t_0095;

  --%test(TC RN 235 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cliente restringido en la fuente de riesgo de recibos  NITS_RET   se invoca PK_T)
  --%disabled(Falta el escenario de datos: TC-RN-235-A-1)
  PROCEDURE t_0096;

  --%test(TC RN 235 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cliente restringido en la fuente de riesgo vigente  NITS   misma verificaci n qu)
  --%disabled(Falta el escenario de datos: TC-RN-235-B-1)
  PROCEDURE t_0097;

  --%test(TC RN 235 C 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cliente restringido en los arrendatarios aprobados  solicitud sin seguro y estud)
  --%disabled(Falta el escenario de datos: TC-RN-235-C-1)
  PROCEDURE t_0098;

  --%test(TC RN 237 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Para el primer arrendatario principal   P   se lee la ciudad principal en PRMTRO)
  --%disabled(Falta el escenario de datos: TC-RN-237-A-1)
  PROCEDURE t_0099;

  --%test(TC RN 237 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Para el primer inquilino   I   la misma lectura de ciudad principal pero sin RTR)
  --%disabled(Falta el escenario de datos: TC-RN-237-B-1)
  PROCEDURE t_0100;

  --%test(TC RN 238 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Solo el primer arrendatario principal   P   PRINCIPAL    N   dispara el INSERT d)
  --%disabled(Falta el escenario de datos: TC-RN-238-A-1)
  PROCEDURE t_0101;

  --%test(TC RN 238 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si no hay principal  el primer inquilino   I   PRINCIPAL    N   dispara el INSER)
  --%disabled(Falta el escenario de datos: TC-RN-238-B-1)
  PROCEDURE t_0102;

  --%test(TC RN 240 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Petici n de la solicitud a archivo   rea  14   en el tramo de riesgo de recibos )
  --%disabled(Falta el escenario de datos: TC-RN-240-A-1)
  PROCEDURE t_0103;

  --%test(TC RN 240 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Petici n a archivo   rea  14   en el tramo de riesgo vigente  NITS   solo si NMR)
  --%disabled(Falta el escenario de datos: TC-RN-240-B-1)
  PROCEDURE t_0104;

  --%test(TC RN 240 C 1 en PRC_REGISTRAR_SINIESTRO  negativo  Petici n a archivo   rea  14   en el tramo de arrendatarios aprobados  se insert)
  --%disabled(Falta el escenario de datos: TC-RN-240-C-1)
  PROCEDURE t_0105;

  --%test(TC RN 270 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  Retorno desde una forma llamada  si GLOBAL SOLICITUD trae valor se carga en DVA_)
  --%disabled(Falta el escenario de datos: TC-RN-270-1)
  PROCEDURE t_0106;

  --%test(TC RN NEW 01 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Con arrendatario encontrado  POST QUERY de DVA carga PRS_TPO_IDNTFCCION1  PRS_NM)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-01-1)
  PROCEDURE t_0107;

  --%test(TC RN NEW 02 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Tras encontrar el arrendatario se invoca IBUSCA_POLIZA  si resuelve  PRS_  recib)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-02-1)
  PROCEDURE t_0108;

  --%test(TC RN NEW 04 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  POST QUERY de SNA sincroniza fechas de aviso  si DRV_FCHA_AVISO es nulo toma SNA)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-04-1)
  PROCEDURE t_0109;

  --%test(TC RN NEW 05 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  POST QUERY de SNA copia las llaves de p liza y ramo del aviso a DVA  DVA_CLSE_PL)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-05-1)
  PROCEDURE t_0110;

  --%test(TC RN NEW 06 1 en PRC_REGISTRAR_SINIESTRO  negativo  POST QUERY de SNA recalcula en cada fila SNA_FCHA_PGO y SNA_PRDO con PKG_SINIEST)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-06-1)
  PROCEDURE t_0111;

  --%test(TC RN NEW 08 1 en PRC_CONSULTAR_SOLICITUD  negativo  POST QUERY de AMS obtiene el tipo de tarifa TAP_TPO_TSA del amparo ramo sucursal)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-08-1)
  PROCEDURE t_0112;

  --%test(TC RN NEW 09 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  POST QUERY de VSN  con per odos mayores a cero  el valor mensual avisado y const)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-09-1)
  PROCEDURE t_0113;

  --%test(TC RN NEW 10 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  POST QUERY de VSN  para conceptos de recuperaci n  VPR_TPO_VLOR    R   el valor )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-10-1)
  PROCEDURE t_0114;

  --%test(TC RN NEW 101 1 en PRC_REGISTRAR_SINIESTRO  negativo  VALIDA_SEGURO_INDEMNIZA  VR_SINIESTRO   SUM AMN_VLOR  de AMNTOS_SNSTROS del conc)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-101-1)
  PROCEDURE t_0115;

  --%test(TC RN NEW 102 1 en PRC_REGISTRAR_SINIESTRO  negativo  Antes de generar la deuda se ejecuta VALIDAR_CUOTA  reglas en liquidaci n   VALI)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-102-1)
  PROCEDURE t_0116;

  --%test(TC RN NEW 11 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  POST QUERY de VSN invoca BUSCAR_ASEGURADO  documentada en F10  para completar DR)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-11-1)
  PROCEDURE t_0117;

  --%test(TC RN NEW 12 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  POST QUERY de ARR_RET y ARR_VIG resuelve el nombre del arrendatario con PK_TERCE)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-12-1)
  PROCEDURE t_0118;

  --%test(TC RN NEW 13 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  PRE QUERY de SNA recalcula los sumarios DVA SUM_SNA_VLOR_AVSDO y SUM_SNA_VLOR_CN)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-13-1)
  PROCEDURE t_0119;

  --%test(TC RN NEW 14 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Con solicitud v lida y arrendatario hallado  se llama IBUSCA_POLIZA para resolve)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-14-1)
  PROCEDURE t_0120;

  --%test(TC RN NEW 15 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cualquier excepci n al consultar el pago de la p liza individual se convierte en)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-15-1)
  PROCEDURE t_0121;

  --%test(TC RN NEW 16 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si IBUSCA_POLIZA resolvi   FU_VALIDA_SOLICITUD asigna PRS_  con la persona de la)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-16-1)
  PROCEDURE t_0122;

  --%test(TC RN NEW 17 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si IBUSCA_POLIZA no resolvi   la p liza se obtiene de SLCTDES_ESTDIOS por la sol)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-17-1)
  PROCEDURE t_0123;

  --%test(TC RN NEW 18 1 en PRC_REGISTRAR_SINIESTRO  negativo  FU_VALIDA_SOLICITUD retorna P_VALIDA  WHEN VALIDATE ITEM de DVA_NMRO_SLCTUD cuen)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-18-1)
  PROCEDURE t_0124;

  --%test(TC RN NEW 20 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Al validar la fecha de aviso  si el estado del formulario no es QUERY se invoca )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-20-1)
  PROCEDURE t_0125;

  --%test(TC RN NEW 22 1 en PRC_REGISTRAR_SINIESTRO  negativo  Fecha de pago y per odo  pagos anticipados  GGM 13 03 2012   SNA_FCHA_PGO    PKG)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-22-1)
  PROCEDURE t_0126;

  --%test(TC RN NEW 23 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Con GLOBAL ADICIONALES    N  se calcula el rango de cobro  DVA_FCHA_HSTA    ltim)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-23-1)
  PROCEDURE t_0127;

  --%test(TC RN NEW 24 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Con GLOBAL ADICIONALES distinto de  N   amparos adicionales  la fecha de mora es)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-24-1)
  PROCEDURE t_0128;

  --%test(TC RN NEW 25 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al validar SNA_FCHA_AVSO  si SNA_NMRO_PLZA es nulo se toman p liza  clase y ramo)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-25-1)
  PROCEDURE t_0129;

  --%test(TC RN NEW 26 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  En fila nueva  RECORD_STATUS    INSERT   y GLOBAL YA_GENERO    N   KEY NEXT ITEM)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-26-1)
  PROCEDURE t_0130;

  --%test(TC RN NEW 27 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Reconciliaci n de p liza tras cesi n  SPPC 19 01 2008   si la p liza de RSGOS_VG)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-27-1)
  PROCEDURE t_0131;

  --%test(TC RN NEW 28 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Se obtiene SNA_POLIZA_SIMON desde PLZAS por el n mero de p liza resuelto  V_POLI)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-28-1)
  PROCEDURE t_0132;

  --%test(TC RN NEW 29 1 en PRC_REGISTRAR_SINIESTRO  negativo  Error al consultar si la p liza es provisoria se convierte en error bloqueante )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-29-1)
  PROCEDURE t_0133;

  --%test(TC RN NEW 30 1 en PRC_ANULAR_SINIESTRO  comportamiento  PRE TEXT ITEM de DVA_FCHA_MRA guarda el valor previo de la fecha de mora en ANT_)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-30-1)
  PROCEDURE t_0134;

  --%test(TC RN NEW 31 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  En fila nueva  RECORD_STATUS    INSERT   y YA_GENERO    N   al salir de la fecha)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-31-1)
  PROCEDURE t_0135;

  --%test(TC RN NEW 32 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  En registro existente  si la fecha de mora cambi   ANT_FCHA_MRA    DVA_FCHA_MRA )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-32-1)
  PROCEDURE t_0136;

  --%test(TC RN NEW 37 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Commit impl cito del bloque DVA  INSERT de la deuda en DDAS_VGNTES_ARRNDMNTOS co)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-37-1)
  PROCEDURE t_0137;

  --%test(TC RN NEW 38 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Commit impl cito del bloque DVA  UPDATE de la deuda cuando cambia la fecha de mo)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-38-1)
  PROCEDURE t_0138;

  --%test(TC RN NEW 41 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  El aviso hereda la solicitud  la fecha de siniestro  fecha de mora  y la fecha d)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-41-1)
  PROCEDURE t_0139;

  --%test(TC RN NEW 42 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si la deuda tiene p liza  el aviso hereda n mero  clase y ramo de la p liza de D)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-42-1)
  PROCEDURE t_0140;

  --%test(TC RN NEW 43 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  El n mero de certificado del aviso se obtiene con BUSCAR_CERTIFICADO p liza  cla)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-43-1)
  PROCEDURE t_0141;

  --%test(TC RN NEW 45 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Al alta  el tipo e identificaci n del cobrador del aviso quedan en NULL )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-45-1)
  PROCEDURE t_0142;

  --%test(TC RN NEW 49 1 en PRC_ANULAR_SINIESTRO  comportamiento  Tras ANULAR_SINIESTRO el bot n ejecuta COMMIT inmediato  sin confirmaci n  y lue)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-49-1)
  PROCEDURE t_0143;

  --%test(TC RN NEW 50 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al insertar un aviso  SNA POST INSERT invoca GUARDAR_ARRENDATARIOS  cualquier ex)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-50-1)
  PROCEDURE t_0144;

  --%test(TC RN NEW 51 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Commit impl cito del bloque SNA  INSERT de un aviso nuevo  Columnas asignadas po)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-51-1)
  PROCEDURE t_0145;

  --%test(TC RN NEW 52 1 en PRC_REGISTRAR_SINIESTRO  negativo  Commit impl cito del bloque SNA  UPDATE de un aviso ya registrado  el paquete pe)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-52-1)
  PROCEDURE t_0146;

  --%test(TC RN NEW 53 1 en PRC_CONSULTAR_SOLICITUD  negativo  Al entrar al bloque DRC se carga la direcci n de estudio  DI_TPO_DRCCION    E   )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-53-1)
  PROCEDURE t_0147;

  --%test(TC RN NEW 55 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cada arrendatario obtenido de riesgo de recibos  riesgo vigente  aprobados o ARR)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-55-1)
  PROCEDURE t_0148;

  --%test(TC RN NEW 57 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  NRO_SOL resuelve la solicitud del arrendatario en ARRNDTRIOS  si la solicitud de)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-57-1)
  PROCEDURE t_0149;

  --%test(TC RN NEW 59 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Alta de amparo por el commit impl cito del bloque AMS  Columnas INS seg n TABLE )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-59-1)
  PROCEDURE t_0150;

  --%test(TC RN NEW 60 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Actualizacion de amparo por el commit implicito del bloque AMS  solo se actualiz)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-60-1)
  PROCEDURE t_0151;

  --%test(TC RN NEW 61 1 en PRC_ANULAR_SINIESTRO  comportamiento  Borrado de amparo por el commit implicito del bloque AMS  Delete Allowed   Yes  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-61-1)
  PROCEDURE t_0152;

  --%test(TC RN NEW 63 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Mora anterior a la vigencia actual  sin recibo a la fecha de mora y con el mes s)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-63-1)
  PROCEDURE t_0153;

  --%test(TC RN NEW 66 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Al terminar la carga  si IBUSCA_POLIZA devolvi  resultado  V_RESUL   se invoca U)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-66-1)
  PROCEDURE t_0154;

  --%test(TC RN NEW 67 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Amparo b sico del riesgo vigente  se lee RSGOS_VGNTES_AMPRO unido a AMPROS_PRDCT)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-67-1)
  PROCEDURE t_0155;

  --%test(TC RN NEW 68 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Valores por defecto del aviso y amparo cargados autom ticamente desde el riesgo )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-68-1)
  PROCEDURE t_0156;

  --%test(TC RN NEW 69 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Valores por concepto del riesgo vigente  se leen todos los conceptos de RSGOS_VG)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-69-1)
  PROCEDURE t_0157;

  --%test(TC RN NEW 70 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Carga desde el riesgo de recibos  RIESGO_PERIODO_ANTERIOR   se toma el amparo b )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-70-1)
  PROCEDURE t_0158;

  --%test(TC RN NEW 71 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Variante de recuperaci n  RIESGO_PERIODO_ANTERIOR_R   el concepto asignado a VSN)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-71-1)
  PROCEDURE t_0159;

  --%test(TC RN NEW 72 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  PR_VALIDA_CONCEPTO recalcula un solo concepto  VSN_CNCPTO_VLOR  del amparo ya di)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-72-1)
  PROCEDURE t_0160;

  --%test(TC RN NEW 73 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y recibo a la fecha de)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-73-1)
  PROCEDURE t_0161;

  --%test(TC RN NEW 74 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y sin recibo a la fech)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-74-1)
  PROCEDURE t_0162;

  --%test(TC RN NEW 75 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  PR_VALIDA_CONCEPTO para solicitud sin riesgo vigente  posible retiro   si hay re)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-75-1)
  PROCEDURE t_0163;

  --%test(TC RN NEW 76 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Cambio de mora con mora    inicio de vigencia y riesgo vigente sin amparo b sico)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-76-1)
  PROCEDURE t_0164;

  --%test(TC RN NEW 77 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Cambio de mora con mora anterior a la vigencia actual  FCHA_SIGUIENTE   RVI_FCHA)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-77-1)
  PROCEDURE t_0165;

  --%test(TC RN NEW 78 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Cambio de mora de una solicitud sin riesgo vigente  si hay recibo a la fecha de )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-78-1)
  PROCEDURE t_0166;

  --%test(TC RN NEW 79 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Variantes de los subprocedimientos en DIF_MRA  RIESGO_PERIODO_ANTERIOR usa la va)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-79-1)
  PROCEDURE t_0167;

  --%test(TC RN NEW 80 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  N mero de per odos  TRAER_PERIODOS   meses de 30 d as entre la mora y el  ltimo )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-80-1)
  PROCEDURE t_0168;

  --%test(TC RN NEW 82 1 en PRC_REGISTRAR_SINIESTRO  negativo  UP_VLDAR_RGSTRO_SNSTRO  solo para p lizas individuales  TIPO_POLIZA    I    cons)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-82-1)
  PROCEDURE t_0169;

  --%test(TC RN NEW 83 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  UP_VLDAR_RGSTRO_SNSTRO recorta el siniestro a un solo per odo  mes de la mora  c)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-83-1)
  PROCEDURE t_0170;

  --%test(TC RN NEW 84 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Tras el upsert de RE01 se ajustan los acumulados AMS_VLOR_AVSDO  SNA_VLOR_AVSDO )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-84-1)
  PROCEDURE t_0171;

  --%test(TC RN NEW 85 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  CALCULAR_DESFASE suma V_VALOR por cada concepto procesado a los acumulados AMS_V)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-85-1)
  PROCEDURE t_0172;

  --%test(TC RN NEW 86 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Despues de insertar un concepto VSN  si hay valor de desfase en la deuda  DVA_VL)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-86-1)
  PROCEDURE t_0173;

  --%test(TC RN NEW 87 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Los  tems DVA_DIAS_DSFSE y DVA_VLOR_DSFSE pertenecen a la tabla base DDAS_VGNTES)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-87-1)
  PROCEDURE t_0174;

  --%test(TC RN NEW 88 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Despues de las restricciones de tipo de poliza  el WHEN VALIDATE ITEM de VSN_CNC)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-88-1)
  PROCEDURE t_0175;

  --%test(TC RN NEW 89 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  En captura manual  GLOBAL GENERA    N   al validar el concepto se actualizan los)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-89-1)
  PROCEDURE t_0176;

  --%test(TC RN NEW 91 1 en PRC_REGISTRAR_SINIESTRO  negativo  En POST UPDATE  si cambio el valor avisado y el concepto es  01  o  02   se invo)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-91-1)
  PROCEDURE t_0177;

  --%test(TC RN NEW 92 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  PRE INSERT de VSN asigna los valores por defecto de la fila  claves heredadas de)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-92-1)
  PROCEDURE t_0178;

  --%test(TC RN NEW 93 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Commit implicito del bloque VSN  tabla base VLRES_SNSTROS  permisos SEL INS UPD )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-93-1)
  PROCEDURE t_0179;

  --%test(TC RN NEW 94 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Commit implicito del bloque VSN  UPDATE VLRES_SNSTROS de los totales y periodos )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-94-1)
  PROCEDURE t_0180;

  --%test(TC RN NEW 95 1 en PRC_BORRAR_CONCEPTO  comportamiento  Commit implicito del bloque VSN  DELETE VLRES_SNSTROS de la fila del concepto al)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-95-1)
  PROCEDURE t_0181;

  --%test(TC RN NEW 96 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  FU_ACTUALIZA_DEUDA  borrado previo  suma VLD_VLOR_PGDO_AFNZDO como total ya paga)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-96-1)
  PROCEDURE t_0182;

  --%test(TC RN NEW 97 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  FU_ACTUALIZA_DEUDA  valor de deuda por concepto de VLRES_SNSTROS  sin recibo  or)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-97-1)
  PROCEDURE t_0183;

  --%test(TC RN NEW 98 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  FU_ACTUALIZA_DEUDA  reparto de lo ya pagado afianzado  el total previo se asigna)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-98-1)
  PROCEDURE t_0184;

  --%test(TC RN NEW 99 1 en PRC_REGISTRAR_SINIESTRO  negativo  FU_ACTUALIZA_DEUDA  upsert  solo si VALOR   0   UPDATE suma VALOR a VLD_VLOR_CNS)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-99-1)
  PROCEDURE t_0185;

  --%test(TC RN 011 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al salir de DVA_NMRO_SLCTUD la solicitud debe ser v lida seg n FU_VALIDA_SOLICIT)
  --%disabled(Falta el escenario de datos: TC-RN-011-1)
  PROCEDURE t_0186;

  --%test(TC RN 012 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si la deuda  01  existente ya tiene un aviso con la misma solicitud y fecha de m)
  --%disabled(Falta el escenario de datos: TC-RN-012-1)
  PROCEDURE t_0187;

  --%test(TC RN 014 1 en PRC_REGISTRAR_SINIESTRO  negativo  La solicitud debe haber sido estudiada  si IBUSCA_ARRENDATARIO no devuelve arren)
  --%disabled(Falta el escenario de datos: TC-RN-014-1)
  PROCEDURE t_0188;

  --%test(TC RN 016 1 en PRC_REGISTRAR_SINIESTRO  negativo  P liza individual   I   cuya vigencia actual termina en o antes de la fecha de m)
  --%disabled(Falta el escenario de datos: TC-RN-016-1)
  PROCEDURE t_0189;

  --%test(TC RN 017 1 en PRC_REGISTRAR_SINIESTRO  negativo  P liza individual con p liza SIMON no nula  PKG_OPERACION FUN_VALIDA_PAGO_PLZA d)
  --%disabled(Falta el escenario de datos: TC-RN-017-1)
  PROCEDURE t_0190;

  --%test(TC RN 021 1 en PRC_REGISTRAR_SINIESTRO  negativo  La fecha de aviso no puede ser futura  El mensaje es  E  con FALSE  informa pero)
  --%disabled(Falta el escenario de datos: TC-RN-021-1)
  PROCEDURE t_0191;

  --%test(TC RN 022 1 en PRC_REGISTRAR_SINIESTRO  negativo  La fecha de mora no puede ser anterior a SYSDATE   180 d as  el mensaje dice 6 m)
  --%disabled(Falta el escenario de datos: TC-RN-022-1)
  PROCEDURE t_0192;

  --%test(TC RN 023 1 en PRC_REGISTRAR_SINIESTRO  negativo  La fecha de mora no puede ser posterior a la fecha de aviso  raise TRUE   Si no )
  --%disabled(Falta el escenario de datos: TC-RN-023-1)
  PROCEDURE t_0193;

  --%test(TC RN 024 1 en PRC_REGISTRAR_SINIESTRO  negativo  La fecha de mora no puede ser anterior a la fecha de ingreso al seguro  Mantis 5)
  --%disabled(Falta el escenario de datos: TC-RN-024-1)
  PROCEDURE t_0194;

  --%test(TC RN 025 1 en PRC_REGISTRAR_SINIESTRO  negativo  No puede existir ya un aviso con la misma solicitud y fecha de mora  raise TRUE )
  --%disabled(Falta el escenario de datos: TC-RN-025-1)
  PROCEDURE t_0195;

  --%test(TC RN 026 1 en PRC_REGISTRAR_SINIESTRO  negativo  SPPC 31 10 2023  la fecha de mora debe ser posterior a la del  ltimo siniestro d)
  --%disabled(Falta el escenario de datos: TC-RN-026-1)
  PROCEDURE t_0196;

  --%test(TC RN 027 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  El rango de la fecha de mora no puede estar ya pagado por un siniestro anterior )
  --%disabled(Falta el escenario de datos: TC-RN-027-A-1)
  PROCEDURE t_0197;

  --%test(TC RN 028 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si hay p liza SIMON  F_POLIZA_PROVISORIA 3 37 486      no debe devolver  S   la )
  --%disabled(Falta el escenario de datos: TC-RN-028-A-1)
  PROCEDURE t_0198;

  --%test(TC RN 028 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si hay p liza SIMON  la marca V_ANUPOL devuelta por F_POLIZA_PROVISORIA no debe )
  --%disabled(Falta el escenario de datos: TC-RN-028-B-1)
  PROCEDURE t_0199;

  --%test(TC RN 029 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  P liza individual  TIPO_POLIZA    I    pagos anticipados  GGM 05 12 2012   el me)
  --%disabled(Falta el escenario de datos: TC-RN-029-A-1)
  PROCEDURE t_0200;

  --%test(TC RN 029 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  P liza individual  si el mes de DVA_FCHA_HSTA no coincide con el de fin de vigen)
  --%disabled(Falta el escenario de datos: TC-RN-029-B-1)
  PROCEDURE t_0201;

  --%test(TC RN 031 1 en PRC_REGISTRAR_SINIESTRO  negativo  Antes de insertar un aviso SNA fuera de modo QUERY se rechaza el siniestro doble)
  --%disabled(Falta el escenario de datos: TC-RN-031-1)
  PROCEDURE t_0202;

  --%test(TC RN 032 1 en PRC_REGISTRAR_SINIESTRO  negativo  No se crea un aviso cuando el valor avisado y el constituido son ambos cero )
  --%disabled(Falta el escenario de datos: TC-RN-032-1)
  PROCEDURE t_0203;

  --%test(TC RN 043 1 en PRC_ANULAR_SINIESTRO  negativo  Anular  no se anula si la suma de valores afianzados de recibos no anulados de c)
  --%disabled(Falta el escenario de datos: TC-RN-043-1)
  PROCEDURE t_0204;

  --%test(TC RN 044 1 en PRC_ANULAR_SINIESTRO  negativo  Anular  no se anula si ya se pag  a la inmobiliaria  Mantis 87936  GGM 10 08 202)
  --%disabled(Falta el escenario de datos: TC-RN-044-1)
  PROCEDURE t_0205;

  --%test(TC RN 045 1 en PRC_ANULAR_SINIESTRO  negativo  Anular  no se anula si el estado del siniestro es  02   el c digo asociado a pag)
  --%disabled(Falta el escenario de datos: TC-RN-045-1)
  PROCEDURE t_0206;

  --%test(TC RN 046 1 en PRC_ANULAR_SINIESTRO  negativo  El bot n ANULAR exige solicitud y fecha de mora cargadas  si no  informa y detie)
  --%disabled(Falta el escenario de datos: TC-RN-046-1)
  PROCEDURE t_0207;

  --%test(TC RN 047 1 en PRC_ANULAR_SINIESTRO  negativo  La propagaci n es secuencial y condicionada  aviso  deuda  caso de cobranza y li)
  --%disabled(Falta el escenario de datos: TC-RN-047-1)
  PROCEDURE t_0208;

  --%test(TC RN 067 1 en PRC_CONSULTAR_SOLICITUD  negativo  No se puede desocupar un inmueble ya desocupado  solo informa  I  FALSE  y no ab)
  --%disabled(Falta el escenario de datos: TC-RN-067-1)
  PROCEDURE t_0209;

  --%test(TC RN 069 1 en PRC_REGISTRAR_SINIESTRO  negativo  Los amparos 02  03  04 y 05 exigen inmueble desocupado  Adem s  al validarlos GL)
  --%disabled(Falta el escenario de datos: TC-RN-069-1)
  PROCEDURE t_0210;

  --%test(TC RN 069 2 en PRC_REGISTRAR_SINIESTRO  negativo  Los amparos 02  03  04 y 05 exigen inmueble desocupado  Adem s  al validarlos GL)
  --%disabled(Falta el escenario de datos: TC-RN-069-2)
  PROCEDURE t_0211;

  --%test(TC RN 073 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al recuperar una fila DVA  si IBUSCA_ARRENDATARIO no encuentra arrendatario se i)
  --%disabled(Falta el escenario de datos: TC-RN-073-1)
  PROCEDURE t_0212;

  --%test(TC RN 078 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Para registrar manualmente el valor de recuperacion  cambio de DVA_VLOR_DSFSE en)
  --%disabled(Falta el escenario de datos: TC-RN-078-A-1)
  PROCEDURE t_0213;

  --%test(TC RN 081 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al validar AMS_CDGO_AMPRO  si la descripcion del amparo  DSP_APR_DSCRPCION  no f)
  --%disabled(Falta el escenario de datos: TC-RN-081-1)
  PROCEDURE t_0214;

  --%test(TC RN 083 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al validar el concepto VSN  si la poliza no es SIMON  cuenta de PLZAS con NVL PO)
  --%disabled(Falta el escenario de datos: TC-RN-083-1)
  PROCEDURE t_0215;

  --%test(TC RN 084 1 en PRC_REGISTRAR_SINIESTRO  negativo  Poliza de desempleo  MARCA_POLIZA    D   no admite conceptos de recuperacion  EX)
  --%disabled(Falta el escenario de datos: TC-RN-084-1)
  PROCEDURE t_0216;

  --%test(TC RN 086 1 en PRC_REGISTRAR_SINIESTRO  negativo  El canon   01   normalmente se paga en 2 periodos  Cambiar los periodos a un val)
  --%disabled(Falta el escenario de datos: TC-RN-086-1)
  PROCEDURE t_0217;

  --%test(TC RN 088 1 en PRC_REGISTRAR_SINIESTRO  negativo  Para conceptos cuyo estado de cuenta es  S   VLRES_PRDCTO VPR_ESTDO_CNTA   VSN_F)
  --%disabled(Falta el escenario de datos: TC-RN-088-1)
  PROCEDURE t_0218;

  --%test(TC RN 089 1 en PRC_REGISTRAR_SINIESTRO  negativo  Para los demas conceptos  estado de cuenta distinto de  S    VSN_FCHA_DSDE no pu)
  --%disabled(Falta el escenario de datos: TC-RN-089-1)
  PROCEDURE t_0219;

  --%test(TC RN 090 1 en PRC_REGISTRAR_SINIESTRO  negativo  Conceptos con estado de cuenta  S   VSN_FCHA_HSTA no puede superar la fecha de m)
  --%disabled(Falta el escenario de datos: TC-RN-090-1)
  PROCEDURE t_0220;

  --%test(TC RN 091 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Otros conceptos  VSN_FCHA_HSTA no puede ser futura )
  --%disabled(Falta el escenario de datos: TC-RN-091-A-1)
  PROCEDURE t_0221;

  --%test(TC RN 091 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  En todos los conceptos  VSN_FCHA_HSTA no puede ser menor que VSN_FCHA_DSDE )
  --%disabled(Falta el escenario de datos: TC-RN-091-B-1)
  PROCEDURE t_0222;

  --%test(TC RN 105 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cualquier excepcion en el POST INSERT de AMS  incluida INSERTAR_RECUPERACION  se)
  --%disabled(Falta el escenario de datos: TC-RN-105-B-1)
  PROCEDURE t_0223;

  --%test(TC RN 115 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si la solicitud no tiene fila en RSGOS_VGNTES se informa que est  retirada y se )
  --%disabled(Falta el escenario de datos: TC-RN-115-1)
  PROCEDURE t_0224;

  --%test(TC RN 116 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Para una solicitud retirada con riesgo de recibos  la fecha de retiro es REN_FCH)
  --%disabled(Falta el escenario de datos: TC-RN-116-A-1)
  PROCEDURE t_0225;

  --%test(TC RN 116 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cualquier otro error al consultar la fecha de retiro se informa con mensaje gen )
  --%disabled(Falta el escenario de datos: TC-RN-116-B-1)
  PROCEDURE t_0226;

  --%test(TC RN 118 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si la solicitud no est  en el seguro  debe existir en SLCTDES_ESTDIOS  unida a A)
  --%disabled(Falta el escenario de datos: TC-RN-118-1)
  PROCEDURE t_0227;

  --%test(TC RN 121 1 en PRC_REGISTRAR_SINIESTRO  negativo  El concepto digitado debe existir en VLRES_PRDCTO para el ramo  Si existe  se ca)
  --%disabled(Falta el escenario de datos: TC-RN-121-1)
  PROCEDURE t_0228;

  --%test(TC RN 123 1 en PRC_REGISTRAR_SINIESTRO  negativo  Un concepto de un amparo no puede estar registrado en otro aviso de la misma sol)
  --%disabled(Falta el escenario de datos: TC-RN-123-1)
  PROCEDURE t_0229;

  --%test(TC RN 125 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si la mora es anterior a la vigencia actual  no hay recibo a la fecha de mora  e)
  --%disabled(Falta el escenario de datos: TC-RN-125-1)
  PROCEDURE t_0230;

  --%test(TC RN 132 1 en PRC_REGISTRAR_SINIESTRO  negativo  En el siniestro fraccionado con PERIODOS   2  si el per odo contable  V_PRDO  fo)
  --%disabled(Falta el escenario de datos: TC-RN-132-1)
  PROCEDURE t_0231;

  --%test(TC RN 134 1 en PRC_REGISTRAR_SINIESTRO  negativo  Se busca la fecha de aumento del valor asegurado en RSGOS_VGNTES_AMPRO del ampar)
  --%disabled(Falta el escenario de datos: TC-RN-134-1)
  PROCEDURE t_0232;

  --%test(TC RN 140 1 en PRC_REGISTRAR_SINIESTRO  negativo  En p lizas SIMON el d a de la fecha de mora debe coincidir con el d a de inicio )
  --%disabled(Falta el escenario de datos: TC-RN-140-1)
  PROCEDURE t_0233;

  --%test(TC RN 141 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cualquier error al consultar la p liza  incluido NO_DATA_FOUND  detiene el guard)
  --%disabled(Falta el escenario de datos: TC-RN-141-1)
  PROCEDURE t_0234;

  --%test(TC RN 146 1 en PRC_REGISTRAR_SINIESTRO  negativo  La fecha de aviso del siniestro  SNA_FCHA_AVSO  debe coincidir con la fecha de a)
  --%disabled(Falta el escenario de datos: TC-RN-146-1)
  PROCEDURE t_0235;

  --%test(TC RN 147 1 en PRC_REGISTRAR_SINIESTRO  negativo  Mantis 68851  GGM 19 10 2018   si el siniestro tiene conceptos con VPR_ESTDO_CNT)
  --%disabled(Falta el escenario de datos: TC-RN-147-1)
  PROCEDURE t_0236;

  --%test(TC RN 150 1 en PRC_REGISTRAR_SINIESTRO  negativo  Tras el POST  el aviso  cabecera DDAS_VGNTES_ARRNDMNTOS y AVSOS_SNSTROS  debe ex)
  --%disabled(Falta el escenario de datos: TC-RN-150-1)
  PROCEDURE t_0237;

  --%test(TC RN 152 1 en PRC_REGISTRAR_SINIESTRO  negativo  Debe existir al menos un registro en VLRES_DDAS de la solicitud y fecha de mora )
  --%disabled(Falta el escenario de datos: TC-RN-152-1)
  PROCEDURE t_0238;

  --%test(TC RN 162 1 en PRC_REGISTRAR_SINIESTRO  negativo  El siniestro queda objetado por cobertura de indemnizaci n si el vencimiento del)
  --%disabled(Falta el escenario de datos: TC-RN-162-1)
  PROCEDURE t_0239;

  --%test(TC RN 172 1 en PRC_REGISTRAR_SINIESTRO  negativo  Un concepto de siniestro  VPR_TPO_VLOR    S   cuyo valor avisado mensual supera )
  --%disabled(Falta el escenario de datos: TC-RN-172-1)
  PROCEDURE t_0240;

  --%test(TC RN 181 1 en PRC_BORRAR_CONCEPTO  negativo  No se puede borrar un concepto de un siniestro objetado  cuenta de AVSOS_SNSTROS)
  --%disabled(Falta el escenario de datos: TC-RN-181-1)
  PROCEDURE t_0241;

  --%test(TC RN 182 1 en PRC_BORRAR_CONCEPTO  negativo  Si el siniestro no esta objetado y el concepto existe en un recibo de caja con e)
  --%disabled(Falta el escenario de datos: TC-RN-182-1)
  PROCEDURE t_0242;

  --%test(TC RN 232 1 en PRC_ANULAR_SINIESTRO  negativo  El siniestro debe existir en AVSOS_SNSTROS por solicitud  siniestro  p liza y ra)
  --%disabled(Falta el escenario de datos: TC-RN-232-1)
  PROCEDURE t_0243;

  --%test(TC RN 236 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si GLOBAL DIRECCION    S   solicitud sin seguro y estudiada   la direcci n del i)
  --%disabled(Falta el escenario de datos: TC-RN-236-1)
  PROCEDURE t_0244;

  --%test(TC RN 239 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Fallback  si INSERTO   0 tras todas las fuentes  se insertan en DDAS_ARRNDTRIOS )
  --%disabled(Falta el escenario de datos: TC-RN-239-A-1)
  PROCEDURE t_0245;

  --%test(TC RN 239 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Debe quedar al menos un arrendatario en DDAS_ARRNDTRIOS para la solicitud y fech)
  --%disabled(Falta el escenario de datos: TC-RN-239-B-1)
  PROCEDURE t_0246;

  --%test(TC RN 250 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 02291 con la constraint SNA_RMO_FK  el ramo del aviso no existe )
  --%disabled(Falta el escenario de datos: TC-RN-250-1)
  PROCEDURE t_0247;

  --%test(TC RN 252 A 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 02292  hijo encontrado  err_code 40510  con SAL_SNA_FK  no se borra el aviso)
  --%disabled(Falta el escenario de datos: TC-RN-252-A-1)
  PROCEDURE t_0248;

  --%test(TC RN 252 B 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 02292 con PES_SNA_FK  no se borra el aviso si hay pagos efectuados )
  --%disabled(Falta el escenario de datos: TC-RN-252-B-1)
  PROCEDURE t_0249;

  --%test(TC RN 252 C 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 02292 con OBS_SNA_FK  no se borra el aviso si hay objeciones )
  --%disabled(Falta el escenario de datos: TC-RN-252-C-1)
  PROCEDURE t_0250;

  --%test(TC RN 252 D 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 02292 con LQS_SNA_FK  no se borra el aviso si hay liquidaciones )
  --%disabled(Falta el escenario de datos: TC-RN-252-D-1)
  PROCEDURE t_0251;

  --%test(TC RN 252 E 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 02292 con CND_SNA_FK  no se borra el aviso si hay contratos por devolver )
  --%disabled(Falta el escenario de datos: TC-RN-252-E-1)
  PROCEDURE t_0252;

  --%test(TC RN 252 F 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 02292 con AMS_SNA_FK  no se borra el aviso si hay amparos )
  --%disabled(Falta el escenario de datos: TC-RN-252-F-1)
  PROCEDURE t_0253;

  --%test(TC RN 252 G 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 02292 con AJS_SNA_FK  no se borra el aviso si hay ajustes )
  --%disabled(Falta el escenario de datos: TC-RN-252-G-1)
  PROCEDURE t_0254;

  --%test(TC RN 254 A 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 00001 con SNA_PK  aviso duplicado para el mismo siniestro y ramo )
  --%disabled(Falta el escenario de datos: TC-RN-254-A-1)
  PROCEDURE t_0255;

  --%test(TC RN 254 B 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 00001 con AMS_PK  amparo duplicado  el bloque de AMS lo atiende la llamada d)
  --%disabled(Falta el escenario de datos: TC-RN-254-B-1)
  PROCEDURE t_0256;

  --%test(TC RN 254 C 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 00001 con VSN_PK  adem s de mostrar el mensaje  pone  V_ERROR     S   Antes )
  --%disabled(Falta el escenario de datos: TC-RN-254-C-1)
  PROCEDURE t_0257;

  --%test(TC RN 256 A 1 en PRC_ANULAR_SINIESTRO  negativo  ORA 00001 con una llave primaria distinta de las cuatro conocidas  o ORA 02290  )
  --%disabled(Falta el escenario de datos: TC-RN-256-A-1)
  PROCEDURE t_0258;

  --%test(TC RN 256 B 1 en PRC_ANULAR_SINIESTRO  negativo  Errores definidos por el usuario ORA 20000 a ORA 20999  se muestra  Error    m s)
  --%disabled(Falta el escenario de datos: TC-RN-256-B-1)
  PROCEDURE t_0259;

  --%test(TC RN 262 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  Validaci n de  tem de la causa  llama a CGFK CHK_SNA_SNA_CAS_FK TRUE   Si la cau)
  --%disabled(Falta el escenario de datos: TC-RN-262-A-1)
  PROCEDURE t_0260;

  --%test(TC RN 262 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  La rutina de FK del generador busca la causa por c digo y ramo en CAUSAS_SNSTRO )
  --%disabled(Falta el escenario de datos: TC-RN-262-B-1)
  PROCEDURE t_0261;

  --%test(TC RN 263 A 1 en PRC_REGISTRAR_SINIESTRO  negativo  CGFK CHK_AMS_AMS_APR_FK rechaza los amparos  02  y  03  como no vigentes para ge)
  --%disabled(Falta el escenario de datos: TC-RN-263-A-1)
  PROCEDURE t_0262;

  --%test(TC RN 263 B 1 en PRC_REGISTRAR_SINIESTRO  negativo  Para amparos distintos de  02   03  se busca el amparo en AMPROS_PRDCTO por codi)
  --%disabled(Falta el escenario de datos: TC-RN-263-B-1)
  PROCEDURE t_0263;

  --%test(TC RN 268 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al actualizar DVA con la fecha de mora cambiada se muestra un aviso previo   E  )
  --%disabled(Falta el escenario de datos: TC-RN-268-1)
  PROCEDURE t_0264;

  --%test(TC RN NEW 03 1 en PRC_REGISTRAR_SINIESTRO  negativo  POST QUERY de SNA consulta la causa del siniestro  CAUSAS_SNSTRO por causa y ram)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-03-1)
  PROCEDURE t_0265;

  --%test(TC RN NEW 07 1 en PRC_REGISTRAR_SINIESTRO  negativo  POST QUERY de AMS  el c digo de amparo debe existir en AMPROS_PRDCTO  CGFK CHK_A)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-07-1)
  PROCEDURE t_0266;

  --%test(TC RN NEW 100 1 en PRC_REGISTRAR_SINIESTRO  negativo  FU_ACTUALIZA_DEUDA  verificaci n final  Mantis 24735  GGM 25 03 2014   si tras r)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-100-1)
  PROCEDURE t_0267;

  --%test(TC RN NEW 103 1 en PRC_REGISTRAR_SINIESTRO  negativo  Los per odos de un concepto de valor  VSN_PRDOS  deben ser mayores que cero  La )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-103-1)
  PROCEDURE t_0268;

  --%test(TC RN NEW 104 1 en PRC_BORRAR_CONCEPTO  negativo  Un siniestro debe tener al menos un concepto de valor  En la forma  VALIDAR_DEUD)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-104-1)
  PROCEDURE t_0269;

  --%test(TC RN NEW 19 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cualquier excepci n no controlada en WHEN VALIDATE ITEM de DVA_NMRO_SLCTUD se in)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-19-1)
  PROCEDURE t_0270;

  --%test(TC RN NEW 21 1 en PRC_REGISTRAR_SINIESTRO  negativo  Al pasar de DRV_FCHA_AVISO  si existe un siniestro de la solicitud en estado obj)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-21-1)
  PROCEDURE t_0271;

  --%test(TC RN NEW 33 1 en PRC_REGISTRAR_SINIESTRO  negativo  VERIFICAR_SIN_ANTERIOR reinicia SNSTRO_DOBLE a  N  y  si ya existe un aviso con )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-33-1)
  PROCEDURE t_0272;

  --%test(TC RN NEW 34 1 en PRC_REGISTRAR_SINIESTRO  negativo  Un concepto distinto de siniestro  VPR_ESTDO_CNTA     S   recuperaci n  no puede)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-34-1)
  PROCEDURE t_0273;

  --%test(TC RN NEW 35 1 en PRC_REGISTRAR_SINIESTRO  negativo  Doble reporte con el mes anterior  si existe un aviso de la solicitud con fecha )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-35-1)
  PROCEDURE t_0274;

  --%test(TC RN NEW 36 1 en PRC_REGISTRAR_SINIESTRO  negativo  Solicitud 4093604  GGM 13 03 2009   doble reporte por liquidaciones pagadas  Si )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-36-1)
  PROCEDURE t_0275;

  --%test(TC RN NEW 46 1 en PRC_REGISTRAR_SINIESTRO  negativo  Cualquier error no manejado en el PRE INSERT de SNA se informa con el prefijo de)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-46-1)
  PROCEDURE t_0276;

  --%test(TC RN NEW 47 1 en PRC_ANULAR_SINIESTRO  negativo  Cualquier otro error al consultar los pagos del inquilino detiene la anulaci n )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-47-1)
  PROCEDURE t_0277;

  --%test(TC RN NEW 48 1 en PRC_ANULAR_SINIESTRO  negativo  Un error al consultar pagos a la inmobiliaria detiene la anulaci n  NO_DATA_FOUN)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-48-1)
  PROCEDURE t_0278;

  --%test(TC RN NEW 54 1 en PRC_REGISTRAR_SINIESTRO  negativo  Errores al resolver el n mero de solicitud del arrendatario con NRO_SOL  seg n e)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-54-1)
  PROCEDURE t_0279;

  --%test(TC RN NEW 65 1 en PRC_REGISTRAR_SINIESTRO  negativo  Solicitud estudiada pero no ingresada al seguro  se marca GLOBAL DIRECCION    S )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-65-1)
  PROCEDURE t_0280;

  --%test(TC RN NEW 81 1 en PRC_REGISTRAR_SINIESTRO  negativo  Si falla la consulta del per odo contable en TRAER_PERIODOS se informa error con)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-81-1)
  PROCEDURE t_0281;

  --%test(TC RN NEW 90 1 en PRC_REGISTRAR_SINIESTRO  negativo  La LOV CGFK VSN_CNCPTO_VLOR lista los conceptos permitidos por ramo y amparo  VL)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-90-1)
  PROCEDURE t_0282;

  --%test(TC RN 035 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Estados y tipo de cobranza iniciales del aviso nuevo )
  --%disabled(Falta el escenario de datos: TC-RN-035-A-1)
  PROCEDURE t_0283;

  --%test(TC RN 038 1 en PRC_ANULAR_SINIESTRO  comportamiento  Un aviso SNA no se borra si tiene amparos hijos  AMS_CDGO_AMPRO con valor  )
  --%disabled(Falta el escenario de datos: TC-RN-038-1)
  PROCEDURE t_0284;

  --%test(TC RN 039 1 en PRC_ANULAR_SINIESTRO  comportamiento  Un amparo AMS no se borra si tiene conceptos hijos  VSN_CNCPTO_VLOR con valor  )
  --%disabled(Falta el escenario de datos: TC-RN-039-1)
  PROCEDURE t_0285;

  --%test(TC RN 040 1 en PRC_ANULAR_SINIESTRO  comportamiento  La deuda DVA no se borra si hay aviso  El trigger eval a  SNA SNA_CAUSA_SNSTRO  )
  --%disabled(Falta el escenario de datos: TC-RN-040-1)
  PROCEDURE t_0286;

  --%test(TC RN 042 A 1 en PRC_ANULAR_SINIESTRO  comportamiento  Al borrar un registro SNA  tecla de borrado  se verifica la integridad referenci)
  --%disabled(Falta el escenario de datos: TC-RN-042-A-1)
  PROCEDURE t_0287;

  --%test(TC RN 042 B 1 en PRC_ANULAR_SINIESTRO  comportamiento  Al borrar una deuda DVA se verifica CGRI CHK_DDAS_VGNTES_ARRNDMNTO TRUE  solicit)
  --%disabled(Falta el escenario de datos: TC-RN-042-B-1)
  PROCEDURE t_0288;

  --%test(TC RN 051 A 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  Bot n ARRENDATARIOS  si existe riesgo vigente en RSGOS_VGNTES para la solicitud )
  --%disabled(Falta el escenario de datos: TC-RN-051-A-1)
  PROCEDURE t_0289;

  --%test(TC RN 051 B 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  Sin riesgo vigente  NO_DATA_FOUND  se abre WINDOW2 y se consulta ARR_RET  arrend)
  --%disabled(Falta el escenario de datos: TC-RN-051-B-1)
  PROCEDURE t_0290;

  --%test(TC RN 052 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  ARR_RET muestra solo la fila m s reciente de RSGOS_RCBOS_NITS  m ximo RRN_FCHA_M)
  --%disabled(Falta el escenario de datos: TC-RN-052-1)
  PROCEDURE t_0291;

  --%test(TC RN 071 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  Solo se consultan deudas en estado  01   la deuda anulada   04  por ANULAR_SINIE)
  --%disabled(Falta el escenario de datos: TC-RN-071-1)
  PROCEDURE t_0292;

  --%test(TC RN 072 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  Los avisos del detalle SNA se limitan a estado de pago  00  o  03   un siniestro)
  --%disabled(Falta el escenario de datos: TC-RN-072-1)
  PROCEDURE t_0293;

  --%test(TC RN 075 A 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  El significado de SNA_ESTDO_SNSTRO se resuelve en el dominio ESTADO_SINIESTRO de)
  --%disabled(Falta el escenario de datos: TC-RN-075-A-1)
  PROCEDURE t_0294;

  --%test(TC RN 075 B 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  El significado de SNA_ESTDO_PGO se resuelve en el dominio ESTADO_SINIESPAGO  si )
  --%disabled(Falta el escenario de datos: TC-RN-075-B-1)
  PROCEDURE t_0295;

  --%test(TC RN 075 C 1 en PRC_CONSULTAR_SOLICITUD  comportamiento  El significado de AMS_ESTDO se resuelve en el dominio ESTADO_SINIESTRO  si el c )
  --%disabled(Falta el escenario de datos: TC-RN-075-C-1)
  PROCEDURE t_0296;

  --%test(TC RN 077 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Solo si el registro DVA esta CHANGED y los dias de desfase cambiaron respecto de)
  --%disabled(Falta el escenario de datos: TC-RN-077-1)
  PROCEDURE t_0297;

  --%test(TC RN 082 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Los amparos adicionales  02   03   04   05  marcan GLOBAL ADICIONALES     S   ca)
  --%disabled(Falta el escenario de datos: TC-RN-082-1)
  PROCEDURE t_0298;

  --%test(TC RN 100 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Al insertar el amparo  el bloque AMS hereda siempre la clave del aviso padre SNA)
  --%disabled(Falta el escenario de datos: TC-RN-100-1)
  PROCEDURE t_0299;

  --%test(TC RN 102 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Estado inicial del amparo en el alta  valor pagado 0 y estado  02  )
  --%disabled(Falta el escenario de datos: TC-RN-102-A-1)
  PROCEDURE t_0300;

  --%test(TC RN 102 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Auditoria del alta  usuario   parametro P_CODIGO_USUARIO  fecha de modificacion )
  --%disabled(Falta el escenario de datos: TC-RN-102-B-1)
  PROCEDURE t_0301;

  --%test(TC RN 110 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  La carga autom tica de riesgos  amparo b sico y conceptos de PR_BUSCAR_RSGOS_VGN)
  --%disabled(Falta el escenario de datos: TC-RN-110-1)
  PROCEDURE t_0302;

  --%test(TC RN 122 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Los conceptos de siniestro  VPR_TPO_VLOR    S   no permiten editar DRV_VLOR_AVSD)
  --%disabled(Falta el escenario de datos: TC-RN-122-1)
  PROCEDURE t_0303;

  --%test(TC RN 161 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Cualquier error o ausencia de l mite deja FCHA_VENC_LIM en NULL  con lo que no s)
  --%disabled(Falta el escenario de datos: TC-RN-161-1)
  PROCEDURE t_0304;

  --%test(TC RN 164 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Solo las p lizas de tipo  C   PLZAS POL_TPOPLZA  generan reserva  Antes se hace )
  --%disabled(Falta el escenario de datos: TC-RN-164-1)
  PROCEDURE t_0305;

  --%test(TC RN 166 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Solo se registra la reserva si el total acumulado es distinto de cero )
  --%disabled(Falta el escenario de datos: TC-RN-166-1)
  PROCEDURE t_0306;

  --%test(TC RN 269 A 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Valores por defecto al insertar DVA  fecha de desocupaci n   ltimo pago y cartas)
  --%disabled(Falta el escenario de datos: TC-RN-269-A-1)
  PROCEDURE t_0307;

  --%test(TC RN 269 B 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Auditor a del alta de DVA  usuario del par metro y fecha del sistema )
  --%disabled(Falta el escenario de datos: TC-RN-269-B-1)
  PROCEDURE t_0308;

  --%test(TC RN NEW 44 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Auditor a del alta del aviso  usuario del par metro y fecha de sistema  Fecha de)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-44-1)
  PROCEDURE t_0309;

  --%test(TC RN NEW 56 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Prioridad de fuentes de arrendatarios  primero riesgo vigente  RSGOS_VGNTES_NITS)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-56-1)
  PROCEDURE t_0310;

  --%test(TC RN NEW 62 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Al iniciar la carga autom tica se inicializan las banderas y acumulados del avis)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-62-1)
  PROCEDURE t_0311;

  --%test(TC RN NEW 64 1 en PRC_REGISTRAR_SINIESTRO  comportamiento  Si ni la mora ni el mes siguiente est n en riesgos vigentes o recibos  se toman )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-64-1)
  PROCEDURE t_0312;

END PKG_RGSTRO_SNSTROS_TEST;
/
