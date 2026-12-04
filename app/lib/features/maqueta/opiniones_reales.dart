import 'dart:async';

import 'package:app/features/maqueta/perfil_publico_real.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/maqueta/confianza_real.dart';
import 'package:app/features/maqueta/datos.dart' show initials;
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/explorar_real.dart' show fechaDeCopia;
import 'package:app/features/maqueta/nav.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/opiniones/opiniones.dart';
import 'package:app/features/tecnico/tecnico_providers.dart';
import 'package:app/features/tecnicos_confianza/tecnicos_confianza.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Carga, error con Reintentar y última copia de las opiniones de un técnico
/// (spec 041, CA-05, CA-12 y CA-13).
class _EstadoDeOpiniones extends ConsumerWidget {
  const _EstadoDeOpiniones(this.tecnicoId, this.datos);

  final String tecnicoId;
  final List<Widget> Function(PaginaOpiniones) datos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    final proveedor = opinionesControllerProvider(tecnicoId);
    final reintentar = ref.read(proveedor.notifier).reintentar;
    Widget aviso(String clase, String texto) => stack([
      NoteK(clase, 'help', texto),
      BtnK(textos.opinionesReintentar, reintentar, kind: Bk.sec),
    ], gap: 8);
    return ref
        .watch(proveedor)
        .when(
          skipLoadingOnRefresh: false,
          loading: () => sMut(textos.opinionesCargando),
          error: (e, _) => aviso('red', switch (e) {
            NoEncontradoFailure() => textos.opinionesNoDisponible,
            ServicioNoDisponibleFailure() => textos.errorSinConexion,
            _ => textos.opinionesError,
          }),
          data: (vista) => stack([
            if (vista.copiaDel case final fecha?)
              aviso('amber', textos.opinionesCopia(fechaDeCopia(fecha))),
            ...datos(vista.pagina),
          ], gap: 12),
        );
  }
}

/// Promedio, total y distribución por estrellas.
class _Resumen extends StatelessWidget {
  const _Resumen(this.resumen);

  final ResumenDeOpiniones resumen;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return CardK(
      child: stack([
        if (resumen.promedio case final promedio?)
          T(
            textos.opinionesPromedio(promedio.toStringAsFixed(1)),
            size: 26,
            w: FontWeight.w900,
          ),
        sMut(textos.opinionesTotal(resumen.total)),
        for (var n = 5; n >= 1; n--)
          sMut(textos.opinionesEstrellas(n, resumen.distribucion[n] ?? 0)),
      ], gap: 4),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta(this.opinion, {this.accion});

  final Opinion opinion;

  /// Lo que se puede hacer con la opinión, si hay algo.
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final partes = opinion.partes;
    return CardK(
      child: stack([
        Align(
          alignment: Alignment.centerLeft,
          child: Stars(opinion.calificacion),
        ),
        sMut(
          MaterialLocalizations.of(context)
              .formatMediumDate(opinion.creadoEn.toLocal()),
        ),
        if (opinion.anonimizada) sMut(textos.opinionesAnonima),
        if (opinion.comentario case final comentario?) T(comentario),
        if (partes != null)
          for (final (nombre, valor) in [
            (textos.opinionesPuntualidad, partes.puntualidad),
            (textos.opinionesCalidad, partes.calidad),
            (textos.opinionesPrecioJusto, partes.precioJusto),
            (textos.opinionesTrato, partes.trato),
          ])
            if (valor != null) sMut('$nombre: $valor ★'),
        if (opinion.servicioVerificado)
          Align(
            alignment: Alignment.centerLeft,
            child: Pill(textos.opinionesServicioVerificado, kind: 'green'),
          ),
        if (opinion.respuesta case final respuesta?)
          sMut(textos.opinionesRespuesta(respuesta.texto)),
        ?accion,
      ], gap: 6),
    );
  }
}

/// «Opiniones» de un técnico real (OPI-01): resumen, lista y «Ver más».
class OpinionesReales extends ConsumerWidget {
  const OpinionesReales({super.key, required this.tecnicoId});

  final String tecnicoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    return _EstadoDeOpiniones(
      tecnicoId,
      (pagina) => [
        if (pagina.items.isEmpty)
          sMut(textos.opinionesVacio)
        else ...[
          _Resumen(pagina.resumen),
          for (final o in pagina.items) _Tarjeta(o),
        ],
        if (pagina.siguiente != null)
          BtnK(textos.opinionesVerMas, () async {
            final falla = await ref
                .read(opinionesControllerProvider(tecnicoId).notifier)
                .cargarMas();
            if (falla != null && context.mounted) {
              maq.toast(mensajeDeError(textos, falla));
            }
          }, kind: Bk.ghost),
      ],
    );
  }
}

/// Las opiniones propias dentro de «Mi reputación», con «Responder» en las que
/// aún no tienen respuesta (OPI-03, CA-15). El id de técnico lo da
/// `GET /tecnicos/me`.
class MisOpinionesReales extends ConsumerWidget {
  const MisOpinionesReales({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    return ref
        .watch(miPerfilProvider)
        .when(
          skipLoadingOnRefresh: false,
          loading: () => sMut(textos.opinionesCargando),
          error: (error, _) => stack([
            NoteK('red', 'help', mensajeDeError(textos, error)),
            BtnK(
              textos.opinionesReintentar,
              () => ref.invalidate(miPerfilProvider),
              kind: Bk.sec,
            ),
          ], gap: 8),
          data: (perfil) => _EstadoDeOpiniones(
            perfil.id,
            (pagina) => [
              h3(textos.opinionesTitulo),
              if (pagina.items.isEmpty) sMut(textos.opinionesVacio),
              for (final o in pagina.items)
                _Tarjeta(
                  o,
                  accion: o.respuesta != null
                      ? null
                      : BtnK(
                          textos.opinionesResponder,
                          () => unawaited(
                            hoja<void>(
                              context,
                              (_, _) => _HojaDeRespuesta(
                                tecnicoId: perfil.id,
                                opinionId: o.id,
                              ),
                            ),
                          ),
                          kind: Bk.sec,
                        ),
                ),
              if (pagina.siguiente != null)
                BtnK(textos.opinionesVerMas, () async {
                  final falla = await ref
                      .read(opinionesControllerProvider(perfil.id).notifier)
                      .cargarMas();
                  if (falla != null && context.mounted) {
                    maq.toast(mensajeDeError(textos, falla));
                  }
                }, kind: Bk.ghost),
            ],
          ),
        );
  }
}

/// La respuesta a una opinión. Un error deja intacto lo escrito (CA-11) y nada
/// se reintenta solo.
class _HojaDeRespuesta extends ConsumerStatefulWidget {
  const _HojaDeRespuesta({required this.tecnicoId, required this.opinionId});

  final String tecnicoId;
  final String opinionId;

  @override
  ConsumerState<_HojaDeRespuesta> createState() => _HojaDeRespuestaState();
}

class _HojaDeRespuestaState extends ConsumerState<_HojaDeRespuesta> {
  final _texto = TextEditingController();
  bool _enviando = false;
  String? _error;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _publicar() async {
    if (_enviando) return;
    final textos = AppLocalizations.of(context);
    final contenedor = ProviderScope.containerOf(context, listen: false);
    final lista = opinionesControllerProvider(widget.tecnicoId);
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await ref
          .read(opinionesRepositoryProvider)
          .responder(widget.opinionId, _texto.text);
    } on Failure catch (falla) {
      // Ya tenía respuesta: la lista se vuelve a pedir para mostrarla.
      if (falla is OpinionYaRespondidaFailure) contenedor.invalidate(lista);
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _error = mensajeDeError(textos, falla);
      });
      return;
    }
    contenedor.invalidate(lista);
    maq.toast(textos.opinionesRespuestaPublicada);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return stack([
      sheetH(context, textos.opinionesResponder),
      FieldK(
        label: textos.opinionesRespuestaCampo,
        c: _texto,
        lines: 4,
        maxLen: NuevaOpinion.largoComentario,
        onChanged: (_) => setState(() {}),
      ),
      if (_error case final error?) NoteK('red', 'help', error),
      BtnK(
        _enviando
            ? textos.opinionesPublicando
            : textos.opinionesRespuestaPublicar,
        _texto.text.trim().isEmpty ? null : _publicar,
        busy: _enviando,
      ),
    ]);
  }
}

/// El perfil de un técnico real: solo lo que manda el servidor (specs 036 y
/// 037) y sus opiniones (spec 041).
class PerfilTecnicoReal extends ConsumerWidget {
  const PerfilTecnicoReal({
    super.key,
    required this.tecnicoId,
    required this.idDeMaqueta,
    required this.nombre,
    required this.verificado,
    required this.alPedir,
  });

  final String tecnicoId;
  final String idDeMaqueta;
  final String nombre;
  final bool verificado;
  final VoidCallback alPedir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    final activas = ref.watch(solicitudesRealesActivasProvider);
    return Pg(
      right: activas
          ? GuardarTecnicoReal(
              tecnicoId: tecnicoId,
              destino: RM.experto(idDeMaqueta),
            )
          : null,
      body: stack([
        // El encabezado de la maqueta: iniciales y marca de verificado.
        Center(
          child: Av(
            ini: initials(nombre),
            color: const Color(0xFF2A5568),
            size: 96,
            verified: verificado,
          ),
        ),
        T(nombre, size: 24, w: FontWeight.w900, align: TextAlign.center),
        if (verificado)
          const Center(
            child: Pill(
              'Identidad verificada',
              kind: 'green',
              icon: 'shield',
              size: 14,
            ),
          ),
        if (normalizarUrlApi(ref.watch(urlApiProvider)) != null)
          PerfilPublicoReal(tecnicoId: tecnicoId, conSesion: activas),
        if (activas)
          FoldK(
            k: 'perfil-real-opiniones-$tecnicoId',
            title: textos.tecnicoOpinionesTitulo,
            icon: 'star',
            open0: true,
            child: _EstadoDeOpiniones(
              tecnicoId,
              (pagina) => [
                if (pagina.items.isEmpty)
                  sMut(textos.opinionesVacio)
                else ...[
                  _Resumen(pagina.resumen),
                  // Las primeras opiniones, como en la maqueta.
                  for (final o in pagina.items.take(2)) _Tarjeta(o),
                  BtnK(
                    textos.opinionesVerTodas,
                    () => context.push(RM.opiniones(idDeMaqueta)),
                    kind: Bk.sec,
                  ),
                ],
              ],
            ),
          )
        else
          BtnK(
            'Iniciar sesión para ver más',
            () => pedirCuenta(context, RM.experto(idDeMaqueta)),
            kind: Bk.sec,
          ),
      ], gap: 12),
      cta: BtnK('Pedir cotización', alPedir),
    );
  }
}

/// «Calificar» una visita terminada de una solicitud real (OPI-02). Un error
/// deja intacto lo escrito (CA-08); nunca reintenta solo.
class CalificarReal extends ConsumerStatefulWidget {
  const CalificarReal({
    super.key,
    required this.visitaId,
    required this.trabajo,
  });

  final String visitaId;
  final String trabajo;

  @override
  ConsumerState<CalificarReal> createState() => _CalificarRealState();
}

class _CalificarRealState extends ConsumerState<CalificarReal> {
  int _general = 0;
  final _partes = <int, int>{};
  bool _guardar = false;
  bool _enviando = false;
  String? _error;
  final _comentario = TextEditingController();

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  Future<void> _publicar() async {
    if (_enviando) return;
    final textos = AppLocalizations.of(context);
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await ref
          .read(opinionesRepositoryProvider)
          .calificar(
            widget.visitaId,
            NuevaOpinion(
              calificacion: _general,
              partes: PartesDeOpinion(
                puntualidad: _partes[0],
                calidad: _partes[1],
                precioJusto: _partes[2],
                trato: _partes[3],
              ),
              comentario: _comentario.text,
              guardarTecnicoConfianza: _guardar,
            ),
          );
    } on Failure catch (falla) {
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _error = falla is NoEncontradoFailure
            ? textos.opinionesVisitaNoDisponible
            : mensajeDeError(textos, falla);
      });
      return;
    }
    if (!mounted) return;
    if (_guardar) ref.invalidate(tecnicosConfianzaControllerProvider);
    maq.reintentarSolicitudes?.call();
    context.go('/actividad');
    maq.toast(textos.opinionesEnviada);
  }

  Widget _estrellas(
    int valor,
    String Function(int) etiqueta,
    ValueChanged<int> alElegir,
  ) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      for (var n = 1; n <= 5; n++)
        Semantics(
          button: true,
          selected: n == valor,
          label: etiqueta(n),
          excludeSemantics: true,
          onTap: () => alElegir(n),
          child: InkWell(
            onTap: () => alElegir(n),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                n <= valor ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 36,
                color: n <= valor ? kc(context).amber : kc(context).mut,
              ),
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final nombres = [
      textos.opinionesPuntualidad,
      textos.opinionesCalidad,
      textos.opinionesPrecioJusto,
      textos.opinionesTrato,
    ];
    return Pg(
      title: textos.opinionesCalificarTitulo,
      body: stack([
        h1(textos.opinionesCalificarPregunta, a: TextAlign.center),
        sMut(widget.trabajo, a: TextAlign.center),
        _estrellas(
          _general,
          textos.opinionesEstrellaBoton,
          (n) => setState(() => _general = n),
        ),
        FieldK(
          label: textos.opinionesComentario,
          opt: true,
          c: _comentario,
          lines: 3,
          maxLen: NuevaOpinion.largoComentario,
        ),
        labT(textos.opinionesPorPartes),
        for (var i = 0; i < nombres.length; i++)
          Column(
            children: [
              bT(nombres[i]),
              _estrellas(
                _partes[i] ?? 0,
                (n) => textos.opinionesParteBoton(nombres[i], n),
                (n) => setState(() => _partes[i] = n),
              ),
            ],
          ),
        ChoiceK(
          on: _guardar,
          check: true,
          onTap: () => setState(() => _guardar = !_guardar),
          title: textos.opinionesGuardarConfianza,
        ),
        if (_error case final error?) NoteK('red', 'help', error),
      ], gap: 16),
      cta: ctaCol([
        BtnK(
          _enviando ? textos.opinionesPublicando : textos.opinionesPublicar,
          _general == 0 || _enviando ? null : _publicar,
        ),
        if (_general == 0) helpT(textos.opinionesElige),
      ]),
    );
  }
}
