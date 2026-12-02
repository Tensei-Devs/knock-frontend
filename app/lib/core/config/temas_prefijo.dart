/// Prefijo que se antepone a los temas de FCM de los consentimientos para no
/// mezclar entornos (spec 012, TEM-01). Vacío por omisión; se define al
/// compilar con `--dart-define=KNOCK_TEMAS_PREFIJO=pruebas-`.
const String temasPrefijoDeCompilacion = String.fromEnvironment(
  'KNOCK_TEMAS_PREFIJO',
);
