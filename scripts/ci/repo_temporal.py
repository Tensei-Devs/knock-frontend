"""Repositorio de git desechable para las pruebas de los scripts del CI."""
from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path


class RepoTemporal:
    def __init__(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.ruta = Path(self._tmp.name)
        self.git("init", "-q")

    def git(self, *args: str) -> str:
        base = ["git", "-c", "user.name=prueba", "-c", "user.email=prueba@example.invalid", "-c", "commit.gpgsign=false", "-c", "core.hooksPath=none"]
        return subprocess.run([*base, *args], cwd=self.ruta, capture_output=True, text=True, check=True).stdout.strip()

    def commit(self, archivo: str, mensaje: str) -> str:
        destino = self.ruta / archivo
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_text(mensaje, encoding="utf-8")
        self.git("add", "--", archivo)
        self.git("commit", "-q", "-m", mensaje)
        return self.git("rev-parse", "HEAD")

    def cerrar(self) -> None:
        self._tmp.cleanup()
