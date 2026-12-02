#!/usr/bin/env python3
"""Pruebas de los interruptores de seguridad móvil de la publicación (spec 049, spec 050).

Uso: python scripts/ci/test_security_defines.py
"""
from __future__ import annotations

import datetime
import unittest

import security_defines

TODAY = datetime.date(2026, 12, 2)


class SecurityDefinesTests(unittest.TestCase):
    def test_without_variables_nothing_is_switched_on(self) -> None:
        self.assertEqual([], security_defines.defines({}, TODAY))

    def test_valid_values_become_dart_defines(self) -> None:
        env = {"APP_CHECK": "true", "FIJACION_TLS": "exigir", "OBSERVAR_DISPOSITIVO": "true", "POLITICA_DISPOSITIVO": "aviso"}
        self.assertEqual([f"--dart-define={k}={v}" for k, v in env.items()], security_defines.defines(env, TODAY))

    def test_unexpected_or_incomplete_values_stop_the_publication(self) -> None:
        for env in (
            {"APP_CHECK": "si"},
            {"FIJACION_TLS": "true"},
            {"FIJACION_TLS_VENCE": "pronto"},
            {"FIJACION_TLS": "exigir", "FIJACION_TLS_VENCE": "2026-01-01"},
            {"POLITICA_DISPOSITIVO": "limitar"},
            {"APP_CHECK": "true --dart-define=KNOCK_API_URL=x"},
        ):
            with self.subTest(env=env), self.assertRaises(ValueError):
                security_defines.defines(env, TODAY)


if __name__ == "__main__":
    unittest.main()
