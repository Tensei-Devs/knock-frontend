#!/usr/bin/env python3
"""Pruebas de las expresiones de scripts/check_coverage.py y scripts/codemap.py (SonarCloud S8786).

Uso: python scripts/test_expresiones.py (sin dependencias).
"""
from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_coverage  # noqa: E402
import codemap  # noqa: E402


class CoberturaTests(unittest.TestCase):
    def test_the_rates_come_from_the_root_element(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            report = Path(tmp) / "cobertura.xml"
            report.write_text('<?xml version="1.0"?>\n<coverage\n  line-rate="0.5" branch-rate="0.25" x-line-rate="9">\n</coverage>', encoding="utf-8")
            self.assertEqual((50.0, 25.0), check_coverage.cobertura(report))


class ImportacionesTsTests(unittest.TestCase):
    def test_side_effect_and_from_imports_are_found(self) -> None:
        text = "import './estilos';\nimport { a,\n  b } from './modulo';\n  import type { C } from \"rxjs\";\nimport d from 'x';\n"
        self.assertEqual(["./estilos", "./modulo", "rxjs", "x"], codemap.ts_imports(text))

    def test_lines_that_are_not_imports_with_a_module_are_ignored(self) -> None:
        for text in ("import x = require('y');", "importar('y');", "import { afrom 'y';", "const a = 'import';"):
            with self.subTest(text=text):
                self.assertEqual([], codemap.ts_imports(text))


class FirmasTests(unittest.TestCase):
    def test_generic_return_types_are_still_recognized(self) -> None:
        for tipo in ("Future<void>", "Future<List<int>>", "Stream<Map<String, List<int>>>?", "Future<(int, String)>"):
            with self.subTest(tipo=tipo):
                found = list(codemap.signatures(codemap.DART_HEAD, codemap.DART_TAIL, f"  {tipo} cargar(int a) async {{ }}"))
                self.assertEqual(["cargar"], [head.group("name") for head, _ in found])

    def test_a_signature_without_a_body_or_without_a_closing_parenthesis_is_skipped(self) -> None:
        for texto in ("  void declarar(int a);", "  void abierta(int a"):
            with self.subTest(texto=texto):
                self.assertEqual([], list(codemap.signatures(codemap.DART_HEAD, codemap.DART_TAIL, texto)))

    def test_a_ts_method_after_a_discarded_one_is_still_found(self) -> None:
        text = "  llamar(1);\n  async guardar(a: number): Promise<void> {\n  }\n"
        found = list(codemap.signatures(codemap.TS_METHOD_HEAD, codemap.TS_METHOD_TAIL, text))
        self.assertEqual(["guardar"], [head.group("name") for head, _ in found])


if __name__ == "__main__":
    unittest.main()
