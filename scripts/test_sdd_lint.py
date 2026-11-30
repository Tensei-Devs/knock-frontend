#!/usr/bin/env python3
"""Pruebas de las specs numeradas en sdd_lint.py. Uso: python scripts/test_sdd_lint.py (sin dependencias; no corre en el CI)."""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sdd_lint  # noqa: E402


class NumberedSpecTests(unittest.TestCase):
    def test_numbered_folders_are_recognised(self) -> None:
        self.assertTrue(sdd_lint.NUMBERED.match("006-contrato-de-la-api-y-cliente-generado"))
        self.assertFalse(sdd_lint.NUMBERED.match("TT-BD-06-catalogo"))
        self.assertFalse(sdd_lint.NUMBERED.match("_legacy"))

    def test_cases_are_the_ca_criteria_of_the_spec(self) -> None:
        text = "## 4. Criterios de aceptación\n- **CA-01:** Dado A.\n- **CA-02:** Dado B.\nTexto con **CA-09:** en medio.\n"
        self.assertEqual(["CA-01", "CA-02"], sdd_lint.numbered_cases(text))

    def test_a_numbered_case_is_cited_with_the_spec_number(self) -> None:
        self.assertEqual(["CA_006_01"], sdd_lint.needles("CA-01", "006"))
        self.assertEqual(["TC_HU_001_01"], sdd_lint.needles("TC-HU-001-01", None))


class TraceNumberedSpecTests(unittest.TestCase):
    """KNOCK-266: --trace no debe dar OK falso para specs numeradas."""

    def setUp(self) -> None:
        import tempfile

        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        (root / "specs" / "_legacy").mkdir(parents=True)
        self.old_root, self.old_specs = sdd_lint.ROOT, sdd_lint.SPECS
        sdd_lint.ROOT, sdd_lint.SPECS = root, root / "specs" / "_legacy"

    def tearDown(self) -> None:
        sdd_lint.ROOT, sdd_lint.SPECS = self.old_root, self.old_specs
        self.tmp.cleanup()

    def _make_spec(self, number: str, cases_text: str) -> None:
        folder = sdd_lint.ROOT / "specs" / f"{number}-tema"
        folder.mkdir(parents=True)
        spec_text = "> **Estado:** Aprobada\n\n## 4. Criterios de aceptación\n" + cases_text + "\n"
        (folder / "spec.md").write_text(spec_text, encoding="utf-8")

    def _make_test(self, name: str, content: str) -> None:
        tests = sdd_lint.ROOT / "app" / "test"
        tests.mkdir(parents=True)
        (tests / f"{name}.dart").write_text(content, encoding="utf-8")

    def _trace(self, spec_id: str) -> tuple[int, str]:
        import contextlib
        import io

        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = sdd_lint.trace(spec_id)
        return code, out.getvalue()

    def test_zero_cases_fails(self) -> None:
        self._make_spec("006", "")
        self._make_test("Dummy", "class Dummy {}")
        code, output = self._trace("006")
        self.assertEqual(1, code, output)
        self.assertIn("no tiene casos", output.lower())

    def test_bare_case_name_without_spec_number_fails(self) -> None:
        """CA_01 suelto no cubre CA-01 de la spec 006."""
        self._make_spec("006", "- **CA-01:** Dado A.\n")
        self._make_test("Spec006Tests", "public class Spec006Tests { public void CA_01() {} }")
        code, output = self._trace("006")
        self.assertEqual(1, code, output)
        self.assertIn("CA-01", output)
        self.assertIn("FALTA", output)

    def test_substring_match_is_not_a_cover(self) -> None:
        """CA_006_01 no debe coincidir dentro de CA_006_010."""
        self._make_spec("006", "- **CA-01:** Dado A.\n")
        self._make_test("Spec006Tests", "public class Spec006Tests { public void CA_006_010() {} }")
        code, output = self._trace("006")
        self.assertEqual(1, code, output)
        self.assertIn("FALTA", output)

    def test_case_with_letter_is_recognized(self) -> None:
        """CA-E01 y CA-08a deben ser casos válidos."""
        self._make_spec("010", "- **CA-E01:** Dado A.\n- **CA-08a:** Dado B.\n")
        self._make_test(
            "Spec010Tests",
            "public class Spec010Tests { public void CA_010_E01() {} public void CA_010_08a() {} }",
        )
        code, output = self._trace("010")
        self.assertEqual(0, code, output)
        self.assertIn("CA-E01", output)
        self.assertIn("CA-08a", output)
        self.assertNotIn("FALTA", output)

    def test_other_definition_formats_are_recognized(self) -> None:
        """Formatos de las specs 020, 054 y 059: paréntesis dentro o fuera de la negrita y viñetas con sangría."""
        self._make_spec(
            "059",
            "- **CA-01** (HU-047 CA1): Dado A.\n- **CA-24 (agregado después, HU-026 CA1):** Dado B.\n"
            "  - **CA-26:** Dado C.\n- **CA-09 se lee:** cita, no define.\n",
        )
        self._make_test("Spec059Tests", "public class Spec059Tests { public void CA_059_01() {} public void CA_059_24() {} }")
        code, output = self._trace("059")
        self.assertEqual(1, code, output)
        self.assertIn("| CA-26 | FALTA |", output)
        self.assertIn("| CA-24 | OK |", output)
        self.assertNotIn("CA-09", output)

    def test_numbered_spec_with_tc_rows_is_checked(self) -> None:
        """La spec 057 define sus casos como TC-HU-NNN-NN."""
        self._make_spec("057", "| TC-HU-068-01 | Dado A |\n| TC-HU-068-02 | Dado B |\n")
        self._make_test("Spec057Tests", "public class Spec057Tests { public void X_TC_HU_068_01() {} }")
        code, output = self._trace("057")
        self.assertEqual(1, code, output)
        self.assertIn("| TC-HU-068-01 | OK |", output)
        self.assertIn("| TC-HU-068-02 | FALTA |", output)

    def test_table_definitions_count_when_there_are_no_bullets(self) -> None:
        """La spec 045 de la app define sus criterios en una tabla."""
        self._make_spec("045", "| CA-01 | Con la bandera | prueba |\n| CA-02 | Sin ella | prueba |\n")
        self._make_test("spec045_test", "test('CA-045-01 abre', () {});")
        code, output = self._trace("045")
        self.assertEqual(1, code, output)
        self.assertIn("| CA-01 | OK |", output)
        self.assertIn("| CA-02 | FALTA |", output)

    def test_missing_case_fails(self) -> None:
        self._make_spec("006", "- **CA-01:** Dado A.\n")
        self._make_test("Spec006Tests", "public class Spec006Tests { }")
        code, output = self._trace("006")
        self.assertEqual(1, code, output)
        self.assertIn("FALTA", output)


class TraceLegacyHuSpecTests(unittest.TestCase):
    """KNOCK-266: --trace reconoce TC-HU-NNN-NN."""

    def setUp(self) -> None:
        import tempfile

        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        folder = root / "specs" / "_legacy" / "HU-001-login"
        folder.mkdir(parents=True)
        (folder / "spec.md").write_text(
            "> **Estado:** Aprobada" + chr(10) * 2 + "| TC-HU-001-01 | Dado A | Identity_TC_HU_001_01 |" + chr(10),
            encoding="utf-8",
        )
        (root / "app" / "test").mkdir(parents=True)
        self.old_root, self.old_specs = sdd_lint.ROOT, sdd_lint.SPECS
        sdd_lint.ROOT, sdd_lint.SPECS = root, root / "specs" / "_legacy"

    def tearDown(self) -> None:
        sdd_lint.ROOT, sdd_lint.SPECS = self.old_root, self.old_specs
        self.tmp.cleanup()

    def test_trace_finds_hu_case(self) -> None:
        import contextlib
        import io

        (sdd_lint.ROOT / "app" / "test" / "spec001_test.dart").write_text(
            "public class Spec001Tests { public void Identity_TC_HU_001_01() {} }", encoding="utf-8"
        )
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = sdd_lint.trace("HU-001")
        self.assertEqual(0, code, out.getvalue())
        self.assertIn("TC-HU-001-01", out.getvalue())

    def test_substring_hu_case_is_not_a_cover(self) -> None:
        import contextlib
        import io

        (sdd_lint.ROOT / "app" / "test" / "spec002_test.dart").write_text(
            "public class Spec002Tests { public void TC_HU_001_010() {} }", encoding="utf-8"
        )
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = sdd_lint.trace("HU-001")
        self.assertEqual(1, code, out.getvalue())
        self.assertIn("FALTA", out.getvalue())


if __name__ == "__main__":
    unittest.main()
