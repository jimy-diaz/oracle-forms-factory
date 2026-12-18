<!-- doc L7-L48 -->
### 1.1 Información General

| Campo | Valor |
|-------|-------|
| **Nombre del Módulo** | IDVLCIONCNTRTOS (internamente ISSPNSIONPGOS) |
| **Título de Ventana** | Devolución de Contratos |
| **Fecha de Creación** | 29/09/1998 |
| **Última Modificación** | SISA 29/09/98 16:32 (Created by Oracle Forms Generator for Oracle Forms Version 4.5.9.0.0) |
| **Aplicación** | SISA Versión 1 |
| **Propósito** | Gestionar la devolución (terminación o desistimiento) de contratos de arrendamiento asociados a siniestros. Permite consultar el estado del contrato/siniestro, calcular la deuda con la inmobiliaria, registrar la causal de devolución y ejecutar el proceso de devolución invocando PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION. |
| **Menú Asociado** | MENUDEF |
| **Template** | TEMPLATESAI.fmb |
| **Sistema de Coordenadas** | Real (Inch) |
| **Unidad de Validación** | Item |
| **Navegación de Mouse** | Form |
| **Canvas Principal** | CG$PAGE_1 (Content) |
| **Canvas Toolbar** | C_ENCABEZADO_NEGOCIO (Horizontal Toolbar) |
| **Ventana Principal** | ROOT_WINDOW (Document) |
| **Primer Bloque de Navegación** | SNA |

**Funciones de Negocio Implementadas:**

- **Consulta de Siniestros del Contrato**: Consulta avisos de siniestro (AVSOS_SNSTROS) por número de solicitud, filtrando contratos no terminados ni desistidos, y carga datos complementarios del inquilino, canon, cuota de administración, dirección, deuda y amparo.
- **Cálculo de Deuda**: Invoca CONSULTAR_DEUDA_DEV para calcular el valor a descontar o girar a la inmobiliaria según el tipo de siniestro (recuperatorio o no).
- **Registro de Devolución**: Permite registrar la causal de devolución (código + texto) y el estado final del contrato (Terminado '03' o Desistido '04').
- **Ejecución de Devolución**: Invoca PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION para ejecutar el proceso completo de devolución, incluyendo cambio de estado del siniestro y liquidación.
- **Navegación a Formas Auxiliares**: Permite abrir JATRZCNES_RVRSNES (Autorización de Reversiones) e ISSPNSIONPGOS_CNSLTA (Consulta de Suspensión de Pagos).
- **Validación de Estado del Contrato**: Verifica que el contrato no esté ya terminado o desistido antes de permitir la devolución, y valida la coherencia entre estado del siniestro y tipo de devolución.
- **Control de Módulo Jurídico**: Restringe que el módulo jurídico (módulo '5') no pueda devolver contratos por concepto de desistimiento ('04').

**Bibliotecas PL/SQL Adjuntas:**

| Biblioteca | Ubicación |
|-----------|-----------|
| OFG4BSL | OFG4BSL |
| LIQUIDADEUDAS | LiquidaDeudas |
| SEGURO | seguro |
| OFG4TEL | OFG4TEL |
| OFG4MES | Ofg4mes |

---


<!-- doc L108-L126 -->
### 1.3 Parámetros de Entrada

| Parámetro | Tipo | Valor Inicial | Propósito |
|-----------|------|---------------|-----------|
| P_CODIGO_CLASE | Char | `00` | Código de clase de póliza; usado en consultas de riesgos vigentes y recibos |
| P_CODIGO_RAMO | Char | `12` | Código del ramo de arrendamiento; filtra siniestros y amparos |
| P_CODIGO_COMPAÑIA | Char | `40` | Código de la compañía (El Libertador); valida póliza por sucursal |
| P_NOMBRE_COMPANIA | Char | `Aseguradora El Libertador S.A.` | Nombre para encabezado corporativo |
| P_CODIGO_SUCURSAL | Char | `2501` | Código de sucursal; valida que la póliza pertenezca a la sucursal |
| P_NOMBRE_SUCURSAL | Char | `Bogotá` | Nombre de sucursal para encabezado |
| P_CODIGO_MODULO | Char | `3` | Código del módulo (3=Indemnizaciones, 5=Jurídico); restringe tipo de devolución en módulo jurídico |
| P_NOMBRE_MODULO | Char | (vacío) | Nombre del módulo para título de forma |
| P_CODIGO_USUARIO | Char | `51555958` | Código del usuario que registra la devolución; se copia a CND_USRIO |
| P_CODIGO_TRANSACCION | Number | (vacío) | Código de transacción |
| P_NOMBRE_TRANSACCION | Char | (vacío) | Nombre de transacción para título de ventana |
| P_PERMISOS | Char | (vacío) | Nivel de permisos: '1' = todo, '2' = solo consulta |

---


<!-- doc L830-L842 -->
### 3.3 Validaciones de Estado y Precondiciones

#### Operación: Guardar (KEY-COMMIT → GRABAR)

1. **RN-015**: El contrato no debe estar ya devuelto (DVA_ESTDO != '02')
2. **RN-011**: Si módulo jurídico (5), no se puede usar estado Desistido ('04')
3. **RN-012**: El estado del siniestro no debe ser '03', '04' o '09' (ya terminado/desistido)
4. **RN-013**: Si siniestro vigente (estado != '01'), no se puede desistir ('04') — debe terminar
5. **RN-014**: Si siniestro nuevo ('01') y se quiere terminar ('03'), debe tener pagos previos
6. **RN-016**: Confirmación del usuario según valor de deuda

---


<!-- doc L843-L853 -->
### 3.4 Control de Acceso por Rol

| Permiso | Campo/Funcionalidad Restringida | Efecto |
|---------|--------------------------------|--------|
| P_PERMISOS = '1' | Todos los bloques | Acceso completo (INSERT/UPDATE/DELETE habilitados) |
| P_PERMISOS = '2' | Todos los bloques | Solo consulta (INSERT/UPDATE/DELETE deshabilitados) |
| P_CODIGO_MODULO = '5' (Jurídico) | Estado Desistido ('04') | No puede seleccionar Desistido; solo Terminado |
| P_CODIGO_MODULO = '3' (Indemnizaciones) | Todos | Acceso sin restricción de tipo |

---

