# 1. ¿A qué se dedica la compañía?

## La idea en una frase

La compañía **asegura a los propietarios de inmuebles contra el riesgo de que su inquilino deje de pagar el arriendo**. Si el inquilino no paga, la aseguradora le paga al propietario (o a la inmobiliaria que lo administra) y después intenta recuperar ese dinero del inquilino.

## Los actores

| Actor | Quién es | Qué quiere |
|---|---|---|
| **Inquilino** (arrendatario) | Persona que arrienda el inmueble | Poder arrendar. Para eso debe demostrar que puede pagar |
| **Propietario** | Dueño del inmueble | Cobrar el arriendo todos los meses |
| **Inmobiliaria** | Empresa que administra muchos inmuebles de propietarios | Arrendar sin asumir el riesgo de que el inquilino no pague |
| **Codeudor** | Persona que respalda al inquilino | Es responsable si el inquilino no paga |
| **El Libertador** | Empresa del Grupo Bolívar, fundada en 1956, que estudia a los inquilinos, opera el seguro y cobra a los morosos | Operar el negocio de forma rentable |
| **Seguros Bolívar** | La aseguradora (compañía 40) que respalda con dinero el producto | Recibir las primas y los dineros recuperados |

> Dos nombres de compañía conviven: **Seguros Bolívar (compañía 40)** pone el dinero del seguro y **El Libertador (compañía 42)** hace la operación y cobra honorarios por la cobranza. Cada sucursal existe para las dos compañías.

## El problema que resuelve

Sin seguro, un propietario que arrienda tiene un riesgo: el inquilino se atrasa o se va sin pagar y el propietario pierde meses de arriendo. Para eso existe el seguro de arrendamiento, con tres piezas:

1. **Antes de arrendar, se estudia al inquilino.** El Libertador revisa su solvencia económica. Si califica ("asegurable"), el inmueble entra al seguro.
2. **Mientras dura el arriendo, el propietario o la inmobiliaria paga una prima mensual.** La prima es el precio del seguro.
3. **Si el inquilino deja de pagar, se avisa un siniestro.** La aseguradora indemniza (paga) al propietario o a la inmobiliaria mes a mes, y El Libertador cobra al inquilino moroso para recuperar el dinero.

## Productos

| Producto | Para quién | Quién contrata (tomador) | Cifras de la capacitación |
|---|---|---|---|
| **Póliza de cumplimiento, modalidad colectiva** | Inmobiliarias | La inmobiliaria, con muchos inmuebles bajo un mismo contrato | Unas 2.600 pólizas y 212.000 inmuebles asegurados |
| **Póliza de cumplimiento, modalidad individual** | Propietarios | El propietario, con un solo inmueble | Unas 5.200 pólizas |
| **Cuotas al Día** | Conjuntos residenciales (copropiedades) | La copropiedad. Cubre las cuotas de administración que los residentes no pagan | Unas 250 pólizas y 17.800 unidades |

Cobertura nacional: 14 ciudades capitales, más de 60 municipios, cerca de 4.000 inmobiliarias en la red y unas 21.000 solicitudes de estudio al mes (cifras de la capacitación, pueden estar desactualizadas).

## Cómo circula el dinero

```mermaid
flowchart LR
    I[Inquilino] -- paga el arriendo --> P[Propietario o inmobiliaria]
    P -- paga la prima mensual --> A[Aseguradora<br/>Seguros Bolívar y El Libertador]
    I -. si NO paga el arriendo .-> X((Siniestro))
    X --> A
    A -- indemniza el arriendo no pagado --> P
    A -- cobra la deuda: honorarios y recuperación --> I
```

Dos detalles importantes:

- **El arriendo nunca pasa por la aseguradora.** El inquilino le paga directamente al propietario. Por eso SAI no puede detectar solo que alguien dejó de pagar: **alguien tiene que avisar**.
- En la póliza **colectiva** se hace un **cruce de cuentas**: lo que la aseguradora debe pagar por siniestros se compensa contra las primas que la inmobiliaria debe. Lo que queda es el **giro neto**.

## Un ejemplo con números (ilustrativo)

- El inquilino paga un canon de 1.200.000 pesos al mes y 300.000 de administración.
- El propietario tiene el inmueble en la póliza. Cada mes se genera una prima.
- El inquilino deja de pagar desde el 1 de enero. La inmobiliaria reporta el problema el 3 de febrero.
- Se registra un **siniestro** con **fecha de mora** 1 de enero y **fecha de aviso** 3 de febrero.
- Cada mes la aseguradora paga (30 días × valor diario): canon 40.000 por día más administración 10.000 por día, o sea 1.500.000 por mes.
- Si el inquilino no se pone al día, el caso pasa a cobranza y, si hace falta, a un proceso jurídico para recuperar el inmueble y el dinero.

## Qué áreas lo operan

| Área | Función | Sistema |
|---|---|---|
| Análisis de riesgo | Estudiar solicitudes | SAI (módulo 147) y Análisis Digital |
| Operaciones | Ingreso, retiro y novedades del seguro | SAI (módulo 228) |
| Indemnizaciones | Registrar y pagar siniestros | SAI y Tronador |
| Cartera y cobranza | Recuperar la deuda | Huella y Distribución de Cartera |
| Jurídico | Restitución del inmueble y procesos ejecutivos | Alistamiento y Procesos Jurídicos |
| Inmobiliarias | Radicar solicitudes, reportar siniestros, aplicar novedades | SIOS (portal web) |
| Póliza individual | Expedir y modificar pólizas | Simón |

**Tronador** es el sistema financiero central del Grupo Bolívar: ahí se hacen los pagos, la tesorería y la contabilidad.
