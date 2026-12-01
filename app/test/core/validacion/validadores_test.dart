import 'package:app/core/validacion/limites.dart';
import 'package:app/core/validacion/normalizar.dart';
import 'package:app/core/validacion/validadores.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Aplica los formateadores en cadena, como el teclado al pegar [texto].
String _encadenar(List<TextInputFormatter> formateadores, String texto) {
  const anterior = TextEditingValue.empty;
  var actual = TextEditingValue(
    text: texto,
    selection: TextSelection.collapsed(offset: texto.length),
  );
  for (final f in formateadores) {
    actual = f.formatEditUpdate(anterior, actual);
  }
  return actual.text;
}

const _ataques = [
  '<script>alert(1)</script>',
  "' OR 1=1 --",
  r'{"$ne":null}',
  '../../etc/passwd',
  '<img src=x onerror=alert(1)>',
  '\$(rm -rf /)',
];

void main() {
  group('normalizar', () {
    test('quita NUL y control, conserva saltos en multilínea', () {
      expect(quitarControl('a\u0000b\u0007c'), 'a b c'.replaceAll(' ', ''));
      expect(quitarControl('a\r\nb\rc', multilinea: true), 'a\nb\nc');
      expect(quitarControl('a\nb'), 'a b');
      expect(quitarControl('a\tb', multilinea: true), 'a b');
    });

    test('limpiarParaEnviar recorta y reduce espacios', () {
      expect(limpiarParaEnviar('   hola    mundo  '), 'hola mundo');
      expect(limpiarParaEnviar('   '), '');
      expect(limpiarParaEnviar('a\n\n\n\nb', multilinea: true), 'a\n\nb');
    });

    test('celular: +52, 52, 052, espacios y guiones se normalizan', () {
      expect(normalizarCelularMx('+52 771 234 5678'), '7712345678');
      expect(normalizarCelularMx('52-771-234-5678'), '7712345678');
      expect(normalizarCelularMx('(771) 234 5678'), '7712345678');
      expect(normalizarCelularMx('0527712345678'), '7712345678');
      expect(normalizarCelularMx('77123456789999'), '7712345678');
      expect(normalizarCelularMx('abc'), '');
    });

    test('un emoji cuenta como un carácter', () {
      expect(largoVisible('a😀'), 2);
    });
  });

  group('celular', () {
    final f = TipoCampo.celular.formateadores();

    test('letras y símbolos no entran', () {
      expect(_encadenar(f, 'abc'), '');
      expect(_encadenar(f, '77a12b34'), '771234');
    });

    test('más de 10 dígitos se recorta a 10', () {
      expect(_encadenar(f, '77123456789012345').length, 10);
    });

    test('pegar con +52 deja los 10 dígitos', () {
      expect(_encadenar(f, '+52 771 234 5678'), '7712345678');
    });

    test('validar: vacío, 9, 10 y 11 dígitos, letras', () {
      expect(TipoCampo.celular.validar(''), ErrorDeCampo.vacio);
      expect(TipoCampo.celular.validar('   '), ErrorDeCampo.vacio);
      expect(TipoCampo.celular.validar('771234567'), ErrorDeCampo.celular);
      expect(TipoCampo.celular.validar('7712345678'), isNull);
      expect(TipoCampo.celular.validar('77123456789'), ErrorDeCampo.celular);
      expect(TipoCampo.celular.validar('77123abcde'), ErrorDeCampo.noEsNumero);
      expect(TipoCampo.celular.validar('', obligatorio: false), isNull);
    });
  });

  group('código SMS', () {
    final f = TipoCampo.codigo.formateadores();

    test('6 dígitos exactos, límite+1 se corta', () {
      expect(_encadenar(f, '123456'), '123456');
      expect(_encadenar(f, '1234567'), '123456');
      expect(_encadenar(f, '12ab34'), '1234');
    });

    test('validar', () {
      expect(TipoCampo.codigo.validar('12345'), ErrorDeCampo.codigo);
      expect(TipoCampo.codigo.validar('123456'), isNull);
      expect(TipoCampo.codigo.validar('12345a'), ErrorDeCampo.noEsNumero);
      expect(TipoCampo.codigo.validar(''), ErrorDeCampo.vacio);
    });
  });

  group('código postal', () {
    test('5 dígitos', () {
      expect(TipoCampo.codigoPostal.validar('42000'), isNull);
      expect(TipoCampo.codigoPostal.validar('4200'), ErrorDeCampo.codigoPostal);
      expect(TipoCampo.codigoPostal.validar('4200a'), ErrorDeCampo.noEsNumero);
      expect(
        _encadenar(TipoCampo.codigoPostal.formateadores(), '4200012'),
        '42000',
      );
    });
  });

  group('nombre', () {
    final f = TipoCampo.nombre.formateadores();

    test('acepta letras Unicode, apóstrofo, guion y punto', () {
      for (final n in ["María José", "O'Connor", 'Ana-Luisa', 'Jr. Núñez']) {
        expect(_encadenar(f, n), n);
        expect(TipoCampo.nombre.validar(n), isNull, reason: n);
      }
    });

    test(
      'el teclado no filtra letras, pero la validación rechaza lo demás',
      () {
        for (final a in [..._ataques, 'Ana123', 'Ana😀']) {
          expect(TipoCampo.nombre.validar(a), ErrorDeCampo.nombre, reason: a);
        }
      },
    );

    test('1 a 80: vacío, solo espacios, límite y límite+1', () {
      expect(TipoCampo.nombre.validar(''), ErrorDeCampo.vacio);
      expect(TipoCampo.nombre.validar('     '), ErrorDeCampo.vacio);
      expect(TipoCampo.nombre.validar('A' * limiteNombre), isNull);
      expect(
        TipoCampo.nombre.validar('A' * (limiteNombre + 1)),
        ErrorDeCampo.demasiadoLargo,
      );
      expect(_encadenar(f, 'A' * 200).length, limiteNombre);
    });

    test('rechaza lo que empieza con símbolo', () {
      expect(TipoCampo.nombre.validar('-Ana'), ErrorDeCampo.nombre);
      expect(TipoCampo.nombre.validar('Ana 2'), ErrorDeCampo.nombre);
    });
  });

  group('correo', () {
    test('formato y largo', () {
      expect(TipoCampo.correo.validar('ana@correo.com'), isNull);
      expect(TipoCampo.correo.validar('ana@correo'), ErrorDeCampo.correo);
      expect(TipoCampo.correo.validar('ana correo.com'), ErrorDeCampo.correo);
      expect(TipoCampo.correo.validar('<script>@x.com'), ErrorDeCampo.correo);
      final largo = '${'a' * 250}@b.co';
      expect(TipoCampo.correo.validar(largo), ErrorDeCampo.demasiadoLargo);
      expect(
        _encadenar(TipoCampo.correo.formateadores(), 'a b\n@c.com'),
        'ab@c.com',
      );
    });
  });

  group('monto', () {
    final f = TipoCampo.monto.formateadores();

    test('solo números, positivo, con tope de dígitos', () {
      expect(_encadenar(f, '12a.5,0'), '1250');
      expect(_encadenar(f, '123456789'), '1234567');
      expect(TipoCampo.monto.validar('0'), ErrorDeCampo.monto);
      expect(TipoCampo.monto.validar('-5'), ErrorDeCampo.noEsNumero);
      expect(TipoCampo.monto.validar('250'), isNull);
      expect(TipoCampo.monto.validar('abc'), ErrorDeCampo.noEsNumero);
      expect(TipoCampo.monto.validar(''), ErrorDeCampo.vacio);
    });
  });

  group('hora', () {
    test('HH:MM', () {
      expect(TipoCampo.hora.validar('09:30'), isNull);
      expect(TipoCampo.hora.validar('24:00'), ErrorDeCampo.hora);
      expect(TipoCampo.hora.validar('9:30'), ErrorDeCampo.hora);
      expect(_encadenar(TipoCampo.hora.formateadores(), 'ab09:3x0'), '09:30');
    });
  });

  group('texto libre', () {
    test('corto: 100 exacto pasa, 101 no; el formateador corta', () {
      expect(TipoCampo.texto.validar('a' * limiteTextoCorto), isNull);
      expect(
        TipoCampo.texto.validar('a' * (limiteTextoCorto + 1)),
        ErrorDeCampo.demasiadoLargo,
      );
      expect(
        _encadenar(TipoCampo.texto.formateadores(), 'a' * 1000).length,
        limiteTextoCorto,
      );
    });

    test('largo: 500 exacto pasa, 501 no', () {
      expect(TipoCampo.textoLargo.validar('a' * limiteTextoLargo), isNull);
      expect(
        TipoCampo.textoLargo.validar('a' * (limiteTextoLargo + 1)),
        ErrorDeCampo.demasiadoLargo,
      );
    });

    test('límite propio (chat 1000)', () {
      expect(
        TipoCampo.textoLargo.validar('a' * 1000, max: limiteMensajeChat),
        isNull,
      );
      expect(
        TipoCampo.textoLargo.validar('a' * 1001, max: limiteMensajeChat),
        ErrorDeCampo.demasiadoLargo,
      );
    });

    test('solo espacios cuenta como vacío si es obligatorio', () {
      expect(TipoCampo.texto.validar('  \n '), ErrorDeCampo.vacio);
      expect(TipoCampo.texto.validar('  ', obligatorio: false), isNull);
    });

    test('control y NUL se rechazan en validación y se quitan al teclear', () {
      expect(TipoCampo.texto.validar('a\u0000b'), ErrorDeCampo.caracteres);
      expect(_encadenar(TipoCampo.texto.formateadores(), 'a\u0000b'), 'ab');
    });

    test('emojis cuentan por carácter y no se parten', () {
      final f = TipoCampo.texto.formateadores(max: 3);
      expect(_encadenar(f, '😀😀😀😀'), '😀😀😀');
      expect(TipoCampo.texto.validar('😀' * 100), isNull);
      expect(TipoCampo.texto.validar('😀' * 101), ErrorDeCampo.demasiadoLargo);
    });

    test('texto de ataque se guarda como texto, nunca se interpreta', () {
      for (final a in _ataques) {
        expect(TipoCampo.texto.validar(a), isNull, reason: a);
        expect(_encadenar(TipoCampo.texto.formateadores(), a), a);
      }
    });

    test('multilínea normaliza saltos de línea', () {
      final f = TipoCampo.textoLargo.formateadores();
      expect(_encadenar(f, 'a\r\nb\rc'), 'a\nb\nc');
    });
  });

  test('pegar texto largo en un campo numérico queda vacío o recortado', () {
    final largo = 'lorem ipsum ' * 200;
    expect(_encadenar(TipoCampo.celular.formateadores(), largo), '');
    expect(_encadenar(TipoCampo.codigo.formateadores(), largo), '');
    expect(_encadenar(TipoCampo.monto.formateadores(), largo), '');
    expect(
      _encadenar(TipoCampo.texto.formateadores(), largo).length,
      limiteTextoCorto,
    );
  });
}
