import 'package:app/core/validacion/formateadores.dart';
import 'package:flutter/material.dart';

/// Campo de búsqueda con tope de [largoMaximo] y sin caracteres de control.
/// La etiqueta accesible, el texto de ayuda y el contador los pone la pantalla.
class CampoDeBusqueda extends StatelessWidget {
  const CampoDeBusqueda({
    required this.controller,
    required this.largoMaximo,
    required this.etiqueta,
    required this.ayuda,
    required this.contador,
    required this.alEscribir,
    required this.alEnviar,
    this.foco,
    this.enfocar = false,
    this.borde,
    super.key,
  });

  final TextEditingController controller;
  final int largoMaximo;
  final String etiqueta;
  final String ayuda;
  final String contador;
  final ValueChanged<String> alEscribir;
  final ValueChanged<String> alEnviar;
  final FocusNode? foco;
  final bool enfocar;
  final InputBorder? borde;

  @override
  Widget build(BuildContext context) => Semantics(
    label: etiqueta,
    child: TextField(
      controller: controller,
      focusNode: foco,
      autofocus: enfocar,
      maxLength: largoMaximo,
      inputFormatters: formateadoresDeTexto(largoMaximo),
      textInputAction: TextInputAction.search,
      onChanged: alEscribir,
      onSubmitted: alEnviar,
      decoration: InputDecoration(
        hintText: ayuda,
        prefixIcon: const Icon(Icons.search),
        counterText: contador,
        border: borde,
      ),
    ),
  );
}
