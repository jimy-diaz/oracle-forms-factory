"""Instrumenta el cuerpo de un paquete de la fabrica con trazas DBMS_OUTPUT para depurar reglas en DEV.

Que inserta (solo lineas nuevas, no cambia la logica):
- Un ayudante privado `PRC_TRZ` que escribe con DBMS_OUTPUT.PUT_LINE y nunca propaga errores
  (si el buffer se llena o DBMS_OUTPUT esta apagado, no pasa nada).
- Al inicio de cada rama condicional: IF, ELSIF, ELSE y cada WHEN de un bloque EXCEPTION.
- Antes y despues de cada llamada a un procedimiento del paquete (con el codigo y la regla que deja
  en el resultado) y de cada llamada a un paquete o funcion externa clave.
- Inicio y fin de las cuatro operaciones publicas, el rechazo (PRC_SET_ERROR), las advertencias y la
  traduccion de excepciones.
Cada traza lleva el procedimiento y las reglas RN que declara su comentario de cabecera.

Uso (desde la carpeta PoC_Factory):
    python -X utf8 tools/instrumentar_traza.py --run IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS            # solo revisa
    python -X utf8 tools/instrumentar_traza.py --run IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS --aplicar  # respalda y escribe

El respaldo queda en output/respaldo_manual_<fecha>/. Para quitar las trazas se restaura ese respaldo.
"""
from __future__ import annotations

import argparse
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent

OPERACIONES_PUBLICAS = {
    "PRC_CONSULTAR_SOLICITUD": False,
    "PRC_REGISTRAR_SINIESTRO": True,
    "PRC_ANULAR_SINIESTRO": True,
    "PRC_BORRAR_CONCEPTO": True,
    # PKG_LQDCN_SNSTROS (2026-12-16): misma T_ENTRADA con solicitud, mora, siniestro, ramo, amparo y concepto
    "PRC_GENERAR_LIQUIDACION": True,
    "PRC_CAMBIAR_LIQUIDACION": True,
    "PRC_BORRAR_LIQUIDACION_CONCEPTO": True,
    "PRC_VALIDAR_CUOTA": True,
    "PRC_CAMBIAR_SEGURO": True,
    "PRC_VALIDAR_EDICION_CONCEPTO": False,
}
SIN_LLAMADA_TRAZADA = {
    "PRC_LOG", "PRC_SET_OK", "PRC_SET_ERROR", "PRC_AGREGAR_ADVERTENCIA", "PRC_INICIALIZAR_CONTEXTO",
    "PRC_MAPEAR_EXCEPCION", "PRC_MAPEAR_PK_DUPLICADA", "PRC_MAPEAR_FK_AVISO_HIJOS_1",
    "PRC_MAPEAR_FK_AVISO_HIJOS_2", "PRC_MAPEAR_FK_AMPARO_HIJOS", "PRC_MAPEAR_ERROR_USUARIO_BD", "PRC_TRZ",
}
SIN_RAMAS_TRAZADAS = {"PRC_LOG", "PRC_SET_OK"}
AYUDANTE_VARIABLE = "  G_TRAZA BOOLEAN := TRUE; -- apagar con FALSE para silenciar las trazas de depuracion\n"
LARGO_CONDICION = 110

AYUDANTE_PROCEDIMIENTO = """
  /*
   * Traza de depuracion por DBMS_OUTPUT. Es opcional: no cambia el resultado y nunca propaga errores.
   * Se ve con SET SERVEROUTPUT ON SIZE UNLIMITED (SQL*Plus) o DBMS_OUTPUT habilitado en el cliente.
   * Origen: ayuda de pruebas en desarrollo (sin origen en la forma)
   * @param P_TEXTO texto de la traza
   */
  PROCEDURE PRC_TRZ(P_TEXTO IN VARCHAR2) IS
  BEGIN
    IF G_TRAZA THEN
      DBMS_OUTPUT.PUT_LINE('[TRZ] ' || SUBSTR(P_TEXTO, 1, 500));
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      NULL; -- la traza nunca debe romper la operacion
  END PRC_TRZ;
"""

RE_ENCABEZADO = re.compile(r"^  (PROCEDURE|FUNCTION)\s+(\w+)")
RE_RN = re.compile(r"RN-[A-Z0-9]+(?:-[A-Z0-9]+)*")
RE_SOLO_RN = re.compile(r"^(?:RN-[A-Z0-9]+(?:-[A-Z0-9]+)*)(?:\s*,\s*RN-[A-Z0-9]+(?:-[A-Z0-9]+)*)*\s*,?$")
RE_IF_UNA_LINEA = re.compile(r"^(\s*)IF (.*) THEN RETURN; END IF;\s*$")
RE_LLAMADA_PROPIA = re.compile(r"^(\s*)(PRC_\w+)\s*\(")
RE_LLAMADA_EXTERNA = re.compile(r"^(\s*)((?:(?:PKG_|PK_)\w+\.\w+)|IBUSCA_\w+|BUSCAR_CERTIFICADO)\s*\(")
RE_ASIGNA_EXTERNA = re.compile(r"^(\s*)([\w\.]+)\s*:=\s*((?:PKG_\w+\.\w+)|FU_\w+)\s*\(")
RE_FUNCION_EXTERNA = re.compile(r"\b((?:PKG_\w+\.\w+)|FU_\w+)\s*\(")


def limpiar_codigo(linea: str, en_bloque: bool) -> tuple[str, bool]:
    """Devuelve la linea sin comentarios ni contenido de textos, y si sigue dentro de un comentario de bloque."""
    salida: list[str] = []
    i = 0
    n = len(linea)
    while i < n:
        if en_bloque:
            fin = linea.find("*/", i)
            if fin < 0:
                return "".join(salida), True
            i = fin + 2
            en_bloque = False
            continue
        par = linea[i:i + 2]
        if par == "/*":
            en_bloque = True
            i += 2
        elif par == "--":
            break
        elif linea[i] == "'":
            i += 1
            while i < n:
                if linea[i] == "'":
                    if i + 1 < n and linea[i + 1] == "'":
                        i += 2
                        continue
                    break
                i += 1
            salida.append("''")
            i += 1
        else:
            salida.append(linea[i])
            i += 1
    return "".join(salida), en_bloque


def sangria(linea: str) -> int:
    return len(linea) - len(linea.lstrip())


def literal(texto: str) -> str:
    """Escapa un texto para ponerlo dentro de un literal de PL/SQL sin disparar variables de sustitucion."""
    return texto.replace("&", "y").replace("'", "''")


def condicion_corta(texto: str) -> str:
    plano = re.sub(r"\s+", " ", texto).strip()
    if len(plano) > LARGO_CONDICION:
        plano = plano[:LARGO_CONDICION - 3] + "..."
    return plano


def cargar_reglas_por_procedimiento(lineas: list[str]) -> tuple[dict[str, list[str]], list[str]]:
    """Lee las etiquetas RN de la primera linea del comentario que antecede a cada procedimiento."""
    reglas: dict[str, list[str]] = {}
    orden: list[str] = []
    en_bloque = False
    inicio_comentario = None
    ultimo_comentario: tuple[int, int] | None = None
    for numero, linea in enumerate(lineas):
        _, sigue = limpiar_codigo(linea, en_bloque)
        if not en_bloque and "/*" in linea:
            inicio_comentario = numero
        if en_bloque or "/*" in linea:
            if not sigue and inicio_comentario is not None:
                ultimo_comentario = (inicio_comentario, numero)
        en_bloque = sigue
        encabezado = RE_ENCABEZADO.match(linea)
        if encabezado:
            nombre = encabezado.group(2)
            orden.append(nombre)
            reglas[nombre] = []
            if ultimo_comentario and numero - ultimo_comentario[1] <= 2:
                reglas[nombre] = etiquetas_rn(lineas, ultimo_comentario)
            ultimo_comentario = None
    return reglas, orden


def etiquetas_rn(lineas: list[str], comentario: tuple[int, int]) -> list[str]:
    etiquetas: list[str] = []
    for numero in range(comentario[0] + 1, comentario[1]):
        texto = lineas[numero].strip().lstrip("*").strip()
        if not texto:
            continue
        if RE_SOLO_RN.match(texto):
            etiquetas.extend(RE_RN.findall(texto))
        else:
            break
    return etiquetas


def juntar_sentencia(lineas: list[str], inicio: int, en_bloque: bool) -> int:
    """Devuelve el indice de la ultima linea de la sentencia que empieza en `inicio` (parentesis cerrados y `;`)."""
    profundidad = 0
    for numero in range(inicio, len(lineas)):
        codigo, en_bloque = limpiar_codigo(lineas[numero], en_bloque)
        profundidad += codigo.count("(") - codigo.count(")")
        if profundidad <= 0 and codigo.rstrip().endswith(";"):
            return numero
    raise ValueError(f"sentencia sin cierre desde la linea {inicio + 1}")


def terminar_encabezado_if(lineas: list[str], inicio: int, en_bloque: bool) -> int:
    """Devuelve la ultima linea de un IF o ELSIF cuya condicion termina en THEN."""
    for numero in range(inicio, len(lineas)):
        codigo, en_bloque = limpiar_codigo(lineas[numero], en_bloque)
        if re.search(r"\bTHEN\s*$", codigo.rstrip()):
            return numero
    raise ValueError(f"IF sin THEN desde la linea {inicio + 1}")


def texto_condicion(lineas: list[str], inicio: int, fin: int) -> str:
    partes = [re.sub(r"--.*$", "", lineas[n]).strip() for n in range(inicio, fin + 1)]
    texto = " ".join(partes)
    texto = re.sub(r"^(ELSIF|IF)\s+", "", texto)
    return re.sub(r"\s*THEN\s*$", "", texto)


def argumento_resultado(sentencia: str) -> str | None:
    """Variable T_RESULTADO que recibe la llamada: P_RES o V_RES, en notacion posicional o con nombre."""
    nombrado = re.search(r"\bP_RESULTADO\s*=>\s*(\w+)", sentencia)
    if nombrado:
        return nombrado.group(1)
    interior = sentencia[sentencia.find("(") + 1:sentencia.rfind(")")]
    ultimo = interior.split(",")[-1].strip()
    return ultimo if ultimo in ("P_RES", "V_RES") else None


def despues_externa(nombre: str, izquierda: str | None, sentencia: str) -> str:
    """Expresion PL/SQL con lo que dejo una llamada externa, o texto vacio si no hay un valor claro."""
    if izquierda:
        plantillas = {
            "PKG_SINIESTROS.FUN_CONSULTA_PERIODO": "' periodo=' || {i}",
            "PKG_SINIESTROS.FUN_FCHA_PAGO": "' fecha_pago=' || TO_CHAR({i}, 'YYYY-MM-DD')",
            "PKG_OPERACION.FUN_VALIDA_PAGO_PLZA": "' pago=' || {i}",
            "PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES": "' fecha=' || TO_CHAR({i}, 'YYYY-MM-DD')",
            "FU_RESTA_MES30": "' dias=' || TO_CHAR({i})",
        }
        plantilla = plantillas.get(nombre)
        return plantilla.format(i=izquierda) if plantilla else ""
    if nombre == "PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO":
        return "' poliza_simon=' || V_MNRO_PLZA_SMON || ' vigente=' || V_ESTDO_VGNTE || ' carencia=' || V_ESTDO_CRNCIA"
    if nombre.startswith("IBUSCA_") and "V_RESUL" in sentencia:
        return "' encontrado=' || CASE WHEN V_RESUL THEN 'S' ELSE 'N' END"
    if nombre == "PK_TERCEROS.CLIENTE_RESTRINGIDO":
        return "' restringido=' || V_ESTA"
    if nombre in ("PKG_OBJETAR_SUBSANAR.PRC_OBJETAR", "PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA"):
        return "' mensaje=' || SUBSTR(V_MENSAJE, 1, 150)"
    variable = argumento_resultado(sentencia)
    if nombre.startswith("PKG_LQDCN_SNSTROS.") and variable:
        return (f"' codigo=' || {variable}.CODIGO || ' regla=' || {variable}.REGLA"
                f" || ' mensaje=' || SUBSTR({variable}.MENSAJE, 1, 120)")
    return ""


class Instrumentador:
    def __init__(self, lineas: list[str]):
        self.lineas = lineas
        self.reglas, self.orden = cargar_reglas_por_procedimiento(lineas)
        self.propios = set(self.orden)
        self.salida: list[tuple[str, str, str | None]] = []  # (texto, tipo, original) con tipo orig, ins o exp
        self.en_bloque = False
        self.procedimiento = ""
        self.activo = False
        self.esperando_begin = False
        self.pila_if: list[dict] = []
        self.pila_excepcion: list[int] = []
        self.ultima_llamada = ""
        self.contadores = {"ramas": 0, "llamadas": 0, "retornos": 0, "excepciones": 0, "entradas": 0}

    def etiqueta(self) -> str:
        reglas = self.reglas.get(self.procedimiento, [])
        return f"[{self.procedimiento}{' ' + ', '.join(reglas) if reglas else ''}]"

    def traza(self, sangria_texto: int, expresion: str) -> None:
        self.salida.append((" " * sangria_texto + f"PRC_TRZ({expresion});", "ins", None))

    def traza_texto(self, sangria_texto: int, texto: str, extra: str = "") -> None:
        valor = f"'{literal(texto)}'" + (f" || {extra}" if extra else "")
        self.traza(sangria_texto, valor)

    def copiar(self, desde: int, hasta: int) -> None:
        for numero in range(desde, hasta + 1):
            self.salida.append((self.lineas[numero], "orig", None))

    def ejecutar(self) -> list[tuple[str, str, str | None]]:
        total = len(self.lineas)
        i = 0
        while i < total:
            i = self.procesar_linea(i)
        return self.salida

    def procesar_linea(self, i: int) -> int:
        linea = self.lineas[i]
        codigo, sigue_en_bloque = limpiar_codigo(linea, self.en_bloque)
        estaba_en_bloque = self.en_bloque
        self.en_bloque = sigue_en_bloque
        if estaba_en_bloque or not codigo.strip():
            self.copiar(i, i)
            return i + 1
        encabezado = RE_ENCABEZADO.match(linea)
        if encabezado:
            self.abrir_procedimiento(encabezado.group(2))
            self.copiar(i, i)
            return i + 1
        if self.esperando_begin and re.match(r"^  BEGIN\s*$", linea):
            self.copiar(i, i)
            self.esperando_begin = False
            self.trazas_de_entrada()
            return i + 1
        if not self.activo or self.esperando_begin:
            self.copiar(i, i)
            return i + 1
        return self.procesar_cuerpo(i, linea, codigo)

    def abrir_procedimiento(self, nombre: str) -> None:
        self.procedimiento = nombre
        self.activo = nombre.startswith("PRC_") and nombre not in SIN_RAMAS_TRAZADAS
        self.esperando_begin = True
        self.pila_if = []
        self.pila_excepcion = []
        self.ultima_llamada = ""

    def trazas_de_entrada(self) -> None:
        nombre = self.procedimiento
        if nombre in OPERACIONES_PUBLICAS:
            confirmar = ("' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || "
                         if OPERACIONES_PUBLICAS[nombre] else "' ' || ")
            self.traza(4, f"'=== INICIO {nombre} solicitud=' || P_ENTRADA.P_NMRO_SLCTUD"
                          f" || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD')"
                          f" || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO"
                          f" || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR"
                          f" || {confirmar}'usuario=' || P_ENTRADA.P_USUARIO")
            self.contadores["entradas"] += 1
        elif nombre == "PRC_SET_ERROR":
            self.traza(4, "'*** RECHAZO codigo=' || P_CODIGO || ' regla=' || P_REGLA"
                          " || ' mensaje=' || SUBSTR(P_MENSAJE, 1, 150)")
            self.contadores["entradas"] += 1
        elif nombre == "PRC_AGREGAR_ADVERTENCIA":
            self.traza(4, "'*** ADVERTENCIA codigo=' || P_CODIGO || ' mensaje=' || SUBSTR(P_MENSAJE, 1, 150)")
            self.contadores["entradas"] += 1
        elif nombre == "PRC_MAPEAR_EXCEPCION":
            self.traza(4, "'*** EXCEPCION sqlcode=' || P_SQLCODE || ' ' || SUBSTR(P_SQLERRM, 1, 150)")
            self.contadores["entradas"] += 1

    def procesar_cuerpo(self, i: int, linea: str, codigo: str) -> int:
        s = sangria(linea)
        texto = codigo.strip()
        if re.match(r"^EXCEPTION\s*$", texto):
            self.pila_excepcion.append(s)
        elif self.pila_excepcion and s == self.pila_excepcion[-1] and re.match(r"^END\b(?!\s+(IF|LOOP|CASE)\b)", texto):
            self.pila_excepcion.pop()
        if self.pila_excepcion and s == self.pila_excepcion[-1] + 2 and re.match(r"^WHEN\b.*\bTHEN$", texto):
            self.copiar(i, i)
            manejador = re.sub(r"^WHEN\s+|\s+THEN$", "", texto)
            # SQLERRM completo en el manejador: CLIENT_INFO corta a 64 caracteres y oculta, por ejemplo, la columna de un ORA-01407
            self.traza_texto(s + 2, f"{self.etiqueta()} rama EXCEPTION WHEN {condicion_corta(manejador)}",
                             "' sqlerrm=' || SUBSTR(SQLERRM, 1, 220)")
            self.contadores["excepciones"] += 1
            return i + 1
        if self.procedimiento in OPERACIONES_PUBLICAS and re.match(r"^P_RESULTADO := V_RES;$", texto):
            self.traza(s, f"'=== FIN {self.procedimiento} codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA"
                          " || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150)")
            self.copiar(i, i)
            return i + 1
        if re.match(r"^END IF;$", texto):
            self.copiar(i, i)
            if self.pila_if:
                bloque = self.pila_if.pop()
                if bloque["despues"]:
                    self.traza_texto(s, bloque["despues"])
            return i + 1
        if re.match(r"^ELSE$", texto) and self.pila_if and s == self.pila_if[-1]["sangria"]:
            self.copiar(i, i)
            self.traza_texto(s + 2, f"{self.etiqueta()} rama ELSE de IF {condicion_corta(self.pila_if[-1]['condicion'])}")
            self.contadores["ramas"] += 1
            return i + 1
        if re.match(r"^(IF|ELSIF)\b", texto):
            return self.procesar_if(i, linea, s)
        return self.procesar_llamada(i, linea, s)

    def procesar_if(self, i: int, linea: str, s: int) -> int:
        una_linea = RE_IF_UNA_LINEA.match(linea)
        if una_linea:
            condicion = una_linea.group(2)
            self.salida.append((f"{una_linea.group(1)}IF {condicion} THEN", "exp", linea))
            texto = f"{self.etiqueta()} rama RETURN: se corta el flujo tras {self.ultima_llamada or 'la llamada previa'}"
            self.traza_texto(s + 2, texto, "' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA")
            self.salida.append((" " * (s + 2) + "RETURN;", "exp", None))
            self.salida.append((" " * s + "END IF;", "exp", None))
            self.contadores["retornos"] += 1
            return i + 1
        fin = terminar_encabezado_if(self.lineas, i, self.en_bloque)
        condicion = texto_condicion(self.lineas, i, fin)
        es_elsif = bool(re.match(r"^\s*ELSIF\b", linea))
        externas = RE_FUNCION_EXTERNA.findall(limpiar_codigo(condicion, False)[0])
        if not es_elsif:
            despues = None
            if externas:
                despues = f"{self.etiqueta()} DESPUES {externas[0]} (resultado ya evaluado en el IF)"
                self.traza_texto(s, f"{self.etiqueta()} ANTES {externas[0]}")
                self.contadores["llamadas"] += 1
            self.pila_if.append({"sangria": s, "condicion": condicion, "despues": despues})
        self.copiar(i, fin)
        self.traza_texto(s + 2, f"{self.etiqueta()} rama {'ELSIF' if es_elsif else 'IF'} {condicion_corta(condicion)}")
        self.contadores["ramas"] += 1
        return fin + 1

    def procesar_llamada(self, i: int, linea: str, s: int) -> int:
        propia = RE_LLAMADA_PROPIA.match(linea)
        externa = RE_LLAMADA_EXTERNA.match(linea)
        asigna = RE_ASIGNA_EXTERNA.match(linea)
        if propia and propia.group(2) in self.propios and propia.group(2) not in SIN_LLAMADA_TRAZADA:
            nombre = propia.group(2)
            fin = juntar_sentencia(self.lineas, i, self.en_bloque)
            sentencia = " ".join(self.lineas[i:fin + 1])
            reglas = self.reglas.get(nombre, [])
            etiqueta = f"{nombre}{' ' + ', '.join(reglas) if reglas else ''}"
            self.traza_texto(s, f"ANTES   {etiqueta}")
            self.copiar(i, fin)
            variable = argumento_resultado(sentencia)
            extra = f"' codigo=' || {variable}.CODIGO || ' regla=' || {variable}.REGLA" if variable else ""
            self.traza_texto(s, f"DESPUES {nombre}", extra)
            self.ultima_llamada = nombre
            self.contadores["llamadas"] += 1
            return fin + 1
        if externa or asigna:
            coincidencia = externa or asigna
            nombre = coincidencia.group(2) if externa else coincidencia.group(3)
            izquierda = None if externa else coincidencia.group(2)
            fin = juntar_sentencia(self.lineas, i, self.en_bloque)
            sentencia = " ".join(self.lineas[i:fin + 1])
            self.traza_texto(s, f"{self.etiqueta()} ANTES   {nombre}")
            self.copiar(i, fin)
            self.traza_texto(s, f"{self.etiqueta()} DESPUES {nombre}", despues_externa(nombre, izquierda, sentencia))
            self.ultima_llamada = nombre
            self.contadores["llamadas"] += 1
            return fin + 1
        self.copiar(i, i)
        return i + 1


def insertar_ayudantes(salida: list[tuple[str, str, str | None]]) -> list[tuple[str, str, str | None]]:
    """Declara G_TRAZA y agrega PRC_TRZ despues de PRC_LOG.

    G_TRAZA va tras G_ENTRADA_LIQUIDACION (registro) o, si el cuerpo no la tiene (liquidacion, 2026-12-16: sin esto
    el cuerpo compilo INVALID con PLS-00201), justo despues de la linea CREATE OR REPLACE PACKAGE BODY.
    """
    tiene_ancla = any(tipo == "orig" and re.match(r"^  G_ENTRADA_LIQUIDACION\s", texto) for texto, tipo, _ in salida)
    resultado: list[tuple[str, str, str | None]] = []
    for texto, tipo, original in salida:
        resultado.append((texto, tipo, original))
        es_ancla = re.match(r"^  G_ENTRADA_LIQUIDACION\s", texto) if tiene_ancla else re.match(
            r"^\s*CREATE\s+OR\s+REPLACE\s+PACKAGE\s+BODY\b", texto, re.IGNORECASE)
        if tipo == "orig" and es_ancla:
            resultado.append(("", "ins", None))
            resultado.append((AYUDANTE_VARIABLE.rstrip("\n"), "ins", None))
        if tipo == "orig" and texto.strip() == "END PRC_LOG;":
            for fila in AYUDANTE_PROCEDIMIENTO.rstrip("\n").split("\n"):
                resultado.append((fila, "ins", None))
    return resultado


def reconstruir_original(salida: list[tuple[str, str, str | None]]) -> list[str]:
    original: list[str] = []
    for texto, tipo, base in salida:
        if tipo == "orig":
            original.append(texto)
        elif tipo == "exp" and base is not None:
            original.append(base)
    return original


def validar(salida: list[tuple[str, str, str | None]], original: list[str]) -> list[str]:
    """Controles locales, porque la base puede no estar disponible: equivalencia, comillas, parentesis y limites."""
    problemas: list[str] = []
    if reconstruir_original(salida) != original:
        problemas.append("al quitar las lineas nuevas no se recupera el archivo original")
    profundidad = 0
    en_bloque = False
    for numero, (texto, tipo, _) in enumerate(salida, start=1):
        codigo, en_bloque = limpiar_codigo(texto, en_bloque)
        if tipo == "ins" and texto.strip().startswith("PRC_TRZ("):
            if texto.count("'") % 2:
                problemas.append(f"linea {numero}: comillas impares")
            if codigo.count("(") != codigo.count(")"):
                problemas.append(f"linea {numero}: parentesis desbalanceados")
            if not texto.rstrip().endswith(");"):
                problemas.append(f"linea {numero}: no termina en );")
            if profundidad != 0:
                problemas.append(f"linea {numero}: traza dentro de una sentencia abierta")
            if "&" in texto:
                problemas.append(f"linea {numero}: contiene &")
        profundidad += codigo.count("(") - codigo.count(")")
    if not any(texto == AYUDANTE_VARIABLE.rstrip("\n") for texto, _, _ in salida):
        problemas.append("no se declaro G_TRAZA: el cuerpo no compilaria (PLS-00201)")
    if not any(texto.strip().startswith("PROCEDURE PRC_TRZ") for texto, _, _ in salida):
        problemas.append("no se agrego PRC_TRZ: falta el ancla END PRC_LOG;")
    return problemas


def procesar(ruta: Path) -> tuple[list[tuple[str, str, str | None]], dict[str, int], list[str], str]:
    bruto = ruta.read_bytes().decode("utf-8")
    fin_linea = "\r\n" if "\r\n" in bruto else "\n"
    lineas = bruto.split(fin_linea)
    cierre = lineas.pop() if lineas and lineas[-1] == "" else None
    instrumentador = Instrumentador(lineas)
    salida = insertar_ayudantes(instrumentador.ejecutar())
    problemas = validar(salida, lineas)
    return salida, instrumentador.contadores, problemas, fin_linea if cierre is None else fin_linea + "\0"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--run", required=True, help="carpeta de la corrida dentro de runs/")
    parser.add_argument("--paquete", default="PKG_RGSTRO_SNSTROS")
    parser.add_argument("--aplicar", action="store_true", help="respalda el .pkb y escribe la version con trazas")
    argumentos = parser.parse_args()
    carpeta = RAIZ / "runs" / argumentos.run / "output"
    ruta = carpeta / f"{argumentos.paquete}.pkb"
    if "PRC_TRZ" in ruta.read_text(encoding="utf-8"):
        print("El cuerpo ya tiene trazas (PRC_TRZ). Restaura el respaldo si quieres regenerarlas.")
        return 1
    salida, contadores, problemas, marca = procesar(ruta)
    print(f"Lineas: {sum(1 for _, t, _ in salida if t != 'ins')} originales, "
          f"{sum(1 for _, t, _ in salida if t == 'ins')} nuevas. {contadores}")
    if problemas:
        print("PROBLEMAS:")
        for problema in problemas[:40]:
            print(" -", problema)
        return 2
    if not argumentos.aplicar:
        print("Revision correcta. Usa --aplicar para escribir.")
        return 0
    fin_linea = "\r\n" if marca.startswith("\r\n") else "\n"
    marca_tiempo = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    respaldo = carpeta / f"respaldo_manual_{marca_tiempo}"
    respaldo.mkdir()
    (respaldo / ruta.name).write_bytes(ruta.read_bytes())
    texto = fin_linea.join(t for t, _, _ in salida) + (fin_linea if marca.endswith("\0") else "")
    ruta.write_bytes(texto.encode("utf-8"))
    print(f"Respaldo: {respaldo / ruta.name}\nEscrito: {ruta}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
