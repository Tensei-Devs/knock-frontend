import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interruptor de la spec 052: bloquear desde el chat, por conversación.
/// **Apagado por omisión** hasta que el servidor desplegado tenga las rutas de
/// backend 066 (D-01).
///
/// Apagado, el menú del chat es el de la spec 047 y la app no llama a
/// `/api/v1/me/bloqueos/conversaciones*`. Se enciende al compilar con
/// `--dart-define=BLOQUEO_EN_CHAT=true`.
const bool bloqueoEnChatDeCompilacion = bool.fromEnvironment('BLOQUEO_EN_CHAT');

/// El interruptor de esta ejecución. Las pruebas lo sustituyen.
final bloqueoEnChatActivoProvider = Provider<bool>(
  (ref) => bloqueoEnChatDeCompilacion,
);
