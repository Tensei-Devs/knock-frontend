import 'package:app/core/validacion/limites.dart';
import 'package:app/core/validacion/formateadores.dart';
import 'package:app/features/inicio/domain/zona.dart';
import 'package:app/features/inicio/presentation/lista_espera_controller.dart';
import 'package:app/features/inicio/presentation/zona/texto_de_error_de_zona.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Zona sin cobertura con su lista de espera (spec 017, R-08, CA-04 y CA-05).
class SinCobertura extends ConsumerStatefulWidget {
  const SinCobertura({this.cp, super.key});

  /// El código postal buscado; `null` si se llegó por ubicación, y entonces se
  /// le pide a la persona (D-06).
  final String? cp;

  @override
  ConsumerState<SinCobertura> createState() => _EstadoSinCobertura();
}

class _EstadoSinCobertura extends ConsumerState<SinCobertura> {
  final _codigo = TextEditingController();
  final _municipio = TextEditingController();
  bool _codigoInvalido = false;

  @override
  void dispose() {
    _codigo.dispose();
    _municipio.dispose();
    super.dispose();
  }

  Future<void> _avisar() async {
    final cp = widget.cp ?? _codigo.text.trim();
    final valido = esCodigoPostalValido(cp);
    setState(() => _codigoInvalido = !valido);
    if (!valido) return;
    await ref
        .read(listaEsperaControllerProvider.notifier)
        .registrar(cp: cp, municipio: _municipio.text);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final estado = ref.watch(listaEsperaControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.cp == null ? textos.inicioZonaFuera : textos.zonaSinColonias,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        if (estado case ListaRegistrada(:final yaRegistrado))
          Semantics(
            liveRegion: true,
            child: Text(
              yaRegistrado
                  ? textos.zonaListaYaEstaba
                  : textos.zonaListaRegistrado,
            ),
          )
        else
          ..._formulario(context, textos, estado),
      ],
    );
  }

  List<Widget> _formulario(
    BuildContext context,
    AppLocalizations textos,
    EstadoListaEspera estado,
  ) => [
    if (widget.cp == null)
      TextField(
        controller: _codigo,
        keyboardType: TextInputType.number,
        maxLength: 5,
        inputFormatters: formateadoresDeDigitos(limiteCodigoPostal),
        decoration: InputDecoration(
          labelText: textos.zonaCodigoPostalAviso,
          errorText: _codigoInvalido ? textos.zonaCodigoPostalInvalido : null,
          errorMaxLines: 3,
        ),
      ),
    TextField(
      controller: _municipio,
      maxLength: limiteTextoCorto,
      inputFormatters: formateadoresDeTexto(limiteTextoCorto),
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: textos.zonaMunicipio,
        errorText: estado is ListaMunicipioRechazado
            ? textos.zonaMunicipioInvalido
            : null,
        errorMaxLines: 4,
      ),
    ),
    if (estado case ListaConFalla(:final falla)) ...[
      Text(
        textoDeErrorDeZona(textos, falla),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      const SizedBox(height: 8),
    ],
    FilledButton(
      onPressed: estado is ListaEnviando ? null : _avisar,
      child: Text(textos.zonaAvisame),
    ),
  ];
}
