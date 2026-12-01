import 'package:app/core/validacion/formateadores.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/core/router/destino_de_regreso_provider.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/tema/tokens.dart';
import 'package:app/features/cuenta/domain/perfil.dart';
import 'package:app/features/cuenta/presentation/avatar_iniciales.dart';
import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:app/features/inicio/inicio.dart' show Colonia;
import 'package:app/features/inicio/presentation/zona/busqueda_de_zona_controller.dart';
import 'package:app/features/inicio/presentation/zona/paso_de_zona.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Completar el perfil la primera vez (HU-002 y spec 017, D-02): el nombre y,
/// en un segundo paso que se puede omitir, la zona. Todo se guarda al terminar,
/// y se despide con «¡Listo, ya entraste!». La foto no está aún.
class CompletarPerfilScreen extends ConsumerStatefulWidget {
  const CompletarPerfilScreen({super.key});

  @override
  ConsumerState<CompletarPerfilScreen> createState() => _EstadoCompletar();
}

class _EstadoCompletar extends ConsumerState<CompletarPerfilScreen> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  bool _enZona = false;
  bool _guardando = false;
  bool _listo = false;
  bool _zonaRechazada = false;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _continuar() {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _enZona = true);
  }

  void _volverAlNombre() => setState(() => _enZona = false);

  /// Guarda el nombre y, si la persona la confirmó, su [colonia] (R-07: con
  /// «Ahora no» no se guarda ninguna).
  Future<void> _guardar([Colonia? colonia]) async {
    if (_guardando) return;
    setState(() {
      _guardando = true;
      _zonaRechazada = false;
    });
    final perfil = ref.read(perfilControllerProvider.notifier);
    final error = colonia == null
        ? await perfil.guardarNombre(_nombre.text)
        : await perfil.guardarZonaElegida(_nombre.text, colonia);
    if (!mounted) return;
    // Con colonia, un 422 es de la colonia (CA-E01): se elige otra vez.
    final rechazada = colonia != null && error is DatosRechazadosFailure;
    setState(() {
      _guardando = false;
      _listo = error == null;
      _zonaRechazada = rechazada;
    });
    if (rechazada) {
      ref.read(busquedaDeZonaProvider.notifier).reiniciar();
    } else if (error != null) {
      final textos = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensajeDeError(textos, error)),
          action: SnackBarAction(
            label: textos.inicioReintentar,
            onPressed: () => _guardar(colonia),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_listo) return _Listo(nombre: _nombre.text.trim());
    return PopScope(
      canPop: !_enZona,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _volverAlNombre();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _enZona ? BackButton(onPressed: _volverAlNombre) : null,
          title: const Text('Tu perfil'),
        ),
        body: _enZona ? _pasoDeZona(context) : _pasoDelNombre(context),
      ),
    );
  }

  Widget _pasoDeZona(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(Espaciado.cuerpo),
    child: PasoDeZona(
      ocupado: _guardando,
      error: _zonaRechazada
          ? AppLocalizations.of(context).zonaNoGuardada
          : null,
      alConfirmar: _guardar,
      alOmitir: _guardar,
    ),
  );

  Widget _pasoDelNombre(BuildContext context) => Form(
    key: _formulario,
    child: ListView(
      padding: const EdgeInsets.all(Espaciado.cuerpo),
      children: [
        Text(
          '¿Cómo te llamas?',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text('Así sabrán con quién tratan los técnicos y clientes.'),
        const SizedBox(height: 24),
        TextFormField(
          controller: _nombre,
          decoration: const InputDecoration(labelText: 'Nombre'),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          maxLength: 60,
          inputFormatters: formateadoresDeNombre(60),
          validator: validarNombre,
          onFieldSubmitted: (_) => _continuar(),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _continuar, child: const Text('Continuar')),
      ],
    ),
  );
}

class _Listo extends ConsumerWidget {
  const _Listo({required this.nombre});

  final String nombre;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AvatarIniciales(perfil: Perfil(nombre: nombre), radio: 40),
            const SizedBox(height: 16),
            Text(
              '¡Listo, ya entraste!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                // Spec 027, R-09: tras completar el perfil se continúa al
                // destino de regreso (válido) o a Inicio.
                final destino = destinoDeRegreso(
                  ref.read(destinoDeRegresoProvider),
                );
                ref.read(destinoDeRegresoProvider.notifier).olvidar();
                context.go(destino);
              },
              child: const Text('Empezar'),
            ),
          ],
        ),
      ),
    ),
  );
}
