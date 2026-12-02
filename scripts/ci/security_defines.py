#!/usr/bin/env python3
"""Valida los interruptores de seguridad móvil de la publicación e imprime un `--dart-define` por línea.

Sin variable no se imprime nada y la app queda con su valor por omisión (apagado). Un valor no previsto, o una
política sin observación del dispositivo, termina con error para no publicar una configuración a medias.
"""
from __future__ import annotations

import datetime
import os
import sys
from collections.abc import Mapping

ALLOWED = {
    "APP_CHECK": ("true", "false"),
    "FIJACION_TLS": ("exigir",),
    "OBSERVAR_DISPOSITIVO": ("true", "false"),
    "POLITICA_DISPOSITIVO": ("observar", "aviso", "limitar"),
}


def defines(env: Mapping[str, str], today: datetime.date) -> list[str]:
    values = {name: env.get(name, "").strip() for name in (*ALLOWED, "FIJACION_TLS_VENCE")}
    for name, allowed in ALLOWED.items():
        if values[name] and values[name] not in allowed:
            raise ValueError(f"{name} solo admite: {', '.join(allowed)}")
    expiry = values["FIJACION_TLS_VENCE"]
    if expiry:
        try:
            parsed = datetime.date.fromisoformat(expiry)
        except ValueError:
            raise ValueError("FIJACION_TLS_VENCE debe ser una fecha AAAA-MM-DD") from None
        if values["FIJACION_TLS"] and parsed <= today:
            raise ValueError("FIJACION_TLS_VENCE ya venció: la fijación quedaría apagada")
    if values["POLITICA_DISPOSITIVO"] in ("aviso", "limitar") and values["OBSERVAR_DISPOSITIVO"] != "true":
        raise ValueError("POLITICA_DISPOSITIVO=aviso o limitar necesita OBSERVAR_DISPOSITIVO=true")
    return [f"--dart-define={name}={value}" for name, value in values.items() if value]


def main() -> int:
    try:
        lines = defines(os.environ, datetime.datetime.now(datetime.timezone.utc).date())
    except ValueError as error:
        print(f"::error::{error}", file=sys.stderr)
        return 1
    for line in lines:
        print(line)
        print(line, file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(newline="\n")
    raise SystemExit(main())
