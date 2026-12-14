---
inclusion: always
---

# Alcance tecnológico: todo es Oracle (oracle-forms-factory)

Este proyecto extrae la lógica de negocio de formas Oracle Forms del sistema SAI y la implementa como paquetes PL/SQL en la misma base Oracle (esquema `ADMSISA`). No hay cambio de motor de base de datos.

## Qué significa

- El destino de la migración es **Oracle**: el paquete (`.pks` y `.pkb`) se compila en el esquema de desarrollo (`10.1.2.76`, `ADMSISA`) y lo consumen los servicios existentes por el adapter SAI (`comunes-adapter-sai-ms`).
- Los datos se quedan en las tablas Oracle actuales. No se crean esquemas ni bases nuevas y no se migran datos a otro motor.
- **No se propone ni se diseña nada en PostgreSQL**, MongoDB u otro motor, ni como destino del paquete, ni para pruebas, ni para guardar resultados. La norma corporativa general que pide PostgreSQL para servicios nuevos no aplica a este proyecto: aquí no se crea un servicio nuevo, se reemplaza la lógica de una forma por un paquete en la base donde ya vive.
- Las herramientas de la fábrica (Python, Kiro CLI, newman) son de apoyo: leen la base, generan código PL/SQL y lo prueban. No son un destino de datos.

## Qué sigue igual

Esta regla no relaja las otras: la fase `compilar` solo crea objetos nuevos (`compilacion-solo-objetos-nuevos`), el agente solo edita lo que la fábrica puede compilar (`modificar-solo-lo-que-se-compila`) y la documentación se mantiene al día (`documentacion-al-dia`).
