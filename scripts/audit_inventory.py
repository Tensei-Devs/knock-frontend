#!/usr/bin/env python3
"""Cifras que cambian y que las auditorías piden: cada corrida las imprime con el commit y la fecha. Solo lee el repositorio."""
from __future__ import annotations

import datetime
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEST = re.compile(r"^\s*(?:testWidgets|test)\(", re.M)


def declared(folder: str) -> int:
    return sum(len(TEST.findall(p.read_text(encoding="utf-8"))) for p in (ROOT / folder).rglob("*_test.dart"))


def entries(folder: str) -> int:
    path = ROOT / folder
    return len(list(path.iterdir())) if path.is_dir() else 0


def permissions() -> list[str]:
    manifest = (ROOT / "app/android/app/src/main/AndroidManifest.xml").read_text(encoding="utf-8")
    return sorted(re.findall(r'<uses-permission[^>]*android:name="android\.permission\.([A-Z_]+)"', manifest))


def operations() -> dict[str, int]:
    counts = {}
    for path in sorted((ROOT / "contracts").rglob("*.json")):
        document = json.loads(path.read_text(encoding="utf-8"))
        if isinstance(document, dict) and "paths" in document:
            verbs = {"get", "post", "put", "patch", "delete"}
            counts[path.relative_to(ROOT).as_posix()] = sum(len(verbs & set(item)) for item in document["paths"].values())
    return counts


def main() -> None:
    commit = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()
    print(f"Medido el {datetime.date.today().isoformat()} sobre {commit}")
    for folder in ["app/test", "app/test/seguridad", "app/test/integracion_api", "app/integration_test"]:
        print(f"Pruebas declaradas en {folder}: {declared(folder)}")
    for folder in [".agents/agents", ".opencode/agents", ".agents/skills", ".opencode/skills"]:
        print(f"Entradas en {folder}: {entries(folder)}")
    print("Permisos del manifiesto principal:", ", ".join(permissions()))
    for path, count in operations().items():
        print(f"Operaciones en {path}: {count}")


if __name__ == "__main__":
    main()
