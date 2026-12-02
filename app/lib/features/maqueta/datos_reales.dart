import 'package:app/core/validacion/validadores.dart';

import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/config/subida_de_fotos.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/actividad/actividad.dart'
    show subidaDeFotoDePerfilProvider;
import 'package:app/features/cuenta/cuenta.dart';
import 'package:app/features/inicio/inicio.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/inicio/zona_providers.dart'
    show esCodigoPostalValido;
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Libera lo que usa una hoja cuando sus widgets ya salieron del árbol. Con
/// `whenComplete` se liberaba mientras la hoja todavía se estaba cerrando.
class AlDesmontar extends StatefulWidget {
  const AlDesmontar({super.key, required this.liberar, required this.child});

  final VoidCallback liberar;
  final Widget child;

  @override
  State<AlDesmontar> createState() => _AlDesmontarState();
}

class _AlDesmontarState extends State<AlDesmontar> {
  @override
  void dispose() {
    widget.liberar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Colonia y «Guardar cambios» de «Mis datos» con servidor: las colonias salen
/// de `GET /zonas/cp/{cp}` y se guarda con `PUT /me` (spec 017, R-06). Nada se
/// da por guardado hasta que el servidor lo acepta.
class ColoniaYGuardarReal extends ConsumerWidget {
  const ColoniaYGuardarReal({
    super.key,
    required this.nombre,
    required this.nombreValido,
    required this.alNombreInvalido,
    required this.alGuardar,
    this.fotoLocal,
    this.quitarFoto = false,
  });

  final String nombre;
  final bool nombreValido;
  final VoidCallback alNombreInvalido;

  /// El servidor guardó.
  final VoidCallback alGuardar;

  /// Foto elegida en el teléfono que aún no está en el servidor: se sube con el
  /// propósito `perfil` y se guarda con `PUT /me` (spec 045, REAL-05).
  final String? fotoLocal;

  /// La persona quitó su foto.
  final bool quitarFoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    return ref
        .watch(perfilControllerProvider)
        .when(
          skipLoadingOnRefresh: false,
          loading: () => sMut(textos.bloqueosCargando),
          error: (error, _) => stack([
            NoteK('red', 'help', mensajeDeError(textos, error)),
            BtnK(
              textos.cuentaReintentar,
              ref.read(perfilControllerProvider.notifier).reintentar,
              kind: Bk.sec,
            ),
          ], gap: 8),
          data: (perfil) => _Formulario(this, perfil),
        );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario(this.hoja, this.perfil);

  final ColoniaYGuardarReal hoja;
  final Perfil perfil;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  late final _cp = TextEditingController(text: widget.perfil.codigoPostal);
  ResultadoZona? _zona;

  /// La colonia que la persona tocó; `null` si no la cambió.
  Colonia? _elegida;
  String? _errorDeZona;
  String? _error;
  bool _buscando = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    if (esCodigoPostalValido(_cp.text)) unawaited(Future(_buscar));
  }

  @override
  void dispose() {
    _cp.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    if (!mounted || _buscando) return;
    final textos = AppLocalizations.of(context);
    final cp = _cp.text.trim();
    if (!esCodigoPostalValido(cp)) {
      setState(() => _errorDeZona = textos.zonaCodigoPostalInvalido);
      return;
    }
    setState(() {
      _buscando = true;
      _errorDeZona = null;
      _zona = null;
      _elegida = null;
    });
    try {
      final zona = await ref.read(zonasRepositoryProvider).porCodigoPostal(cp);
      if (!mounted) return;
      setState(() {
        _buscando = false;
        _zona = zona;
      });
    } on Failure catch (falla) {
      if (!mounted) return;
      setState(() {
        _buscando = false;
        _errorDeZona = mensajeDeError(textos, falla);
      });
    }
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    if (!widget.hoja.nombreValido) {
      widget.hoja.alNombreInvalido();
      return;
    }
    final textos = AppLocalizations.of(context);
    final nombre = widget.hoja.nombre;
    final colonia = _elegida;
    final control = ref.read(perfilControllerProvider.notifier);
    final contenedor = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _guardando = true;
      _error = null;
    });
    String? fotoUrl;
    final foto = widget.hoja.fotoLocal;
    if (foto != null && ref.read(subidaDeFotosActivaProvider)) {
      try {
        fotoUrl = await ref.read(subidaDeFotoDePerfilProvider)(foto);
      } on Failure catch (falla) {
        if (!mounted) return;
        setState(() {
          _guardando = false;
          _error = mensajeDeError(textos, falla);
        });
        return;
      }
    }
    final quitar = widget.hoja.quitarFoto && fotoUrl == null;
    final error = colonia == null
        ? await control.guardarNombre(
            nombre,
            fotoUrl: fotoUrl,
            quitarFoto: quitar,
          )
        : await control.guardarZonaElegida(
            nombre,
            colonia,
            fotoUrl: fotoUrl,
            quitarFoto: quitar,
          );
    if (error != null) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = mensajeDeError(textos, error);
      });
      return;
    }
    final guardado = perfilCargado(contenedor.read(perfilControllerProvider));
    if (guardado == null) return;
    // Aunque la hoja ya se haya cerrado, la app muestra lo que quedó guardado.
    maq.user.name = guardado.nombre;
    maq.user.first = guardado.nombre.split(' ').first;
    maq.user.col = guardado.colonia ?? maq.user.col;
    maq.user.cp = guardado.codigoPostal ?? maq.user.cp;
    if (mounted) widget.hoja.alGuardar();
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final zona = _zona;
    final actual = widget.perfil.colonia;
    return stack([
      stack([
        labT('Colonia'),
        if (actual != null) sMut(actual),
        FieldK(
          label: textos.zonaCodigoPostal,
          tipo: TipoCampo.codigoPostal,
          c: _cp,
          keyboard: TextInputType.number,
          maxLen: 5,
          err: _errorDeZona,
        ),
        BtnK(textos.zonaBuscar, _buscar, kind: Bk.sec, busy: _buscando),
        if (zona != null && (!zona.enCobertura || zona.colonias.isEmpty))
          sMut(textos.zonaSinColonias)
        else if (zona != null)
          chipsWrap([
            for (final c in zona.colonias)
              ChipK(
                c.nombre,
                on: _elegida == null
                    ? c.nombre == actual && c.cp == widget.perfil.codigoPostal
                    : _elegida?.id == c.id,
                onTap: () => setState(() => _elegida = c),
              ),
          ]),
      ], gap: 8),
      if (_error case final error?) NoteK('red', 'help', error),
      BtnK(
        _guardando ? textos.direccionesGuardando : 'Guardar cambios',
        _guardar,
        busy: _guardando,
      ),
    ]);
  }
}
