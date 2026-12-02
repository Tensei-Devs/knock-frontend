/// Entrada pública de la feature «Visita» (specs 039 y 040): lo que otras features
/// (la maqueta) pueden usar sin tocar sus internos.
library;

export 'package:app/features/visita/presentation/agenda_controller.dart';
export 'package:app/features/visita/presentation/tecnico_ausente_controller.dart';

export 'package:app/features/visita/domain/acciones_visita.dart';
export 'package:app/features/visita/domain/agenda.dart';
export 'package:app/features/visita/domain/permiso_fotos.dart';
export 'package:app/features/visita/domain/precio_de_visita.dart';
export 'package:app/features/visita/domain/precio_tecnico.dart';
export 'package:app/features/visita/presentation/precio_de_visita_controller.dart';
export 'package:app/features/visita/visita_providers.dart';
