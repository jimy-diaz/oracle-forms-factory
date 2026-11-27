# Cómo se compila el paquete en desarrollo

Este documento explica cómo la fábrica compiló `PKG_NVDDES_AMPRS` en el ambiente de desarrollo (host `10.1.2.76`, base `PSAI`, esquema `ADMSISA`) el 2026-11-25, qué permite hacerlo, qué límites tiene y cómo repetirlo. La regla que acota lo que se puede tocar está en `.kiro/steering/compilacion-solo-objetos-nuevos.md` y `.kiro/steering/modificar-solo-lo-que-se-compila.md`.

## Qué permitió compilar

Tres piezas, ninguna nueva en el equipo:

| Pieza | Qué es | Dónde está |
|---|---|---|
| Credenciales de la sesión | Variables de entorno `SAI_ORACLE_HOST`, `SAI_ORACLE_PORT`, `SAI_ORACLE_SID`, `SAI_ORACLE_USER` y `SAI_ORACLE_PASSWORD`. Son las que ya usa el MCP `oracle-sai`. Entran como `ADMSISA`, dueño del esquema | Variables de usuario de Windows (las puso el instalador del power `sai-n3`). La clave no está en ningún archivo del repositorio |
| Cliente Oracle | `python-oracledb` en modo thick, con el Instant Client de `ORACLE_CLIENT_DIR` (`DocumentacionSAI\oracle-client\instantclient_23_9`) | Python del equipo; no se instaló nada |
| Red | Conexión TCP a `10.1.2.76:1521`. Requiere VPN corporativa activa | — |

La fase `compilar` (`factory/compile_phase.py`) usa esas piezas: abre la conexión, ejecuta el `CREATE OR REPLACE PACKAGE` de la especificación y luego el del cuerpo, y lee `ALL_ERRORS` y `ALL_SOURCE` para mostrar cada error con su línea.

### Por qué el MCP no compila y la fábrica sí

El MCP `oracle-sai` solo acepta `SELECT`; rechaza cualquier otra sentencia con el mensaje "Operación prohibida detectada". Esa restricción vive en el servidor MCP, no en la cuenta de la base. La cuenta `ADMSISA` sí puede crear objetos en su propio esquema, y la fase `compilar` se conecta con el mismo usuario por `python-oracledb`, sin pasar por el MCP.

Consecuencia: el límite real de lo que la fábrica puede escribir en la base **no lo pone la base**, lo ponen las reglas del repositorio y los controles de `compile_phase.py`. Por eso existen las dos reglas de steering y las validaciones descritas abajo.

## Cómo se hizo, paso a paso

1. **Verificar sin escribir.** `python orchestrator.py --forma ORGSNVDDES --alcance F1,...,F21 --paquete PKG_NVDDES_AMPRS --fase compilar` informa usuario, base, host y si el paquete existe. Aquí se comprobó que el paquete no existía en la base (`PKG_NVDDES_SLCTDES` sí, pero es otro objeto).
2. **Crear.** El mismo comando con `--confirmar-compilar 10.1.2.76`. El host debe coincidir con `SAI_ORACLE_HOST`. Crea la especificación y el cuerpo.
3. **Leer los errores.** Oracle no lanza excepción cuando un cuerpo no compila: lo deja `INVALID`. La fase lee `ALL_ERRORS` y los muestra con la línea de código. Oracle entrega los errores de uno en uno, así que se repitió el ciclo de editar y recompilar.
4. **Recompilar lo propio.** Con `--reemplazar`, y solo si el paquete figura en `runs/<corrida>/objetos_creados_bd.json` y su fecha DDL en la base no cambió desde que lo creó la fábrica. Antes de reemplazar se respalda el código actual en `runs/<corrida>/respaldos_bd/`.
5. **Registrar.** `compilacion.json` guarda el resultado (estado final, errores, host, fecha). `verify` lo lee y muestra "Compilación en Oracle: VALID".

## Qué falló al compilar y cómo se resolvió

El `.pkb` generado y aprobado no compilaba. Cuatro defectos, corregidos a mano en `output/PKG_NVDDES_AMPRS.pkb` (copia previa en `output/PKG_NVDDES_AMPRS.pkb.antes_compilar_2026-11-25.bak`):

| Intento | Síntoma | Causa | Corrección |
|---|---|---|---|
| 1 | `PLS-00103` en la sección 5 | Constantes declaradas después de procedimientos | Se movieron antes del primer procedimiento. `generate` ya lo hace solo (`factory/body_assembly.py`) |
| 2 | `PLS-00103` en la sección 6 | Igual, y `C_MOTIVO_LIMITE` duplicada | Igual; se dejó una sola |
| 3 | `PLS-00306` en `CLIENTE_RESTRINGIDO` | El diseño llamaba a la función suelta con 8 argumentos; esa función tiene 3 | Se usa `PK_TERCEROS.CLIENTE_RESTRINGIDO`, que sí tiene 8 (consultado en `ALL_ARGUMENTS`) |
| 3 | `ORA-00904` `ASN_NMRO_SNSTRO` | La tabla `AMPROS_SNSTROS` usa el prefijo `AMS_` | Se corrigieron las dos columnas (consultado en `ALL_TAB_COLUMNS`) |
| Después | `ORA-06502` al ejecutar, sin error de compilación | `C_FORMATO_FECHA_HORA` era `VARCHAR2(20)` con un literal de 21 caracteres | Se amplió a `VARCHAR2(21)`. `verify` ahora lo detecta |

Dos de los cuatro defectos (firma y columnas) los dejó pasar `verify` con 0 hallazgos. Compilar es un control que `verify` no reemplaza, y ejecutar es otro: el cuarto defecto solo apareció al correr una operación.

## Qué valida la fase antes de escribir

`compile_phase.py` rechaza la compilación, sin tocar la base, en estos casos:

- el host de `--confirmar-compilar` no coincide con el de la conexión;
- un archivo tiene más de una sentencia DDL, o su sentencia no es `CREATE OR REPLACE PACKAGE [BODY]` del paquete y esquema de la corrida;
- el nombre ya existe como paquete que la fábrica no creó, o como cualquier otro tipo de objeto (tabla, sinónimo, procedimiento);
- el paquete existe y es propio, pero no se pasó `--reemplazar`;
- el paquete propio cambió en la base después de crearlo (otra persona lo modificó).

Está cubierto con pruebas unitarias (`tests/test_compile_phase.py`). Lo que no está probado contra la base real es el rechazo de un objeto ajeno: se verificó con pruebas unitarias, no ejecutando el intento.

## Control técnico de lo que se puede modificar

Además de las reglas de steering, el hook `PreToolUse` `proteger-codigo-ajeno` (`.kiro/hooks/proteger-codigo-ajeno.json`, que ejecuta `PoC_Factory/.kiro/hooks/proteger_codigo_ajeno.py`) impide que el agente escriba, borre o mueva archivos de los proyectos protegidos (`psai-admsisa-oracle-db`, los microservicios, `DocumentacionSAI`, `power-sai-kiro`, `dev-flows-share`) o el paquete generado de una corrida no registrada en la base. Pide confirmación para tocar sus propios controles y para comandos con un cliente SQL. Las excepciones las autoriza la persona en `.kiro/hooks/excepciones.txt`. Pruebas: `tests/test_hook_proteger_codigo_ajeno.py`.

El hook revisa los argumentos de las herramientas; no entiende scripts que arman rutas por dentro. El control de fondo sigue siendo una cuenta de base de datos con permisos mínimos.

## Límites y riesgos

- **La cuenta puede más de lo que la fábrica debería usar.** Mientras `ADMSISA` sea la cuenta de la fábrica, solo las reglas y los controles del código impiden tocar otros objetos del esquema. Lo sano es una cuenta propia de la fábrica, con permiso para crear en un esquema de pruebas y sin permiso sobre `ADMSISA`. Es una petición al DBA, no algo que la fábrica pueda resolver.
- **El ambiente de desarrollo es compartido.** Un paquete nuevo en `ADMSISA` lo ven otros equipos. No lo invoca nadie salvo quien lo conozca, pero ocupa nombre en el esquema.
- **Solo desarrollo.** La fase no debe apuntar a `STAGE` (`10.1.20.23`) ni a producción.
- **Compilar no prueba el comportamiento.** El paquete pasó la compilación y dos operaciones de consulta con una solicitud real (fase `ejecutar_pruebas`, con ROLLBACK). Las operaciones que escriben no se han ejecutado.
- **Borrar no está automatizado.** Si el paquete creado ya no sirve, la persona decide si hace `DROP PACKAGE`; la fábrica no lo hace.

## Cómo repetirlo en otra máquina

1. Tener VPN y las variables `SAI_ORACLE_*` (las crea `install.ps1` del power `sai-n3`; la clave se pide una vez).
2. Tener el Instant Client y `ORACLE_CLIENT_DIR` apuntando a él (opcional si `python-oracledb` funciona en modo thin con esa base).
3. Ejecutar la fase `compilar` primero sin confirmación y revisar la salida.
4. Compilar con `--confirmar-compilar <HOST>`.
