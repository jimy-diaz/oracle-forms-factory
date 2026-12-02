<!-- doc L7-L36 -->
### 1.1 Información General

| Campo | Valor |
|-------|-------|
| **Nombre del Módulo** | OPE_RGSTRO_ADCNLES |
| **Nombre de la Forma** | ORGSNVDDES |
| **Título** | REGISTRA LAS NOVEDADES DE LOS AMPAROS |
| **Fecha Creación** | 30/07/98 09:49 |
| **Aplicación** | SISA Versión 1 |
| **Propósito** | Registrar manualmente las novedades de los amparos básicos del Seguro de Arrendamiento |
| **Menú Asociado** | MENUDEF |
| **Ventana Principal** | ROOT_WINDOW (Tipos de Novedades) |
| **Sistema de Coordenadas** | Real (Inch) |
| **Unidad de Validación** | Item |

**Funciones de Negocio Implementadas:**
- **REG_BASICO**: Registra las novedades del amparo Básico del seguro
- **REG_ADIC**: Registra manualmente las novedades de los amparos básicos del Seguro de Arrendamiento

**Bibliotecas PL/SQL Adjuntas:**

| Biblioteca | Ubicación |
|-----------|-----------|
| OFG4BSL | OFG4BSL |
| OFG4MES | OFG4MES |
| SEGURO | SEGURO |
| OFG4TEL | OFG4TEL |

---


<!-- doc L188-L208 -->
### 1.3 Parámetros de Entrada

| Parámetro | Tipo | Valor Inicial | Propósito |
|-----------|------|---------------|-----------|
| P_CODIGO_CLASE | Char | 00 | Clase de póliza (siempre '00' para colectivas) |
| P_CODIGO_RAMO | Char | 12 | Ramo de seguro (12 = Arrendamiento) |
| P_CODIGO_COMPAÑIA | Char | 40 | Código compañía (Aseguradora El Libertador) |
| P_NOMBRE_COMPANIA | Char | Aseguradora El Libertador S.A. | Nombre para presentación |
| P_CODIGO_SUCURSAL | Char | 2501 | Código sucursal (Bogotá) |
| P_NOMBRE_SUCURSAL | Char | Bogotá | Nombre sucursal para presentación |
| P_CODIGO_MODULO | Char | 2 | Módulo: 2=Operación, 3=Indemnización. Controla qué novedades se habilitan |
| P_NOMBRE_MODULO | Char | | Nombre del módulo para encabezado |
| P_CODIGO_USUARIO | Char | 28816359 | Código del usuario logueado |
| P_CODIGO_TRANSACCION | Number | | Código de la transacción de menú |
| P_NOMBRE_TRANSACCION | Char | | Nombre transacción para título de ventana |
| P_PERMISOS | Char | | Permisos del usuario |

**Nota sobre P_CODIGO_MODULO:** Cuando es '3' (Indemnización), se deshabilitan las novedades de Ingreso, Retiro, Cambio de Inmueble, Devolución de Primas, Cesión de Contratos y Reingreso. Solo queda habilitado el Aumento de Valor Asegurado.

---


<!-- doc L1321-L1334 -->
### 3.3 Restricciones por Tipo de Operación

| Aspecto | 01 Ingreso | 02 Retiro | 03 Modif. | 04 Aumento | 05 Reingreso | 06 Cesión | 07 Cambio Inmb. | 09 Devol. | 10 Devol.Pol | 15 Ret.Cuota | 17 Dir.Riesgo |
|---------|-----------|----------|----------|-----------|-------------|----------|---------------|----------|-----------|------------|-------------|
| SES_DRCCION | Editable | — | Editable | — | — | — | — | — | — | — | — |
| SES_DSTNO_INMBLE | Editable | — | — | — | — | — | — | — | — | — | — |
| SES_TPO_INMBLE | Editable | — | — | — | — | — | — | — | — | — | — |
| RAV.NUEVO_VALOR | Editable | Solo lectura | — | Editable | Editable | Solo lectura | Editable | — | — | — | — |
| RAV.FECHA_NVDAD | Editable | Editable | — | Editable | Editable | Editable | Editable | — | — | — | — |
| Ventana modal | — | — | — | — | — | PAGE_4 | PAGE_2 | PAGE_5 | PAGE_7 | — | PAGE_8 |
| Módulo 3 permitido | No | No | Sí | Sí | No | No | No | No | No | Sí | Sí |

---


<!-- doc L1335-L1386 -->
### 3.4 Validaciones de Estado y Precondiciones

#### Operación: Cualquier Novedad (DESPLEGAR_DATOS)

| # | ID | Precondición | Mensaje si falla |
|---|----|--------------|--------------------|
| 1 | RN-044 | Debe seleccionar tipo de novedad | "Ingrese la novedad que desea realizar" |
| 2 | RN-045 | Debe digitar número de solicitud | "Digite el número de la solicitud" |
| 3 | RN-002 | Póliza no puede ser Individual | "La póliza es Individual no puede grabar" |
| 4 | RN-003 | Póliza no puede ser Garantía 820 | "La póliza es de Garantía 820" |
| 5 | RN-004 | Póliza no puede ser NIT 860005412 | "No puede registrar ninguna novedad" |

#### Operación: Ingreso al Seguro (01)

| # | ID | Precondición | Mensaje si falla |
|---|----|--------------|--------------------|
| 1 | RN-007 | Cuota no puede estar ya asegurada | "La cuota de Admon esta asegurada" |
| 2 | RN-006 | Fechas de novedades deben ser iguales | "Las Fechas No Pueden Ser Diferentes" |
| 3 | — | PKG_OPERACION.PRC_VALIDA_MANUAL sin rechazo | (mensaje del rechazo) |

#### Operación: Cesión de Contratos (06)

| # | ID | Precondición | Mensaje si falla |
|---|----|--------------|--------------------|
| 1 | RN-017 | Póliza destino ≠ póliza origen | "No puede realizar la cesión a la misma agencia" |
| 2 | RN-018 | Póliza destino vigente | "La póliza no se encuentra vigente" |
| 3 | RN-019 | Retiro registrado previamente | "El Retiro no se encuentra registrado" |
| 4 | RN-021 | Solicitud no vigente | "El retiro NO se encuentra registrado" |
| 5 | RN-020 | No ceder retroactivamente a póliza nueva | "No se puede realizar cesiones con anterioridad" |

#### Operación: Cambio de Inmueble (07)

| # | ID | Precondición | Mensaje si falla |
|---|----|--------------|--------------------|
| 1 | RN-023 | Solo desde amparo básico (01) | "Solo puede realizarse para el Amparo Básico" |
| 2 | RN-024 | Valor asegurado > 0 | "El Valor Asegurado no puede ser cero" |
| 3 | RN-025 | Dirección obligatoria | "Debe digitar la Dirección del Nuevo Inmueble" |

#### Operación: Devolución de Primas (09) - Amparo 13 (Cláusula Penal)

| # | ID | Precondición | Mensaje si falla |
|---|----|--------------|--------------------|
| 1 | RN-048 | Valor de devolución obligatorio | "Debe digitar el valor de la devolución" |
| 2 | RN-047 | Tasa del riesgo > 0 | "La tasa del riesgo es cero" |
| 3 | RN-027 | Valor ≥ 1 peso | "El valor es menor a 1 peso" |
| 4 | RN-028 | Valor ≤ prima neta | "El valor supera el valor de la prima" |
| 5 | RN-029 | Ingresado hace < 12 meses | "Fue ingresado hace mas de un año" |
| 6 | RN-030 | Sin siniestro en el amparo | "La solicitud presenta siniestro" |
| 7 | RN-031 | Amparo retirado | "No se encuentra retirado" |

---


<!-- doc L2422-L2493 -->
## APÉNDICE C: PARTICULARIDADES Y GOTCHAS

### C.1 La Fecha con Hora (Mantis MABO 01/2019)

La novedad se registra con fecha + hora del sistema para evitar colisiones:
```plsql
FECHA := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
```
Esto genera una fecha como `01/03/2019 14:35:22` donde el día es el digitado por el usuario pero la hora es la del momento de ejecución.

### C.2 El Flag GLOBAL.CONTADOR (Cuota como Aumento)

Cuando el usuario ingresa una solicitud que solo tiene concepto cuota ('02') como registro a modificar:
1. KEY-COMMIT cuenta cuántos registros hay y cuántos son concepto '02'
2. Si `v_contador = 1 AND GLOBAL.CONTADOR = 1`: marca que la cuota es el único registro
3. En INGRESO_SEGURO: si `GLOBAL.CONTADOR = 1` → `GLOBAL.NOVEDAD_INGRESO := '04'` (trata como aumento, no ingreso)

**Propósito:** Cuando se agrega solo cuota de administración a una solicitud ya asegurada, se procesa como aumento (04) para no duplicar el ingreso del básico.

### C.3 Duplicación de Código de Certificado

El patrón de creación de certificado (CER_SEQ.NEXTVAL + INSERT INTO CRTFCDOS FROM PLZAS) aparece **3 veces** en INGRESO_SEGURO:
1. Cuando hay rechazo y usuario elige "Rechazar" → necesita certificado para INSERTA_RECHAZO
2. Cuando hay rechazo tipo Warning y usuario elige "Continuar" → necesita certificado para PRC_NOVEDADES
3. Cuando no hay rechazo → necesita certificado para PRC_NOVEDADES

**Nota para migración:** Este código puede refactorizarse en un solo procedimiento `OBTENER_O_CREAR_CERTIFICADO`.

### C.4 Bloque SES — No es Realmente un Bloque de BD

Aunque SES tiene `Database Data Block = No` en la definición, muchos de sus items tienen `Database Item = Yes`. Esto se debe a que originalmente fue generado como bloque de BD pero fue cambiado a control. Los items con `Database Item = Yes` son vestigios — la carga real se hace 100% programática en DESPLEGAR_DATOS.

### C.5 POST-FORM Guarda la PK

```plsql
:GLOBAL.CG$SES_SES_NMRO := :SES.SES_NMRO;
```
Esto permite a la forma que llame a ORGSNVDDES (si se invoca vía CALL_FORM) conocer en qué solicitud quedó posicionado el usuario.

### C.6 Diferencia entre RAV Cargado y RAV de BD

El bloque RAV está vinculado a RSGOS_VGNTES_AVLOR pero:
- **No se usa EXECUTE_QUERY** — los datos se cargan vía CREATE_RECORD + asignación
- **No se hace COMMIT automático** vía DML de Forms — las escrituras se hacen todas vía PKG_OPERACION.PRC_NOVEDADES
- El campo `NUEVO_VALOR` es `Database Item = No` — es puramente de UI para que el usuario digite el nuevo valor

### C.7 Manejo de Mensajes 'restringido'

Cuando PKG_OPERACION.PRC_NOVEDADES retorna un mensaje que contiene la palabra 'restringido', la forma lo trata como **informativo** (no detiene la operación):
```plsql
IF MENSAJE LIKE '%restringido%' THEN
    MOSTRAR_MENSAJE(MENSAJE, 'I', FALSE);
    MENSAJE := NULL;  -- Limpia para continuar
END IF;
```
Esto permite que el usuario vea el aviso de restricción (ej. "cliente restringido") pero la novedad se ejecuta igual.

### C.8 Validación de Fechas — Prioridad del Canon

La fecha del canon (concepto '01') es la "ancla" contra la cual se validan las fechas de otros conceptos:
1. Al cargar la primera vez: `global.fecha_canon := to_char(:SES.SES_FCHA_INGRSO,'yyyymmdd')`
2. Al navegar en RAV sobre concepto '01': se actualiza `global.fecha_canon`
3. Las validaciones de fecha de otros conceptos verifican que no sean retroactivos respecto al canon

### C.9 Tabla NVDDES_CTA — Solo para Concepto Cuota

La tabla `NVDDES_CTA` solo se usa cuando el concepto es '02' (cuota de administración). Registra:
- Amparo, solicitud, póliza, clase, ramo
- Tipo novedad (siempre GLOBAL.NOVEDAD_INGRESO)
- Fecha novedad, certificado, usuario, fecha actualización

**Mantis 76421:** Se hace DELETE previo antes del INSERT para evitar problemas con registros existentes del mismo periodo.
