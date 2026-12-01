#!/usr/bin/env python3
"""Genera el cliente TypeScript del panel (spec 006, T-03) desde contracts/openapi.v1.json.

Uso (desde la raíz del repositorio, Python 3.11+ y Java 11+):
    python panel/tool/generar_cliente_api.py            # regenera panel/src/app/api/
    python panel/tool/generar_cliente_api.py --check    # falla (exit 1) si el cliente no corresponde al contrato

Reutiliza app/tool/generar_cliente_api.py: la misma normalización del contrato, el mismo generador fijado por
SHA-256 (openapi-generator-cli) y el mismo manifiesto. Solo cambian el generador (`typescript-angular`), el destino
y la limpieza: se quitan los comentarios que suprimen analizadores (`@ts-ignore`, `tslint:disable`, `eslint-disable`),
que scripts/ci/check_exceptions.py rechaza sin excepción registrada.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]


def _cargar_comun():
    ruta = RAIZ / "app" / "tool" / "generar_cliente_api.py"
    spec = importlib.util.spec_from_file_location("generar_cliente_api_comun", ruta)
    modulo = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(modulo)
    return modulo


COMUN = _cargar_comun()
DESTINO = RAIZ / "panel" / "src" / "app" / "api"
OPCIONES = [
    "-g", "typescript-angular",
    "--additional-properties=ngVersion=22.0.0,fileNaming=kebab-case,stringEnums=true,useSingleRequestParameter=false",
    "--global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false",
    "--skip-validate-spec",
]
# Archivos del generador que no aportan nada al cliente.
IGNORAR = ["git_push.sh", ".gitignore", "README.md"]
_SUPRESIONES = ("@ts-ignore", "tslint:", "eslint-disable")


def quitar_supresiones(codigo: str) -> str:
    """Quita las líneas que solo son un comentario de supresión de analizadores y los espacios al final de línea."""
    lineas = []
    for linea in codigo.split("\n"):
        recortada = linea.strip()
        es_comentario = recortada.startswith(("//", "/*"))
        if es_comentario and any(marca in recortada for marca in _SUPRESIONES):
            continue
        lineas.append(linea.rstrip())
    return "\n".join(lineas).rstrip("\n") + "\n"


def preferir_json(nodo: object) -> None:
    """ASP.NET declara cada respuesta como text/plain, application/json y text/json. El generador de Angular elige el
    primero y trataría el cuerpo como texto: donde existe application/json se quitan las dos variantes de texto."""
    if isinstance(nodo, dict):
        contenido = nodo.get("content")
        if isinstance(contenido, dict) and "application/json" in contenido:
            contenido.pop("text/plain", None)
            contenido.pop("text/json", None)
        for valor in nodo.values():
            preferir_json(valor)
    elif isinstance(nodo, list):
        for valor in nodo:
            preferir_json(valor)


def generar_en(salida: Path) -> None:
    datos_contrato = COMUN._contenido_lf(COMUN.CONTRATO)
    normalizado = COMUN.normalizar(json.loads(datos_contrato.decode("utf-8")))
    preferir_json(normalizado)
    jar = COMUN.obtener_generador()
    with tempfile.TemporaryDirectory(prefix="knock-api-ts-") as tmp:
        tmp_path = Path(tmp)
        entrada = tmp_path / "openapi.3.1.json"
        entrada.write_text(json.dumps(normalizado, indent=2, ensure_ascii=False), encoding="utf-8")
        generado = tmp_path / "salida"
        generado.mkdir()
        (generado / ".openapi-generator-ignore").write_text("".join(f"{n}\n" for n in IGNORAR), encoding="utf-8")
        resultado = subprocess.run(
            ["java", "-jar", str(jar), "generate", "-i", str(entrada), "-o", str(generado), *OPCIONES],
            capture_output=True,
            text=True,
            check=False,
        )
        if resultado.returncode != 0:
            sys.stderr.write(resultado.stdout[-4000:] + resultado.stderr[-4000:])
            raise SystemExit("openapi-generator falló")
        for ruta in generado.rglob("*"):
            if ruta.is_file():
                contenido = COMUN._contenido_lf(ruta)
                if ruta.suffix == ".ts":
                    contenido = quitar_supresiones(contenido.decode("utf-8")).encode("utf-8")
                ruta.write_bytes(contenido)
        datos = COMUN.manifiesto(generado, COMUN._sha256(datos_contrato))
        datos["aviso"] = "Generado por panel/tool/generar_cliente_api.py. No editar a mano."
        datos["generador"] = f"openapi-generator-cli {COMUN.GENERADOR_VERSION} (typescript-angular)"
        (generado / COMUN.MANIFIESTO).write_text(
            json.dumps(datos, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n"
        )
        if salida.exists():
            shutil.rmtree(salida)
        shutil.copytree(generado, salida)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="solo comprueba; no escribe")
    args = parser.parse_args(argv)
    if not args.check:
        generar_en(DESTINO)
        print(f"Cliente generado en {DESTINO.as_posix()}")
        return 0
    with tempfile.TemporaryDirectory(prefix="knock-api-ts-check-") as tmp:
        esperado = Path(tmp) / "api"
        generar_en(esperado)
        diferencias = COMUN.comparar(esperado, DESTINO)
    if diferencias:
        print("El cliente TypeScript no corresponde al contrato:", file=sys.stderr)
        print("\n".join(f"  - {d}" for d in diferencias), file=sys.stderr)
        return 1
    print("OK: el cliente TypeScript corresponde al contrato")
    return 0


if __name__ == "__main__":
    sys.exit(main())
