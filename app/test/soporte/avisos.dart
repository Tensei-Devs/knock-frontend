// Cargas de ejemplo de la spec 024 (§4.1), solo con datos ficticios. Los
// mismos archivos sirven de contrato para el envío del backend.
import 'dart:convert';
import 'dart:io';

/// Carga de `test/fixtures/avisos/<nombre>.json`.
Map<String, Object?> cargaDeEjemplo(String nombre) => Map<String, Object?>.from(
  jsonDecode(File('test/fixtures/avisos/$nombre.json').readAsStringSync())
      as Map,
);

/// Carga válida de [evento]; [cambios] sustituye o agrega campos.
Map<String, Object?> cargaValida(
  String evento, [
  Map<String, Object?> cambios = const {},
]) => {...cargaDeEjemplo('valida_$evento'), ...cambios};

/// Nombres de los archivos de ejemplo que empiezan por [prefijo].
List<String> ejemplosDeCarga(String prefijo) => [
  for (final f in Directory(
    'test/fixtures/avisos',
  ).listSync().whereType<File>())
    if (f.uri.pathSegments.last.startsWith(prefijo))
      f.uri.pathSegments.last.replaceAll('.json', ''),
]..sort();
