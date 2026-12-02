"""Enmienda del 2026-12-01 de la spec 004: landing de producción (PRO-01 a PRO-07).

Solo biblioteca estándar y sin red ni navegador (la prueba con `node` es opcional
y se omite si no está instalado). Corre con
`python -m unittest discover -s landing/tests -v` desde la raíz del repositorio.
Los métodos llevan el ID del caso con guiones bajos.
"""

import json
import re
import shutil
import struct
import subprocess
import sys
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from test_landing import (  # noqa: E402
    CABECERAS,
    DOMINIO,
    LANDING,
    LD_JSON,
    PAGINAS_CON_SELECTOR,
    URL_BETA_ANDROID,
    URLS_REDES,
    analizar,
    bloques_css,
    bloques_nginx,
    cabeceras_declaradas,
    contraste,
    leer,
    pares_declarados,
    resolver,
    tokens_de_color,
)

RUTAS = {
    "index.html": "/",
    "privacidad/index.html": "/privacidad/",
    "privacidad/sitio/index.html": "/privacidad/sitio/",
    "terminos/index.html": "/terminos/",
    "eliminar-cuenta/index.html": "/eliminar-cuenta/",
}
ICONOS = {
    "favicon.ico": None,
    "favicon.svg": None,
    "apple-touch-icon.png": (180, 180),
    "icon-192.png": (192, 192),
    "icon-512.png": (512, 512),
    "img/og-knock.png": (1200, 630),
}
TOPE_ICONO = 100_000


def meta(pagina, clave, valor):
    """Contenido de `<meta clave="valor" content="...">`, o None si no está."""
    for m in pagina.de("meta"):
        if m.get(clave) == valor:
            return m.get("content")
    return None


def tamano_png(ruta):
    datos = (LANDING / ruta).read_bytes()
    assert datos[:8] == b"\x89PNG\r\n\x1a\n", ruta
    return struct.unpack(">II", datos[16:24])


def tamanos_ico(ruta):
    datos = (LANDING / ruta).read_bytes()
    reservado, tipo, cantidad = struct.unpack("<HHH", datos[:6])
    assert (reservado, tipo) == (0, 1), ruta
    return sorted(
        (datos[6 + 16 * i] or 256, datos[7 + 16 * i] or 256) for i in range(cantidad)
    )


def indices_del_cabezal(html):
    """Posición de cada etiqueta de la cabeza: sirve para el orden de tema.js y la hoja."""
    cabeza = html[: html.index("</head>")]
    return {
        "tema": cabeza.index('<script src="/js/tema.js"></script>'),
        "hoja": cabeza.index('<link rel="stylesheet"'),
        "config": cabeza.index('<script src="/js/config.js"'),
    }


class ControlesDeLasAyudas(unittest.TestCase):
    def test_los_iconos_se_miden_por_su_cabecera(self):
        self.assertEqual(tamano_png("icon-192.png"), (192, 192))
        self.assertEqual(tamanos_ico("favicon.ico"), [(16, 16), (32, 32), (48, 48)])

    def test_el_orden_de_la_cabeza_detecta_tema_js_despues_de_la_hoja(self):
        malo = (
            '<head><link rel="stylesheet" href="/a.css"><script src="/js/tema.js"></script>'
            '<script src="/js/config.js" defer></script></head>'
        )
        indices = indices_del_cabezal(malo)
        self.assertGreater(indices["tema"], indices["hoja"])
        bueno = (
            '<head><script src="/js/tema.js"></script><link rel="stylesheet" href="/a.css">'
            '<script src="/js/config.js" defer></script></head>'
        )
        indices = indices_del_cabezal(bueno)
        self.assertLess(indices["tema"], indices["hoja"])


class Tema(unittest.TestCase):
    def test_CA_004_E01_el_tema_se_aplica_se_guarda_y_sigue_al_sistema(self):
        """Sin navegador: el guion corre en un entorno simulado y el CSS define los tres modos."""
        codigo = leer("js/tema.js")
        for esperado in ("knock-tema", "data-tema", "removeItem", "prefers-color-scheme", "'claro'", "'oscuro'"):
            self.assertIn(esperado, codigo)
        self.assertNotRegex(codigo, r"\beval\(|new Function|\.innerHTML|document\.write|\.style\.|setAttribute\('style'")
        self.assertGreaterEqual(len(re.findall(r"try \{", codigo)), 2, "localStorage bloqueado debe tolerarse")
        for nombre in PAGINAS_CON_SELECTOR:
            self.assertIn('<script src="/js/tema.js"></script>', leer(nombre), nombre)
        reglas = bloques_css(leer("css/landing.css"))
        claro, oscuro = tokens_de_color(reglas)  # falla si los temas elegidos difieren de los del sistema
        self.assertNotEqual(claro["--color-fondo"], oscuro["--color-fondo"])
        node = shutil.which("node")
        if not node:
            self.skipTest("node no está instalado")
        salida = subprocess.run(
            [node, str(LANDING / "tests" / "arnes_tema.js"), str(LANDING / "js" / "tema.js")],
            capture_output=True, text=True, timeout=60, check=False,
        )
        self.assertEqual(salida.returncode, 0, salida.stdout + salida.stderr)
        resultado = json.loads(salida.stdout)
        self.assertTrue(all(resultado.values()), [k for k, v in resultado.items() if not v])

    def test_CA_004_E02_tema_js_va_antes_de_la_hoja_sin_defer_async_ni_codigo_en_linea(self):
        for nombre in PAGINAS_CON_SELECTOR:
            html = leer(nombre)
            indices = indices_del_cabezal(html)
            self.assertLess(indices["tema"], indices["hoja"], nombre)
            self.assertLess(indices["hoja"], indices["config"], nombre)
            cabeza = analizar(html[: html.index("</head>") + len("</head>")])
            scripts = [s for s in cabeza.de("script") if s.get("type") != LD_JSON]
            self.assertEqual(scripts[0], {"src": "/js/tema.js"}, f"tema.js primero y sin atributos: {nombre}")
            self.assertEqual(html.count("/js/tema.js"), 1, nombre)
            self.assertNotRegex(html, r'<script src="/js/tema\.js"[^>]*(defer|async)', nombre)

    def test_CA_004_E03_contraste_aa_en_los_dos_temas_y_selector_operable_con_teclado(self):
        reglas = bloques_css(leer("css/landing.css"))
        claro, oscuro = tokens_de_color(reglas)
        pares = pares_declarados(reglas)
        self.assertTrue(pares)
        for tema, tokens in (("claro", claro), ("oscuro", oscuro)):
            for color, fondo in pares:
                par = (resolver(color, tokens), resolver(fondo, tokens))
                self.assertGreaterEqual(contraste(*par), 4.5, f"{tema}: {par}")
            # El selector: la opción marcada y las demás sobre la tarjeta.
            self.assertGreaterEqual(contraste(tokens["--color-enlace"], tokens["--color-tarjeta"]), 4.5, tema)
            self.assertGreaterEqual(contraste(tokens["--color-boton-texto"], tokens["--color-boton-fondo"]), 4.5, tema)
        foco = [c for s, c in reglas if s == ".tema-opcion:focus-visible"]
        self.assertRegex(foco[0], r"outline:\s*2px solid var\(--color-foco\)")
        codigo = leer("js/tema.js")
        for tecla in ("ArrowRight", "ArrowLeft", "ArrowDown", "ArrowUp", "Home", "End"):
            self.assertIn(tecla, codigo)
        self.assertIn("tabIndex", codigo)  # Tab entra al grupo en la opción marcada


class Posicionamiento(unittest.TestCase):
    def test_CA_004_E04_cada_pagina_publica_tiene_canonical_titulo_descripcion_y_vista_previa(self):
        titulos, descripciones = set(), set()
        for nombre, ruta in RUTAS.items():
            pagina = analizar(leer(nombre))
            url = DOMINIO + ruta
            canonicas = [l for l in pagina.de("link") if l.get("rel") == "canonical"]
            self.assertEqual([c["href"] for c in canonicas], [url], nombre)
            self.assertEqual(meta(pagina, "property", "og:url"), url, nombre)
            robots = meta(pagina, "name", "robots")
            self.assertEqual(robots, "index, follow, max-image-preview:large", nombre)
            self.assertNotIn("noindex", leer(nombre), nombre)
            titulo = " ".join("".join(t for t in re.findall(r"<title>(.*?)</title>", leer(nombre), flags=re.S)).split())
            descripcion = meta(pagina, "name", "description")
            self.assertTrue(titulo and descripcion, nombre)
            self.assertLessEqual(len(descripcion), 160, nombre)
            titulos.add(titulo)
            descripciones.add(descripcion)
            self.assertEqual(meta(pagina, "property", "og:title"), titulo, nombre)
            self.assertEqual(meta(pagina, "property", "og:description"), descripcion, nombre)
            self.assertEqual(meta(pagina, "name", "twitter:title"), titulo, nombre)
            self.assertEqual(meta(pagina, "name", "twitter:description"), descripcion, nombre)
            self.assertEqual(meta(pagina, "property", "og:type"), "website", nombre)
            self.assertEqual(meta(pagina, "property", "og:image"), DOMINIO + "/img/og-knock.png", nombre)
            self.assertEqual(meta(pagina, "name", "twitter:image"), DOMINIO + "/img/og-knock.png", nombre)
            self.assertEqual(meta(pagina, "name", "twitter:card"), "summary_large_image", nombre)
            self.assertEqual((meta(pagina, "property", "og:image:width"), meta(pagina, "property", "og:image:height")), ("1200", "630"), nombre)
            self.assertTrue(meta(pagina, "property", "og:image:alt"), nombre)
        self.assertEqual(len(titulos), len(RUTAS), "Títulos únicos")
        self.assertEqual(len(descripciones), len(RUTAS), "Descripciones únicas")

        inicio = analizar(leer("index.html"))
        titulo = re.search(r"<title>(.*?)</title>", leer("index.html")).group(1)
        self.assertLessEqual(len(titulo), 60)
        self.assertIn("técnicos de confianza", titulo)
        self.assertIn("México", titulo)
        texto = inicio.texto_visible()
        for palabra in ("plomeros", "electricistas", "mecánicos", "confianza", "México"):
            self.assertIn(palabra, texto)

        # El 404 es lo único con noindex y no declara canonical.
        p404 = analizar(leer("404.html"))
        self.assertEqual(meta(p404, "name", "robots"), "noindex")
        self.assertEqual([l for l in p404.de("link") if l.get("rel") == "canonical"], [])
        for nombre in ("favicon.ico", "favicon.svg", "apple-touch-icon.png", "icon-192.png"):
            self.assertIn(f'href="/{nombre}"', leer("404.html"))

    def test_CA_004_E05_rastreo_iconos_y_tipos_de_contenido(self):
        robots = [linea.strip() for linea in leer("robots.txt").splitlines() if linea.strip()]
        self.assertEqual(robots, ["User-agent: *", "Allow: /", f"Sitemap: {DOMINIO}/sitemap.xml"])

        espacio = {"s": "http://www.sitemaps.org/schemas/sitemap/0.9"}
        raiz = ET.fromstring((LANDING / "sitemap.xml").read_bytes())
        self.assertEqual(raiz.tag, "{%s}urlset" % espacio["s"])
        urls = [(u.findtext("s:loc", namespaces=espacio), u.findtext("s:lastmod", namespaces=espacio)) for u in raiz.findall("s:url", espacio)]
        self.assertEqual(urls, [(DOMINIO + ruta, "2026-12-02") for ruta in RUTAS.values()])

        conf = leer("nginx.conf")
        servidor, locations = bloques_nginx(conf)
        self.assertEqual(
            {f"add_header {n} \"{v}\" always" for n, v in CABECERAS.items()}, set(cabeceras_declaradas(servidor))
        )
        self.assertNotRegex(conf, r"(?i)x-robots-tag|noindex")
        for nombre, directivas in locations.items():
            self.assertEqual(cabeceras_declaradas(directivas), [], f"add_header en «{nombre}» anula las cabeceras del servidor")
        self.assertIn("default_type text/plain", locations["location = /robots.txt"])
        self.assertIn("default_type application/xml", locations["location = /sitemap.xml"])
        self.assertIn("types { }", locations["location = /sitemap.xml"])
        self.assertNotIn("location = /favicon.ico", locations)
        self.assertNotIn("return 204", conf)

        for ruta, medidas in ICONOS.items():
            peso = (LANDING / ruta).stat().st_size
            self.assertLessEqual(peso, TOPE_ICONO, f"{ruta} pesa {peso} bytes")
            if medidas:
                self.assertEqual(tamano_png(ruta), medidas, ruta)
        self.assertEqual(tamanos_ico("favicon.ico"), [(16, 16), (32, 32), (48, 48)])
        svg = leer("favicon.svg")
        marca = re.search(r'<svg class="marca-icono" viewBox="([^"]+)"[^>]*>\s*<path class="f-acento" fill-rule="evenodd" d="([^"]+)"', leer("index.html"))
        self.assertIn(f'viewBox="{marca.group(1)}"', svg, "favicon.svg es el logotipo de la página")
        self.assertIn(f'd="{marca.group(2)}"', svg)

        dockerfile = leer("Dockerfile")
        ignorados = leer(".dockerignore")
        for nombre in ("robots.txt", "sitemap.xml", "favicon.ico", "favicon.svg", "apple-touch-icon.png", "icon-192.png", "icon-512.png"):
            self.assertRegex(dockerfile, rf"COPY [^\n]*\b{re.escape(nombre)}\b[^\n]*/usr/share/nginx/html/", nombre)
            self.assertIn(f"!{nombre}", ignorados)
        self.assertIn("COPY js /usr/share/nginx/html/js", dockerfile)  # incluye js/tema.js
        self.assertTrue((LANDING / "js" / "tema.js").is_file())

    def test_CA_004_E06_los_datos_estructurados_son_validos_y_solo_con_datos_reales(self):
        html = leer("index.html")
        bloques = re.findall(r'<script type="application/ld\+json">(.*?)</script>', html, flags=re.S)
        datos = {}
        for bloque in bloques:
            objeto = json.loads(bloque)
            self.assertEqual(objeto["@context"], "https://schema.org")
            datos[objeto["@type"]] = objeto
        self.assertEqual(sorted(datos), ["Organization", "SoftwareApplication", "WebSite"])

        organizacion = datos["Organization"]
        self.assertEqual(organizacion["name"], "Knock")
        self.assertEqual(organizacion["url"], DOMINIO + "/")
        self.assertEqual(organizacion["email"], "soporte@tdevs.com.mx")
        self.assertEqual(organizacion["sameAs"], URLS_REDES)
        self.assertTrue(organizacion["logo"].startswith(DOMINIO + "/"))
        self.assertTrue((LANDING / organizacion["logo"][len(DOMINIO) + 1:]).is_file())

        sitio = datos["WebSite"]
        self.assertEqual((sitio["name"], sitio["url"], sitio["inLanguage"]), ("Knock", DOMINIO + "/", "es-MX"))

        app = datos["SoftwareApplication"]
        self.assertEqual(app["name"], "Knock")
        self.assertEqual(app["operatingSystem"], "Android")
        self.assertTrue(app["applicationCategory"])
        self.assertEqual(app["offers"], {"@type": "Offer", "price": "0", "priceCurrency": "MXN"})
        self.assertEqual(app["installUrl"], URL_BETA_ANDROID)

        self.assertNotRegex("\n".join(bloques), r"(?i)aggregateRating|ratingValue|ratingCount|review|\"rating\"")
        # Las URL de los datos son las del pie y la ficha de la página (nada inventado).
        pagina = analizar(html)
        hrefs = {e["attrs"].get("href") for e in pagina.enlaces}
        self.assertTrue(set(URLS_REDES) <= hrefs)
        self.assertIn(URL_BETA_ANDROID, hrefs)


class SinGoogleTagManager(unittest.TestCase):
    def test_CA_004_E07_no_hay_google_tag_manager_ni_eventos_duplicados(self):
        # Los patrones se arman por partes para que esta prueba no se encuentre a sí misma.
        prohibidos = (
            "gtm" + r"\.js",
            "GTM" + "-",
            r"googletagmanager\.com/ns\.html",
            r"<iframe",
        )
        yo = Path(__file__).resolve()
        revisados = 0
        for ruta in LANDING.rglob("*"):
            if not ruta.is_file() or ruta == yo or ruta.suffix in (".webp", ".woff2", ".png", ".ico", ".pyc"):
                continue
            if "__pycache__" in ruta.parts:
                continue
            contenido = ruta.read_text(encoding="utf-8")
            revisados += 1
            for patron in prohibidos:
                self.assertNotRegex(contenido, patron, f"{patron} en {ruta}")
        self.assertGreater(revisados, 10)

        # GA4 directo: gtag.js se carga en un solo lugar y cada evento sale de un solo manejador.
        codigo = leer("js/analitica.js")
        self.assertEqual(codigo.count("s.src = "), 1)
        self.assertEqual(codigo.count("cargarGtag()"), 2)  # definición y una sola llamada
        self.assertEqual(codigo.count("gtag('config'"), 1)
        self.assertEqual(codigo.count("gtag('event'"), 1)
        self.assertEqual(codigo.count("document.addEventListener('click'"), 1)
        self.assertIn("if (activa) { return; }", codigo)  # activar() no corre dos veces
        for nombre in ("index.html", "404.html", *RUTAS):
            self.assertEqual(leer(nombre).count("/js/analitica.js"), 1, nombre)


if __name__ == "__main__":
    unittest.main()
