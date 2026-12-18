# Pedido 04: otros equipos (dueños de objetos ajenos)

Estos pedidos dependen de objetos que la fábrica no puede modificar. Cada uno lo resuelve el dueño del objeto.

## 1. Equipo de Terceros (Mantis 75295)

- **Qué falta:** habilitar el módulo `RSTDOS` en el servicio de terceros para el ambiente DEV.
- **Casos que desbloquea:** `TC-RN-235-A`, `TC-RN-235-B`, `TC-RN-235-C`.
- **Cómo se confirma:** la fábrica repite `ejecutar_pruebas` sobre esos casos; deben pasar de plantilla a ejecutado.

## 2. Dueño de `PKG_SINIESTRO_DESEMPLEO` y de las rutinas `PD_*`

- **Qué falta:** una solicitud de desempleo con datos completos en DEV, o la confirmación de que la rutina no se invoca en DEV.
- **Por qué:** la regla depende de rutinas que la fábrica solo puede leer.

## 3. Dueño de `PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION`

- **Qué falta:** revisar el error `ORA-20021` que lanza la rutina en DEV para los datos de prueba.
- **Resultado esperado:** indicar si es un defecto de la rutina o una condición de datos, y cuál dato la evita.

## 4. SIMON / Tronador

- **Qué falta:** acceso de prueba o datos de referencia para las reglas que consultan pólizas por el core.
- **Nota:** la consulta de póliza 486 está disponible en solo lectura; las reglas que requieren emisión o escritura no son ejecutables desde la fábrica.

## Cómo reportar

Quien resuelva un punto anota la fecha y el cambio en este archivo y avisa para repetir las pruebas. La fábrica no marca nada como ejecutado hasta que el caso corra en DEV y dé el esperado del catálogo.
