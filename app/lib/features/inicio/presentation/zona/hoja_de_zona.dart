import 'package:app/core/errores/failure.dart';
import 'package:app/core/tema/tokens.dart';
import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/presentation/zona/paso_de_zona.dart';
import 'package:app/features/inicio/presentation/zona/texto_de_error_de_zona.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// «Cambiar zona» desde Inicio (spec 017, D-09): el mismo selector en una hoja.
/// Se cierra solo cuando la zona quedó guardada.
Future<void> elegirZonaEnHoja(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (_) => const _HojaDeZona(),
    );

class _HojaDeZona extends ConsumerStatefulWidget {
  const _HojaDeZona();

  @override
  ConsumerState<_HojaDeZona> createState() => _EstadoHojaDeZona();
}

class _EstadoHojaDeZona extends ConsumerState<_HojaDeZona> {
  bool _guardando = false;
  String? _error;

  Future<void> _guardar(Colonia colonia) async {
    if (_guardando) return;
    final textos = AppLocalizations.of(context);
    final controlador = ref.read(perfilControllerProvider.notifier);
    final perfil = perfilCargado(ref.read(perfilControllerProvider));
    // `PUT /me` reenvía el nombre vigente (R-06): sin perfil no se guarda.
    if (perfil == null || !perfil.completo) {
      controlador.reintentar();
      setState(() => _error = textos.zonaError);
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    final error = await controlador.guardarZonaElegida(perfil.nombre, colonia);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _guardando = false;
      _error = error is DatosRechazadosFailure
          ? textos.zonaNoGuardada
          : textoDeErrorDeZona(textos, error);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Mantiene vivo el perfil mientras la hoja está abierta.
    ref.watch(perfilControllerProvider);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Espaciado.cuerpo,
        0,
        Espaciado.cuerpo,
        Espaciado.cuerpo + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: PasoDeZona(
        ocupado: _guardando,
        error: _error,
        alConfirmar: _guardar,
      ),
    );
  }
}
