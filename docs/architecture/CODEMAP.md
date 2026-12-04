# Mapa de código

> Generado por `scripts/codemap.py` el 2026-12-04T04:18:19Z. No editar a mano.
> **Antes de crear una clase, método o archivo, busca aquí o corre `python scripts/codemap.py --query "<qué necesitas>"`.**

## Resumen

| Módulo | Capas | Archivos | Tipos | Métodos públicos |
|---|---|---|---|---|
| `acceso` | -, pages | 5 | 7 | 11 |
| `actividad` | -, data, domain, presentation | 54 | 142 | 171 |
| `app` | - | 3 | 2 | 5 |
| `asistente` | -, data, domain, presentation | 5 | 14 | 13 |
| `auth` | core | 8 | 11 | 21 |
| `bandeja_avisos` | -, data, domain, presentation | 5 | 11 | 20 |
| `busqueda` | -, data, domain, presentation | 8 | 21 | 25 |
| `cache` | core | 2 | 7 | 11 |
| `catalogo-de-oficios` | -, components, models, pages, services | 9 | 13 | 20 |
| `config` | core | 16 | 2 | 7 |
| `cuenta` | -, data, domain, presentation | 31 | 51 | 67 |
| `direcciones` | -, data, domain, presentation | 6 | 7 | 15 |
| `enlaces` | core | 2 | 3 | 6 |
| `entrada` | -, domain, presentation | 9 | 14 | 27 |
| `errores` | core | 3 | 33 | 3 |
| `errors` | core | 1 | 2 | 4 |
| `explorar` | -, data, domain, presentation | 7 | 11 | 7 |
| `home` | -, pages | 2 | 1 | 0 |
| `i18n` | core | 1 | 0 | 2 |
| `inicio` | -, data, domain, presentation | 34 | 72 | 58 |
| `l10n` | - | 3 | 4 | 267 |
| `layout` | core | 2 | 2 | 2 |
| `locale` | - | 2 | 1 | 0 |
| `maqueta` | - | 81 | 403 | 741 |
| `mensajes` | -, data, domain, presentation | 17 | 32 | 46 |
| `mi` | -, data, domain, presentation | 6 | 11 | 21 |
| `notificaciones` | -, core, data | 24 | 38 | 78 |
| `oficios` | -, data, domain, presentation | 15 | 23 | 20 |
| `opiniones` | -, data, domain, presentation | 5 | 11 | 8 |
| `panel` | -, shared | 11 | 9 | 17 |
| `permisos` | core | 2 | 4 | 4 |
| `plataforma` | core | 6 | 17 | 14 |
| `preferencias` | core | 8 | 19 | 41 |
| `previa` | domain, presentation | 13 | 27 | 41 |
| `red` | core | 16 | 14 | 37 |
| `reportes` | -, data, domain, presentation | 7 | 20 | 31 |
| `revision-de-verificaciones-y-reportes` | -, components, models, pages, services | 13 | 17 | 49 |
| `router` | core | 4 | 4 | 18 |
| `sesion` | core | 16 | 27 | 56 |
| `suspension` | -, data, domain, presentation | 6 | 8 | 12 |
| `tecnico` | -, data, domain, presentation | 25 | 52 | 54 |
| `tecnicos_confianza` | -, data, domain, presentation | 6 | 6 | 11 |
| `tema` | core | 6 | 11 | 5 |
| `trabajo` | -, data, domain, presentation | 13 | 37 | 30 |
| `validacion` | core | 5 | 5 | 19 |
| `verificacion` | -, data, domain, presentation | 17 | 33 | 28 |
| `visita` | -, data, domain, presentation | 15 | 26 | 26 |
| `widgets` | core | 8 | 9 | 11 |

## Tipos con el mismo nombre en varios lugares

- `Bitacora`: `app/lib/features/asistente/domain/asistente.dart:72`, `app/lib/features/maqueta/tecnico_estado.dart:123`
- `Consentimiento`: `app/lib/features/cuenta/domain/privacidad.dart:3`, `app/lib/features/verificacion/domain/consentimiento.dart:8`
- `EntradaCache`: `app/lib/core/cache/almacen_cache.dart:8`, `app/lib/core/red/cache_respuestas.dart:7`
- `EstadoDeEnvio`: `app/lib/features/mensajes/presentation/envio_mensajes_controller.dart:8`, `app/lib/features/verificacion/presentation/estado_de_envio.dart:11`
- `Franja`: `app/lib/features/actividad/domain/franja.dart:5`, `app/lib/features/tecnico/domain/horarios.dart:18`
- `Opinion`: `app/lib/features/maqueta/tecnico_estado.dart:173`, `app/lib/features/opiniones/domain/opinion.dart:35`
- `SesionNotifier`: `app/lib/core/sesion/sesion.dart:68`, `app/lib/core/sesion/sesion_provider.dart:26`
- `Solicitud`: `app/lib/features/actividad/domain/solicitud.dart:30`, `app/lib/features/maqueta/estado.dart:171`
- `TipoPrecio`: `app/lib/features/actividad/domain/cotizacion.dart:6`, `app/lib/features/trabajo/domain/cotizar.dart:91`
- `Visita`: `app/lib/features/actividad/domain/visita.dart:100`, `app/lib/features/maqueta/tecnico_estado.dart:153`

## Índice por módulo

### acceso

**-**

- `panel/src/app/features/acceso/acceso.routes.ts` — —

**pages**

- `panel/src/app/features/acceso/pages/acceso-page.ts` — type `Step`, type `Feedback`, class `AccesoPage`
  - `isConfigured()`:260, `ngOnDestroy()`:103, `onlyDigits()`:107, `sendSms()`:114, `confirmSms()`:122, `enter()`:129, `retry()`:136
- `panel/src/app/features/acceso/pages/activacion-page.ts` — type `View`, class `ActivacionPage`
  - `secretOf()`:95, `ngOnInit()`:52, `ngOnDestroy()`:56, `activate()`:61
- `panel/src/app/features/acceso/pages/sin-acceso-page.ts` — class `SinAccesoPage`
- `panel/src/app/features/acceso/pages/sin-permiso-page.ts` — class `SinPermisoPage`

### actividad

**-**

- `app/lib/features/actividad/actividad.dart` — —
- `app/lib/features/actividad/actividad_providers.dart` — —

**data**

- `app/lib/features/actividad/data/actividad_repository_api.dart` — class `ActividadRepositoryApi`, class `ActividadDeUnaPagina`
  - `pagina()`:22, `pagina()`:58
- `app/lib/features/actividad/data/ampliar_solicitud_api.dart` — class `AmpliarSolicitudApi`
  - `ampliar()`:13
- `app/lib/features/actividad/data/aviso_local_repository.dart` — class `ContactosConfianzaSeguros`, class `RespaldoAvisoSeguro`
  - `listar()`:15, `guardar()`:28, `borrar()`:50, `leer()`:69, `guardar()`:93
- `app/lib/features/actividad/data/borrador_repository.dart` — class `BorradorRepository`
  - `leer()`:27, `guardar()`:53, `borrarTodo()`:60, `agregarFoto()`:73, `quitarFoto()`:94
- `app/lib/features/actividad/data/contrato_json.dart` — —
  - `obtenerJsonONoEncontrado()`:11, `diaLocalDelContrato()`:31, `mapaDelContrato()`:38, `textoDelContrato()`:44, `textoOpcionalDelContrato()`:52, `booleanoDelContrato()`:56
- `app/lib/features/actividad/data/foto_preparada.dart` — enum `MotivoFotoRechazada`, class `ResultadoFoto`, class `FotoLista`, class `FotoRechazada`, enum `_Formato`
  - `prepararFoto()`:88, `prepararFotoEnSegundoPlano()`:147
- `app/lib/features/actividad/data/fuente_de_fotos_sistema.dart` — class `FuenteDeFotosSistema`
  - `tomarConCamara()`:16, `elegirDeGaleria()`:22
- `app/lib/features/actividad/data/solicitud_contrato_mapper.dart` — class `SolicitudContratoMapper`
  - `detalle()`:30, `comparacion()`:54, `cita()`:73
- `app/lib/features/actividad/data/solicitud_mapper.dart` — —
  - `cuerpoDeSolicitud()`:11
- `app/lib/features/actividad/data/solicitud_repository_api.dart` — class `SolicitudRepositoryApi`
  - `cancelar()`:42, `subirFoto()`:99, `crear()`:106, `obtener()`:133, `listar()`:144, `cotizaciones()`:164, `elegir()`:201
- `app/lib/features/actividad/data/solicitud_repository_de_prueba.dart` — class `SolicitudRepositoryDePrueba`
  - `cancelar()`:24, `subirFoto()`:78, `crear()`:81, `obtener()`:122, `listar()`:129, `cotizaciones()`:136, `elegir()`:166, `obtenerVisita()`:215, `pedirAviso()`:244, `cotizacion()`:262, `etiquetarComoElServidor()`:356, `ordenarComoElServidor()`:393, `porCalificacion()`:397, `porTope()`:399
- `app/lib/features/actividad/data/subida_de_fotos_api.dart` — class `SubidaDeFotosApi`, class `_Enlace`
  - `subir()`:45, `subirPublica()`:49
- `app/lib/features/actividad/data/sugerencia_oficio_api.dart` — class `SugerenciaOficioApi`
  - `sugerir()`:18
- `app/lib/features/actividad/data/visita_contrato_mapper.dart` — class `VisitaContratoMapper`
  - `visita()`:15, `aviso()`:53
- `app/lib/features/actividad/data/visita_local_repository.dart` — class `VisitaLocalRepositorySeguro`
  - `leer()`:15, `guardar()`:32, `borrar()`:44
- `app/lib/features/actividad/data/visita_repository_api.dart` — class `VisitaRepositoryApi`, class `AvisoRepositoryApi`
  - `obtenerVisita()`:19, `pedirAviso()`:40

**domain**

- `app/lib/features/actividad/domain/actividad_repository.dart` — class `PaginaDeActividad`, class `ActividadRepository`
- `app/lib/features/actividad/domain/aviso.dart` — enum `ErrorContacto`, class `ContactoNoGuardado`, class `ContactoConfianza`, class `MensajeAviso`, class `DatosAvisoLocal`, class `PlantillaAviso`, enum `CanalDeAviso`, class `AvisoRepository`, class `ContactosConfianzaRepository`, class `RespaldoAvisoRepository`
  - `aMapa()`:39, `desdeMapa()`:45, `soloDigitos()`:57, `validarContacto()`:60, `puedeGuardarse()`:74, `textoContieneCodigo()`:110, `vigente()`:141, `armarAvisoLocal()`:170
- `app/lib/features/actividad/domain/borrador_solicitud.dart` — class `BorradorSolicitud`
  - `aMapa()`:38, `desdeMapa()`:51
- `app/lib/features/actividad/domain/cotizacion.dart` — enum `TipoPrecio`, enum `EtiquetaCotizacion`, enum `OrdenCotizaciones`, enum `MotivoSinEleccion`, class `TecnicoResumen`, class `Cotizacion`, class `ResultadoComparacion`, class `TecnicoElegido`, class `CitaConfirmada`
  - `desdeTexto()`:15, `desdeTexto()`:34, `desdeTexto()`:66
- `app/lib/features/actividad/domain/fotos_permitidas.dart` — —
  - `esFotoPermitida()`:10, `fotosPermitidas()`:23
- `app/lib/features/actividad/domain/franja.dart` — enum `Franja`
  - `desdeTexto()`:16
- `app/lib/features/actividad/domain/orden_actividad.dart` — —
  - `esActividadTerminada()`:5
- `app/lib/features/actividad/domain/regla_cancelacion.dart` — class `ReglaCancelacion`, enum `MotivoCancelacion`, class `ResultadoCancelacion`, class `Cancelada`, class `CancelacionConCita`, class `CancelacionYaVencida`, class `CancelacionNoDisponible`, class `CancelacionInvalida`, class `CancelacionLimite`, class `CancelacionError`, class `CancelacionSinConexion`
- `app/lib/features/actividad/domain/servicio_de_actividad.dart` — enum `AccionPrincipal`
  - `accionPrincipalDe()`:9
- `app/lib/features/actividad/domain/solicitud.dart` — enum `EstadoSolicitud`, class `Solicitud`, class `PrellenadoSolicitud`, class `NuevaSolicitud`
  - `desdeTexto()`:21
- `app/lib/features/actividad/domain/solicitud_repository.dart` — class `SolicitudRepository`, class `BorradorSolicitudRepository`, class `FuenteDeFotos`
- `app/lib/features/actividad/domain/sugerencia_oficio.dart` — enum `FuenteDeSugerencia`, class `OficioSugerido`, class `SugerenciaDeOficio`, class `SugerenciaOficioRepository`
- `app/lib/features/actividad/domain/validacion_solicitud.dart` — enum `ErrorDeLargo`, enum `ErrorDeFotos`
  - `largoVisible()`:30, `validarDescripcion()`:40, `validarDireccion()`:44, `validarCantidadDeFotos()`:48, `puedeAgregarFoto()`:55, `soloFecha()`:58, `diasPermitidos()`:65, `esDiaPermitido()`:74, `diaDelContrato()`:78, `dos()`:79
- `app/lib/features/actividad/domain/vencimiento.dart` — class `ZonaMexico`, class `PresentacionVencimiento`, class `VencimientoAbsoluto`, class `VencimientoRelativo`, class `MenosDeUnaHora`, class `VencimientoCerrando`, class `Vencimiento`
  - `horaCivil()`:9
- `app/lib/features/actividad/domain/visita.dart` — enum `EstadoVisita`, enum `MotivoCodigo`, class `TecnicoDeVisita`, enum `ParteDeVisita`, class `PropuestaDeReprogramacion`, class `Visita`, class `VisitaGuardada`, class `VisitaRepository`, class `VisitaLocalRepository`
  - `desdeTexto()`:19, `desdeTexto()`:42, `desdeTexto()`:78, `aMapa()`:187, `desdeMapa()`:202

**presentation**

- `app/lib/features/actividad/presentation/actividad_screen.dart` — class `ActividadScreen`
  - `build()`:20, `PantallaTitulada()`:57
- `app/lib/features/actividad/presentation/aviso_controller.dart` — class `TextoDeAviso`, class `AvisoDelServidor`, class `AvisoDeRespaldo`, class `AvisoNoPermitido`, class `AvisoSinDatos`, class `ContactosController`
  - `build()`:84, `guardar()`:90, `borrar()`:127
- `app/lib/features/actividad/presentation/cotizaciones_controller.dart` — class `OrdenCotizacionesNotifier`, class `EstadoEleccion`, class `EleccionInactiva`, class `EleccionEnCurso`, class `EleccionHecha`, class `EleccionVisitaExistente`, class `EleccionFallida`, class `EleccionController`
  - `build()`:19, `elegir()`:21, `build()`:84, `elegir()`:88, `reiniciar()`:154
- `app/lib/features/actividad/presentation/cotizaciones_reales_controller.dart` — typedef `ConsultaCotizaciones`, class `EleccionRealController`
  - `build()`:33, `elegir()`:35, `reiniciar()`:88
- `app/lib/features/actividad/presentation/cotizaciones_screen.dart` — class `CotizacionesScreen`, class `_Lista`, class `_Aviso`
  - `build()`:24, `nombreOrden()`:29, `build()`:97, `EstadoKnock()`:118, `build()`:192
- `app/lib/features/actividad/presentation/pasos/paso_cuando_donde.dart` — class `PasoCuandoDonde`, class `_PasoCuandoDondeState`
  - `initState()`:23, `dispose()`:31, `build()`:37, `nombreFranja()`:54
- `app/lib/features/actividad/presentation/pasos/paso_descripcion_fotos.dart` — class `PasoDescripcionFotos`, class `_PasoDescripcionFotosState`
  - `initState()`:23, `dispose()`:31, `build()`:37
- `app/lib/features/actividad/presentation/pasos/paso_oficio.dart` — class `PasoOficio`
  - `build()`:13
- `app/lib/features/actividad/presentation/solicitud_controller.dart` — enum `PasoSolicitud`, class `FormularioSolicitud`, class `SolicitudController`
  - `build()`:146, `iniciar()`:153, `reintentarOficios()`:181, `elegirOficio()`:191, `cambiarDescripcion()`:201, `elegirDia()`:204, `elegirFranja()`:209, `cambiarDireccion()`:213, `tomarFoto()`:217, `elegirFotos()`:222, `quitarFoto()`:257, `avanzar()`:270, `retroceder()`:287, `enviar()`:299, `descartar()`:368
- `app/lib/features/actividad/presentation/solicitud_detalle_screen.dart` — class `SolicitudDetalleScreen`, class `_Contenido`
  - `esperaCotizaciones()`:36, `textoEstadoSolicitud()`:42, `build()`:63, `build()`:98, `showModalBottomSheet()`:191
- `app/lib/features/actividad/presentation/solicitud_nueva_screen.dart` — class `SolicitudNuevaScreen`, class `_SolicitudNuevaScreenState`, class `_Avisos`, class `_Botones`
  - `initState()`:33, `build()`:45, `build()`:115, `build()`:157
- `app/lib/features/actividad/presentation/solicitudes_reales_controller.dart` — class `SolicitudesRealesController`
  - `build()`:34, `cargarMas()`:46, `reintentar()`:75
- `app/lib/features/actividad/presentation/visita_controller.dart` — class `VistaDeVisita`, class `VisitaEnLinea`, class `VisitaSinConexion`
- `app/lib/features/actividad/presentation/visita_screen.dart` — class `VisitaScreen`, class `_VisitaScreenState`, class `_VisitaEnLinea`, class `_VisitaGuardada`, class `_Contacto`, class `_BotonEnlace`
  - `initState()`:40, `dispose()`:49, `didChangeAppLifecycleState()`:56, `build()`:63, `build()`:113, `build()`:212, `build()`:256, `build()`:303
- `app/lib/features/actividad/presentation/visitas_reales_controller.dart` — —
- `app/lib/features/actividad/presentation/widgets/codigo_visita.dart` — class `CodigoVisita`, class `_CodigoVisitaState`
  - `build()`:37
- `app/lib/features/actividad/presentation/widgets/formulario_contacto.dart` — class `_FormularioContacto`, class `_FormularioContactoState`
  - `mostrarFormularioContacto()`:11, `showDialog()`:15, `mensajeErrorContacto()`:25, `initState()`:55, `dispose()`:62, `build()`:89
- `app/lib/features/actividad/presentation/widgets/hoja_avisar.dart` — class `HojaAvisar`, class `_HojaAvisarState`
  - `mostrarHojaAvisar()`:14, `build()`:68
- `app/lib/features/actividad/presentation/widgets/hoja_confirmar_eleccion.dart` — class `HojaConfirmarEleccion`, class `_Confirmacion`, class `_Cita`
  - `mostrarHojaConfirmarEleccion()`:15, `showModalBottomSheet()`:21, `build()`:52, `build()`:104, `build()`:182
- `app/lib/features/actividad/presentation/widgets/selector_fotos.dart` — class `SelectorFotos`, class `_Miniatura`
  - `build()`:16, `build()`:117
- `app/lib/features/actividad/presentation/widgets/tarjeta_cotizacion.dart` — class `TarjetaCotizacion`
  - `build()`:28

### app

**-**

- `app/lib/app.dart` — class `KnockApp`
  - `build()`:24
- `app/lib/main.dart` — —
  - `main()`:24, `arrancar()`:34
- `app/lib/main_spike_mapa.dart` — class `SpikeMapaApp`
  - `main()`:11, `build()`:20

### asistente

**-**

- `app/lib/features/asistente/asistente.dart` — —
- `app/lib/features/asistente/asistente_providers.dart` — —

**data**

- `app/lib/features/asistente/data/asistente_repository_api.dart` — typedef `_Llamada`, class `AsistenteRepositoryApi`
  - `turno()`:33, `resumir()`:50, `borrador()`:66, `rango()`:84, `bitacora()`:110, `guardarBitacora()`:122

**domain**

- `app/lib/features/asistente/domain/asistente.dart` — class `TurnoAsistente`, class `ResumenChat`, class `BorradorCotizacionIa`, class `RangoPrecio`, class `Bitacora`, class `AsistenteRepository`

**presentation**

- `app/lib/features/asistente/presentation/asistente_controller.dart` — class `TurnoController`, class `ResumenController`, class `BorradorController`, typedef `ConsultaDeRango`, class `RangoController`, class `BitacoraController`
  - `build()`:14, `enviar()`:19, `build()`:40, `build()`:58, `build()`:78, `build()`:98, `guardar()`:104

### auth

**core**

- `panel/src/app/core/auth/activation-token.ts` — interface `ActivationLink`
  - `takeActivationLink()`:20
- `panel/src/app/core/auth/almacen-sesion.ts` — interface `PanelSession`, class `SessionStore`
  - `open()`:22, `clear()`:31, `accessToken()`:36, `has()`:40
- `panel/src/app/core/auth/auth.interceptor.ts` — —
  - `authInterceptor()`:18
- `panel/src/app/core/auth/firebase-phone.service.ts` — interface `SmsChallenge`, type `FirebaseSdk`, class `FirebasePhoneService`
  - `sendCode()`:36
- `panel/src/app/core/auth/inactividad.service.ts` — class `InactividadService`
  - `start()`:18, `stop()`:29
- `panel/src/app/core/auth/permiso.ts` — type `Permission`
  - `knownPermissions()`:13
- `panel/src/app/core/auth/permisos.guard.ts` — —
  - `requireSession()`:7, `sessionGuard()`:18, `permisosGuard()`:24
- `panel/src/app/core/auth/sesion-panel.service.ts` — type `EndReason`, type `RenewOutcome`, class `SesionPanelService`
  - `verifyPhone()`:45, `verifyTotp()`:49, `activate()`:56, `restore()`:61, `renew()`:66, `logout()`:71, `end()`:81, `reset()`:96

### bandeja_avisos

**-**

- `app/lib/features/bandeja_avisos/bandeja_avisos.dart` — —
- `app/lib/features/bandeja_avisos/bandeja_avisos_providers.dart` — —

**data**

- `app/lib/features/bandeja_avisos/data/bandeja_avisos_repository_api.dart` — class `BandejaAvisosRepositoryApi`, class `RecuperacionesRepositoryApi`
  - `listar()`:21, `sinLeer()`:37, `marcarLeido()`:52, `marcarTodos()`:60, `preferencias()`:64, `cambiar()`:69, `rechazar()`:142

**domain**

- `app/lib/features/bandeja_avisos/domain/aviso_en_bandeja.dart` — class `AvisoEnBandeja`, class `PaginaAvisos`, class `PreferenciaDeAviso`, class `AvisosSinLeer`, class `RecuperacionesRepository`, class `BandejaAvisosRepository`
  - `comoLeido()`:37, `toString()`:50

**presentation**

- `app/lib/features/bandeja_avisos/presentation/bandeja_avisos_controller.dart` — class `BandejaAvisosController`, class `AvisosSinLeerController`, class `PreferenciasDeAvisosController`
  - `build()`:13, `reintentar()`:19, `cursorDe()`:22, `pedirPagina()`:25, `unirPaginas()`:30, `marcarLeido()`:38, `marcarTodos()`:59, `build()`:84, `build()`:101, `reintentar()`:106, `cambiar()`:109

### busqueda

**-**

- `app/lib/features/busqueda/busqueda.dart` — —
- `app/lib/features/busqueda/busqueda_providers.dart` — —

**data**

- `app/lib/features/busqueda/data/busqueda_repository_api.dart` — class `BusquedaRepositoryApi`
  - `buscar()`:18, `sugerencias()`:62, `opcional()`:80

**domain**

- `app/lib/features/busqueda/domain/busqueda.dart` — class `OficioBuscado`, enum `EstadoInterpretacion`, class `InterpretacionBusqueda`, class `ExpertoBuscado`, class `PaginaBusqueda`, class `BusquedaNoDisponible`, class `SugerenciaBusqueda`
  - `normalizarConsulta()`:8, `desde()`:36
- `app/lib/features/busqueda/domain/busqueda_repository.dart` — class `BusquedaRepository`

**presentation**

- `app/lib/features/busqueda/presentation/busqueda_controller.dart` — class `ConsultaBusqueda`, class `ConsultaBusquedaNotifier`, class `BusquedaController`
  - `build()`:34, `escribir()`:42, `buscarYa()`:48, `filtrarOficio()`:59, `soloVerificados()`:65, `build()`:87, `reintentar()`:104, `cursorDe()`:107, `pedirPagina()`:110, `unirPaginas()`:119, `verMas()`:130
- `app/lib/features/busqueda/presentation/busqueda_screen.dart` — class `BusquedaScreen`, class `_BusquedaScreenState`, class `_SinZona`, class `_ResultadosView`, class `_ErrorView`, class `_PaginaView`, class `_BotonVerMas`, class `_BotonVerMasState`
  - `initState()`:31, `dispose()`:40, `build()`:56, `build()`:172, `build()`:204, `build()`:255, `build()`:294, `build()`:436
- `app/lib/features/busqueda/presentation/tarjeta_experto.dart` — class `TarjetaExperto`
  - `build()`:20

### cache

**core**

- `app/lib/core/cache/almacen_cache.dart` — class `EntradaCache`, class `AlmacenCache`, class `AlmacenCacheEnMemoria`, class `AlmacenCacheShared`
  - `conFecha()`:19, `esClaveCacheable()`:34, `leer()`:57, `guardar()`:60, `borrarTodo()`:66, `borrarPrefijo()`:69, `leer()`:86, `guardar()`:107, `borrarTodo()`:120, `borrarPrefijo()`:127
- `app/lib/core/cache/revalidador_etag.dart` — enum `OrigenCache`, class `RespuestaCache`, class `RevalidadorEtag`
  - `leerGuardado()`:52

### catalogo-de-oficios

**-**

- `panel/src/app/features/catalogo-de-oficios/catalogo.routes.ts` — —

**components**

- `panel/src/app/features/catalogo-de-oficios/components/catalogo-nav.component.ts` — class `CatalogoNavComponent`
- `panel/src/app/features/catalogo-de-oficios/components/conteos.component.ts` — interface `Count`, class `ConteosComponent`
  - `ngOnInit()`:42, `ngOnDestroy()`:46
- `panel/src/app/features/catalogo-de-oficios/components/oficio-form.component.ts` — class `OficioFormComponent`
  - `text()`:46, `ngOnInit()`:93, `submit()`:103

**models**

- `panel/src/app/features/catalogo-de-oficios/models/catalogo.ts` — type `Trade`, interface `RequestedTrade`, interface `WaitlistZone`, interface `TradeDraft`
  - `phrasesOf()`:39, `arePhrasesValid()`:46

**pages**

- `panel/src/app/features/catalogo-de-oficios/pages/espera-page.ts` — class `EsperaPage`
- `panel/src/app/features/catalogo-de-oficios/pages/oficios-page.ts` — interface `Editing`, class `OficiosPage`
  - `ngOnInit()`:71, `ngOnDestroy()`:75, `load()`:80, `edit()`:87, `close()`:93, `save()`:98
- `panel/src/app/features/catalogo-de-oficios/pages/pedidos-page.ts` — class `PedidosPage`

**services**

- `panel/src/app/features/catalogo-de-oficios/services/catalogo.service.ts` — class `CatalogoService`
  - `trade()`:10, `fields()`:27, `list()`:47, `create()`:52, `update()`:58, `requested()`:65, `waitlist()`:73

### config

**core**

- `app/lib/core/config/app_check.dart` — —
- `app/lib/core/config/asistente_ia.dart` — —
- `app/lib/core/config/aviso_de_privacidad.dart` — —
  - `direccionHttpsOPorDefecto()`:16, `direccionDelAvisoDePrivacidad()`:31
- `app/lib/core/config/bloqueo_de_capturas.dart` — —
- `app/lib/core/config/bloqueo_en_chat.dart` — —
- `app/lib/core/config/envio_de_verificacion.dart` — —
- `app/lib/core/config/exportacion_de_datos.dart` — —
- `app/lib/core/config/modo_maqueta.dart` — —
- `app/lib/core/config/notificaciones_push.dart` — —
- `app/lib/core/config/seguridad_movil.dart` — —
- `app/lib/core/config/subida_de_fotos.dart` — —
- `app/lib/core/config/sugerencia_oficio.dart` — —
- `app/lib/core/config/temas_prefijo.dart` — —
- `app/lib/core/config/terminos.dart` — —
  - `direccionDeLosTerminos()`:16
- `app/lib/core/config/version_de_la_app.dart` — —
- `panel/src/app/core/config/panel-config.ts` — interface `FirebaseWebConfig`, interface `PanelConfig`
  - `apiOrigin()`:21, `firebaseConfig()`:34, `parsePanelConfig()`:40, `loadPanelConfig()`:46

### cuenta

**-**

- `app/lib/features/cuenta/cuenta.dart` — —
- `app/lib/features/cuenta/cuenta_providers.dart` — —

**data**

- `app/lib/features/cuenta/data/eliminacion_repository_api.dart` — class `EliminacionRepositoryApi`
  - `pendientes()`:18, `programar()`:28, `eliminarAhora()`:42, `cancelar()`:83
- `app/lib/features/cuenta/data/numero_repository_api.dart` — class `NumeroRepositoryApi`
  - `comprobar()`:17, `confirmar()`:21, `recuperar()`:27
- `app/lib/features/cuenta/data/perfil_mapper.dart` — class `PerfilMapper`
  - `desdeContrato()`:8
- `app/lib/features/cuenta/data/perfil_repository_api.dart` — class `PerfilRepositoryApi`
  - `obtener()`:37, `guardarNombre()`:42, `cerrarSesion()`:84
- `app/lib/features/cuenta/data/perfil_repository_simulado.dart` — class `PerfilRepositorySimulado`
  - `obtener()`:22, `guardarNombre()`:25, `cerrarSesion()`:38
- `app/lib/features/cuenta/data/privacidad_repository_api.dart` — class `PrivacidadRepositoryApi`
  - `consentimientos()`:18, `cambiarConsentimiento()`:24, `pedirExportacion()`:39, `ultimaExportacion()`:43
- `app/lib/features/cuenta/data/sesiones_repository_api.dart` — class `SesionesRepositoryApi`
  - `listar()`:16, `cerrar()`:24

**domain**

- `app/lib/features/cuenta/domain/eliminacion.dart` — class `PendientesDeCuenta`, class `ResultadoDeEliminacion`, class `EliminacionProgramada`, class `EliminacionInmediata`, class `PideVerificacion`, class `EliminacionRepository`
- `app/lib/features/cuenta/domain/numero.dart` — enum `TipoDeCuenta`, class `NumeroRepository`
- `app/lib/features/cuenta/domain/perfil.dart` — class `Perfil`
  - `validarNombre()`:66
- `app/lib/features/cuenta/domain/perfil_repository.dart` — typedef `ZonaDelPerfil`, class `PerfilRepository`
- `app/lib/features/cuenta/domain/privacidad.dart` — class `Consentimiento`, enum `EstadoExportacion`, class `Exportacion`, class `PrivacidadRepository`
  - `toString()`:32
- `app/lib/features/cuenta/domain/sesion_dispositivo.dart` — class `SesionDispositivo`
- `app/lib/features/cuenta/domain/sesiones_repository.dart` — class `SesionesRepository`

**presentation**

- `app/lib/features/cuenta/presentation/avatar_iniciales.dart` — class `AvatarIniciales`
  - `build()`:12
- `app/lib/features/cuenta/presentation/bloqueo/guardia_de_bloqueo.dart` — class `GuardiaDeBloqueo`, class `_GuardiaDeBloqueoState`
  - `initState()`:31, `dispose()`:37, `didChangeAppLifecycleState()`:43, `build()`:59
- `app/lib/features/cuenta/presentation/bloqueo/pantalla_de_bloqueo.dart` — class `PantallaDeBloqueo`, class `_PantallaDeBloqueoState`
  - `initState()`:22, `build()`:37
- `app/lib/features/cuenta/presentation/completar_perfil_screen.dart` — class `CompletarPerfilScreen`, class `_EstadoCompletar`, class `_Listo`
  - `dispose()`:37, `build()`:86, `PopScope()`:88, `build()`:150
- `app/lib/features/cuenta/presentation/configuracion_screen.dart` — class `ConfiguracionScreen`, class `_Encabezado`, class `_Opcion`
  - `build()`:18, `build()`:81, `build()`:98
- `app/lib/features/cuenta/presentation/contactos_confianza_screen.dart` — class `ContactosConfianzaScreen`
  - `build()`:14
- `app/lib/features/cuenta/presentation/cuenta_screen.dart` — class `CuentaScreen`, class `_AvisoDeDispositivo`, class `_ErrorDePerfil`, class `_TarjetaDePerfil`, class `_ConfirmarCierreDeSesion`
  - `build()`:39, `build()`:99, `build()`:124, `build()`:149, `build()`:199
- `app/lib/features/cuenta/presentation/eliminacion_controller.dart` — class `PendientesController`, class `EliminacionController`
  - `build()`:14, `reintentar()`:19, `build()`:29, `programar()`:36, `eliminarAhora()`:50, `cancelar()`:83
- `app/lib/features/cuenta/presentation/perfil_controller.dart` — class `PerfilController`
  - `build()`:29, `guardarNombre()`:74, `guardarZonaElegida()`:98, `cerrarSesion()`:129, `reintentar()`:158, `perfilCargado()`:178
- `app/lib/features/cuenta/presentation/privacidad_controller.dart` — class `ConsentimientosController`, class `ExportacionController`
  - `build()`:13, `reintentar()`:19, `cambiar()`:22, `build()`:47, `reintentar()`:53, `pedir()`:57
- `app/lib/features/cuenta/presentation/sesiones_controller.dart` — class `SesionesController`
  - `build()`:11, `reintentar()`:15, `cerrar()`:20
- `app/lib/features/cuenta/presentation/temas_por_consentimiento.dart` — —
- `app/lib/features/cuenta/presentation/widgets/menu_de_prueba.dart` — class `MenuDePrueba`
  - `build()`:15
- `app/lib/features/cuenta/presentation/widgets/seccion_avisos.dart` — class `SeccionAvisos`
  - `build()`:14
- `app/lib/features/cuenta/presentation/widgets/seccion_bloqueo.dart` — class `SeccionBloqueo`, class `_SeccionBloqueoState`
  - `build()`:29, `FutureBuilder()`:32

### direcciones

**-**

- `app/lib/features/direcciones/direcciones.dart` — —
- `app/lib/features/direcciones/direcciones_providers.dart` — —

**data**

- `app/lib/features/direcciones/data/direcciones_repository_api.dart` — class `DireccionesRepositoryApi`
  - `listar()`:17, `crear()`:28, `editar()`:45, `eliminar()`:65, `texto()`:78

**domain**

- `app/lib/features/direcciones/domain/direccion.dart` — class `Direccion`, class `DireccionNueva`, class `CambiosDireccion`
  - `toString()`:22, `toString()`:41, `toString()`:66
- `app/lib/features/direcciones/domain/direcciones_repository.dart` — class `DireccionesRepository`

**presentation**

- `app/lib/features/direcciones/presentation/direcciones_controller.dart` — class `DireccionesController`, class `DireccionElegida`
  - `build()`:12, `reintentar()`:18, `crear()`:20, `editar()`:23, `eliminar()`:27, `build()`:56, `elegir()`:61

### enlaces

**core**

- `app/lib/core/enlaces/abridor_de_enlaces.dart` — class `AbridorDeEnlaces`, class `AbridorDeEnlacesDelSistema`
  - `abrir()`:19
- `app/lib/core/enlaces/enlaces.dart` — class `Enlaces`
  - `mapa()`:7, `llamada()`:13, `whatsapp()`:19, `sms()`:28, `whatsappConTexto()`:36

### entrada

**-**

- `app/lib/features/entrada/entrada.dart` — —

**domain**

- `app/lib/features/entrada/domain/validacion_entrada.dart` — —
  - `esCelularValido()`:17, `esCodigoValido()`:20, `formatearCelular()`:25

**presentation**

- `app/lib/features/entrada/presentation/celular_screen.dart` — class `CelularScreen`, class `_CelularScreenState`, class `_CasillaDelAviso`, class `_CasillaDelAvisoState`
  - `dispose()`:38, `build()`:62, `dispose()`:151, `build()`:169, `CheckboxListTile()`:199
- `app/lib/features/entrada/presentation/codigo_screen.dart` — class `CodigoScreen`, class `_CodigoScreenState`
  - `dispose()`:37, `build()`:60
- `app/lib/features/entrada/presentation/cuenta_regresiva_controller.dart` — class `CuentaRegresivaNotifier`
  - `build()`:18, `reiniciar()`:25
- `app/lib/features/entrada/presentation/entrada_controller.dart` — class `EntradaUiState`, class `EntradaController`
  - `copyWith()`:26, `build()`:44, `enviarCodigo()`:49, `reenviar()`:67, `verificar()`:85, `limpiarError()`:117
- `app/lib/features/entrada/presentation/mensaje_de_error.dart` — —
  - `mensajeDeErrorDeEntrada()`:5
- `app/lib/features/entrada/presentation/widgets/marco_de_entrada.dart` — class `MarcoDeEntrada`, class `_Marca`, class `BotonPrincipalDeEntrada`, class `MensajeDeErrorDeEntrada`
  - `build()`:29, `build()`:91, `decoracionDeEntrada()`:129, `estiloBotonPrincipal()`:147, `build()`:167, `build()`:189
- `app/lib/features/entrada/presentation/widgets/pie_de_codigo.dart` — class `PieDeCodigo`
  - `build()`:32, `TextButton()`:53

### errores

**core**

- `app/lib/core/errores/failure.dart` — class `Failure`, class `DatosInvalidosFailure`, class `ServicioNoDisponibleFailure`, class `ApiNoConfiguradaFailure`, class `NoAutorizadoFailure`, class `CuentaSuspendidaFailure`, class `AccesoDenegadoFailure`, class `ConflictoFailure`, class `DatosRechazadosFailure`, class `DemasiadosIntentosFailure`, class `AvisoNoAceptadoFailure`, class `CodigoIncorrectoFailure`, class `CodigoVencidoFailure`, class `CelularRechazadoFailure`, class `VerificacionNoDisponibleFailure`, class `NoEncontradoFailure`, class `ContenidoRechazadoFailure`, class `ModeracionNoDisponibleFailure`, class `OpcionNoDisponibleFailure`, class `FotoNoValidaFailure`, enum `MotivoEleccionRechazada`, class `EleccionRechazadaFailure`, class `AvisoNoPermitidoFailure`, class `OpinionNoPermitidaFailure`, class `YaBloqueadoFailure`, class `ApelacionNoPermitidaFailure`, class `OpinionYaRespondidaFailure`, class `SinPerfilTecnicoFailure`, enum `MotivoCotizacionRechazada`, class `CotizacionNoPermitidaFailure`, class `AsistenteNoDisponibleFailure`, enum `MotivoDeVerificacion`, class `VerificacionRechazadaFailure`
  - `toString()`:10
- `app/lib/core/errores/mensaje_failure.dart` — —
  - `mensajeDeError()`:10
- `app/lib/core/errores/mensajes_failure.dart` — —
  - `mensajeDeFailure()`:7

### errors

**core**

- `panel/src/app/core/errors/api-error.ts` — interface `ApiFailure`, interface `HttpErrorLike`
  - `isHttpError()`:17, `codeOf()`:25, `secondsOf()`:30, `toApiFailure()`:35

### explorar

**-**

- `app/lib/features/explorar/explorar.dart` — —
- `app/lib/features/explorar/explorar_providers.dart` — —

**data**

- `app/lib/features/explorar/data/explorar_repository_api.dart` — class `ExplorarRepositoryApi`
  - `cargar()`:17, `explorarDesdeJson()`:31, `tecnicoDesdeJson()`:48
- `app/lib/features/explorar/data/explorar_repository_simulado.dart` — class `ExplorarRepositorySimulado`
  - `cargar()`:42, `entra()`:43

**domain**

- `app/lib/features/explorar/domain/explorar.dart` — enum `FiltroExplorar`, class `ServicioPopular`, class `IdeaExplorar`, class `TecnicoDestacado`, class `FotoTrabajo`, class `Explorar`, class `ExplorarRepository`
  - `deOficio()`:18

**presentation**

- `app/lib/features/explorar/presentation/explorar_controller.dart` — class `VistaExplorar`
- `app/lib/features/explorar/presentation/explorar_screen.dart` — class `ExplorarScreen`
  - `build()`:17

### home

**-**

- `panel/src/app/features/home/home.routes.ts` — —

**pages**

- `panel/src/app/features/home/pages/home-page.component.ts` — class `HomePageComponent`

### i18n

**core**

- `panel/src/app/core/i18n/texts.ts` — —
  - `pickCatalog()`:5, `format()`:16

### inicio

**-**

- `app/lib/features/inicio/inicio.dart` — —
- `app/lib/features/inicio/inicio_providers.dart` — class `ZonaRevision`
  - `build()`:68, `avanzar()`:70
- `app/lib/features/inicio/zona_providers.dart` — class `EstadoZona`, class `ZonaSinElegir`, class `ZonaPideCodigoPostal`, class `ZonaPorUbicacion`, class `ZonaPorCodigoPostal`, class `ZonaController`
  - `build()`:40, `usarCodigoPostal()`:60

**data**

- `app/lib/features/inicio/data/colonia_mapper.dart` — class `ColoniaMapper`
  - `desdeContrato()`:7
- `app/lib/features/inicio/data/colonias_repository_http.dart` — class `ColoniasRepositoryHttp`
  - `enPunto()`:26
- `app/lib/features/inicio/data/colonias_repository_simulado.dart` — class `ColoniasRepositorySimulado`
  - `enPunto()`:11
- `app/lib/features/inicio/data/lista_espera_repository_http.dart` — class `ListaEsperaRepositoryHttp`
  - `registrar()`:23
- `app/lib/features/inicio/data/ubicacion_geolocator_repository.dart` — class `UbicacionGeolocatorRepository`
  - `permisoConcedido()`:19, `obtenerUnaVez()`:30, `abrirAjustes()`:76
- `app/lib/features/inicio/data/zona_local_repository.dart` — class `ZonaLocalRepository`
  - `leer()`:17, `guardar()`:28, `borrarZonaLocal()`:36
- `app/lib/features/inicio/data/zona_mapper.dart` — class `ZonaMapper`
  - `zonaDesdeContrato()`:8, `registroDesdeContrato()`:22
- `app/lib/features/inicio/data/zona_repository_api.dart` — class `ZonaRepositoryApi`
  - `porCodigoPostal()`:41
- `app/lib/features/inicio/data/zonas_repository_simulado.dart` — class `ZonasRepositorySimulado`, class `ListaEsperaRepositorySimulado`
  - `porCodigoPostal()`:16, `registrar()`:44

**domain**

- `app/lib/features/inicio/domain/colonia.dart` — class `Colonia`, class `ResultadoColonia`
- `app/lib/features/inicio/domain/colonias_repository.dart` — class `ColoniasRepository`
- `app/lib/features/inicio/domain/punto_mapa.dart` — class `PuntoMapa`
  - `toString()`:28
- `app/lib/features/inicio/domain/ubicacion_repository.dart` — class `ResultadoUbicacion`, class `Concedida`, class `Denegada`, class `DenegadaParaSiempre`, class `ServicioDesactivado`, class `UbicacionRepository`
  - `toString()`:26
- `app/lib/features/inicio/domain/ubicar_con_aviso.dart` — —
  - `ubicarSiHayPermiso()`:24
- `app/lib/features/inicio/domain/zona.dart` — class `ResultadoZona`, class `RegistroListaEspera`
  - `esCodigoPostalValido()`:35, `esMunicipioValido()`:40
- `app/lib/features/inicio/domain/zonas_repository.dart` — class `ZonasRepository`, class `ListaEsperaRepository`

**presentation**

- `app/lib/features/inicio/presentation/colonia_controller.dart` — class `EstadoColonia`, class `ColoniaSinPedir`, class `ColoniaConsultando`, class `ColoniaEncontrada`, class `ColoniaFueraDeCobertura`, class `ColoniaSinUbicacion`, class `ColoniaConError`, class `ColoniaController`
  - `build()`:46
- `app/lib/features/inicio/presentation/inicio_screen.dart` — class `InicioScreen`, class `_TarjetaColonia`, class `_BarraBusqueda`
  - `build()`:28, `build()`:71, `consultar()`:74, `build()`:173
- `app/lib/features/inicio/presentation/lista_espera_controller.dart` — class `EstadoListaEspera`, class `ListaSinEnviar`, class `ListaEnviando`, class `ListaRegistrada`, class `ListaMunicipioRechazado`, class `ListaConFalla`, class `ListaEsperaController`
  - `build()`:40, `registrar()`:42
- `app/lib/features/inicio/presentation/mapa/boton_mi_ubicacion.dart` — class `BotonMiUbicacion`
  - `build()`:25, `FloatingActionButton()`:45
- `app/lib/features/inicio/presentation/mapa/mapa_con_pines.dart` — class `MapaConPines`, class `_MapaConPinesState`, class `_CamaraGoogleMap`
  - `didUpdateWidget()`:37, `build()`:45, `moverA()`:71
- `app/lib/features/inicio/presentation/mapa/marcadores.dart` — —
  - `construirMarcadores()`:16
- `app/lib/features/inicio/presentation/mapa/mi_ubicacion_controller.dart` — class `CamaraMapa`, enum `AvisoUbicacion`, class `MiUbicacionController`
  - `build()`:49, `abrirAjustes()`:82
- `app/lib/features/inicio/presentation/spike/mapa_spike_screen.dart` — class `MapaSpikeScreen`, class `_MapaSpikeScreenState`
  - `build()`:30, `Scaffold()`:31
- `app/lib/features/inicio/presentation/spike/pines_de_prueba.dart` — —
  - `pinesDePrueba()`:28
- `app/lib/features/inicio/presentation/zona/busqueda_de_zona_controller.dart` — class `EstadoBusquedaZona`, class `ZonaSinBuscar`, class `ZonaBuscando`, class `ZonaConColonias`, class `ZonaSinCobertura`, class `ZonaConFalla`, class `BusquedaDeZonaController`
  - `build()`:48, `porCodigoPostal()`:50, `porUbicacion()`:60, `reintentar()`:72, `elegir()`:74, `cambiar()`:82, `reiniciar()`:91, `intento()`:98
- `app/lib/features/inicio/presentation/zona/hoja_de_zona.dart` — class `_HojaDeZona`, class `_EstadoHojaDeZona`
  - `elegirZonaEnHoja()`:13, `build()`:64
- `app/lib/features/inicio/presentation/zona/paso_de_zona.dart` — class `PasoDeZona`
  - `build()`:37
- `app/lib/features/inicio/presentation/zona/selector_de_zona.dart` — class `SelectorDeZona`, class `_SelectorDeZonaState`
  - `dispose()`:51, `build()`:75
- `app/lib/features/inicio/presentation/zona/sin_cobertura.dart` — class `SinCobertura`, class `_EstadoSinCobertura`
  - `dispose()`:28, `build()`:45
- `app/lib/features/inicio/presentation/zona/texto_de_error_de_zona.dart` — —
  - `textoDeErrorDeZona()`:7

### l10n

**-**

- `app/lib/l10n/generado/app_localizations.dart` — class `AppLocalizations`, class `_AppLocalizationsDelegate`
  - `of()`:70, `load()`:7259, `isSupported()`:7264, `shouldReload()`:7268, `lookupAppLocalizations()`:7271
- `app/lib/l10n/generado/app_localizations_en.dart` — class `AppLocalizationsEn`
  - `tecnicoCopia()`:22, `tecnicoCalificacion()`:30, `tecnicoAnios()`:35, `tecnicoRadio()`:49, `tecnicoLlega()`:61, `tecnicoNoLlega()`:66, `tecnicoAniosCifra()`:80, `tecnicoServiciosResumen()`:94, `tecnicoDesde()`:108, `citaMonto()`:139, `citaTope()`:144, `solicitudVenceEnHoras()`:200, `solicitudVenceEl()`:211, `busquedaContador()`:231, `busquedaBuscamos()`:248, `busquedaSinResultadosOficio()`:265, `busquedaTotal()`:286, `busquedaEspera()`:304, `busquedaCalificacion()`:309, `busquedaDistancia()`:314, `busquedaVerificado()`:319, `entradaAceptoAviso()`:590, `entradaCodigoEnviadoA()`:653, `entradaReenviarEn()`:667, `solicitudPasoDeTotal()`:770 …
- `app/lib/l10n/generado/app_localizations_es.dart` — class `AppLocalizationsEs`
  - `tecnicoCopia()`:22, `tecnicoCalificacion()`:30, `tecnicoAnios()`:35, `tecnicoRadio()`:49, `tecnicoLlega()`:61, `tecnicoNoLlega()`:66, `tecnicoAniosCifra()`:80, `tecnicoServiciosResumen()`:94, `tecnicoDesde()`:108, `citaMonto()`:139, `citaTope()`:144, `solicitudVenceEnHoras()`:200, `solicitudVenceEl()`:211, `busquedaContador()`:231, `busquedaBuscamos()`:248, `busquedaSinResultadosOficio()`:266, `busquedaTotal()`:287, `busquedaEspera()`:305, `busquedaCalificacion()`:310, `busquedaDistancia()`:315, `busquedaVerificado()`:320, `entradaAceptoAviso()`:591, `entradaCodigoEnviadoA()`:656, `entradaReenviarEn()`:670, `solicitudPasoDeTotal()`:774 …

### layout

**core**

- `panel/src/app/core/layout/app-shell.component.ts` — class `AppShellComponent`
  - `logout()`:38
- `panel/src/app/core/layout/menu.ts` — interface `MenuItem`
  - `menuFor()`:21

### locale

**-**

- `panel/src/locale/en.ts` — —
- `panel/src/locale/es.ts` — type `Catalog`

### maqueta

**-**

- `app/lib/features/maqueta/actividad_real.dart` — class `MensajeDeServicio`, class `AvisoDeMensajes`, class `ErrorDeSolicitudes`, class `PieDeActividad`, class `AlLlegarAlFinal`
  - `tarjetaReal()`:25, `build()`:164, `build()`:222, `build()`:246, `build()`:282, `build()`:314
- `app/lib/features/maqueta/agenda_real.dart` — class `AgendaReal`
  - `build()`:49
- `app/lib/features/maqueta/ampliar_real.dart` — class `AmpliarSolicitudReal`, enum `_Paso`, class `_AmpliarState`
  - `build()`:50
- `app/lib/features/maqueta/anim_k.dart` — class `Pulsa`, class `_PulsaState`, class `Aparece`, class `_ApareceState`, class `TransicionKnock`, class `EntradaK`, class `_EntradaKState`, class `FundidoK`, class `_FundidoKState`, class `ShimmerK`, class `_ShimmerKState`, class `BoneK`, class `EsqueletoLista`, class `CargaInicial`, class `_CargaInicialState`, class `PulsoInsignia`, class `_PulsoInsigniaState`, class `EsqueletoReputacion`
  - `sinMovimiento()`:20, `hapticoLigero()`:25, `hapticoExito()`:27, `hapticoSeleccion()`:29, `build()`:55, `Listener()`:57, `didChangeDependencies()`:90, `dispose()`:109, `build()`:116, `FadeTransition()`:118, `escalona()`:133, `buildTransitions()`:176, `didUpdateWidget()`:248, `dispose()`:254, `build()`:260, `didChangeDependencies()`:285, `dispose()`:296, `build()`:302, `estiloHojaK()`:308, `didChangeDependencies()`:345, `dispose()`:358, `build()`:364, `AnimatedBuilder()`:368, `build()`:401, `build()`:420 …
- `app/lib/features/maqueta/asistente_real.dart` — class `NotaIaDeEjemplo`, class `RAsistente`, class `_Pantalla`, class `AsistenteChatReal`, class `_ChatState`, class `ResumenReal`, class `BorradorReal`, class `_BorradorEditable`, class `_BorradorState`, class `RangoReal`, class `BitacoraReal`, class `_BitacoraEditable`, class `_BitacoraState`
  - `build()`:38, `mensajeDelAsistente()`:55, `resumen()`:65, `borrador()`:67, `rango()`:69, `bitacora()`:72, `rutasAsistente()`:79, `build()`:120, `dispose()`:198, `build()`:270, `build()`:330, `build()`:364, `dispose()`:412, `build()`:420, `build()`:468, `build()`:513, `dispose()`:550, `build()`:598
- `app/lib/features/maqueta/avisos_reales.dart` — class `AvisosReales`, class `_Fila`, class `PreferenciasDeAvisosReales`, class `ContadorDeAvisos`
  - `destinoDeAvisoEnBandeja()`:75, `iconoDeAvisoEnBandeja()`:87, `build()`:126, `build()`:203, `build()`:249, `build()`:334
- `app/lib/features/maqueta/bandeja_trabajo_real.dart` — class `TarjetaDeCotizacionPropia`, class `SolicitudesNuevasReal`, class `_TarjetaDeSolicitud`, class `_TarjetaDeSolicitudState`, class `_ConsejoDeRespuesta`, class `_ConsejoDeRespuestaState`, class `_AvisoDeColonia`, class `CotizacionesEnviadasReal`
  - `precioDeCotizacion()`:15, `build()`:30, `textosDeLista()`:56, `textoDeError()`:64, `titulo()`:68, `filas()`:83, `hayMas()`:91, `reintentar()`:94, `cargarMas()`:98, `build()`:177, `haceRecibida()`:255, `build()`:274, `build()`:313, `textosDeLista()`:322, `textoDeError()`:330, `filas()`:338, `hayMas()`:343, `reintentar()`:346, `cargarMas()`:350
- `app/lib/features/maqueta/bloqueo_de_chat_real.dart` — class `_Confirmacion`, class `_ConfirmacionState`, class `BloqueadosDesdeChatReales`, class `_FilaDeChat`, class `_FilaDeChatState`
  - `textoDeErrorDeChat()`:19, `bloquearDesdeChat()`:36, `build()`:125, `textosDeLista()`:154, `filas()`:166, `hayMas()`:172, `reintentar()`:175, `cargarMas()`:179, `build()`:217
- `app/lib/features/maqueta/bloqueos_reales.dart` — class `PersonasBloqueadasReales`, class `_FilaBloqueada`, class `DesbloquearReal`, class `_DesbloquearRealState`, class `BloquearReal`, class `_ConfirmarBloqueo`, class `_ConfirmarBloqueoState`
  - `textosDeLista()`:30, `filas()`:42, `hayMas()`:47, `reintentar()`:50, `cargarMas()`:54, `build()`:64, `build()`:121, `build()`:148, `build()`:261
- `app/lib/features/maqueta/boton_conversacion.dart` — class `BotonConversacion`, class `_BotonConversacionState`
  - `build()`:83
- `app/lib/features/maqueta/busqueda_real.dart` — class `BusquedaReal`, class `_BusquedaRealState`, class `_SinZona`, class `_Error`, class `_Sugerencias`, class `_Resultados`, class `_Experto`
  - `initState()`:57, `dispose()`:63, `build()`:90, `stack()`:145, `build()`:164, `build()`:180, `build()`:198, `build()`:245, `stack()`:276, `build()`:348
- `app/lib/features/maqueta/campo_buscar.dart` — class `CampoBuscarK`
  - `build()`:18
- `app/lib/features/maqueta/carga_k.dart` — enum `TipoCarga`, class `CargaK`, class `MensajesRotativos`, class `_MensajesRotativosState`, class `ExitoK`, class `_ExitoKState`
  - `build()`:76, `initState()`:122, `dispose()`:132, `build()`:138, `exitoRapido()`:182, `initState()`:219, `build()`:225
- `app/lib/features/maqueta/casa_y_auto_real.dart` — class `CasaYAutoReal`, class `_Fila`, class `_Formulario`, class `_FormularioState`
  - `build()`:20, `stack()`:23, `build()`:74, `Semantics()`:76, `nombreDeTipo()`:126, `textoDeErrorCasa()`:135, `abrirFormulario()`:190, `dispose()`:219, `build()`:257, `abrirHistorial()`:316, `hoja()`:328, `cargar()`:329
- `app/lib/features/maqueta/cobertura.dart` — class `PantallaFueraDeCobertura`
  - `build()`:52, `mostrarFueraDeCobertura()`:139, `hoja()`:143
- `app/lib/features/maqueta/confianza_real.dart` — class `ConfianzaReal`, class `_Tarjeta`, class `GuardarTecnicoReal`, class `_GuardarTecnicoState`
  - `idDeTecnicoReal()`:15, `build()`:33, `stack()`:36, `build()`:73, `build()`:140
- `app/lib/features/maqueta/conversacion_real.dart` — class `ConversacionReal`, class `_ConversacionRealState`, class `_Burbuja`, class `_Encabezado`
  - `initState()`:60, `didChangeAppLifecycleState()`:93, `dispose()`:127, `build()`:141, `LayoutBuilder()`:207, `NotificationListener()`:280, `hoja()`:360, `abrir()`:436, `PopupMenuButton()`:483, `build()`:515, `build()`:581
- `app/lib/features/maqueta/conversaciones_reales.dart` — class `ConversacionesReales`, class `_ConversacionesRealesState`, class `_Fila`
  - `initState()`:26, `dispose()`:71, `build()`:78, `build()`:129
- `app/lib/features/maqueta/cotizar_real.dart` — class `CotizarReal`, class `_Detalle`, class `_Envio`, class `_EnvioState`, class `_ReferenciaDeMercado`, class `_BorradorUsado`
  - `build()`:29, `build()`:57, `dispose()`:135, `build()`:213, `build()`:381, `build()`:442
- `app/lib/features/maqueta/datos.dart` — class `Cat`, class `CatalogoDeOficios`, class `Review`, class `Prov`
  - `registrar()`:59, `limpiarDinamicos()`:64, `clear()`:73, `remove()`:79, `iconoDeOficio()`:83, `guessCat()`:207, `longDate()`:689, `money()`:692, `nowH()`:702, `initials()`:707
- `app/lib/features/maqueta/datos_reales.dart` — class `AlDesmontar`, class `_AlDesmontarState`, class `ColoniaYGuardarReal`, class `_Formulario`, class `_FormularioState`
  - `dispose()`:35, `build()`:41, `build()`:73, `initState()`:115, `dispose()`:121, `build()`:217
- `app/lib/features/maqueta/dejar_de_ser_tecnico_real.dart` — class `DejarDeSerTecnicoReal`, class `_DejarDeSerTecnicoRealState`
  - `dispose()`:32, `build()`:63
- `app/lib/features/maqueta/detalle_oficio_real.dart` — class `FrasesDelOficio`
  - `build()`:31, `pedirOficioNuevo()`:70
- `app/lib/features/maqueta/direcciones_reales.dart` — class `DireccionesReales`, class `DireccionAlPedirReal`, class `_FormularioDireccion`, class `_FormularioState`, class `_Eliminar`, class `_EliminarState`
  - `build()`:60, `build()`:123, `PantallaSensible()`:129, `editarDireccion()`:156, `dispose()`:192, `build()`:242, `build()`:326
- `app/lib/features/maqueta/disponible_hoy_real.dart` — class `DisponibleHoyReal`, class `_DisponibleHoyState`
  - `build()`:44
- `app/lib/features/maqueta/eliminar_real.dart` — class `PendientesReales`, class `EliminarCuentaReal`, class `_EliminarCuentaRealState`, class `AvisoDeEliminacionReal`, class `EliminadaReal`
  - `build()`:26, `dispose()`:92, `build()`:173, `build()`:275, `build()`:304, `BtnK()`:340
- `app/lib/features/maqueta/en_dict.dart` — —
- `app/lib/features/maqueta/entrada_maqueta.dart` — class `EntradaMaqueta`, class `_EntradaState`
  - `initState()`:76, `dispose()`:82, `build()`:348, `head()`:357
- `app/lib/features/maqueta/enviar_verificacion_real.dart` — class `EnviarVerificacionReal`, class `_BotonVolver`, class `_PasoConsentimiento`, class `_ConsentimientoState`
  - `build()`:23, `build()`:54, `dispose()`:76, `build()`:95
- `app/lib/features/maqueta/envio_de_visita.dart` — mixin `EnvioDeVisita`, class `ErrorDeCargaDeVisita`
  - `build()`:60
- `app/lib/features/maqueta/estado.dart` — class `Quote`, class `Adjust`, class `Resched`, class `Job`, enum `CargaReal`, class `Msg`, class `Notif`, class `Contacto`, class `Casa`, class `Solicitud`, class `AsisMsg`, class `Asis`, class `UserData`, class `MaquetaEstado`, class `AvisoToast`
  - `qTope()`:47, `fijarOficios()`:269, `fijarSolicitudesReales()`:285, `refresh()`:293, `cargarTelefono()`:301, `guardarTelefono()`:307, `olvidarTelefono()`:313, `dispose()`:319, `after()`:330, `toast()`:341, `job()`:345, `notif()`:355, `results()`:365, `convIds()`:384, `accepted()`:388, `toggleSave()`:393, `openChat()`:398, `sendMsg()`:403, `block()`:426, `unblock()`:431, `startReq()`:437, `sendReq()`:456, `agregarSolicitudReal()`:497, `startClientQuotes()`:503, `reach()`:514 …
- `app/lib/features/maqueta/explorar_maqueta.dart` — class `ExplorarMaqueta`
  - `build()`:29
- `app/lib/features/maqueta/explorar_real.dart` — class `ExplorarReal`, class `_SinTrabajos`, class `_Aviso`, class `_Seccion`, class `_Fila`, class `_Servicio`, class `_Fotos`, class `_Tecnico`
  - `fechaDeCopia()`:19, `dos()`:20, `build()`:39, `reintentar()`:42, `build()`:119, `build()`:135, `build()`:154, `build()`:174, `build()`:192, `build()`:279, `tarjeta()`:281, `build()`:357
- `app/lib/features/maqueta/fachada_maqueta.dart` — class `PantallasMaqueta`, class `_SoloSinServidor`, class `_Desvio`, class `_DesvioState`, class `_DesvioDelAsistente`, class `_DesvioDelAsistenteState`, class `_TerminosEnLaLanding`, class `_TerminosEnLaLandingState`, class `ShellMaqueta`, class `RaizMaqueta`, class `_PuenteDeDatos`, class `_PuenteDeDatosState`
  - `previa()`:58, `entrada()`:59, `inicio()`:60, `explorar()`:61, `actividad()`:62, `trabajo()`:63, `cuenta()`:64, `olvidarCuenta()`:68, `conversacion()`:83, `configuracion()`:85, `rutaMaqueta()`:89, `Consumer()`:113, `build()`:324, `initState()`:340, `build()`:348, `initState()`:363, `build()`:372, `initState()`:385, `build()`:399, `build()`:443, `ListenableBuilder()`:446, `preparar()`:481, `conTransiciones()`:488, `envolver()`:496, `initState()`:519 …
- `app/lib/features/maqueta/falla_de_lista.dart` — —
  - `textoDeFallaDeLista()`:6
- `app/lib/features/maqueta/foto_de_trabajo.dart` — class `FotoDeTrabajoVista`
  - `build()`:24, `hueco()`:27, `verFotoDeTrabajo()`:69
- `app/lib/features/maqueta/globo_real.dart` — class `GloboReal`, class `AvisoCanalCaido`
  - `build()`:23, `GloboConversaciones()`:28, `build()`:49
- `app/lib/features/maqueta/horarios_reales.dart` — class `HorariosSegunSesion`, class `HorariosReales`
  - `build()`:21, `build()`:51
- `app/lib/features/maqueta/inicio_maqueta.dart` — class `InicioMaqueta`, class `_InicioMaquetaState`, class `_PuntoDeAvisos`
  - `marcadoresDeAgendaReal()`:86, `initState()`:252, `dispose()`:285, `build()`:351, `MaqBuilder()`:393, `Scaffold()`:500, `build()`:1015
- `app/lib/features/maqueta/lista_paginada_real.dart` — class `ListaPaginadaReal`, typedef `TextosDeLista`
  - `titulo()`:24, `textoDeError()`:27, `build()`:33
- `app/lib/features/maqueta/lista_tecnicos_reales.dart` — class `ListaTecnicosReales`, class `_ListaTecnicosRealesState`, class `_TarjetaTecnico`
  - `build()`:55, `build()`:158
- `app/lib/features/maqueta/llegada_real.dart` — class `LlegadaReal`, class `_LlegadaRealState`, class `_BitacoraDelTrabajo`
  - `initState()`:34, `dispose()`:42, `build()`:49, `build()`:215
- `app/lib/features/maqueta/mapa_google.dart` — class `MarcadorAgenda`, class `ControlMapaGoogle`, class `MapaGoogleKnock`, class `_MapaGoogleState`, class `ControlesMapaGoogle`
  - `posicionDeMundo()`:43, `posicionDeExperto()`:53, `vista()`:94, `acercar()`:106, `alejar()`:107, `marcarUbicacion()`:121, `moverA()`:128, `ir()`:138, `ajustar()`:141, `radioDeZonaAproximada()`:166, `dibujarPuntoYo()`:173, `zonaDeUbicacion()`:192, `consultaDeVista()`:215, `grados()`:216, `estiloDelMapa()`:245, `colorDeOficio()`:261, `dibujarPin()`:275, `initState()`:414, `dispose()`:427, `build()`:616, `ListenableBuilder()`:633, `build()`:674, `b()`:694, `ListenableBuilder()`:711
- `app/lib/features/maqueta/mapa_tecnicos_real.dart` — class `EstadoDelMapaReal`
  - `build()`:35, `abrirTecnicoDelMapa()`:77
- `app/lib/features/maqueta/mi_perfil_real.dart` — class `MiPerfilReal`, class `_Formulario`, class `_FormularioState`
  - `build()`:38, `dispose()`:90, `build()`:191, `alCambiar()`:195
- `app/lib/features/maqueta/nav.dart` — class `RM`
  - `experto()`:25, `opiniones()`:26, `enviada()`:29, `comparar()`:30, `visita()`:31, `cita()`:32, `calificar()`:33, `reportar()`:34, `bloquear()`:36, `compartir()`:37, `chat()`:39, `ayuda()`:51, `hayCuenta()`:55, `abrirAvisoDePrivacidad()`:89, `abrirTerminos()`:94, `pedirCuenta()`:99, `registrarIrA()`:108, `elegirFotos()`:118
- `app/lib/features/maqueta/numero_real.dart` — enum `_Paso`, class `HojaDeNumeroReal`, class `_HojaDeNumeroState`
  - `dispose()`:41, `build()`:126
- `app/lib/features/maqueta/oficios_reales.dart` — class `EstadoDeOficios`, class `AvisoOficios`
  - `build()`:12, `build()`:37
- `app/lib/features/maqueta/opiniones_reales.dart` — class `_EstadoDeOpiniones`, class `_Resumen`, class `_Tarjeta`, class `OpinionesReales`, class `MisOpinionesReales`, class `_HojaDeRespuesta`, class `_HojaDeRespuestaState`, class `PerfilTecnicoReal`, class `CalificarReal`, class `_CalificarRealState`
  - `build()`:33, `aviso()`:37, `build()`:67, `build()`:94, `build()`:137, `build()`:169, `dispose()`:241, `build()`:275, `build()`:317, `BtnK()`:374, `dispose()`:410, `build()`:487
- `app/lib/features/maqueta/pantalla_segun_sesion.dart` — class `PantallaSegunSesion`
  - `build()`:22
- `app/lib/features/maqueta/pantallas_actividad.dart` — class `Marca`, class `BarraMarcaK`, class `PgTab`, class `ActividadMaqueta`, class `MensajesScreen`, class `ChatScreen`, class `_ChatScreenState`, class `VisitaMaqueta`, class `CitaScreen`, class `CalificarScreen`, class `_CalificarScreenState`, class `BloquearScreen`, class `ReportarScreen`, class `_ReportarScreenState`, class `CompartirScreen`, class `_CompartirScreenState`
  - `build()`:40, `build()`:64, `build()`:129, `build()`:173, `MaqBuilder()`:175, `tarjeta()`:185, `msgFab()`:261, `Positioned()`:262, `GloboConversaciones()`:272, `jobCard()`:285, `marcoDeTarjeta()`:446, `jobChat()`:493, `adjustCard()`:545, `build()`:605, `InkWell()`:646, `initState()`:732, `dispose()`:747, `build()`:818, `reprogBlock()`:1254, `BtnK()`:1262, `reprogSheet()`:1271, `cancelBlock()`:1360, `cancelSheet()`:1368, `build()`:1418, `VisitaRealGate()`:1422 …
- `app/lib/features/maqueta/pantallas_buscar.dart` — class `BuscarScreen`, class `_BuscarScreenState`, class `PerfilScreen`, class `_PerfilScreenState`, class `OpinionesScreen`, class `_OpinionesScreenState`, class `AsistenteScreen`, class `_AsistenteScreenState`
  - `provCard()`:28, `CardK()`:30, `initState()`:92, `dispose()`:98, `build()`:162, `reviewW()`:403, `build()`:510, `PerfilTecnicoReal()`:515, `build()`:985, `initState()`:1169, `dispose()`:1188, `build()`:1287, `composerK()`:1526, `quickK()`:1532, `burbujaK()`:1534
- `app/lib/features/maqueta/pantallas_cuenta.dart` — class `CuentaMaqueta`, class `_Gl`, class `MiCasaScreen`, class `ConfianzaScreen`, class `ConfigMaqueta`, class `AvisosConfigScreen`, class `AvisosScreen`, class `AvisoScreen`, class `TerminosScreen`, class `PrivacidadScreen`, class `Eliminar1Screen`, class `_Eliminar1State`, class `Eliminar2Screen`, class `_Eliminar2State`, class `EliminadoScreen`, class `AyudaScreen`, class `_AyudaState`, class `SinConexionScreen`, class `_SinConexionState`
  - `hoja()`:58, `build()`:93, `MaqBuilder()`:105, `build()`:409, `editarDatos()`:419, `FieldK()`:511, `BtnK()`:545, `AlDesmontar()`:559, `cambiarNumero()`:581, `e()`:601, `phone()`:602, `build()`:863, `build()`:929, `Pg()`:952, `CardK()`:972, `build()`:1017, `build()`:1148, `build()`:1213, `build()`:1396, `build()`:1470, `build()`:1533, `MaqBuilder()`:1535, `build()`:1667, `dispose()`:1789, `build()`:1795 …
- `app/lib/features/maqueta/pantallas_solicitud.dart` — class `SolicitarScreen`, class `_SolicitarScreenState`, class `EnviadaScreen`, class `CompararScreen`, class `_CompararScreenState`
  - `volverAPedir()`:68, `initState()`:121, `dispose()`:129, `build()`:188, `FieldK()`:507, `build()`:587, `step()`:593, `stateK0()`:710, `widenBlock()`:736, `initState()`:795, `dispose()`:820, `TextButton()`:1026, `FilledButton()`:1031, `build()`:1631, `CardK()`:1665, `BtnK()`:1785
- `app/lib/features/maqueta/pantallas_tecnico.dart` — class `Servicio`, class `TecRegistroScreen`, class `_TecRegistroState`, class `VerifScreen`, class `_VerifState`, class `PendienteScreen`, class `_PendienteState`, class `VerificadoScreen`, class `RechazadaScreen`, class `TrabajoMaqueta`, class `AgendaEnMapaBloque`, class `TecMensajesScreen`, class `TecChatScreen`, class `_TecChatState`
  - `registrarRutasTecnico()`:44, `dispose()`:162, `clean()`:242, `advErrors()`:244, `initState()`:293, `dispose()`:300, `build()`:549, `openVerif()`:940, `privacyCard()`:961, `BtnK()`:1142, `build()`:1167, `initState()`:1299, `dispose()`:1305, `build()`:1311, `build()`:1454, `build()`:1543, `visitCard()`:1637, `BtnK()`:1705, `reqCard()`:1800, `workFab()`:1851, `Positioned()`:1858, `build()`:1920, `verifRow()`:1932, `build()`:2235, `build()`:2335 …
- `app/lib/features/maqueta/pantallas_tecnico2.dart` — class `CotizarScreen`, class `_CotizarState`, class `IniciarScreen`, class `_IniciarState`, class `CerrarScreen`, class `_CerrarState`, class `PerfilEditarScreen`, class `_PerfilEditarState`, class `ReputacionScreen`, class `_ReputacionState`
  - `dispose()`:41, `doSend()`:56, `build()`:67, `upd()`:105, `seg()`:110, `BtnK()`:281, `FieldK()`:369, `dispose()`:477, `build()`:483, `Pg()`:487, `check()`:573, `dispose()`:669, `build()`:731, `BtnK()`:855, `initState()`:905, `dispose()`:925, `build()`:990, `dispose()`:1206, `build()`:1212
- `app/lib/features/maqueta/pasos_de_verificacion.dart` — class `PasoDeCaptura`, class `PasoDeRevision`, class `_Miniaturas`, class `_Miniatura`, class `_MiniaturaState`
  - `build()`:17, `build()`:53, `build()`:85, `didUpdateWidget()`:123, `dispose()`:131, `build()`:137
- `app/lib/features/maqueta/perfil_publico_real.dart` — class `PerfilPublicoReal`, class `_Resumen`, class `_Colonia`, class `_ColoniaState`, class `_Servicios`, class `_Fotos`
  - `build()`:57, `build()`:81, `build()`:188, `FutureBuilder()`:190, `build()`:230, `FoldK()`:234, `build()`:300
- `app/lib/features/maqueta/permiso_fotos_real.dart` — class `BotonPermisoFotosReal`, class `_HojaPermisoFotos`, class `PermisoFotosReal`, class `_PermisoFotosState`
  - `build()`:19, `build()`:37, `build()`:75
- `app/lib/features/maqueta/precio_de_visita_real.dart` — class `PrecioDeVisitaReal`, class `_TarjetaPorDecidir`, class `_TarjetaPorDecidirState`
  - `build()`:22, `NoteK()`:78, `build()`:159
- `app/lib/features/maqueta/precio_tecnico_real.dart` — class `PrecioTecnicoReal`, class `_HojaCotizacionFinal`, class `_FinalState`, class `_HojaAjuste`, class `_AjusteState`
  - `build()`:22, `stack()`:24, `dispose()`:60, `build()`:84, `dispose()`:134, `build()`:163
- `app/lib/features/maqueta/privacidad_real.dart` — class `ExportacionReal`, class `ConsentimientosReales`, class `_FilaConsentimiento`
  - `build()`:21, `pedir()`:52, `fechaDeCuenta()`:84, `build()`:115, `build()`:159
- `app/lib/features/maqueta/reportar_respuesta_real.dart` — class `BotonReportarRespuesta`, class `_HojaDeReporte`, class `_HojaDeReporteState`
  - `build()`:28, `dispose()`:69, `build()`:108
- `app/lib/features/maqueta/reportes_reales.dart` — class `ReportarReal`, class `_Formulario`, class `_FormularioState`, class `MisReportesReales`, class `_TarjetaDeReporte`, class `_TarjetaDeReporteState`
  - `build()`:40, `soloTexto()`:42, `dispose()`:101, `build()`:137, `textosDeLista()`:196, `filas()`:208, `hayMas()`:214, `reintentar()`:217, `cargarMas()`:221, `dispose()`:241, `build()`:268
- `app/lib/features/maqueta/reputacion_real.dart` — class `ReputacionReal`
  - `build()`:12, `aviso()`:17
- `app/lib/features/maqueta/rutas_tecnico.dart` — class `RT`
  - `chat()`:9, `cotizar()`:10, `iniciar()`:11, `cerrar()`:12
- `app/lib/features/maqueta/servicios_reales.dart` — class `MisServiciosSegunSesion`, class `MisServiciosReales`, class `_MisServiciosState`, class `_FilaDeServicio`, class `FormularioDeServicio`, class `_FormularioState`, class `ServiciosDeTecnicoReal`
  - `build()`:28, `build()`:107, `stack()`:121, `build()`:194, `dispose()`:242, `build()`:286, `build()`:346
- `app/lib/features/maqueta/sesiones_reales.dart` — class `SesionesAbiertas`
  - `build()`:16, `GroupK()`:20, `BtnK()`:82, `haceTiempo()`:117
- `app/lib/features/maqueta/solicitudes_reales.dart` — —
  - `claveDeOficio()`:19, `estadoDeJob()`:33, `preferenciaDeSolicitud()`:47, `jobDeSolicitud()`:75, `cuandoDeCotizacion()`:103, `provDeTecnico()`:109, `quoteDeCotizacion()`:136, `textoDeErrorReal()`:156, `provDeVisita()`:181, `aplicarVisitaAlJob()`:209, `coloniaIdDeLaPersona()`:227, `crearSolicitudReal()`:249
- `app/lib/features/maqueta/sugerir_oficio_real.dart` — class `SugerirOficioReal`, class `_SugerirOficioRealState`
  - `build()`:109, `stack()`:119
- `app/lib/features/maqueta/sugerir_respuesta_real.dart` — class `SugerirRespuestaReal`, class `_SugerirState`
  - `contextoDeChatParaSugerir()`:22, `build()`:77
- `app/lib/features/maqueta/tecnico_estado.dart` — class `Cliente`, class `Cot`, class `Borrador`, class `Bitacora`, class `Req`, class `Visita`, class `Opinion`, class `Trabajo`, class `AvisoT`, class `Yo`, class `TecEstado`
  - `cliente()`:18, `copy()`:89, `seed()`:261, `dl()`:262, `seedDemo()`:340, `req()`:419, `reqOfClient()`:420, `visita()`:421, `dayLabel()`:432, `verifLabel()`:441, `register()`:453, `defaultSvcs()`:497, `syncMe()`:513, `verifSkip()`:589, `verifSend()`:598, `startTicker()`:621, `dispose()`:663, `ensureThread()`:666, `workerMsgs()`:670, `t()`:682, `workerSay()`:709, `reject()`:734, `dayIndexFor()`:809, `norm()`:810, `summary0()`:825 …
- `app/lib/features/maqueta/terminar_servicio_real.dart` — class `TerminarServicioReal`, class `_TerminarState`
  - `dispose()`:45, `build()`:84
- `app/lib/features/maqueta/textos_de_verificacion.dart` — —
  - `nombreDeFoto()`:7, `textoDeRevision()`:13, `textoDeErrorDeEnvio()`:24
- `app/lib/features/maqueta/trabajo_real.dart` — class `TrabajoSegunSesion`, class `_TrabajoReal`, class `_TrabajoRealState`, class `_Encabezado`, class `_FilaDeVerificacion`, class `_Seccion`, class `_Contadores`, class `_TarjetaDeNivel`, class `_TarjetaVisita`, class `_TarjetaCotizacion`, class `_Terminadas`, class `_TerminadasState`
  - `build()`:32, `initState()`:52, `dispose()`:58, `build()`:82, `build()`:171, `build()`:230, `build()`:257, `build()`:282, `cuenta()`:290, `build()`:335, `GroupK()`:338, `build()`:363, `build()`:487, `build()`:558
- `app/lib/features/maqueta/ui.dart` — class `KC`, class `T`, enum `Bk`, class `BtnK`, class `LinkK`, class `CardK`, class `Pill`, class `NoteK`, class `Av`, class `Stars`, class `ChipK`, class `ChoiceK`, class `GroupK`, class `LiK`, class `FoldK`, class `_FoldKState`, class `Sw`, class `Prog`, class `FieldK`, class `PhoneCc`, class `PhotoTile`, class `AddPhoto`, class `Pg`, class `MaqBuilder`, class `AvisosHost`, class `_AvisosHostState`
  - `tr()`:44, `hit()`:47, `kc()`:114, `build()`:151, `h1()`:165, `h2()`:168, `h3()`:170, `bT()`:172, `tT()`:174, `sMut()`:177, `mutT()`:187, `labT()`:190, `fechaLegible()`:194, `stack()`:212, `rowW()`:223, `icn()`:238, `build()`:322, `build()`:418, `build()`:451, `build()`:509, `build()`:560, `rich()`:590, `build()`:646, `build()`:715, `rateW()`:736 …
- `app/lib/features/maqueta/usar_texto_ia.dart` — enum `UsoDeTexto`, class `TextoDeIaEnSolicitud`, typedef `OrigenDeBorrador`, class `OrigenDelBorrador`, typedef `BorradorParaCotizar`, class `BorradorDeCotizar`
  - `combinarTextoDeIa()`:17, `preguntarReemplazarOAgregar()`:32, `hoja()`:34, `build()`:58, `usar()`:60, `olvidar()`:62, `build()`:74, `fijar()`:76, `build()`:94, `guardar()`:96, `olvidar()`:99
- `app/lib/features/maqueta/verificacion_real.dart` — class `EstadoDeVerificacionReal`, class `_EstadoState`
  - `etiquetaDeVerificacion()`:14, `initState()`:40, `dispose()`:48, `build()`:54
- `app/lib/features/maqueta/visita_acciones_reales.dart` — class `AccionesVisitaReal`, class `PropuestaDeFechaReal`, class `_PropuestaDeFechaRealState`, class `BotonNoTerminadoReal`, class `_HojaDeEnvio`, class `_HojaDeEnvioState`
  - `build()`:27, `build()`:110, `build()`:155, `hojaClienteAusente()`:166, `hojaCancelarVisita()`:228, `hojaReprogramarVisita()`:271, `elegida()`:279, `aTiempo()`:285, `dispose()`:407, `build()`:426
- `app/lib/features/maqueta/visita_contacto_real.dart` — class `ChatDeVisitaReal`, class `ContactoDeVisitaReal`, class `ComoLlegarReal`
  - `build()`:23, `build()`:47, `build()`:91, `BtnK()`:98
- `app/lib/features/maqueta/visita_real.dart` — class `VisitaRealGate`
  - `build()`:29, `textoDeMotivoDeCodigo()`:75

### mensajes

**-**

- `app/lib/features/mensajes/mensajes.dart` — —
- `app/lib/features/mensajes/mensajes_providers.dart` — —

**data**

- `app/lib/features/mensajes/data/canal_mensajes_signalr.dart` — class `CanalMensajesSignalR`
  - `unirse()`:71, `salir()`:89, `cerrar()`:102, `mensajeDelCanal()`:115, `totalDeNoLeidos()`:148
- `app/lib/features/mensajes/data/conversaciones_repository_api.dart` — class `ConversacionesRepositoryApi`
  - `consultar()`:24, `contador()`:44, `abrir()`:55, `detalle()`:73, `mensajes()`:100, `marcarLeido()`:119, `enviar()`:140

**domain**

- `app/lib/features/mensajes/domain/canal_mensajes.dart` — class `CanalMensajes`
- `app/lib/features/mensajes/domain/conversacion.dart` — class `Conversacion`, class `ContraparteConversacion`, class `UltimoMensaje`, class `ContadorDeNoLeidos`, class `ResumenConversaciones`
- `app/lib/features/mensajes/domain/conversacion_abierta.dart` — class `DetalleDeConversacion`, class `PaginaDeMensajes`, class `MensajeEnVivo`, class `LecturaDeConversacion`
- `app/lib/features/mensajes/domain/conversaciones_repository.dart` — class `ConversacionesRepository`
- `app/lib/features/mensajes/domain/envio_de_mensajes.dart` — class `EnvioDeMensajes`
- `app/lib/features/mensajes/domain/mensaje.dart` — class `Mensaje`, enum `MotivoTextoInvalido`, class `TextoDeMensaje`
  - `preparar()`:46, `validar()`:49
- `app/lib/features/mensajes/domain/mensajes_por_solicitud.dart` — class `MensajesDeSolicitud`
  - `mensajesPorSolicitud()`:25

**presentation**

- `app/lib/features/mensajes/presentation/campo_envio_mensaje.dart` — class `CampoEnvioMensaje`, class `_CampoEnvioMensajeState`, class `_MensajePropioVista`
  - `textoDeFallaDeEnvio()`:12, `initState()`:68, `didUpdateWidget()`:75, `dispose()`:102, `build()`:110, `build()`:167
- `app/lib/features/mensajes/presentation/conversacion_controller.dart` — class `EstadoDeConversacion`, class `_EnvioConHuella`, class `ConversacionController`
  - `enviar()`:74, `visible()`:121, `cargar()`:131, `releer()`:159, `cargarAnteriores()`:234, `canalConectado()`:278, `canalCaido()`:285, `limpiar()`:288, `dispose()`:358
- `app/lib/features/mensajes/presentation/conversaciones_controller.dart` — class `EstadoConversaciones`, class `ConversacionesController`
  - `reintentar()`:36, `cargarMas()`:67, `canalConectado()`:118, `canalDesconectado()`:122, `actualizarTotalDesdeServidor()`:136, `limpiar()`:149, `dispose()`:162
- `app/lib/features/mensajes/presentation/envio_mensajes_controller.dart` — enum `EstadoDeEnvio`, class `MensajePropio`, class `EstadoEnvioMensajes`, class `EnvioMensajesController`
  - `enviar()`:97, `reintentar()`:142, `descartar()`:181, `limpiar()`:222, `marcarCerrada()`:228, `dispose()`:303
- `app/lib/features/mensajes/presentation/globo_controller.dart` — class `EstadoGlobo`, class `GloboController`
  - `build()`:44, `reintentar()`:58, `actualizar()`:64
- `app/lib/features/mensajes/presentation/mensajes_por_solicitud_provider.dart` — —

### mi

**-**

- `app/lib/features/mi/mi.dart` — —
- `app/lib/features/mi/mi_providers.dart` — —

**data**

- `app/lib/features/mi/data/casa_y_auto_repository_api.dart` — class `CasaYAutoRepositoryApi`
  - `listar()`:19, `agregar()`:26, `editar()`:44, `quitar()`:64, `historial()`:76, `elementoDesdeJson()`:108, `paginaDesdeJson()`:134
- `app/lib/features/mi/data/casa_y_auto_repository_simulado.dart` — class `CasaYAutoRepositorySimulado`
  - `listar()`:15, `agregar()`:18, `editar()`:39, `quitar()`:60, `historial()`:67

**domain**

- `app/lib/features/mi/domain/casa_y_auto.dart` — enum `TipoElemento`, class `ElementoCasa`, class `TrabajoDelElemento`, class `PaginaHistorial`, enum `CampoElemento`, class `ReglasElemento`, class `CasaYAutoRepository`
  - `deClave()`:13, `anioMaximo()`:77, `validar()`:81

**presentation**

- `app/lib/features/mi/presentation/casa_y_auto_controller.dart` — class `CasaYAutoController`, class `HistorialElemento`
  - `build()`:12, `reintentar()`:16, `agregar()`:18, `editar()`:29, `quitar()`:44, `cargarMas()`:89

### notificaciones

**-**

- `app/lib/features/notificaciones/notificaciones_providers.dart` — —
  - `registroDispositivosReal()`:26, `overridesDeNotificaciones()`:43, `prepararNotificacionesDelSistema()`:73
- `app/lib/features/notificaciones/refresco_de_listas.dart` — —
  - `refrescarPorAviso()`:25

**core**

- `app/lib/core/notificaciones/aviso_en_segundo_plano.dart` — enum `ResultadoSegundoPlano`
- `app/lib/core/notificaciones/avisos_provider.dart` — class `PreferenciasAvisos`, class `AvisosNotifier`, class `ConversacionAbiertaNotifier`
  - `recibe()`:28, `build()`:33, `elegir()`:42, `build()`:67, `abrir()`:69, `cerrar()`:72
- `app/lib/core/notificaciones/carga_aviso.dart` — class `IdRecurso`, class `CargaAviso`
  - `desde()`:17, `toString()`:29, `desde()`:44, `toString()`:84
- `app/lib/core/notificaciones/carga_notificacion.dart` — enum `DestinoNotificacion`, class `CargaNotificacion`
  - `desde()`:39, `toString()`:83
- `app/lib/core/notificaciones/contenido_notificacion.dart` — enum `MotivoSensible`
  - `revisarTextoDeNotificacion()`:27, `esTextoSeguro()`:34
- `app/lib/core/notificaciones/destino_aviso.dart` — typedef `DestinoAviso`
  - `destinoDeAviso()`:13
- `app/lib/core/notificaciones/evento_aviso.dart` — enum `EventoAviso`
  - `ruta()`:46
- `app/lib/core/notificaciones/navegacion_notificaciones.dart` — —
  - `abrirPantallaDesdeNotificaciones()`:27, `contexto()`:28, `abrir()`:30, `mostrar()`:49
- `app/lib/core/notificaciones/notificaciones_locales.dart` — class `NotificacionLocal`, class `NotificacionesLocales`, class `NotificacionesLocalesNoDisponibles`
  - `toString()`:47, `mostrar()`:74, `cancelarTodas()`:77, `toqueInicial()`:83, `idDeCanal()`:91, `nombreDeCanal()`:94, `armarNotificacionLocal()`:107
- `app/lib/core/notificaciones/permiso_notificaciones.dart` — class `PermisoDeNotificaciones`, class `_PermisoDeNotificacionesState`
  - `initState()`:28, `build()`:55
- `app/lib/core/notificaciones/presentador_avisos.dart` — enum `DecisionAviso`, class `PresentadorAvisos`
  - `build()`:27, `recibir()`:32
- `app/lib/core/notificaciones/refresco_por_aviso.dart` — —
- `app/lib/core/notificaciones/registro_dispositivo_controller.dart` — class `EstadoRegistro`, class `SinRegistrar`, class `SinPermisoDeNotificaciones`, class `SinIdentificador`, class `RegistroFallido`, class `NotificacionesNoDisponibles`, class `Registrado`, class `RegistroDispositivoController`
  - `toString()`:50, `build()`:60, `alIniciarSesion()`:64, `alCerrarSesion()`:104
- `app/lib/core/notificaciones/registro_dispositivos.dart` — class `NotificacionesNoDisponiblesException`, class `RegistroDispositivosRepository`, class `RegistroDispositivosSimulado`
  - `toString()`:8, `registrar()`:36, `desregistrar()`:44
- `app/lib/core/notificaciones/registro_dispositivos_provider.dart` — —
- `app/lib/core/notificaciones/servicio_notificaciones.dart` — class `ServicioNotificaciones`, class `ServicioNotificacionesNoDisponible`
  - `obtenerIdentificador()`:39, `borrarIdentificador()`:42, `toqueInicial()`:48, `suscribirTema()`:54, `desuscribirTema()`:57
- `app/lib/core/notificaciones/temas_notificacion.dart` — class `TemasNotificacionController`
  - `build()`:36, `reconciliar()`:40, `desuscribirTodos()`:44
- `app/lib/core/notificaciones/texto_aviso.dart` — —

**data**

- `app/lib/features/notificaciones/data/notificaciones_locales_plugin.dart` — class `NotificacionesLocalesPlugin`
  - `detallesAndroidDe()`:12, `idDeEtiqueta()`:28, `iniciar()`:49, `mostrar()`:60, `cancelarTodas()`:86, `toqueInicial()`:95, `leerPayloadDeToque()`:106
- `app/lib/features/notificaciones/data/registro_dispositivos_api.dart` — class `RegistroDispositivosApi`
  - `registrar()`:30, `desregistrar()`:52
- `app/lib/features/notificaciones/data/segundo_plano_fcm.dart` — —
  - `textosDelTelefono()`:14, `manejarMensajeEnSegundoPlano()`:30
- `app/lib/features/notificaciones/data/servicio_notificaciones_fcm.dart` — class `FuenteFcm`, class `FuenteFcmFirebase`, class `ServicioNotificacionesFcm`, class `GestorPermisosFcm`
  - `token()`:55, `borrarToken()`:59, `inicial()`:67, `permiso()`:77, `pedirPermiso()`:82, `suscribirTema()`:87, `desuscribirTema()`:90, `abrirAjustes()`:95, `estadoDePermisoFcm()`:104, `obtenerIdentificador()`:131, `borrarIdentificador()`:141, `toqueInicial()`:148, `suscribirTema()`:155, `desuscribirTema()`:158, `estado()`:181, `pedir()`:187, `abrirAjustes()`:193

### oficios

**-**

- `app/lib/features/oficios/oficios.dart` — —
- `app/lib/features/oficios/oficios_providers.dart` — —

**data**

- `app/lib/features/oficios/data/detalle_oficio_repository_api.dart` — class `DetalleOficioRepositoryApi`
  - `detalle()`:16, `pedirOficio()`:34
- `app/lib/features/oficios/data/oficio_mapper.dart` — class `OficioMapper`
  - `listaDesdeContrato()`:13, `desdeContrato()`:21
- `app/lib/features/oficios/data/oficios_repository_api.dart` — class `OficiosRepositoryApi`
  - `listar()`:25, `observar()`:28
- `app/lib/features/oficios/data/oficios_repository_de_prueba.dart` — class `OficiosRepositoryDePrueba`
  - `listar()`:24
- `app/lib/features/oficios/data/oficios_repository_http.dart` — class `OficiosRepositoryHttp`
  - `listar()`:15

**domain**

- `app/lib/features/oficios/domain/detalle_oficio.dart` — class `DetalleOficio`, class `DetalleOficioRepository`
- `app/lib/features/oficios/domain/modalidad.dart` — class `Modalidad`
- `app/lib/features/oficios/domain/oficio.dart` — class `Oficio`
- `app/lib/features/oficios/domain/oficios_repository.dart` — class `OficiosRepository`
- `app/lib/features/oficios/domain/resultado_oficios.dart` — class `ResultadoOficios`, class `OficiosRepositoryConCache`

**presentation**

- `app/lib/features/oficios/presentation/detalle_oficio_controller.dart` — class `VistaDetalleOficio`, class `DetalleOficioController`
  - `build()`:30
- `app/lib/features/oficios/presentation/oficios_controller.dart` — class `OficiosSinConexion`, class `OficiosController`
  - `build()`:12, `fijar()`:14, `build()`:26, `reintentar()`:53
- `app/lib/features/oficios/presentation/oficios_screen.dart` — class `OficiosScreen`, class `_AvisoSinConexion`, class `_Cargando`, class `_Vacio`, class `_ConError`, class `_Lista`, class `_FilaOficio`
  - `build()`:19, `build()`:58, `build()`:83, `build()`:92, `build()`:104, `build()`:120, `build()`:136

### opiniones

**-**

- `app/lib/features/opiniones/opiniones.dart` — —
- `app/lib/features/opiniones/opiniones_providers.dart` — —

**data**

- `app/lib/features/opiniones/data/opiniones_repository_api.dart` — class `OpinionesRepositoryApi`
  - `listar()`:18, `calificar()`:35, `responder()`:68

**domain**

- `app/lib/features/opiniones/domain/opinion.dart` — class `PartesDeOpinion`, class `RespuestaDeOpinion`, class `Opinion`, class `ResumenDeOpiniones`, class `PaginaOpiniones`, class `NuevaOpinion`, class `OpinionCreada`, class `OpinionesRepository`

**presentation**

- `app/lib/features/opiniones/presentation/opiniones_controller.dart` — class `VistaOpiniones`, class `OpinionesController`
  - `build()`:40, `reintentar()`:56, `cursorDe()`:59, `pedirPagina()`:62, `unirPaginas()`:70

### panel

**-**

- `panel/src/app/app.routes.ts` — —
- `panel/src/app/app.ts` — class `App`
- `panel/src/main.ts` — —

**shared**

- `panel/src/app/shared/bad-number.directive.ts` — class `BadNumberDirective`
  - `validate()`:16
- `panel/src/app/shared/confirm-dialog.component.ts` — interface `Confirmation`, class `ConfirmDialogComponent`
  - `confirmAction()`:34
- `panel/src/app/shared/cursor-list.ts` — interface `Page`, class `CursorList`
  - `reload()`:25, `next()`:34, `update()`:46, `destroy()`:52
- `panel/src/app/shared/day-range.ts` — —
  - `dayStart()`:2, `dayEnd()`:6
- `panel/src/app/shared/request-state.ts` — class `RequestState`
  - `discard()`:39, `destroy()`:45
- `panel/src/app/shared/request-status.component.ts` — class `RequestStatusComponent`
- `panel/src/app/shared/retry-wait.ts` — class `RetryWait`
  - `start()`:14, `stop()`:25
- `panel/src/app/shared/text-rules.ts` — —
  - `isControl()`:5, `hasControlChars()`:12, `noControlChars()`:17, `digitsOnly()`:25, `isRealDay()`:30

### permisos

**core**

- `app/lib/core/permisos/explicacion_permiso.dart` — —
  - `explicarPermiso()`:10
- `app/lib/core/permisos/gestor_permisos.dart` — enum `PermisoApp`, enum `EstadoPermiso`, class `GestorPermisos`, class `GestorPermisosNoDisponible`
  - `estado()`:39, `pedir()`:43, `abrirAjustes()`:47

### plataforma

**core**

- `app/lib/core/plataforma/autenticador_local.dart` — class `AutenticadorLocal`, class `AutenticadorLocalSistema`
  - `disponible()`:26, `autenticar()`:36
- `app/lib/core/plataforma/captura_en_recientes.dart` — class `CapturaEnRecientes`, class `CapturaEnRecientesAndroid`
  - `permitir()`:17
- `app/lib/core/plataforma/compartir.dart` — class `CompartidorDeTexto`, class `CompartidorDelSistema`
  - `compartir()`:14
- `app/lib/core/plataforma/integridad_dispositivo.dart` — enum `Senal`, class `SenalesDeDispositivo`, enum `RiesgoDeDispositivo`, enum `PoliticaDeDispositivo`, class `IntegridadDeDispositivo`, class `IntegridadDeDispositivoAndroid`
  - `desdeTexto()`:15, `aTexto()`:65, `evaluarRiesgo()`:82, `desdeTexto()`:109, `leer()`:130
- `app/lib/core/plataforma/modo_noche_de_la_app.dart` — class `ModoNocheDeLaApp`, class `ModoNocheDeLaAppAndroid`
  - `codigo()`:26, `fijar()`:33
- `app/lib/core/plataforma/ventana_segura.dart` — class `VentanaSegura`, class `VentanaSeguraAndroid`, class `ContadorDeVentanaSegura`
  - `marcar()`:22, `entrar()`:60, `salir()`:69

### preferencias

**core**

- `app/lib/core/preferencias/almacen_avisos.dart` — enum `TipoAviso`, class `AlmacenAvisos`, mixin `AvisosSobreShared`, mixin `AvisosEnMemoria`
  - `claveDeAviso()`:34, `leerAviso()`:40, `guardarAviso()`:46, `borrarAvisos()`:50, `leerAviso()`:61, `guardarAviso()`:64, `borrarAvisos()`:68, `leerRecepcionDeAvisosActual()`:76
- `app/lib/core/preferencias/almacen_borrador_solicitud.dart` — class `AlmacenBorradorSolicitud`, mixin `BorradorSobreShared`, mixin `BorradorEnMemoria`
  - `leerBorrador()`:28, `guardarBorrador()`:40, `borrarBorrador()`:47, `leerBorrador()`:55, `guardarBorrador()`:58, `borrarBorrador()`:62
- `app/lib/core/preferencias/almacen_observacion.dart` — class `AlmacenObservacion`, class `AlmacenObservacionEnMemoria`, class `AlmacenObservacionShared`
  - `leer()`:26, `anotar()`:29, `borrar()`:39, `leer()`:50, `anotar()`:62, `borrar()`:73
- `app/lib/core/preferencias/almacen_preferencias.dart` — class `AlmacenPreferencias`, class `AlmacenPreferenciasShared`, class `AlmacenPreferenciasEnMemoria`
  - `leerTema()`:57, `leerIdioma()`:60, `guardarTema()`:63, `guardarIdioma()`:67, `leerTema()`:83, `leerIdioma()`:86, `guardarTema()`:89, `guardarIdioma()`:92
- `app/lib/core/preferencias/almacen_zona.dart` — typedef `ZonaGuardada`, class `AlmacenZona`, mixin `ZonaSobreShared`, mixin `ZonaEnMemoria`
  - `leerZona()`:38, `guardarZona()`:63, `borrarZona()`:74, `leerZona()`:81, `guardarZona()`:84, `borrarZona()`:87, `borrarZonaYCatalogo()`:93
- `app/lib/core/preferencias/arranque.dart` — —
- `app/lib/core/preferencias/directorio_fotos_borrador.dart` — —
  - `directorioFotosBorrador()`:14, `borrarBorradorDeSolicitud()`:30
- `app/lib/core/preferencias/preferencias_provider.dart` — class `Preferencias`, class `PreferenciasNotifier`
  - `copyWith()`:25, `build()`:47, `cambiarTema()`:55, `cambiarIdioma()`:61

### previa

**domain**

- `app/lib/features/previa/domain/requerir_cuenta.dart` — —
- `app/lib/features/previa/domain/vista_mapa.dart` — class `VistaMapa`
  - `kMin()`:33, `acotada()`:37, `inicial()`:48, `zoomEn()`:53, `desplazada()`:64, `toString()`:79

**presentation**

- `app/lib/features/previa/presentation/barra_marca.dart` — class `BarraMarca`
  - `build()`:17
- `app/lib/features/previa/presentation/buscador_previa.dart` — class `BuscadorPrevia`
  - `build()`:15
- `app/lib/features/previa/presentation/catalogo_previa.dart` — class `CatalogoPrevia`, class `_AvisoSinConexion`, class `_FilaOficio`
  - `build()`:22, `build()`:80, `build()`:110
- `app/lib/features/previa/presentation/chips_oficio.dart` — class `ChipsOficio`
  - `build()`:28
- `app/lib/features/previa/presentation/hoja_invitacion.dart` — class `_HojaInvitacion`
  - `mostrarHojaInvitacion()`:12, `showModalBottomSheet()`:14, `build()`:33
- `app/lib/features/previa/presentation/mapa/controlador_mapa.dart` — class `ControladorMapa`
  - `ajustarCaja()`:20, `acercar()`:36, `alejar()`:38, `ubicarme()`:53, `gesto()`:59, `dispose()`:75
- `app/lib/features/previa/presentation/mapa/lienzo_mapa.dart` — class `LienzoMapa`, class `_Avenida`
  - `paint()`:24, `shouldRepaint()`:37
- `app/lib/features/previa/presentation/mapa/mapa_previa.dart` — class `MapaPrevia`, class `_MapaPreviaState`, class `_Capas`, class `_PuntoYo`, class `ControlesMapa`, class `_Boton`
  - `build()`:43, `LayoutBuilder()`:49, `GestureDetector()`:52, `build()`:120, `build()`:152, `build()`:172, `build()`:210
- `app/lib/features/previa/presentation/panel_expertos.dart` — class `TamanosPanel`, class `PanelExpertos`, class `_PanelExpertosState`, class `_Asa`, class `_Encabezado`, class `_TarjetaExplorar`
  - `dispose()`:46, `build()`:58, `NotificationListener()`:62, `build()`:131, `build()`:155, `build()`:196, `abrir()`:200
- `app/lib/features/previa/presentation/previa_oficios_screen.dart` — class `PreviaOficiosScreen`
  - `build()`:12
- `app/lib/features/previa/presentation/previa_screen.dart` — class `PreviaScreen`, class `_PreviaScreenState`, class `_Superior`
  - `dispose()`:40, `build()`:49, `build()`:134

### red

**core**

- `app/lib/core/red/app_check.dart` — class `ProveedorDeAppCheck`, class `ClienteConAppCheck`
  - `send()`:56, `close()`:92
- `app/lib/core/red/app_check_firebase.dart` — class `ProveedorDeAppCheckFirebase`
  - `token()`:12, `proveedorAndroidSegunModo()`:18, `ProveedorDeAppCheckFirebase()`:41
- `app/lib/core/red/cache_respuestas.dart` — class `EntradaCache`, class `CacheRespuestas`, class `ClienteConCache`
  - `obtener()`:38, `guardar()`:48, `borrarTodo()`:63, `send()`:85, `close()`:132
- `app/lib/core/red/cliente_api_provider.dart` — —
  - `usaApiReal()`:63
- `app/lib/core/red/con_espera_maxima.dart` — —
  - `conEsperaMaxima()`:9
- `app/lib/core/red/configuracion_api.dart` — —
  - `validarConfiguracionApi()`:11, `normalizarUrlApi()`:24
- `app/lib/core/red/contrato_json.dart` — —
  - `objetoDelContrato()`:10, `listaDelContrato()`:16, `textoObligatorio()`:22, `textoOpcional()`:30, `booleanoObligatorio()`:37, `enteroObligatorio()`:43, `fechaHoraObligatoria()`:49, `falloDeModeracionAlGuardar()`:66, `enviarJsonONoEncontrado()`:80
- `app/lib/core/red/diagnostico_app_check.dart` — —
- `app/lib/core/red/enviar_json.dart` — class `RespuestaJson`
  - `enviarJson()`:35
- `app/lib/core/red/errores_api.dart` — —
  - `mapearErrorApi()`:11, `codigoDeProblema()`:36
- `app/lib/core/red/espera_por_limite.dart` — class `ClienteConEspera`
  - `send()`:39, `close()`:87
- `app/lib/core/red/fijacion_tls.dart` — enum `ModoDeFijacion`, class `ClienteConFijacion`, enum `ResultadoTls`, typedef `ConectorTls`
  - `desdeTexto()`:17, `venceDeFijacion()`:23, `raicesVigentes()`:35, `ClienteConFijacion()`:93, `send()`:135, `close()`:158, `conectorTlsReal()`:186
- `app/lib/core/red/observacion_tls.dart` — —
- `app/lib/core/red/obtener_json.dart` — —
  - `obtenerJson()`:11
- `app/lib/core/red/paginas_por_cursor.dart` — mixin `PaginasPorCursor`
  - `cargarMas()`:18
- `app/lib/core/red/raices_de_confianza.dart` — class `RaizDeConfianza`

### reportes

**-**

- `app/lib/features/reportes/reportes.dart` — —
- `app/lib/features/reportes/reportes_providers.dart` — —

**data**

- `app/lib/features/reportes/data/reportes_repository_api.dart` — class `ReportesRepositoryApi`
  - `destinoDeVisita()`:22, `crear()`:40, `crearDeRespuesta()`:52, `listar()`:105, `apelar()`:111, `bloquear()`:128, `desbloquear()`:144, `bloqueados()`:148, `bloquearConversacion()`:156, `desbloquearPorId()`:176, `bloqueadosDesdeChat()`:187

**domain**

- `app/lib/features/reportes/domain/reporte.dart` — enum `MotivoDeReporte`, enum `MotivoDeRespuesta`, enum `FuncionDelAsistente`, class `NuevoReporteDeRespuesta`, class `DestinoDeReporte`, class `NuevoReporte`, class `ReporteCreado`, class `ResumenDeReporte`, class `PaginaReportes`, class `PersonaBloqueada`, class `PaginaBloqueados`, class `ReportesRepository`, class `BloqueosRepository`, class `BloqueoDeChat`, class `PaginaBloqueosDeChat`, class `BloqueosDeChatRepository`
  - `desdeTexto()`:20

**presentation**

- `app/lib/features/reportes/presentation/bloqueos_controller.dart` — class `BloqueosController`
  - `build()`:13, `reintentar()`:19, `cursorDe()`:22, `pedirPagina()`:25, `unirPaginas()`:30, `bloquear()`:40, `desbloquear()`:51
- `app/lib/features/reportes/presentation/bloqueos_de_chat_controller.dart` — class `BloqueosDeChatController`
  - `build()`:15, `reintentar()`:21, `cursorDe()`:24, `pedirPagina()`:27, `unirPaginas()`:32, `desbloquear()`:41
- `app/lib/features/reportes/presentation/mis_reportes_controller.dart` — class `MisReportesController`
  - `build()`:13, `reintentar()`:19, `cursorDe()`:22, `pedirPagina()`:25, `unirPaginas()`:30, `apelar()`:37

### revision-de-verificaciones-y-reportes

**-**

- `panel/src/app/features/revision-de-verificaciones-y-reportes/revision.routes.ts` — —

**components**

- `panel/src/app/features/revision-de-verificaciones-y-reportes/components/decision-form.component.ts` — interface `DecisionValue`, class `DecisionFormComponent`
  - `reasonError()`:64, `submit()`:69
- `panel/src/app/features/revision-de-verificaciones-y-reportes/components/filtros-cola.component.ts` — class `FiltrosColaComponent`
  - `isSupportedDay()`:20, `dateRange()`:26, `error()`:75, `submit()`:86

**models**

- `panel/src/app/features/revision-de-verificaciones-y-reportes/models/revision.ts` — type `Report`, interface `QueueFilters`, interface `PhotoSummary`, interface `VerificationSummary`, interface `VerificationView`
  - `isValidReason()`:57, `isSecureEvidence()`:63

**pages**

- `panel/src/app/features/revision-de-verificaciones-y-reportes/pages/apelaciones-page.ts` — class `ApelacionesPage`
  - `ngOnInit()`:30, `ngOnDestroy()`:34
- `panel/src/app/features/revision-de-verificaciones-y-reportes/pages/opinion-page.ts` — class `OpinionPage`
  - `ngOnInit()`:66, `ngOnDestroy()`:78, `load()`:84, `change()`:94
- `panel/src/app/features/revision-de-verificaciones-y-reportes/pages/reportes-page.ts` — class `ReportesPage`
  - `ngOnInit()`:97, `ngOnDestroy()`:113, `openDetail()`:121, `apply()`:132, `select()`:138, `decide()`:144, `resolveAppeal()`:168
- `panel/src/app/features/revision-de-verificaciones-y-reportes/pages/verificacion-page.ts` — class `VerificacionPage`
  - `ngOnInit()`:62, `ngOnDestroy()`:66, `load()`:73, `photoLabel()`:83, `show()`:87, `hide()`:104, `decide()`:118
- `panel/src/app/features/revision-de-verificaciones-y-reportes/pages/verificaciones-page.ts` — class `VerificacionesPage`
  - `ngOnInit()`:48, `ngOnDestroy()`:52, `apply()`:56

**services**

- `panel/src/app/features/revision-de-verificaciones-y-reportes/services/cola.ts` — type `Query`
  - `readQueue()`:16
- `panel/src/app/features/revision-de-verificaciones-y-reportes/services/moderacion.service.ts` — class `ModeracionService`
  - `listAppeals()`:16, `resolveAppeal()`:33, `review()`:40, `hideReview()`:60, `showReview()`:68
- `panel/src/app/features/revision-de-verificaciones-y-reportes/services/reportes.service.ts` — class `ReportesService`
  - `report()`:11, `list()`:34, `detail()`:43, `decide()`:72
- `panel/src/app/features/revision-de-verificaciones-y-reportes/services/verificaciones.service.ts` — class `VerificacionesService`
  - `summary()`:16, `ticketOf()`:22, `readBlobError()`:28, `readAsDataUrl()`:44, `list()`:58, `open()`:71, `photo()`:89, `decide()`:105

### router

**core**

- `app/lib/core/router/app_router.dart` — —
- `app/lib/core/router/app_shell.dart` — class `_Destino`, class `AppShell`
  - `ramasVisibles()`:36, `build()`:67
- `app/lib/core/router/destino_de_regreso_provider.dart` — class `DestinoDeRegreso`
  - `build()`:10, `recordar()`:13, `olvidar()`:18
- `app/lib/core/router/rutas.dart` — class `Rutas`
  - `solicitud()`:25, `cotizaciones()`:29, `visita()`:33, `conversacion()`:38, `maquetaEnviada()`:45, `maquetaComparar()`:47, `esRutaPublica()`:87, `redireccionPorSesion()`:110, `rutaDeEntrada()`:128, `destinoDeRegreso()`:147, `destinoValidoODescartar()`:152, `redireccionPorRol()`:180, `redireccionPorPerfil()`:190

### sesion

**core**

- `app/lib/core/sesion/almacen_seguro.dart` — class `AlmacenSeguro`, class `AlmacenSeguroEnMemoria`, class `AlmacenSeguroFlutterSecureStorage`
  - `leer()`:25, `escribir()`:28, `borrar()`:32, `leer()`:46, `escribir()`:49, `borrar()`:53
- `app/lib/core/sesion/almacen_sesion.dart` — class `AlmacenSesion`
  - `guardar()`:24, `leerAcceso()`:32, `leerRefresco()`:34, `cerrarSesion()`:39
- `app/lib/core/sesion/arranque_sesion.dart` — —
  - `iniciarFirebase()`:17, `leerTokensGuardados()`:31
- `app/lib/core/sesion/bloqueo_local.dart` — class `EstadoBloqueo`, class `BloqueoLocalNotifier`
  - `build()`:31, `disponible()`:44, `activar()`:48, `desactivar()`:58, `alVolver()`:66, `bloquear()`:70, `desbloquear()`:78, `apagar()`:86, `leerBloqueoGuardado()`:114
- `app/lib/core/sesion/canje_sesion.dart` — class `SesionEmitida`, class `CanjeSesion`, class `CanjeSesionApi`
  - `toString()`:24, `canjear()`:46
- `app/lib/core/sesion/cliente_autenticado.dart` — class `ClienteAutenticado`
  - `send()`:42, `close()`:85
- `app/lib/core/sesion/datos_de_visita.dart` — —
  - `leerIndiceDeVisitas()`:21, `escribirIndiceDeVisitas()`:32, `borrarDatosDeVisita()`:40
- `app/lib/core/sesion/es_tecnico_provider.dart` — class `EsTecnicoNotifier`
  - `build()`:15, `cambiar()`:22
- `app/lib/core/sesion/identificador_dispositivo.dart` — class `IdentificadorDispositivo`
  - `borrarIdDispositivoEnServidor()`:13, `obtener()`:42
- `app/lib/core/sesion/preparar_canje.dart` — class `PrepararCanje`
  - `preparar()`:18
- `app/lib/core/sesion/renovador_sesion_api.dart` — class `RenovadorSesionApi`
  - `renovar()`:21
- `app/lib/core/sesion/servicio_entrada.dart` — class `ResultadoEntrada`, class `ServicioEntrada`, class `ServicioEntradaReal`
  - `enviarCodigo()`:48, `verificarCodigo()`:54
- `app/lib/core/sesion/sesion.dart` — class `TokensSesion`, class `RenovadorSesion`, class `RenovadorNoDisponible`, class `SesionNotifier`, class `CierresDeSesion`
  - `toString()`:40, `renovar()`:57, `build()`:72, `iniciar()`:75, `cerrar()`:89, `renovar()`:137, `build()`:226, `registrar()`:228
- `app/lib/core/sesion/sesion_provider.dart` — class `SesionNotifier`
  - `build()`:28, `iniciar()`:31, `cerrar()`:34, `nombreDeDispositivo()`:53
- `app/lib/core/sesion/verificador_celular.dart` — class `SolicitudCodigo`, class `VerificadorCelular`, class `VerificadorNoConfigurado`
  - `toString()`:26, `enviarCodigo()`:52, `tokenDeId()`:58, `cerrarSesion()`:62
- `app/lib/core/sesion/verificador_celular_firebase.dart` — class `VerificadorCelularFirebase`
  - `enviarCodigo()`:21, `tokenDeId()`:66, `cerrarSesion()`:84, `mapearErrorFirebase()`:88

### suspension

**-**

- `app/lib/features/suspension/suspension.dart` — —
- `app/lib/features/suspension/suspension_providers.dart` — —

**data**

- `app/lib/features/suspension/data/apelacion_suspension_repository_api.dart` — class `ApelacionSuspensionRepositoryApi`
  - `consultar()`:45, `presentar()`:49

**domain**

- `app/lib/features/suspension/domain/apelacion_suspension.dart` — class `ApelacionDeSuspension`, class `ApelacionSuspensionRepository`
  - `textoDeApelacionValido()`:22

**presentation**

- `app/lib/features/suspension/presentation/apelacion_controller.dart` — enum `PasoDeApelacion`, class `ApelacionUiState`, class `ApelacionController`
  - `build()`:49, `enviarCodigo()`:53, `verificar()`:58, `reenviarCodigo()`:75, `cambiarNumero()`:91, `reintentarConsulta()`:97, `presentar()`:113
- `app/lib/features/suspension/presentation/apelacion_screen.dart` — class `ApelacionScreen`, class `_ApelacionScreenState`
  - `dispose()`:34, `build()`:90

### tecnico

**-**

- `app/lib/features/tecnico/tecnico.dart` — —
- `app/lib/features/tecnico/tecnico_providers.dart` — —

**data**

- `app/lib/features/tecnico/data/buscar_tecnicos_repository_api.dart` — class `BuscarTecnicosRepositoryApi`
  - `listar()`:14, `mapa()`:51
- `app/lib/features/tecnico/data/disponible_hoy_repository_api.dart` — class `DisponibleHoyRepositoryApi`
  - `consultar()`:17
- `app/lib/features/tecnico/data/horarios_repository_api.dart` — class `HorariosRepositoryApi`
  - `horarios()`:19, `guardar()`:23, `cambiarDisponibilidad()`:37
- `app/lib/features/tecnico/data/mi_perfil_repository_api.dart` — class `MiPerfilRepositoryApi`
  - `leer()`:18, `guardar()`:23, `dejarDeSerTecnico()`:38, `miPerfilDesdeJson()`:56
- `app/lib/features/tecnico/data/perfil_publico_repository_api.dart` — class `PerfilPublicoRepositoryApi`
  - `perfil()`:33, `servicios()`:53, `fotos()`:59, `llegaAColonia()`:67, `texto()`:91, `texto()`:103
- `app/lib/features/tecnico/data/reputacion_repository_api.dart` — class `ReputacionRepositoryApi`
  - `obtener()`:13
- `app/lib/features/tecnico/data/servicios_repository_api.dart` — class `ServiciosRepositoryApi`
  - `deTecnico()`:22, `agregar()`:36, `editar()`:40, `quitar()`:44
- `app/lib/features/tecnico/data/tecnico_repository_api.dart` — class `TecnicoRepositoryApi`
  - `registrar()`:17, `cuerpoDeAlta()`:69

**domain**

- `app/lib/features/tecnico/domain/alta_tecnico.dart` — enum `Atencion`, class `AltaTecnico`, class `PerfilTecnico`, class `TecnicoRepository`
- `app/lib/features/tecnico/domain/buscar_tecnicos.dart` — class `TecnicoEncontrado`, class `PaginaTecnicos`, class `GrupoMapa`, typedef `ConsultaMapa`
- `app/lib/features/tecnico/domain/disponible_hoy.dart` — class `DisponibleHoyRepository`
- `app/lib/features/tecnico/domain/horarios.dart` — enum `DiaSemana`, typedef `Franja`, class `HorarioDelDia`, class `Disponibilidad`, class `HorariosRepository`
- `app/lib/features/tecnico/domain/mi_perfil.dart` — class `MiPerfilTecnico`, enum `CampoPerfil`, class `EdicionPerfil`, class `MiPerfilRepository`
  - `erroresDeEdicion()`:94, `cambiosDelPerfil()`:127, `igual()`:131, `cambio()`:135, `opcional()`:141, `textoDeUnaLinea()`:167
- `app/lib/features/tecnico/domain/perfil_publico.dart` — class `DetallePerfil`, class `PerfilPublico`, class `ServicioPublico`, class `FotoDeTrabajo`, class `PaginaFotos`, class `PerfilPublicoRepository`
- `app/lib/features/tecnico/domain/reputacion.dart` — class `Reputacion`, class `ReputacionRepository`
- `app/lib/features/tecnico/domain/servicios.dart` — class `ServicioTecnico`, class `DatosDeServicio`, enum `RechazoDeServicio`, typedef `ServicioGuardado`, class `ServiciosRepository`

**presentation**

- `app/lib/features/tecnico/presentation/dejar_de_ser_tecnico.dart` — —
- `app/lib/features/tecnico/presentation/horarios_controller.dart` — class `HorariosController`
  - `franjasDeLaMaqueta()`:9, `build()`:24, `reintentar()`:30, `franjasParaAbrir()`:33, `cambiar()`:38
- `app/lib/features/tecnico/presentation/lista_tecnicos_controller.dart` — typedef `FiltrosTecnicos`, class `ListaTecnicosController`
  - `build()`:29, `reintentar()`:52, `cursorDe()`:55, `pedirPagina()`:59
- `app/lib/features/tecnico/presentation/mapa_tecnicos_controller.dart` — class `MapaTecnicosController`
  - `build()`:15, `conCopia()`:17, `reintentar()`:33
- `app/lib/features/tecnico/presentation/perfil_publico_controller.dart` — class `ConFecha`, class `FotosDeTrabajosController`
  - `build()`:91, `reintentar()`:97, `cursorDe()`:100, `pedirPagina()`:104
- `app/lib/features/tecnico/presentation/reputacion_controller.dart` — class `VistaReputacion`, class `_Copia`, class `ReputacionController`
  - `olvidarCopiaDeReputacion()`:24, `build()`:28, `reintentar()`:43
- `app/lib/features/tecnico/presentation/servicios_controller.dart` — typedef `ServiciosVistos`, class `MiTecnicoId`, typedef `MisServicios`, class `MisServiciosController`
  - `build()`:47, `recordar()`:52, `build()`:65, `reintentar()`:75, `guardar()`:79, `quitar()`:100

### tecnicos_confianza

**-**

- `app/lib/features/tecnicos_confianza/tecnicos_confianza.dart` — —
- `app/lib/features/tecnicos_confianza/tecnicos_confianza_providers.dart` — —

**data**

- `app/lib/features/tecnicos_confianza/data/tecnicos_confianza_repository_api.dart` — class `TecnicosConfianzaRepositoryApi`
  - `listar()`:22, `guardar()`:38, `quitar()`:50

**domain**

- `app/lib/features/tecnicos_confianza/domain/tecnico_confianza.dart` — class `TecnicoDeConfianza`, class `PaginaTecnicosConfianza`, class `ResultadoGuardado`
  - `toString()`:19
- `app/lib/features/tecnicos_confianza/domain/tecnicos_confianza_repository.dart` — class `TecnicosConfianzaRepository`

**presentation**

- `app/lib/features/tecnicos_confianza/presentation/tecnicos_confianza_controller.dart` — class `TecnicosConfianzaController`
  - `build()`:13, `reintentar()`:19, `cursorDe()`:22, `pedirPagina()`:25, `unirPaginas()`:30, `guardar()`:38, `quitar()`:61

### tema

**core**

- `app/lib/core/tema/colores.dart` — class `ColoresClaro`, class `ColoresOscuro`, class `ColoresError`, class `ColoresKnock`, extension `ColoresKnockEnContexto`
  - `copyWith()`:258, `lerp()`:277
- `app/lib/core/tema/colores_mapa.dart` — class `ColoresMapa`, class `PaletaMapa`
- `app/lib/core/tema/contraste.dart` — —
  - `relacionDeContraste()`:16
- `app/lib/core/tema/tema.dart` — —
  - `sinRelleno()`:26, `estiloBotonOscuro()`:168
- `app/lib/core/tema/tipografia.dart` — —
- `app/lib/core/tema/tokens.dart` — class `Radios`, class `Alturas`, class `Espaciado`, class `Sombras`

### trabajo

**-**

- `app/lib/features/trabajo/cotizar_providers.dart` — —
- `app/lib/features/trabajo/llegada_providers.dart` — —
- `app/lib/features/trabajo/trabajo.dart` — —

**data**

- `app/lib/features/trabajo/data/cotizar_repository_api.dart` — class `CotizarRepositoryApi`
  - `recibidas()`:66, `descartar()`:78, `enviadas()`:98, `solicitud()`:148, `enviar()`:164, `referenciaDeMercado()`:212, `ReferenciaDeMercado()`:221
- `app/lib/features/trabajo/data/llegada_repository_api.dart` — class `LlegadaRepositoryApi`
  - `obtener()`:26, `confirmar()`:37
- `app/lib/features/trabajo/data/resumen_trabajo_repository_api.dart` — class `ResumenTrabajoRepositoryApi`
  - `consultar()`:16

**domain**

- `app/lib/features/trabajo/domain/cotizar.dart` — class `FotoParaCotizar`, class `SolicitudParaCotizar`, enum `OrigenReferencia`, class `ReferenciaDeMercado`, class `SolicitudRecibida`, enum `TipoPrecio`, class `CotizacionPropia`, class `PaginaDeSolicitudes`, class `PaginaDeCotizaciones`, class `CotizacionNueva`, enum `CampoCotizacion`, class `RevisionDeCotizacion`, enum `ResultadoDescarte`, class `CotizarRepository`
  - `montoValido()`:172, `horaValida()`:179, `diasParaCotizar()`:185, `revisarCotizacion()`:207
- `app/lib/features/trabajo/domain/llegada.dart` — class `VisitaDelTecnico`, enum `MotivoLlegada`, class `ResultadoLlegada`, class `LlegadaConfirmada`, class `LlegadaRechazada`, class `ReglasDeLlegada`, class `LlegadaRepository`
  - `codigoValido()`:79
- `app/lib/features/trabajo/domain/resumen_de_trabajo.dart` — typedef `ResumenDeTrabajo`, typedef `VisitaProxima`, typedef `CotizacionEnviada`, typedef `TrabajoTerminado`, typedef `PaginaTerminadas`, class `ResumenTrabajoRepository`

**presentation**

- `app/lib/features/trabajo/presentation/cotizar_controller.dart` — class `ListaDelTecnicoController`, class `SolicitudesRecibidasController`, class `CotizacionesEnviadasController`
  - `build()`:15, `reintentar()`:20, `pedirPagina()`:23, `build()`:33, `pedir()`:42, `cursorDe()`:46, `retirar()`:48, `unirPaginas()`:64, `pedir()`:88, `cursorDe()`:92, `unirPaginas()`:95
- `app/lib/features/trabajo/presentation/llegada_controller.dart` — class `EstadoLlegada`, class `LlegadaController`
  - `build()`:46
- `app/lib/features/trabajo/presentation/resumen_trabajo_controller.dart` — class `ResumenTrabajoController`
  - `build()`:21, `cargarTerminadas()`:30
- `app/lib/features/trabajo/presentation/trabajo_screen.dart` — class `TrabajoScreen`
  - `build()`:11

### validacion

**core**

- `app/lib/core/validacion/formateadores.dart` — class `FormateadorSinControl`, class `FormateadorCelularMx`, class `FormateadorDeHora`
  - `formatEditUpdate()`:25, `formatEditUpdate()`:37, `formateadoresDeDigitos()`:44, `formateadoresDeTexto()`:50, `formateadoresDeNombre()`:60, `formateadoresDeHora()`:67, `formatEditUpdate()`:73, `formateadoresDeCorreo()`:94
- `app/lib/core/validacion/limites.dart` — —
- `app/lib/core/validacion/mensajes.dart` — —
  - `mensajeDeCampo()`:9, `localizacionesOpcionales()`:28
- `app/lib/core/validacion/normalizar.dart` — —
  - `quitarControl()`:19, `limpiarParaEnviar()`:29, `soloDigitos()`:38, `normalizarCelularMx()`:42, `largoVisible()`:57
- `app/lib/core/validacion/validadores.dart` — enum `ErrorDeCampo`, enum `TipoCampo`
  - `formateadores()`:74, `validar()`:94, `validarCampo()`:114, `exacto()`:127

### verificacion

**-**

- `app/lib/features/verificacion/verificacion.dart` — —
- `app/lib/features/verificacion/verificacion_providers.dart` — —

**data**

- `app/lib/features/verificacion/data/foto_local_repository.dart` — typedef `CamaraDelSistema`, typedef `PrepararFoto`, class `FotoLocalRepository`
  - `camaraDelTelefono()`:21, `tomar()`:43, `borrarTodas()`:69
- `app/lib/features/verificacion/data/preparar_foto.dart` — —
  - `medirFoto()`:98, `prepararFotoDeVerificacion()`:118, `prepararFotoDeVerificacionAparte()`:140
- `app/lib/features/verificacion/data/subida_de_verificacion_api.dart` — class `SubidaDeVerificacionApi`
  - `subir()`:16
- `app/lib/features/verificacion/data/verificacion_mapper.dart` — —
  - `verificacionDelContrato()`:25, `capturaDelContrato()`:47
- `app/lib/features/verificacion/data/verificacion_repository_api.dart` — class `VerificacionRepositoryApi`
  - `miEstado()`:41, `crear()`:47, `confirmarFoto()`:66, `enviar()`:73

**domain**

- `app/lib/features/verificacion/domain/consentimiento.dart` — class `Consentimiento`
- `app/lib/features/verificacion/domain/curp.dart` — class `Curp`
  - `leer()`:17, `toString()`:23
- `app/lib/features/verificacion/domain/envio.dart` — enum `NivelDeVerificacion`, class `Subida`, class `CapturaCreada`, class `SubidaDeVerificacion`
  - `leer()`:20, `toString()`:46, `toString()`:57
- `app/lib/features/verificacion/domain/foto_de_verificacion.dart` — enum `TipoDeFoto`, class `FotoDeVerificacion`, class `ResultadoDeCaptura`, class `FotoTomada`, class `FotoNoAceptada`, class `CapturaCancelada`, class `SinCamara`, class `FotosDeVerificacion`
  - `toString()`:29
- `app/lib/features/verificacion/domain/revision_foto.dart` — enum `CodigoDeRevision`, class `MedidasDeFoto`, class `RevisionFoto`
  - `evaluar()`:55
- `app/lib/features/verificacion/domain/verificacion.dart` — enum `EstadoDeVerificacion`, enum `EstadoDeFoto`, enum `VistaPublicaDeVerificacion`, class `Verificacion`, class `VerificacionRepository`

**presentation**

- `app/lib/features/verificacion/presentation/consentimiento_controller.dart` — class `EstadoDeConsentimiento`, class `ConsentimientoController`
  - `build()`:21, `marcar()`:26
- `app/lib/features/verificacion/presentation/envio_de_verificacion_controller.dart` — class `EnvioDeVerificacionController`
  - `build()`:29, `continuar()`:43, `tomarFoto()`:56, `repetir()`:76, `enviar()`:84
- `app/lib/features/verificacion/presentation/estado_de_envio.dart` — enum `PasoDeEnvio`, class `EstadoDeEnvio`
- `app/lib/features/verificacion/presentation/verificacion_controller.dart` — class `VerificacionController`
  - `build()`:10

### visita

**-**

- `app/lib/features/visita/visita.dart` — —
- `app/lib/features/visita/visita_providers.dart` — —

**data**

- `app/lib/features/visita/data/acciones_visita_repository_api.dart` — class `AccionesVisitaRepositoryApi`
  - `cancelar()`:36, `reprogramar()`:45, `responderReprogramacion()`:60, `reportarNoTerminado()`:76, `clienteAusente()`:82, `tecnicoAusente()`:86, `terminar()`:97
- `app/lib/features/visita/data/agenda_repository_api.dart` — class `AgendaRepositoryApi`
  - `listar()`:12
- `app/lib/features/visita/data/permiso_fotos_repository_api.dart` — class `PermisoFotosRepositoryApi`
  - `consultar()`:33, `guardar()`:58
- `app/lib/features/visita/data/precio_de_visita_repository_api.dart` — class `PrecioDeVisitaRepositoryApi`
  - `cotizacionFinal()`:37, `ajustesPendientes()`:53, `decidirCotizacionFinal()`:69, `decidirAjuste()`:75
- `app/lib/features/visita/data/precio_tecnico_repository_api.dart` — class `PrecioTecnicoRepositoryApi`
  - `cotizacionAceptada()`:16, `enviarFinal()`:43, `proponerAjuste()`:61

**domain**

- `app/lib/features/visita/domain/acciones_visita.dart` — class `VisitaCancelada`, class `PropuestaDeFecha`, class `RespuestaDeReprogramacion`, class `ReglasDeVisita`, class `AccionesVisitaRepository`
- `app/lib/features/visita/domain/agenda.dart` — class `ZonaDeAgenda`, class `VisitaAgenda`, class `PaginaAgenda`, class `AgendaRepository`
- `app/lib/features/visita/domain/permiso_fotos.dart` — class `PermisoDeFotos`, class `PermisoFotosRepository`
- `app/lib/features/visita/domain/precio_de_visita.dart` — class `CotizacionFinal`, class `AjusteDePrecio`, class `PrecioDeVisita`, class `PrecioDeVisitaRepository`
- `app/lib/features/visita/domain/precio_tecnico.dart` — class `CotizacionAceptada`, class `ReglasDePrecioTecnico`, class `PrecioTecnicoRepository`
  - `pesos()`:26

**presentation**

- `app/lib/features/visita/presentation/agenda_controller.dart` — class `AgendaController`
  - `build()`:10, `reintentar()`:15, `cursorDe()`:18, `pedirPagina()`:21, `unirPaginas()`:25
- `app/lib/features/visita/presentation/precio_de_visita_controller.dart` — class `PrecioDeVisitaController`
  - `build()`:14
- `app/lib/features/visita/presentation/tecnico_ausente_controller.dart` — class `TecnicoAusenteController`
  - `build()`:9, `anotar()`:14

### widgets

**core**

- `app/lib/core/widgets/aviso_en_app.dart` — —
  - `avisoEnApp()`:8
- `app/lib/core/widgets/campo_de_busqueda.dart` — class `CampoDeBusqueda`
  - `build()`:33
- `app/lib/core/widgets/estado_knock.dart` — class `EstadoKnock`
  - `build()`:25
- `app/lib/core/widgets/fila_knock.dart` — class `GrupoDeFilas`, class `FilaKnock`
  - `build()`:13, `build()`:59
- `app/lib/core/widgets/globo_conversaciones.dart` — class `GloboConversaciones`
  - `build()`:24
- `app/lib/core/widgets/pantalla_sensible.dart` — class `PantallaSensible`, class `_PantallaSensibleState`
  - `initState()`:23, `dispose()`:29, `build()`:35
- `app/lib/core/widgets/pantalla_titulada.dart` — class `PantallaTitulada`
  - `build()`:14
- `app/lib/core/widgets/tarjeta_knock.dart` — class `TarjetaKnock`
  - `build()`:21
