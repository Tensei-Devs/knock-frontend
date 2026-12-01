# Versiones publicadas

> Registro de cada publicación del frontend (R-07 de la spec 011): una fila por publicación y componente (`app`, `panel`, `landing`). Se llena a mano hasta que el pipeline de publicación lo haga automático (T-03 de la spec 011, depende de KNOCK-221).
>
> - **Versión:** `X.Y.Z` calculada con `python scripts/ci/version.py bump --current <anterior> --points <N>`.
> - **Etiqueta de Git:** `<componente>-vX.Y.Z`.
> - **versionCode:** solo para la app; `python scripts/ci/version.py code --version <X.Y.Z> --n <n>`. `n` es el número de subida de esa versión (0 a 99).
> - **Cambios:** PR incluidos (`#N`). **Puntos:** suma de las etiquetas `puntos-<componente>-N` de esos PR; con 0 puntos la versión no cambia.

| Fecha | Componente | Versión | Etiqueta de Git | versionCode | Puntos | Cambios | Responsable |
|---|---|---|---|---|---|---|---|
| 2026-11-10 | app | 1.0.0 | app-v1.0.0-n0 | 1000000 | 0 | Primera publicación (R-01): la app completa de `develop` a `main` (#36). Pista interna de Google Play. | José Julián Hernández Hernández |
| 2026-11-10 | app | 1.0.0 | app-v1.0.0-n1 | 1000001 | 1 | Corrección del token de renovación (#32, 0 puntos) e ícono de lanzador (#37, 1 punto), llevados por #38 y #40. La versión no se subió en `app/pubspec.yaml` antes de publicar, así que salió como 1.0.0 con n=1; el punto se aplica en 1.0.1. Pista interna de Google Play. | José Julián Hernández Hernández |
| 2026-11-17 | app | 1.2.1 | app-v1.2.1-n0 | 1020100 | Sin medir | `release` a `main` (#83), commit `119865b2`; corrida `publish-android` 44181893037. Pista interna de Google Play. | Guillermo (actor de la corrida) |
| 2026-11-21 | app | 1.2.1 | app-v1.2.1-n1 | 1020101 | Sin medir | `release` a `main` (#94), commit `a7f33510`; corrida `publish-android` 44951470631. Pista interna de Google Play. | José Julián Hernández Hernández |
| 2026-11-29 | app | 1.2.1 | app-v1.2.1-n2 | 1020102 | Sin medir | `release` a `main` (#180), commit `79aac66c`; corrida `publish-android` 46299964109 (AAB firmado y ofuscado, subida a la pista interna y etiqueta en éxito). Compilada solo con la URL de la API: no incluye lo integrado en `sprint-05` después. Pista interna de Google Play. | José Julián Hernández Hernández |

## Notas

- Las filas de 1.2.1 (n0, n1 y n2) se agregaron el 2026-12-01 a partir de las etiquetas de Git y de las corridas de `publish-android`; los puntos de esas versiones no se sumaron (sin medir). Para n0 y n1 el commit es el de la etiqueta; la versión 1.2.1 sale de `app/pubspec.yaml`.
- La publicación final con lo integrado en `sprint-05` todavía no se hizo (`main` sigue en `79aac66c`).
