"""Páginas legales vigentes y revisión de enlaces (spec 004, KNOCK-218).

Solo biblioteca estándar y sin red. Corre con
`python -m unittest discover -s landing/tests -v` desde la raíz del repositorio.
Los métodos llevan el ID del caso con guiones bajos (CA-03 de la spec 004).
"""

import re
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_links  # noqa: E402
from test_landing import DOMINIO, LANDING, analizar, comprobar_scripts, enlaces_externos, leer  # noqa: E402

PAGINAS_LEGALES = ("privacidad/index.html", "eliminar-cuenta/index.html")
# Versión vigente de cada texto legal. El aviso de privacidad sube junto con
# `versionDelAvisoBiometrico` (app) y `Consentimientos:*` / `Verificacion:AvisoVersion` (backend).
VERSIONES = {"privacidad/index.html": "1.2", "eliminar-cuenta/index.html": "1.3"}
CORREO = "soporte@tdevs.com.mx"
RESPONSABLE = ("José Julián Hernández Hernández", "Alonso de Borja 92", "Aviación", "42506", "Actopan", "Hidalgo")


class PaginasLegales(unittest.TestCase):
    def test_CA_004_03_los_enlaces_de_la_landing_no_estan_rotos(self):
        self.assertEqual(check_links.revisar(LANDING), [])

    def test_CA_004_03_un_enlace_roto_hace_fallar(self):
        with tempfile.TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            (raiz / "index.html").write_text(
                '<a href="/no-existe/">x</a><a href="#nada">y</a>'
                '<a href="https://otro.example/">z</a>',
                encoding="utf-8",
            )
            errores = check_links.revisar(raiz)
        self.assertEqual(len(errores), 3, errores)

    def test_R_01_las_rutas_reservadas_existen_y_estan_enlazadas(self):
        for ruta in ("/privacidad/", "/eliminar-cuenta/"):
            self.assertTrue((LANDING / ruta.strip("/") / "index.html").is_file(), ruta)
            hrefs = [e["attrs"].get("href") for e in analizar(leer("index.html")).enlaces]
            self.assertIn(ruta, hrefs)

    def test_vigente_indexable_version_y_fecha(self):
        for nombre in PAGINAS_LEGALES:
            pagina = analizar(leer(nombre))
            html = pagina.de("html")[0]
            self.assertEqual(html.get("lang"), "es-MX", nombre)
            self.assertEqual(html.get("data-estado"), "vigente", nombre)
            self.assertEqual(html.get("data-version"), VERSIONES[nombre], nombre)
            self.assertNotIn({"name": "robots", "content": "noindex"}, pagina.de("meta"), nombre)
            texto = pagina.texto_visible()
            for ausente in ("Borrador por revisar", "Texto provisional", "(borrador)"):
                self.assertNotIn(ausente, texto, nombre)
            self.assertEqual([a for t, a in pagina.etiquetas if "aviso-borrador" in a.get("class", "")], [], nombre)
            self.assertRegex(texto, rf"Versión {re.escape(html['data-version'])}\b", nombre)
            fechas = [a for a in pagina.de("time") if re.fullmatch(r"\d{4}-\d{2}-\d{2}", a.get("datetime", ""))]
            self.assertEqual(len(fechas), 1, nombre)
            self.assertEqual(len(pagina.de("h1")), 1, nombre)
            for region in ("header", "main", "footer"):
                self.assertEqual(len(pagina.de(region)), 1, f"<{region}> en {nombre}")

    def test_sin_marcadores_con_responsable_y_correo_de_contacto(self):
        for nombre in PAGINAS_LEGALES:
            html = leer(nombre)
            for marcador in ("POR COMPLETAR", "POR CONFIRMAR"):
                self.assertNotIn(marcador, html, nombre)
            self.assertNotRegex(html, r"\[[A-ZÁÉÍÓÚÑ ]{6,}[^\]]*\]", nombre)
            self.assertNotRegex(html, r"\b(TT|HU|KNOCK)-[A-Za-z0-9]", nombre)
            # El único contacto es el correo de soporte del proyecto, en texto (un mailto: contaría como enlace externo).
            self.assertEqual(set(re.findall(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+", html)), {CORREO}, nombre)
            # Solo el dominio oficial (canonical, og:url, og:image); nada de terceros.
            self.assertNotRegex(html.replace(DOMINIO, ""), r"https?://", nombre)
        privacidad = analizar(leer("privacidad/index.html")).texto_visible()
        for dato in RESPONSABLE:
            self.assertIn(dato, privacidad)

    def test_sin_scripts_formularios_ni_terceros(self):
        for nombre in PAGINAS_LEGALES:
            pagina = analizar(leer(nombre))
            comprobar_scripts(self, leer(nombre), nombre)
            for prohibida in ("style", "form", "input", "iframe"):
                self.assertEqual(pagina.de(prohibida), [], f"<{prohibida}> en {nombre}")
            for tag, atributos in pagina.etiquetas:
                self.assertNotIn("style", atributos, nombre)
                self.assertEqual([a for a in atributos if a.startswith("on")], [], nombre)
            self.assertEqual(enlaces_externos(pagina), [], nombre)
            for enlace in pagina.enlaces:
                nombre_accesible = enlace["texto"].strip() or enlace["attrs"].get("aria-label", "").strip()
                self.assertTrue(nombre_accesible, f"Enlace sin nombre en {nombre}")

    def test_el_aviso_declara_region_y_datos_que_respaldan_las_specs(self):
        texto = analizar(leer("privacidad/index.html")).texto_visible()
        for esperado in (
            "West US",
            "Estados Unidos",
            "cifrad",
            "aviso de privacidad y de los términos",
            "código postal",
            "Aviso de privacidad del sitio web",
        ):
            self.assertIn(esperado, texto)
        ids = [a["id"] for tag, a in analizar(leer("privacidad/index.html")).etiquetas if tag == "h2" and "id" in a]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertTrue({"responsable", "datos-tratados", "alojamiento", "derechos", "contacto"} <= set(ids))
        self.assertNotIn("no usa cookies ni analítica", texto)
        self.assertIn('href="/privacidad/sitio/"', leer("privacidad/index.html"))
        # Afirmaciones que ninguna spec respalda no deben aparecer.
        for prohibida in ("anonimiz", "contraseña", "garantiz", "vendemos", "publicidad"):
            self.assertNotIn(prohibida, texto.lower())

    def test_el_aviso_declara_curp_chat_asistente_foto_y_comprobacion_de_integridad(self):
        texto = analizar(leer("privacidad/index.html")).texto_visible()
        for esperado in (
            "CURP",
            "huella calculada con una llave secreta",
            "se conservan 365 días más y luego se borran",
            "Mensajes del chat",
            "180 días",
            "Eliminar tu cuenta cierra tus conversaciones, pero no borra los mensajes",
            "Azure AI Content Safety",
            "Asistente Knock",
            "Azure OpenAI",
            "no reconoce nombres de personas",
            "Azure AI Vision",
            "Firebase App Check",
            "Play Integrity",
            # Enmienda 2026-12-02 de la spec 004 (CA-E08): activa en la versión publicada, sin exigencia.
            "La versión publicada de la aplicación para Android la activa",
            "puede no estar activa todavía en la versión que tengas instalada",
            "nuestros servidores no la exigen",
            "la petición se envía igual",
            "Nuestros servidores no guardan la prueba",
        ):
            self.assertIn(esperado, texto)
        for falsa in ("Hoy no está activa", "si se activa", "fijación de certificado", "teléfono modificado"):
            self.assertNotIn(falsa, texto)

    def test_el_aviso_dice_lo_que_la_app_hace_con_notificaciones_y_descarga_de_datos(self):
        texto = analizar(leer("privacidad/index.html")).texto_visible()
        for esperado in (
            "Solo si das el permiso de notificaciones",
            "Firebase Cloud Messaging",
            "identificadores internos",
            "todavía no muestra notificaciones en el teléfono",
            "lo descargas desde la aplicación",
            "La descarga puede no estar activa todavía",
        ):
            self.assertIn(esperado, texto)
        # El aviso de «tu archivo está listo» no lleva enlace (backend 039).
        self.assertNotIn("llega con un enlace", texto)

    def test_el_aviso_dice_que_el_resumen_y_el_borrador_envian_el_chat_a_azure_openai(self):
        texto = analizar(leer("privacidad/index.html")).texto_visible()
        for esperado in (
            "Resumen y borrador para técnicos",
            "conversación abierta y sin bloqueos",
            "incluidos los mensajes del cliente",
            "hasta 4 000 caracteres",
            "los nombres de personas escritos dentro de un mensaje no se reconocen",
            "su versión reducida y sin metadatos",
            "La aplicación de hoy no adjunta fotos al asistente",
            "el técnico con quien conversas",
        ):
            self.assertIn(esperado, texto)
        self.assertNotIn("todavía no están disponibles", texto)

    def test_el_aviso_no_promete_un_aviso_de_cambios_que_la_app_no_hace(self):
        texto = analizar(leer("privacidad/index.html")).texto_visible()
        self.assertNotIn("te lo avisamos dentro de la aplicación", texto)
        self.assertIn("no te muestra un aviso automático del cambio", texto)

    def test_eliminar_cuenta_no_recoge_datos(self):
        pagina = analizar(leer("eliminar-cuenta/index.html"))
        self.assertEqual(pagina.de("form") + pagina.de("input"), [])
        ids = {a["id"] for tag, a in pagina.etiquetas if tag == "h2" and "id" in a}
        self.assertTrue({"como-solicitar", "que-se-borra", "que-se-conserva", "contacto"} <= ids)


if __name__ == "__main__":
    unittest.main()


class RevisionLegal(unittest.TestCase):
    """Contenido mínimo del aviso (LFPDPPP 2025, art. 15) y de la página de eliminación (Google Play)."""

    def test_el_aviso_nombra_la_ley_vigente_y_la_autoridad_actual(self):
        texto = analizar(leer("privacidad/index.html")).texto_visible()
        self.assertIn("20 de marzo de 2025", texto)
        self.assertIn("Secretaría Anticorrupción y Buen Gobierno", texto)
        self.assertNotIn("INAI", texto)
        self.assertIn("datos sensibles", texto)

    def test_la_pagina_de_eliminacion_nombra_la_aplicacion_y_el_motivo_de_lo_que_se_conserva(self):
        texto = analizar(leer("eliminar-cuenta/index.html")).texto_visible()
        self.assertIn("aplicación Knock", texto)
        self.assertIn("motivos de seguridad", texto)

    def test_CA_E09_la_retencion_y_la_eliminacion_describen_el_servicio_de_hoy(self):
        pagina = analizar(leer("eliminar-cuenta/index.html")).texto_visible()
        aviso = analizar(leer("privacidad/index.html")).texto_visible()
        for esperado in (
            "180 días",
            "730 días",
            "365 días",
            "puede recuperarse todavía durante 7 días",
            "permite recuperarla durante 7 días más",
            "Registro de la cuenta eliminada",
            "se borran al eliminar tu cuenta",
            "Hoy no hay copias de seguridad automáticas",
        ):
            self.assertIn(esperado, pagina)
        for esperado in ("730 días", "se borra a los 180 días y al eliminar tu cuenta", "Se conservan 30 días."):
            self.assertIn(esperado, aviso)
        for nombre in PAGINAS_LEGALES:
            self.assertNotIn("plazos-pendientes", leer(nombre), nombre)
        for retirada in ("todavía no funcionan en el servicio publicado", "un máximo de 30 días"):
            self.assertNotIn(retirada, pagina)
