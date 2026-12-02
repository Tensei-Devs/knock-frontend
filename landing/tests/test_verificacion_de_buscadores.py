"""Verificación de la propiedad del dominio en Google Search Console (KNOCK-297).

Google pide un archivo con un contenido fijo en la raíz pública. No es una página
del sitio: por eso no lleva metadatos, selector de tema ni analítica y no está en
`PAGINAS` ni en el mapa del sitio.
"""

import re
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from test_landing import LANDING, bloques_nginx, leer  # noqa: E402

ARCHIVO = "google396257bea473c2b6.html"


class VerificacionDeBuscadoresTest(unittest.TestCase):
    def test_el_archivo_tiene_exactamente_el_contenido_que_pide_google(self):
        self.assertEqual((LANDING / ARCHIVO).read_bytes(), f"google-site-verification: {ARCHIVO}".encode("ascii"))

    def test_la_imagen_lo_copia_a_la_raiz_publica(self):
        self.assertRegex(leer("Dockerfile"), rf"(?m)^COPY {re.escape(ARCHIVO)} /usr/share/nginx/html/$")
        self.assertIn(f"!{ARCHIVO}", leer(".dockerignore").split())

    def test_nginx_lo_sirve_sin_redirigir_ni_reescribir(self):
        servidor, locations = bloques_nginx(leer("nginx.conf"))
        directivas = [*servidor, *(d for bloque in locations.values() for d in bloque)]
        self.assertFalse([d for d in directivas if d.split()[0] in ("return", "rewrite", "try_files")])
        self.assertIn("root /usr/share/nginx/html", servidor)
        self.assertFalse([nombre for nombre in locations if "google" in nombre or ".html" in nombre.replace("/404.html", "")])

    def test_no_se_anuncia_como_pagina_del_sitio(self):
        self.assertNotIn(ARCHIVO, leer("sitemap.xml"))
        self.assertNotIn(ARCHIVO, leer("index.html"))


if __name__ == "__main__":
    unittest.main()
