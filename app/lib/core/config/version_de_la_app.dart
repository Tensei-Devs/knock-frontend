/// Versión de la app que muestra Mi cuenta (spec 045, REAL-06).
///
/// Sale de `--dart-define=KNOCK_APP_VERSION=<versión>`, el mismo valor que se
/// pasa a `--build-name`. Sin ese define se usa [versionDelPubspec], que
/// una prueba mantiene igual a la `version` de `pubspec.yaml`.
const String versionDelPubspec = '1.2.1';

const String versionDeLaApp = String.fromEnvironment(
  'KNOCK_APP_VERSION',
  defaultValue: versionDelPubspec,
);
