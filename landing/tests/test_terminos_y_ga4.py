"""Enmiendas del 2026-12-01 de la spec 004: página de términos y Google Analytics 4.

Solo biblioteca estándar y sin red ni navegador (la prueba con `node` es opcional y
se omite si no está instalado). Corre con
`python -m unittest discover -s landing/tests -v` desde la raíz del repositorio.
Los métodos llevan el ID del caso con guiones bajos.
"""

import json
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from test_landing import (  # noqa: E402
    CABECERAS,
    LANDING,
    analizar,
    bloques_nginx,
    cabeceras_declaradas,
    comprobar_scripts,
    leer,
)

PAGINAS = (
    "index.html",
    "404.html",
    "privacidad/index.html",
    "eliminar-cuenta/index.html",
    "terminos/index.html",
    "privacidad/sitio/index.html",
)
TEXTOS_DE_JOSE = {"terminos/index.html": "1.0", "privacidad/sitio/index.html": "1.0"}
ESTADOS = ("vigente", "pendiente-de-aprobacion")
CSP_GA = {
    "script-src": "'self' https://www.googletagmanager.com",
    "img-src": "'self' https://*.google-analytics.com https://*.analytics.google.com https://*.googletagmanager.com",
    "connect-src": "https://*.google-analytics.com https://*.analytics.google.com https://*.googletagmanager.com",
}


def marcadores_de_borrador(html):
    """Lo que no puede haber en un texto legal publicado como vigente."""
    pagina = analizar(html)
    texto = pagina.texto_visible()
    marcas = []
    if re.search(r"\[[^\]]+\]", texto):
        marcas.append("marcador entre corchetes")
    for frase in ("pendiente de revisión legal", "pendiente de aprobación", "borrador", "por completar", "por confirmar"):
        if frase in texto.lower():
            marcas.append(frase)
    if {"name": "robots", "content": "noindex"} in pagina.de("meta"):
        marcas.append("noindex")
    if [a for _, a in pagina.etiquetas if "aviso-borrador" in a.get("class", "")]:
        marcas.append("aviso-borrador")
    if "<!--" in html:
        marcas.append("comentario HTML")
    return marcas


def estado_de(html):
    return analizar(html).de("html")[0].get("data-estado")


def js():
    return leer("js/analitica.js")


class ControlesDeLasAyudas(unittest.TestCase):
    def test_CA_004_E02_el_detector_de_borradores_rechaza_lo_incorrecto(self):
        self.assertEqual(marcadores_de_borrador("<html><body><p>Texto final</p></body></html>"), [])
        borrador = '<meta name="robots" content="noindex"><p>Vigentes desde: [fecha de publicación]</p>'
        self.assertIn("marcador entre corchetes", marcadores_de_borrador(borrador))
        self.assertIn("noindex", marcadores_de_borrador(borrador))
        self.assertIn("borrador", marcadores_de_borrador("<p>Es un borrador</p>"))


class Terminos(unittest.TestCase):
    def test_CA_004_E01_la_ruta_existe_con_version_1_0_y_estructura_de_privacidad(self):
        html = leer("terminos/index.html")
        pagina = analizar(html)
        raiz = pagina.de("html")[0]
        self.assertEqual(raiz.get("lang"), "es-MX")
        self.assertEqual(raiz.get("data-version"), "1.0")
        self.assertIn(raiz.get("data-estado"), ESTADOS)
        for region in ("header", "main", "footer"):
            self.assertEqual(len(pagina.de(region)), 1, region)
        self.assertEqual(len(pagina.de("h1")), 1)
        self.assertRegex(pagina.texto_visible(), r"Versión 1\.0\b")
        ids = [a["id"] for t, a in pagina.etiquetas if t == "h2" and "id" in a]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertGreaterEqual(len(ids), 15)  # «En pocas palabras» y los 14 apartados
        self.assertIn("Términos y condiciones de Knock", pagina.texto_visible())
        self.assertIn("/privacidad/", [e["attrs"].get("href") for e in pagina.enlaces])

    def test_CA_004_E01_el_pie_de_todas_las_paginas_enlaza_a_terminos(self):
        for nombre in PAGINAS:
            html = leer(nombre)
            pie = html[html.index("<footer>") : html.index("</footer>")]
            hrefs = [e["attrs"].get("href") for e in analizar(pie).enlaces]
            self.assertIn("/terminos/", hrefs, nombre)

    def test_CA_004_E01_el_dockerfile_y_el_contexto_de_build_incluyen_la_carpeta(self):
        self.assertIn("COPY terminos /usr/share/nginx/html/terminos", leer("Dockerfile"))
        self.assertIn("!terminos/", leer(".dockerignore"))

    def test_CA_004_E02_solo_se_publica_como_vigente_si_no_quedan_marcadores_de_borrador(self):
        html = leer("terminos/index.html")
        estado = estado_de(html)
        marcas = marcadores_de_borrador(html)
        if estado == "vigente":
            self.assertEqual(marcas, [], "/terminos/ vigente con marcadores de borrador")
            fechas = [a for a in analizar(html).de("time") if re.fullmatch(r"\d{4}-\d{2}-\d{2}", a.get("datetime", ""))]
            self.assertEqual(len(fechas), 1, "Falta la fecha de vigencia")
        else:
            # Pendiente: debe verse como borrador y no indexarse ni confundirse con el texto vigente.
            self.assertEqual(estado, "pendiente-de-aprobacion")
            for esperada in ("noindex", "aviso-borrador", "comentario HTML"):
                self.assertIn(esperada, marcas)
            self.assertIn("PENDIENTE DE APROBACION", html)

    def test_CA_004_E02_publicable_como_vigente(self):
        """Se activa cuando José aprueba: data-estado pasa a «vigente» (ver README)."""
        for nombre in TEXTOS_DE_JOSE:
            if estado_de(leer(nombre)) != "vigente":
                self.skipTest(f"{nombre} sigue pendiente de aprobación de José")
            self.assertEqual(marcadores_de_borrador(leer(nombre)), [], nombre)

    def test_el_texto_conserva_lo_que_decidio_jose(self):
        texto = analizar(leer("terminos/index.html")).texto_visible()
        for esperado in (
            "Knock no cobra comisiones, no recibe pagos y no guarda datos de tarjetas",
            "Una solicitud sin respuesta vence a las 48 horas",
            "Tres advertencias vigentes en 90 días suspenden la cuenta por 7 días",
            "Nada de estos términos excluye ni limita las obligaciones que la ley impone a Knock",
            "leyes de los Estados Unidos Mexicanos",
            "soporte@tdevs.com.mx",
        ):
            self.assertIn(esperado, texto)
        for ajeno in ("Correcciones respecto del texto actual", "Notas para José", "Cuándo se publica"):
            self.assertNotIn(ajeno, texto)


class AvisoDelSitioWeb(unittest.TestCase):
    def test_GA_06_pagina_propia_con_version_propia_y_el_aviso_de_la_app_no_cambia(self):
        pagina = analizar(leer("privacidad/sitio/index.html"))
        raiz = pagina.de("html")[0]
        self.assertEqual(raiz.get("data-version"), "1.0")
        self.assertIn(raiz.get("data-estado"), ESTADOS)
        self.assertRegex(pagina.texto_visible(), r"Versión 1\.0\b")
        app = analizar(leer("privacidad/index.html")).de("html")[0]
        self.assertEqual((app.get("data-estado"), app.get("data-version")), ("vigente", "1.2"))

    def test_GA_06_describe_la_analitica(self):
        texto = analizar(leer("privacidad/sitio/index.html")).texto_visible()
        for esperado in (
            "Google Analytics 4",
            "«Aceptar» y «Rechazar»",
            "Google LLC",
            "fuera de México",
            "2 meses",
            "Preferencias de medición",
            "soporte@tdevs.com.mx",
            "Este sitio no tiene formularios",
        ):
            self.assertIn(esperado, texto)
        self.assertNotIn("no usa cookies ni analítica", texto)

    def test_GA_06_esta_enlazado_desde_el_pie_el_banner_y_el_aviso_de_la_app(self):
        for nombre in PAGINAS:
            html = leer(nombre)
            pie = html[html.index("<footer>") : html.index("</footer>")]
            hrefs = [e["attrs"].get("href") for e in analizar(pie).enlaces]
            self.assertIn("/privacidad/sitio/", hrefs, nombre)
        self.assertIn("enlace.href = '/privacidad/sitio/'", js())
        self.assertIn('href="/privacidad/sitio/"', leer("privacidad/index.html"))
        self.assertNotIn("no usa cookies ni analítica", leer("privacidad/index.html"))

    def test_GA_06_esta_pendiente_hasta_que_jose_lo_apruebe(self):
        html = leer("privacidad/sitio/index.html")
        if estado_de(html) == "vigente":
            self.assertEqual(marcadores_de_borrador(html), [])
        else:
            self.assertEqual(estado_de(html), "pendiente-de-aprobacion")
            self.assertIn("PENDIENTE DE APROBACION", html)
            self.assertIn("noindex", marcadores_de_borrador(html))


class ConsentimientoYMedicion(unittest.TestCase):
    def test_CA_004_E01_con_id_vacio_no_hay_aviso_ni_peticiones_a_google(self):
        config = leer("js/config.js")
        self.assertRegex(config, r'window\.KNOCK_GA_ID = "";')
        self.assertNotRegex(config, r"G-[A-Z0-9]{4,}")
        codigo = js()
        # La guarda va antes de tocar el DOM, el almacenamiento o la red.
        guarda = codigo.index("if (!/^G-[A-Z0-9]{4,20}$/.test(ID)) { return; }")
        self.assertLess(guarda, codigo.index("gtag('consent'"))
        self.assertLess(guarda, codigo.index("document."))
        self.assertLess(guarda, codigo.index("localStorage"))
        # Ninguna página nombra dominios de Google (salvo Google Play) ni trae el aviso en el HTML.
        for nombre in PAGINAS:
            html = leer(nombre)
            sin_play = html.replace("play.google.com", "")
            self.assertNotRegex(sin_play, r"(?i)googletagmanager|google-analytics|analytics\.google|gtag", nombre)
            self.assertNotIn("medicion-aviso", html, nombre)
        # Con ID vacío, el Dockerfile escribe un config vacío; el ID solo entra si tiene el formato de GA4.
        dockerfile = leer("Dockerfile")
        self.assertIn('ARG GA_MEASUREMENT_ID=""', dockerfile)
        self.assertIn("^G-[A-Z0-9]{4,20}$", dockerfile)
        self.assertIn("/usr/share/nginx/html/js/config.js", dockerfile)
        self.assertIn("!js/", leer(".dockerignore"))

    def test_CA_004_E01_el_repositorio_no_trae_ningun_id_de_medicion(self):
        for ruta in LANDING.rglob("*"):
            if ruta.suffix in (".html", ".js", ".css", ".conf", ".md", ".json", ".py") or ruta.name == "Dockerfile":
                contenido = ruta.read_text(encoding="utf-8")
                ids = re.findall(r"\bG-(?!X+\b)[A-Z0-9]{8,12}\b", contenido)
                self.assertEqual(ids, [], f"ID de medición en {ruta}")

    def test_CA_004_E02_con_id_y_sin_eleccion_no_se_carga_gtag_ni_se_guardan_cookies(self):
        codigo = js()
        # Todo denegado por omisión (consentimiento v2).
        defecto = re.search(r"gtag\('consent', 'default', \{(.*?)\}\);", codigo, re.S).group(1)
        for clave in ("analytics_storage", "ad_storage", "ad_user_data", "ad_personalization"):
            self.assertRegex(defecto, rf"{clave}: 'denied'")
        self.assertNotIn("granted", defecto)
        # gtag.js se pide en un solo lugar, y solo lo alcanza «activar», que solo llaman Aceptar o una elección guardada.
        self.assertEqual(codigo.count("googletagmanager.com/gtag/js"), 1)
        self.assertEqual(len(re.findall(r"(?<!function )cargarGtag\(\)", codigo)), 1)
        self.assertEqual(len(re.findall(r"(?<![a-z])activar\(\);", codigo)), 2)  # elegir(ACEPTADA) y arranque con la elección guardada
        arranque = codigo[codigo.index("/* ---- Arranque ---- */") :]
        self.assertIn("if (elegida === ACEPTADA) { activar(); } else if (elegida !== RECHAZADA) { mostrarAviso(false); }", arranque)
        # Sin elección no se escribe nada (ni cookies propias): lo único que se guarda es la elección.
        self.assertEqual(len(re.findall(r"document\.cookie\s*=", codigo)), 1)  # solo para BORRAR cookies _ga*
        self.assertIn("expires=Thu, 01 Jan 1970", codigo)
        self.assertEqual(codigo.count("setItem("), 1)

    def test_CA_004_E02_el_aviso_tiene_aceptar_y_rechazar_del_mismo_peso_y_accesibles_por_teclado(self):
        codigo = js()
        self.assertIn("boton('Aceptar', ACEPTADA)", codigo)
        self.assertIn("boton('Rechazar', RECHAZADA)", codigo)
        self.assertIn("document.createElement('button')", codigo)  # <button>: foco y Enter/Espacio sin código extra
        self.assertIn("b.className = 'medicion-boton'", codigo)  # una sola clase para los dos
        self.assertNotRegex(codigo, r"medicion-(aceptar|rechazar)")
        self.assertIn("setAttribute('role', 'dialog')", codigo)
        self.assertIn("aria-labelledby", codigo)
        css = leer("css/landing.css")
        self.assertEqual(len(re.findall(r"\.medicion-boton\s*\{", css)), 1)
        self.assertIn(".medicion-boton:focus-visible", css)
        self.assertNotRegex(css, r"outline:\s*(none|0)\b")
        # Elección en el navegador y retiro desde el pie.
        self.assertIn("localStorage.setItem(CLAVE, valor)", codigo)
        self.assertIn("getElementById('preferencias-medicion')", codigo)
        self.assertIn("mostrarAviso(true)", codigo)
        for nombre in PAGINAS:
            pagina = analizar(leer(nombre))
            enlaces = [e for e in pagina.enlaces if e["attrs"].get("id") == "preferencias-medicion"]
            self.assertEqual(len(enlaces), 1, nombre)
            self.assertEqual(enlaces[0]["texto"].strip(), "Preferencias de medición", nombre)
            html = leer(nombre)
            antes = html[: html.index('id="preferencias-medicion"')]
            self.assertRegex(antes[-60:], r"<(li|p) hidden><a $", nombre)  # oculto hasta que haya ID

    def test_CA_004_E03_eventos_parametros_y_privacidad_de_los_datos(self):
        codigo = js()
        for evento in ("descarga_play", "clic_red_social", "ver_privacidad", "ver_terminos", "ver_eliminar_cuenta"):
            self.assertIn(evento, codigo)
        self.assertIn("'beta_web'", codigo)
        self.assertIn("'tienda'", codigo)
        self.assertEqual(
            sorted(set(re.findall(r"gtag\('event'", codigo))), ["gtag('event'"]
        )
        self.assertIn("page_location: paginaLimpia()", codigo)
        self.assertIn("window.location.origin + window.location.pathname", codigo)
        self.assertNotRegex(codigo, r"location\.(search|hash|href)\b")
        self.assertIn("allow_google_signals: false", codigo)
        self.assertIn("allow_ad_personalization_signals: false", codigo)
        for prohibido in ("user_id", "setUserId", "phone", "email", "telefono", "token"):
            self.assertNotIn(prohibido, codigo)
        # Tras rechazar o retirar no se envía nada: los eventos exigen `activa`, y retirar la apaga.
        self.assertIn("if (!activa) { return; }", codigo)
        self.assertIn("activa = false;", codigo)
        self.assertIn("'ga-disable-' + ID] = true", codigo)
        self.assertIn("analytics_storage: 'denied'", codigo)
        # Botones de Play de la landing: los dos enlaces de la beta tienen host play.google.com.
        index = analizar(leer("index.html"))
        play = [e["attrs"]["href"] for e in index.enlaces if "play.google.com" in e["attrs"].get("href", "")]
        self.assertEqual(len(play), 2)

    def test_CA_004_E03_comportamiento_en_node_con_un_navegador_simulado(self):
        node = shutil.which("node")
        if not node:
            self.skipTest("node no está instalado")
        arnes = LANDING / "tests" / "arnes_analitica.js"
        with tempfile.TemporaryDirectory() as tmp:
            salida = subprocess.run(
                [node, str(arnes), str(LANDING / "js" / "analitica.js")],
                capture_output=True, text=True, timeout=60, cwd=tmp, check=False,
            )
        self.assertEqual(salida.returncode, 0, salida.stdout + salida.stderr)
        resultado = json.loads(salida.stdout)
        self.assertTrue(all(resultado.values()), resultado)

    def test_CA_004_E04_csp_ampliada_solo_con_lo_de_ga_02_y_sin_unsafe(self):
        conf = leer("nginx.conf")
        servidor, locations = bloques_nginx(conf)
        csp = [d for d in cabeceras_declaradas(servidor) if "Content-Security-Policy" in d]
        self.assertEqual(len(csp), 1)
        politica = re.search(r'"(.*)"', csp[0]).group(1)
        self.assertEqual(politica, CABECERAS["Content-Security-Policy"])
        self.assertNotRegex(politica, r"unsafe-|\*\s|data:|blob:")
        directivas = dict(d.strip().split(" ", 1) if " " in d.strip() else (d.strip(), "") for d in politica.split(";"))
        for nombre, valor in CSP_GA.items():
            self.assertEqual(directivas[nombre], valor)
        self.assertEqual(directivas["default-src"], "'none'")
        self.assertEqual(directivas["style-src"], "'self'")
        self.assertNotIn("script-src-attr", politica)
        for nombre, dirs in locations.items():
            self.assertFalse([d for d in dirs if "Content-Security-Policy" in d], nombre)

    def test_CA_004_E04_sin_codigo_en_linea_y_un_solo_script_propio(self):
        for nombre in PAGINAS:
            html = leer(nombre)
            comprobar_scripts(self, html, nombre)
            pagina = analizar(html)
            self.assertEqual(pagina.de("style"), [], nombre)
            for tag, atributos in pagina.etiquetas:
                self.assertNotIn("style", atributos, nombre)
                self.assertEqual([a for a in atributos if a.startswith("on")], [], nombre)
                self.assertNotRegex(atributos.get("href", ""), r"(?i)^javascript:", nombre)
        codigo = js()
        self.assertNotRegex(codigo, r"\beval\(|new Function|\.innerHTML|document\.write|\.setAttribute\('style'|\.style\.")
        self.assertEqual(sorted(p.name for p in (LANDING / "js").glob("*")), ["analitica.js", "config.js", "tema.js"])

    def test_CA_004_E04_el_peso_de_la_pagina_sigue_dentro_del_tope(self):
        self.assertLessEqual(len(js().encode("utf-8")), 12_000, "analitica.js pasa de 12 KB")
        self.assertLessEqual(len(leer("js/config.js").encode("utf-8")), 400)
        html = leer("index.html")
        css = leer("css/landing.css")
        total = len(html.encode("utf-8")) + len(css.encode("utf-8"))
        for carpeta in ("img", "fonts"):
            total += sum(p.stat().st_size for p in (LANDING / carpeta).glob("*") if p.suffix in (".webp", ".woff2"))
        total += len(js().encode("utf-8")) + len(leer("js/config.js").encode("utf-8"))
        self.assertLessEqual(total, 300_000, f"La página pesa {total} bytes")


if __name__ == "__main__":
    unittest.main()
