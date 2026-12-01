import 'dart:async';

import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hoja de «no reconocimos tu zona» (spec 045, enmienda del 2026-11-30). La
/// cobertura la decide el servidor: aquí no hay zonas ni coordenadas fijas.
const _redes = <(String, IconData, String)>[
  (
    'Instagram',
    Icons.camera_alt_outlined,
    'https://www.instagram.com/knock.mx/',
  ),
  ('TikTok', Icons.music_note, 'https://www.tiktok.com/@knockmx'),
  ('X', Icons.close, 'https://x.com/knock_mx'),
  ('Facebook', Icons.facebook, 'https://www.facebook.com/share/1C3PA8XoUb/'),
];

/// Sin [cp], la ubicación no cayó en ninguna colonia y se pide el código
/// postal. Con [cp], el servidor no tiene colonias para el código escrito y se
/// ofrece la lista de espera (misma estética que las hojas de la maqueta).
class PantallaFueraDeCobertura extends ConsumerWidget {
  const PantallaFueraDeCobertura({
    super.key,
    required this.alCerrar,
    required this.alEscribirCodigo,
    this.cp,
    this.enHoja = true,
    this.alAvisar,
    this.avisando = false,
    this.avisado = false,
  });
  final VoidCallback alCerrar, alEscribirCodigo;

  /// El código postal escrito por la persona, si lo hay.
  final String? cp;

  /// Registra la zona en la lista de espera (spec 017, R-08). Si es `null`, no
  /// se ofrece el botón (por ejemplo, cuando la zona salió de la ubicación y no
  /// hay código postal escrito: nunca se envían coordenadas).
  final VoidCallback? alAvisar;

  /// Hay un registro en curso (el botón se deshabilita, R-15) o ya se hizo.
  final bool avisando, avisado;

  /// `false` cuando va dentro de otra hoja (entrada): sin botón de cerrar.
  final bool enHoja;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = kc(context);
    final sinCodigo = cp == null;
    final titulo = sinCodigo
        ? 'No encontramos tu colonia'
        : '¡Pronto estaremos cerca de ti!';
    return stack([
      if (enHoja) sheetH(context, titulo, big: true) else h1(titulo),
      Center(
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(color: k.navySoft, shape: BoxShape.circle),
          child: Icon(Icons.place_outlined, size: 46, color: k.navy),
        ),
      ),
      T(
        sinCodigo
            ? 'Con tu ubicación no reconocimos una colonia. Escribe tu código postal para encontrarla.'
            : 'Todavía no tenemos colonias para ese código postal. Revísalo o, si quieres estar al tanto de nuestra llegada, déjanos tu aviso y síguenos en nuestras redes sociales.',
        color: k.ink2,
      ),
      if (alAvisar != null || avisado)
        BtnK(
          avisado
              ? 'Ya estás en la lista de espera'
              : avisando
              ? 'Guardando…'
              : 'Avisarme cuando lleguen',
          avisado || avisando ? null : alAvisar,
        ),
      BtnK(
        sinCodigo ? 'Escribir mi código postal' : 'Escribir otro código postal',
        alEscribirCodigo,
        kind: Bk.sec,
      ),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final r in _redes)
            Semantics(
              label: r.$1,
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => unawaited(
                  ref.read(abridorDeEnlacesProvider).abrir(Uri.parse(r.$3)),
                ),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: k.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: k.navy, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Icon(r.$2, size: 20, color: k.navy),
                      Text(
                        r.$1,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: k.navy,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      BtnK('Entendido', alCerrar, kind: Bk.ghost),
    ]);
  }
}

bool _hojaAbierta = false;

/// Muestra la hoja y devuelve `true` si la persona quiere escribir su código
/// postal.
Future<bool> mostrarFueraDeCobertura(BuildContext context) async {
  if (_hojaAbierta) return false;
  _hojaAbierta = true;
  var escribir = false;
  await hoja<void>(
    context,
    (ctx, _) => PantallaFueraDeCobertura(
      alCerrar: () => Navigator.pop(ctx),
      alEscribirCodigo: () {
        escribir = true;
        Navigator.pop(ctx);
      },
    ),
  );
  _hojaAbierta = false;
  return escribir;
}
