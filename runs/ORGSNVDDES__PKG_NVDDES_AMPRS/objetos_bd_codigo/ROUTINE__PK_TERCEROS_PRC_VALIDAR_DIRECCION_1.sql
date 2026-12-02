-- Packages/PK_TERCEROS.pkb, líneas 1200-1335
  1200|   procedure PRC_VALIDAR_DIRECCION(P_DIRECCION           IN VARCHAR2,
  1201|                                   P_DIRECCION_ESTANDAR  OUT VARCHAR2,
  1202|                                   P_MENSAJE_SALIDA      OUT VARCHAR2,
  1203|                                   P_CODIGO_SALIDA       OUT NUMBER)IS
  1204| 
  1205|      Direccion_Estandarizada  Varchar2(100);
  1206|      Direccion_Transformada   Varchar2(100);
  1207|      Es_Urbana                Number;
  1208|      Indice                   Number;
  1209|      Caracter                 Varchar2(1);
  1210| 
  1211|  BEGIN
  1212| 
  1213|     Direccion_Transformada := Upper(P_Direccion);
  1214| 
  1215| 
  1216|   Direccion_Transformada := Replace (Direccion_Transformada, 'AGRUPACION ', 'AGP ');
  1217|   Direccion_Transformada := Replace (Direccion_Transformada, 'NO ', ' ');
  1218|   Direccion_Transformada := Replace (Direccion_Transformada, 'NO. ', ' ');
  1219|   Direccion_Transformada := Replace (Direccion_Transformada, 'NUM ', ' ');
  1220|   Direccion_Transformada := Replace (Direccion_Transformada, 'NUMERO ', ' ');
  1221|   Direccion_Transformada := Replace (Direccion_Transformada, 'NRO ', ' ');
  1222|   Direccion_Transformada := Replace (Direccion_Transformada, 'N0 ', ' ');
  1223|   Direccion_Transformada := Replace (Direccion_Transformada, 'NNO ', ' ');
  1224| 
  1225| 
  1226|   Direccion_Transformada := Replace (Direccion_Transformada, 'APARTAMENT ', 'AP ');
  1227|   Direccion_Transformada := Replace (Direccion_Transformada, 'APARTAMEN ', 'AP ');
  1228|   Direccion_Transformada := Replace (Direccion_Transformada, 'APARTAME ', 'AP ');
  1229|   Direccion_Transformada := Replace (Direccion_Transformada, 'APARTAM ', 'AP ');
  1230|   Direccion_Transformada := Replace (Direccion_Transformada, 'APARTA ', 'AP ');
  1231|   Direccion_Transformada := Replace (Direccion_Transformada, 'APARTAMTO ', 'AP ');
  1232|   Direccion_Transformada := Replace (Direccion_Transformada, 'APART ', 'AP ');
  1233|   Direccion_Transformada := Replace (Direccion_Transformada, 'APAR ', 'AP ');
  1234|   Direccion_Transformada := Replace (Direccion_Transformada, 'APA ', 'AP ');
  1235|   Direccion_Transformada := Replace (Direccion_Transformada, 'APART ', 'AP ');
  1236|   Direccion_Transformada := Replace (Direccion_Transformada, 'APT ', 'AP ');
  1237|   Direccion_Transformada := Replace (Direccion_Transformada, 'BODEGAS ', 'BG ');
  1238|   Direccion_Transformada := Replace (Direccion_Transformada, 'BLOQUE ', 'BL ');
  1239|   Direccion_Transformada := Replace (Direccion_Transformada, 'BARRIO ', 'BRR ');
  1240|   Direccion_Transformada := Replace (Direccion_Transformada, 'CASA ', 'CA ');
  1241|   Direccion_Transformada := Replace (Direccion_Transformada, 'CACERIO ', 'CAS ');
  1242|   Direccion_Transformada := Replace (Direccion_Transformada, 'CASERIO ', 'CAS ');
  1243|   Direccion_Transformada := Replace (Direccion_Transformada, 'CENTRO COMERCIAL ', 'CC ');
  1244|   Direccion_Transformada := Replace (Direccion_Transformada, 'CIRCULAR ', 'CIR ');
  1245|   Direccion_Transformada := Replace (Direccion_Transformada, 'CLL ', 'CL ');
  1246|   Direccion_Transformada := Replace (Direccion_Transformada, 'CAMINO ', 'CN ');
  1247|   Direccion_Transformada := Replace (Direccion_Transformada, 'CONJUNTO ', 'CONJ ');
  1248|   Direccion_Transformada := Replace (Direccion_Transformada, 'CRA ', 'CR ');
  1249|   Direccion_Transformada := Replace (Direccion_Transformada, 'FINCA ', 'FCA ');
  1250|   Direccion_Transformada := Replace (Direccion_Transformada, 'KILOMETRO ', 'KM ');
  1251|   Direccion_Transformada := Replace (Direccion_Transformada, 'KILOMETR ', 'KM ');
  1252|   Direccion_Transformada := Replace (Direccion_Transformada, 'KILOMET ', 'KM ');
  1253|   Direccion_Transformada := Replace (Direccion_Transformada, 'KILOME ', 'KM ');
  1254|   Direccion_Transformada := Replace (Direccion_Transformada, 'KILOM ', 'KM ');
  1255|   Direccion_Transformada := Replace (Direccion_Transformada, 'KILO ', 'KM ');
  1256|   Direccion_Transformada := Replace (Direccion_Transformada, 'LOTE ', 'LT ');
  1257|   Direccion_Transformada := Replace (Direccion_Transformada, 'PARCELA ', 'PA ');
  1258|   Direccion_Transformada := Replace (Direccion_Transformada, 'MANZANA ', 'MZ ');
  1259|   Direccion_Transformada := Replace (Direccion_Transformada, 'MANZ ', 'MZ ');
  1260|   Direccion_Transformada := Replace (Direccion_Transformada, 'PUENTE ', 'PN ');
  1261|   Direccion_Transformada := Replace (Direccion_Transformada, 'PREDIO ', 'PD ');
  1262|   Direccion_Transformada := Replace (Direccion_Transformada, 'URBANIZACION ', 'UBN ');
  1263|   Direccion_Transformada := Replace (Direccion_Transformada, 'VEREDA ', 'VDA ');
  1264|   Direccion_Transformada := Replace (Direccion_Transformada, 'ZON ', 'ZN ');
  1265|   Direccion_Transformada := Replace (Direccion_Transformada, 'ZONA ', 'ZN ');
  1266|   Direccion_Transformada := Replace (Direccion_Transformada, 'AVENIDA CARRERA ', 'AK ');
  1267| 
  1268|   Direccion_Transformada := Replace (Direccion_Transformada, 'CARRETERA ', 'CRT ');
  1269|   Direccion_Transformada := Replace (Direccion_Transformada, 'CARRETE ', 'CRT ');
  1270| 
  1271|   Direccion_Transformada := Replace (Direccion_Transformada, 'INTERIOR ', 'IN ');
  1272|   Direccion_Transformada := Replace (Direccion_Transformada, 'INTERIO ', 'IN ');
  1273|   Direccion_Transformada := Replace (Direccion_Transformada, 'INTERI ', 'IN ');
  1274|   Direccion_Transformada := Replace (Direccion_Transformada, 'INTER ', 'IN ');
  1275|   Direccion_Transformada := Replace (Direccion_Transformada, 'INT ', 'IN ');
  1276| 
  1277|   Direccion_Transformada := Replace (Direccion_Transformada, 'GARAJE ', 'GJ ');
  1278|   Direccion_Transformada := Replace (Direccion_Transformada, 'GARAJ ', 'GJ ');
  1279|   Direccion_Transformada := Replace (Direccion_Transformada, 'GARA ', 'GJ ');
  1280|   Direccion_Transformada := Replace (Direccion_Transformada, 'GAR ', 'GJ ');
  1281| 
  1282|   Direccion_Transformada := Replace (Direccion_Transformada, 'LOCAL ', 'LC ');
  1283|   Direccion_Transformada := Replace (Direccion_Transformada, 'LOCA ', 'LC ');
  1284|   Direccion_Transformada := Replace (Direccion_Transformada, 'LOC ', 'LC ');
  1285| 
  1286|   Direccion_Transformada := Replace (Direccion_Transformada, 'OFICINA ', 'OF ');
  1287|   Direccion_Transformada := Replace (Direccion_Transformada, 'OFICIN ', 'OF ');
  1288|   Direccion_Transformada := Replace (Direccion_Transformada, 'OFICI ', 'OF ');
  1289|   Direccion_Transformada := Replace (Direccion_Transformada, 'OFIC ', 'OF ');
  1290|   Direccion_Transformada := Replace (Direccion_Transformada, 'OFI ', 'OF ');
  1291| 
  1292| 
  1293|     Indice := 1;
  1294|     While Indice <= Length(Direccion_Transformada) Loop
  1295| 
  1296|       Caracter := Substr(Direccion_Transformada, Indice, 1);
  1297|       If (Ascii(Caracter) < 48) Or
  1298|          (Ascii(Caracter) > 57 And Ascii(Caracter) < 65) Or
  1299|          (Ascii(Caracter) > 90)
  1300|          Then
  1301|               Direccion_Transformada := Replace (Direccion_Transformada, Caracter, ' ');
  1302|       End If;
  1303| 
  1304|       Indice := Indice + 1;
  1305| 
  1306|     End Loop;
  1307| 
  1308| 
  1309| 
  1310| 
  1311|  --     P_Direccion := Direccion_Transformada;
  1312| 
  1313|       PKG_VALIDACIONES_TER.PRC_VALIDAR_DIRECCION ( Direccion_Transformada, P_DIRECCION_ESTANDAR, P_CODIGO_SALIDA, P_MENSAJE_SALIDA );
  1314| 
  1315|       Direccion_Estandarizada := Pk_Terceros.F_Estandarizacion_Direcciones(P_Direccion_Estandar, Es_Urbana);
  1316|       If
  1317|         (Direccion_Estandarizada Like 'CR %' Or
  1318|          Direccion_Estandarizada Like 'CL %' Or
  1319|          Direccion_Estandarizada Like 'TV %' Or
  1320|          Direccion_Estandarizada Like 'DG %')
  1321|          Then
  1322|            If Es_Urbana = 0
  1323|               Then P_DIRECCION_ESTANDAR := Null;
  1324|                    P_Mensaje_Salida     := 'Direcci�n Urbana No Cumple Estandarizaci�n';
  1325|                    P_Codigo_Salida      := -20500;
  1326|               Else
  1327|                    P_DIRECCION_ESTANDAR := Direccion_Estandarizada;
  1328|                    P_Mensaje_Salida     := Null;
  1329|            End If;
  1330|          Elsif Direccion_Estandarizada Like 'C %'
  1331|                Then P_DIRECCION_ESTANDAR := Null;
  1332|                     P_Mensaje_Salida     := 'Direcci�n Urbana No Cumple Estandarizaci�n';
  1333|                     P_Codigo_Salida      := -20501;
  1334|          End If;
  1335|  END;
