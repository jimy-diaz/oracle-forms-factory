# Perfil funcionalidades: complemento del clasificador

Este complemento aplica cuando el alcance de la corrida son funcionalidades de la documentación (`F2`, `F10`, ...) y
no novedades. Prevalece sobre lo que `classify.md` dice de novedades.

## Vocabulario
- "Novedad" se lee como "funcionalidad". El campo `novedades` de cada regla lleva ids de funcionalidad.
- El paquete de destino es una API PL/SQL sin pantalla que registra y consulta lo que hacía la forma. No hay un
  tipo de novedad que discrimine: las ramas por tipo de póliza, amparo, aviso con aumento o tipo de concepto
  (sección 3.3 del documento) son condiciones dentro de las reglas.

## Qué se descarta (`descartada`)
- Pantalla pura: navegación entre formas, canvases, ventanas, LOVs, teclas anuladas, habilitar o deshabilitar campos.
- Código del generador de Forms (`CG*$`) y el paquete `DLL`.
- Reglas con `vigente: false`: código comentado, unidades sin invocadores (hallazgo H-04), mensajes de depuración
  (H-01, H-02).
- Duplicadas entre sí (indica de cuál).

## Hallazgos del documento
No corrijas ni descartes una regla por un hallazgo. Clasifícala como lo que el código hace y escribe en `motivo` el
hallazgo (por ejemplo "H-26: compara días con valor; decisión pendiente de la persona"). La persona decide en el
Gate 1 si se replica, se corrige o se omite.

## Cómo adaptar lo que nace de la pantalla (`adaptada`, con `regla_api`)
- `MOSTRAR_MENSAJE(texto, 'E', TRUE)`: rechazo de la operación con un código de resultado y ese mensaje.
- `MOSTRAR_MENSAJE(texto, 'I' o FALSE)`: advertencia en el resultado; la operación continúa.
- `CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK)` y `PRESENTACION`: deshacer la transacción y devolver error.
- Estado de pantalla (`GLOBAL.*`, `SYSTEM.*`, `:BLOQUE.ITEM` calculados): pasa a parámetro de entrada o a un valor
  que el paquete calcula; dilo en `regla_api`.
- Constantes embebidas (sucursal, ramo, rol, códigos de concepto, usuario por defecto): la regla se implementa, y en
  `motivo` se anota que el valor debe ser parámetro configurable.

## Orden de ejecución (`orden`)
Carga y consulta de datos de la solicitud, precondiciones, validaciones de entrada, cálculos (períodos, valores,
desfase), persistencia por bloque en el orden aviso, amparos, valores, deuda, integraciones (objeción, reserva) y
cierre. Las validaciones van antes de cualquier persistencia, aunque la forma original valide después de insertar
(hallazgo H-22).
