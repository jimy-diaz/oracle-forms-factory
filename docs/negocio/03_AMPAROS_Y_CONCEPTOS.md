# 3. Amparos, conceptos y valores

## Qué es un amparo

Un **amparo** es **una cobertura específica del seguro**: una cosa concreta que la aseguradora promete pagar si el inquilino incumple. Un seguro de arrendamiento no cubre "todo": cubre lo que sus amparos digan. Cada amparo tiene su propio valor asegurado y su propia prima.

Analogía: un seguro de carro puede tener amparo de choque, de robo y de responsabilidad civil. Cada uno cubre algo distinto y se paga por separado. En arrendamiento los amparos cubren distintas deudas del inquilino.

### Amparos del ramo 12 (arrendamiento)

Están en la tabla paramétrica `AMPROS_PRDCTO`. Cifras de uso según la documentación del ciclo de vida:

| Código | Qué cubre | Riesgos que lo usan |
|:---:|---|---:|
| **01** | **Amparo básico:** el canon de arrendamiento y la cuota de administración | 295.069 |
| 04 | Integral de servicios públicos | 8.906 |
| 05 | Daños y faltantes de inventario | 1.609 |
| 06 | Expensas comunes ordinarias | 8 |
| 07 | Integral sin telefonía | 15 |
| 08 | Integral completo: servicios públicos y telefonía | 164.119 |
| 09 | Cargo fijo y cargo por consumo | 307 |
| 11 | Hogar (genera una póliza separada en Tronador) | 7.782 |
| 12 | Cuotas de administración de copropiedades | 19.241 |
| 13 | Cláusula penal | 944 |

### Quién decide los amparos

No se eligen en el estudio. Se asignan **al ingresar el inmueble al seguro**:

- **Póliza colectiva:** la póliza ya trae amparos negociados con la inmobiliaria y todas las solicitudes los heredan.
- **Póliza individual:** el propietario los elige al expedir la póliza en Simón Web.

### Amparo básico y amparos adicionales

- El **amparo básico (01)** es el que casi todos los riesgos tienen. Al registrar un siniestro, si no se dice otra cosa, se afecta el básico.
- Los **amparos adicionales** se pueden sumar a un siniestro ya registrado. El paquete acepta los **04 y 05** como adicionales. Los códigos **02 y 03** están **retirados** en la tabla de productos (estado R) y se rechazan con el código 1019. Los amparos **06 a 13** están vigentes en el producto pero el paquete hoy los rechaza con 1001 (hallazgo D-6, pendiente de decisión de negocio).
- Un siniestro puede tener varios amparos afectados. Cada uno vive en su propia fila (`AMPROS_SNSTROS`).
- Un amparo adicional solo se puede registrar si el inmueble ya fue desocupado (código 1021 en caso contrario).

> **Hallazgo de las pruebas (2026-12-02):** `AMPROS_PRDCTO` marca los amparos 04 a 13 como adicionales vigentes y el 02 y el 03 como retirados. El paquete reproduce la lista fija de la forma (04 y 05) y por eso rechaza el resto. En los datos de desarrollo hay avisos con amparos como el 08. Por confirmar con negocio si el registro debe aceptarlos. Detalle en `PROPUESTA_correcciones_pruebas_2026-12-02.md`, defecto D-6.

## Qué es un concepto de valor

Dentro de cada amparo, el dinero se desglosa en **conceptos de valor**: son las "partidas" que se aseguran. El código está en la tabla `VLRES_PRDCTO`.

| Código | Concepto | Ejemplo |
|:---:|---|---|
| **01** | **Canon** de arrendamiento | 1.200.000 por mes |
| **02** | **Cuota de administración** | 300.000 por mes |
| 03 | Servicios públicos | |
| 05 | Daños y faltantes | |
| 07 | Arrendamientos | |
| RE01, RE02 | **Recuperación por desfase** del canon y de la cuota | Ver "Desfase" más abajo |
| RM01, RM02 | **Recuperación mensual** del canon y de la cuota | |

Cada concepto es de uno de dos tipos (`VPR_TPO_VLOR`):

- **S (siniestro):** una partida que la aseguradora paga.
- **R (recuperación):** una partida de dinero que se **recupera** del inquilino. El valor constituido de una recuperación se muestra completo, sin dividir por periodos.

La **relación** es: un siniestro tiene uno o más **amparos**; cada amparo tiene uno o más **conceptos**; cada concepto tiene valores y fechas.

```mermaid
flowchart TD
    S[Aviso de siniestro<br/>AVSOS_SNSTROS] --> A1[Amparo 01 básico<br/>AMPROS_SNSTROS]
    S --> A2[Amparo 04 adicional]
    A1 --> C1[Concepto 01 canon<br/>VLRES_SNSTROS]
    A1 --> C2[Concepto 02 cuota]
    A2 --> C3[Concepto 03 servicios]
```

## Valor avisado y valor constituido

Cada concepto lleva dos montos. La documentación no los define con estas palabras, por eso esta lectura es una **interpretación (por confirmar con negocio)**:

- **Valor avisado:** el monto que se reporta como adeudado en el aviso del siniestro.
- **Valor constituido:** el monto que la aseguradora reconoce y aparta para pagar (en seguros se llama reserva constituida).

El paquete nunca acepta un siniestro con ambos valores en cero (código 1031). En los conceptos de recuperación, el constituido no se divide por periodos. Para los demás, el valor mensual es el total dividido por los periodos (regla RN-NEW-09).

## Periodos

Un **periodo** es un mes de arriendo que se indemniza. Reglas que aplica el paquete:

- El mes comercial tiene **30 días**.
- Se indemnizan **como máximo 2 periodos** por aviso al registrar (`C_MAX_PERIODOS_INDEMNIZABLES`). Si la mora cubre más meses, el paquete aplica un recorte de periodos según el día del mes y el cierre contable (reglas RN-128 a RN-133). El detalle de cada caso está en `DETALLE_REGLAS.md` de la corrida.
- Si la tarifa es **mensual** (tipo `M`), los días de un periodo son periodos × 30; si no, es un día.
- Los periodos salen del **riesgo vigente**: la vigencia del seguro de ese inmueble. Si el seguro estaba vigente en la fecha de mora, se cargan los conceptos desde el riesgo vigente. Si el inmueble ya se retiró del seguro, se cargan desde los recibos (riesgo "retirado").
- Hay una excepción para ciertos roles y para un rango de solicitudes (1.900.000 a 1.930.000) en el recorte de periodos (RN-129).

## Desfase y recuperación (por confirmar con negocio)

El **desfase** son días de diferencia entre el ciclo de pago del contrato y el periodo del seguro. El operador puede digitar los **días de desfase** y el **valor de desfase** (RN-076 a RN-080). Lo que se debe por esos días no se indemniza como siniestro: se registra como **recuperación por desfase** (conceptos RE01 y RE02), es decir, dinero que se cobra al inquilino. Esa lectura sale de los nombres de campos, conceptos y reglas; ninguna fuente lo explica en un párrafo.

## Ejemplo completo (ilustrativo)

Inquilino con canon 1.200.000 y administración 300.000. Póliza colectiva, ramo 12, mora desde el 1 de enero, aviso el 3 de febrero, 2 periodos, tarifa mensual.

| Amparo | Concepto | Periodos | Valor avisado (total) | Valor mensual | Días |
|---|---|---:|---:|---:|---:|
| 01 básico | 01 canon | 2 | 2.400.000 | 1.200.000 | 60 |
| 01 básico | 02 cuota | 2 | 600.000 | 300.000 | 60 |

Así queda registrado el dato. La indemnización de cada mes la calcula después el cierre: días por valor diario, donde el valor diario es el canon dividido por 30 (40.000 por día para el canon y 10.000 por día para la administración, 1.500.000 por mes).
