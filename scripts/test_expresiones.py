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


class FuncionesDartTests(unittest.TestCase):
    def test_nested_generic_return_types_are_still_recognized(self) -> None:
        for tipo in ("Future<void>", "Future<List<int>>", "Stream<Map<String, List<int>>>?", "Future<List<Map<String, Set<int>>>>", "Future<(int, String)>"):
            with self.subTest(tipo=tipo):
                match = codemap.DART_FUNC.search(f"  {tipo} cargar(int a) async {{\n  }}\n")
                self.assertEqual("cargar", match.group("name"))

    def test_an_unclosed_generic_with_many_closing_signs_is_rejected_quickly(self) -> None:
        self.assertIsNone(codemap.DART_FUNC.search("Future<" + ">" * 20000 + " ;\n"))


if __name__ == "__main__":
    unittest.main()
