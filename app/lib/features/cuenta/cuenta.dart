/// Entrada pública de «Cuenta y datos personales» (spec 029): lo que otras
/// features (la maqueta) pueden usar sin tocar sus internos.
library;

export 'package:app/features/cuenta/cuenta_providers.dart';
export 'package:app/features/cuenta/domain/eliminacion.dart';
export 'package:app/features/cuenta/domain/perfil.dart' show Perfil;
export 'package:app/features/cuenta/domain/privacidad.dart';
export 'package:app/features/cuenta/presentation/eliminacion_controller.dart';
export 'package:app/features/cuenta/presentation/perfil_controller.dart';
export 'package:app/features/cuenta/presentation/privacidad_controller.dart';
export 'package:app/features/cuenta/cuenta_providers.dart'
    show numeroRepositoryProvider;
export 'package:app/features/cuenta/domain/numero.dart';
