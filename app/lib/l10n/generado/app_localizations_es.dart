// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get tecnicoCargando => 'Cargando…';

  @override
  String get tecnicoReintentar => 'Reintentar';

  @override
  String get tecnicoNoDisponible => 'Ese técnico ya no está disponible.';

  @override
  String tecnicoCopia(DateTime fecha) {
    final intl.DateFormat fechaDateFormat = intl.DateFormat.yMd(localeName);
    final String fechaString = fechaDateFormat.format(fecha);

    return 'Sin conexión. Es la copia del $fechaString; puede estar desactualizada.';
  }

  @override
  String tecnicoCalificacion(String calificacion) {
    return '★ $calificacion';
  }

  @override
  String tecnicoAnios(int n) {
    return '$n años de experiencia';
  }

  @override
  String get tecnicoAtiendeTaller => 'Atiende en su taller';

  @override
  String get tecnicoAtiendeDomicilio => 'Va a domicilio';

  @override
  String get tecnicoAtiendeAmbos => 'En taller y a domicilio';

  @override
  String tecnicoRadio(int km) {
    return 'hasta $km km';
  }

  @override
  String get tecnicoDisponibleHoy => 'Disponible hoy';

  @override
  String get tecnicoSinColonia =>
      'Elige tu colonia para saber si llega hasta ti.';

  @override
  String tecnicoLlega(String colonia) {
    return 'Sí atiende $colonia';
  }

  @override
  String tecnicoNoLlega(String colonia) {
    return 'No atiende $colonia';
  }

  @override
  String get tecnicoServicios => 'Servicios y precios';

  @override
  String get tecnicoSinServicios => 'Todavía no publica servicios.';

  @override
  String get tecnicoQueHace => '¿Qué hace?';

  @override
  String tecnicoAniosCifra(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String get tecnicoDeExperiencia => 'de experiencia';

  @override
  String tecnicoServiciosResumen(int total, String precio) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total servicios',
      one: '1 servicio',
    );
    return '$_temp0 · desde $precio';
  }

  @override
  String get tecnicoOpinionesTitulo => 'Lo que dicen sus clientes';

  @override
  String tecnicoDesde(String precio) {
    return 'desde $precio';
  }

  @override
  String get tecnicoPreciosDeReferencia =>
      'Son precios de referencia. El precio final lo acuerdas con el técnico.';

  @override
  String get tecnicoFotos => 'Fotos de sus trabajos';

  @override
  String get tecnicoSinFotos => 'Todavía no hay fotos de sus trabajos.';

  @override
  String get tecnicoFotoEtiqueta => 'Foto de un trabajo terminado';

  @override
  String get tecnicoFotoDePerfil => 'Foto del técnico';

  @override
  String get tecnicoVerMasFotos => 'Ver más fotos';

  @override
  String get citaExistente => 'Cita existente';

  @override
  String get visitaRecuperacionFallida =>
      'No pudimos recuperar la visita. Consulta tu actividad.';

  @override
  String citaMonto(String monto) {
    return 'Cotización: $monto';
  }

  @override
  String citaTope(String monto) {
    return 'Máximo: $monto';
  }

  @override
  String get solicitudCancelar => 'Cancelar solicitud';

  @override
  String get solicitudCancelarTitulo => '¿Cancelar tu solicitud?';

  @override
  String get solicitudCancelarDetalle =>
      'Los técnicos que cotizaron recibirán un aviso y ya no podrás elegir una cotización.';

  @override
  String get solicitudCancelarMotivo => '¿Por qué cancelas? (opcional)';

  @override
  String get solicitudMotivoYaNo => 'Ya no lo necesito';

  @override
  String get solicitudMotivoResolvi => 'Lo resolví por otro medio';

  @override
  String get solicitudMotivoTarda => 'Tarda mucho';

  @override
  String get solicitudMotivoOtro => 'Otro motivo';

  @override
  String get solicitudCancelarConfirmar => 'Sí, cancelar';

  @override
  String get solicitudCancelarMantener => 'No, mantener';

  @override
  String get solicitudCanceladaDetalle => 'Cancelaste esta solicitud.';

  @override
  String get solicitudVencidaDetalle =>
      'Pasaron 48 horas sin que eligieras una cotización.';

  @override
  String get solicitudErrorConCita =>
      'Ya elegiste una cotización: esta solicitud ya no se puede cancelar. Revisa tu visita.';

  @override
  String get solicitudErrorYaVencida => 'Tu solicitud ya había vencido.';

  @override
  String get solicitudVenceMenosHora => 'Vence en menos de una hora';

  @override
  String get solicitudCerrando => 'Cerrando tu solicitud…';

  @override
  String solicitudVenceEnHoras(int horas) {
    String _temp0 = intl.Intl.pluralLogic(
      horas,
      locale: localeName,
      other: '$horas horas',
      one: '1 hora',
    );
    return 'Vence en $_temp0';
  }

  @override
  String solicitudVenceEl(String dia, String hora) {
    return 'Vence el $dia a las $hora';
  }

  @override
  String get appTitle => 'Knock';

  @override
  String get busquedaTitulo => 'Buscar';

  @override
  String get busquedaEtiqueta => '¿Qué necesitas?';

  @override
  String get busquedaPlaceholder => 'Ej.: boiler, frenos, un contacto';

  @override
  String get busquedaMinimo => 'Escribe al menos 2 letras';

  @override
  String busquedaContador(int n) {
    return '$n/80';
  }

  @override
  String get busquedaCargando => 'Buscando…';

  @override
  String get busquedaSugerencias => 'Sugerencias';

  @override
  String get busquedaSoloVerificados => 'Solo verificados';

  @override
  String get busquedaSoloVerificadosActivo => 'Solo verificados, seleccionado';

  @override
  String busquedaBuscamos(String oficio) {
    return 'Buscamos: $oficio';
  }

  @override
  String get busquedaAmbiguo => '¿Cuál de estos buscas?';

  @override
  String get busquedaNoEntendimos => 'No entendimos qué necesitas';

  @override
  String get busquedaElegirCategoria => 'Elige una categoría';

  @override
  String get busquedaSinResultados =>
      'No encontramos expertos con esa búsqueda.';

  @override
  String busquedaSinResultadosOficio(String oficio) {
    return 'Todavía no hay expertos de $oficio en tu colonia';
  }

  @override
  String get busquedaPedirCotizacion => 'Pedir cotización de todos modos';

  @override
  String get busquedaSinZona => 'Elige tu zona para buscar expertos cerca';

  @override
  String get busquedaElegirZona => 'Elegir mi zona';

  @override
  String get busquedaCargarMas => 'Ver más';

  @override
  String get busquedaTope =>
      'Mostramos los primeros 100. Agrega más palabras para afinar.';

  @override
  String busquedaTotal(int n) {
    return '$n resultados';
  }

  @override
  String get busquedaReintentar => 'Reintentar';

  @override
  String get busquedaSinConexion => 'Sin conexión';

  @override
  String get busquedaNoDisponible =>
      'La búsqueda no está disponible en este momento. Intenta de nuevo.';

  @override
  String get busquedaOtrasPalabras => 'Prueba con otras palabras';

  @override
  String busquedaEspera(int segundos) {
    return 'Hiciste muchas búsquedas seguidas. Espera $segundos segundos.';
  }

  @override
  String busquedaCalificacion(String calificacion, int n) {
    return '$calificacion estrellas, $n reseñas';
  }

  @override
  String busquedaDistancia(int km) {
    return 'a unos $km km';
  }

  @override
  String busquedaVerificado(String nivel) {
    return 'Verificado: $nivel';
  }

  @override
  String get busquedaNoAtiende => 'No atiende tu colonia';

  @override
  String get tabInicio => 'Inicio';

  @override
  String get tabExplorar => 'Explorar';

  @override
  String get explorarOficios => 'Oficios';

  @override
  String get tabActividad => 'Actividad';

  @override
  String get actividadVaciaTitulo => 'Aún no tienes actividad';

  @override
  String get actividadVaciaDetalle =>
      'Cuando pidas una cotización, aquí verás en qué va cada una.';

  @override
  String get tabTrabajo => 'Trabajo';

  @override
  String get tabCuenta => 'Mi cuenta';

  @override
  String get pruebaModoTecnico => 'Modo técnico (prueba)';

  @override
  String get configuracionTitulo => 'Configuración';

  @override
  String get configuracionIdioma => 'Idioma';

  @override
  String get configuracionIdiomaEspanol => 'Español';

  @override
  String get configuracionIdiomaIngles => 'English';

  @override
  String get configuracionTema => 'Tema';

  @override
  String get configuracionTemaAutomatico => 'Automático';

  @override
  String get configuracionTemaAutomaticoDetalle => 'Igual que el teléfono';

  @override
  String get configuracionTemaClaro => 'Claro';

  @override
  String get configuracionTemaOscuro => 'Oscuro';

  @override
  String get inicioSaludo => 'Hola';

  @override
  String get inicioZonaTitulo => 'Tu zona';

  @override
  String get inicioZonaSinPedir => 'Descubre si tu zona tiene cobertura.';

  @override
  String get inicioTuZonaSinElegir => 'Elige tu zona para ver expertos cerca';

  @override
  String get zonaSinConexion =>
      'Sin conexión. Intenta de nuevo cuando tengas señal.';

  @override
  String get zonaError => 'Algo salió mal de nuestro lado. Intenta de nuevo.';

  @override
  String get inicioZonaBuscando => 'Buscando tu colonia…';

  @override
  String get inicioZonaFuera =>
      'No encontramos tu colonia con tu ubicación. Escribe tu código postal.';

  @override
  String get inicioZonaSinUbicacion =>
      'Necesitamos tu ubicación para ubicar tu colonia.';

  @override
  String get inicioVerColonia => 'Ver mi colonia';

  @override
  String get inicioActualizar => 'Actualizar';

  @override
  String get inicioReintentar => 'Reintentar';

  @override
  String get inicioExplorarOficios => 'Explorar oficios';

  @override
  String get inicioExplorarOficiosDetalle =>
      'Mira qué técnicos puedes encontrar';

  @override
  String get cuentaEditarPerfil => 'Editar perfil';

  @override
  String get cuentaCerrarSesion => 'Cerrar sesión';

  @override
  String get cuentaCerrarSesionTitulo => '¿Cerrar sesión?';

  @override
  String get cuentaCerrarSesionCuerpo =>
      'Tendrás que volver a entrar para usar tu cuenta.';

  @override
  String get cuentaCancelar => 'Cancelar';

  @override
  String get permisoContinuar => 'Continuar';

  @override
  String get permisoAhoraNo => 'Ahora no';

  @override
  String get permisoNotificacionesTitulo => '¿Activar las notificaciones?';

  @override
  String get permisoNotificacionesCuerpo =>
      'Te avisamos cuando haya novedades en tus solicitudes, mensajes y visitas. Los avisos no muestran códigos ni direcciones.';

  @override
  String get permisoUbicacionTitulo => '¿Usar tu ubicación?';

  @override
  String get permisoUbicacionCuerpo =>
      'La usamos una sola vez para mostrarte técnicos de tu colonia. No la guardamos. Si prefieres, puedes escribir tu código postal.';

  @override
  String get avisosTitulo => 'Avisos';

  @override
  String get avisosCotizaciones => 'Cotizaciones';

  @override
  String get avisosMensajes => 'Mensajes';

  @override
  String get avisosVisitas => 'Visitas';

  @override
  String get avisosActivar => 'Activar notificaciones';

  @override
  String get avisosApagadas =>
      'Las notificaciones están apagadas en tu teléfono. La app sigue funcionando; puedes activarlas cuando quieras.';

  @override
  String get avisosAbrirAjustes => 'Abrir ajustes';

  @override
  String get avisosActivadas => 'Notificaciones activadas';

  @override
  String get avisosNoDisponibles =>
      'Las notificaciones no están disponibles por ahora. La app sigue funcionando.';

  @override
  String get zonaUsarUbicacion => 'Usar mi ubicación';

  @override
  String get zonaPideCodigoPostal =>
      'Sin la ubicación, escribe tu código postal para continuar.';

  @override
  String get zonaCodigoPostal => 'Código postal';

  @override
  String get zonaCodigoPostalInvalido =>
      'Escribe los 5 números de tu código postal.';

  @override
  String get zonaContinuar => 'Continuar';

  @override
  String get errorSinConexion =>
      'No pudimos conectar con Knock. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorSesionVencida =>
      'Tu sesión ya no es válida. Inicia sesión de nuevo.';

  @override
  String get errorCuentaSuspendida =>
      'Tu cuenta está suspendida. Contacta a soporte si crees que es un error.';

  @override
  String get errorAccesoDenegado => 'No tienes permiso para hacer esto.';

  @override
  String get errorConflicto =>
      'Esta acción choca con otra cuenta o con el estado actual. Revisa los datos e inténtalo de nuevo.';

  @override
  String get errorDatosRechazados =>
      'Revisa los datos que escribiste e inténtalo de nuevo.';

  @override
  String get errorDemasiadosIntentos =>
      'Hiciste demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get errorDatosInvalidos =>
      'Recibimos información que no pudimos leer. Inténtalo más tarde.';

  @override
  String get errorApiNoConfigurada =>
      'La app no está conectada a un servidor. Instala una versión oficial.';

  @override
  String get errorInesperado => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errorCodigoIncorrecto =>
      'El código de verificación es incorrecto.';

  @override
  String get errorCodigoVencido =>
      'El código de verificación venció. Solicita otro.';

  @override
  String get errorCelularRechazado => 'El número de celular no es válido.';

  @override
  String get errorVerificacionNoDisponible =>
      'La verificación por SMS no está disponible.';

  @override
  String get entradaCelularTitulo => 'Entra con tu celular';

  @override
  String get entradaCelularDetalle => 'Te enviaremos un código por SMS';

  @override
  String get entradaCelularEtiqueta => 'Número de celular';

  @override
  String get entradaCelularAyuda => '10 dígitos sin el +52';

  @override
  String get entradaCelularError => 'Escribe los 10 dígitos de tu celular';

  @override
  String get entradaPrefijoPais => '+52';

  @override
  String get entradaContinuar => 'Continuar';

  @override
  String get entradaCargando => 'Enviando código…';

  @override
  String get entradaAvisoPrivacidad => 'aviso de privacidad';

  @override
  String entradaAceptoAviso(String aviso) {
    return 'Acepto el $aviso';
  }

  @override
  String get entradaAvisoError =>
      'Acepta el aviso de privacidad para continuar';

  @override
  String get entradaAvisoNoSeAbrio =>
      'No pudimos abrir el aviso de privacidad. Inténtalo de nuevo más tarde.';

  @override
  String get entradaAvisoAbrirIndicacion => 'Se abre en el navegador';

  @override
  String get entradaErrorCodigoIncorrecto =>
      'El código no es correcto. Revísalo e inténtalo otra vez.';

  @override
  String get entradaErrorCodigoVencido => 'El código venció. Pide otro.';

  @override
  String get entradaErrorCelularRechazado => 'Número de celular no válido.';

  @override
  String get entradaErrorCuentaSuspendida =>
      'Tu cuenta está suspendida. Si crees que es un error, escríbenos.';

  @override
  String get entradaErrorConflicto =>
      'Este número ya está ligado a otra cuenta. Escríbenos para revisarlo.';

  @override
  String get entradaErrorDatos =>
      'No pudimos procesar la entrada. Inténtalo otra vez.';

  @override
  String get entradaErrorDemasiadosIntentos =>
      'Hiciste muchos intentos. Espera un momento y vuelve a intentarlo.';

  @override
  String get entradaErrorSinConexion =>
      'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.';

  @override
  String get entradaErrorVerificacionNoDisponible =>
      'La verificación por SMS no está disponible en esta versión de la app.';

  @override
  String get entradaErrorApiNoConfigurada =>
      'La app no tiene servidor configurado.';

  @override
  String get entradaErrorGenerico =>
      'Error al iniciar sesión. Inténtalo de nuevo.';

  @override
  String get entradaErrorAvisoNoAceptado =>
      'Debes aceptar el aviso de privacidad antes de continuar.';

  @override
  String get entradaCodigoTitulo => 'Escribe el código';

  @override
  String entradaCodigoEnviadoA(String celular) {
    return 'Lo enviamos al +52 $celular';
  }

  @override
  String get entradaCodigoEtiqueta => 'Código de verificación';

  @override
  String get entradaCodigoError => 'Escribe los 6 dígitos del código';

  @override
  String get entradaEntrar => 'Entrar';

  @override
  String entradaReenviarEn(int segundos) {
    return 'Reenviar en $segundos s';
  }

  @override
  String get entradaReenviarCodigo => 'Reenviar código';

  @override
  String get entradaCambiarNumero => 'Cambiar número';

  @override
  String get previaEntrar => 'Entrar';

  @override
  String get previaRegistrarme => 'Registrarme';

  @override
  String get previaBuscadorTitulo => 'Busca un experto cerca de ti';

  @override
  String get previaBuscadorLeyenda => 'Mecánica · Plomería · Electricidad';

  @override
  String get previaInvitacionTitulo => 'Entra para continuar';

  @override
  String get previaInvitacionDetalle =>
      'Para buscar expertos, pedir cotizaciones y ver su contacto necesitas una cuenta.';

  @override
  String get previaAhoraNo => 'Ahora no';

  @override
  String get previaChipsEtiqueta => 'Oficios';

  @override
  String get previaChipTodos => 'Todos';

  @override
  String get previaChipNoSeCual => 'No sé cuál';

  @override
  String get previaCatalogoTitulo => 'Oficios disponibles';

  @override
  String get previaCargando => 'Cargando oficios';

  @override
  String get previaVacioTitulo => 'Todavía no hay oficios disponibles';

  @override
  String get previaErrorTitulo => 'No pudimos cargar los oficios';

  @override
  String get previaSinConexion =>
      'Sin conexión. Se muestra lo último guardado.';

  @override
  String get previaReintentar => 'Reintentar';

  @override
  String get previaModalidadDomicilio => 'A domicilio';

  @override
  String get previaModalidadTaller => 'En taller';

  @override
  String get previaExplorarTitulo => 'Explorar servicios y trabajos';

  @override
  String get previaExplorarDetalle =>
      'Mira los oficios que hay en Knock sin crear una cuenta.';

  @override
  String get previaVerLista => 'Ver lista';

  @override
  String get previaMapaSemantica => 'Mapa ilustrativo.';

  @override
  String get previaYoAqui => 'Tú estás aquí';

  @override
  String get previaMapaAcercar => 'Acercar';

  @override
  String get previaMapaAlejar => 'Alejar';

  @override
  String get previaMapaMiUbicacion => 'Volver a mi ubicación';

  @override
  String get previaVerMapa => 'Ver mapa';

  @override
  String get previaPanelEtiqueta => 'Panel de técnicos y oficios';

  @override
  String get actividadPedirCotizacion => 'Pide tu primera cotización';

  @override
  String get solicitudTitulo => 'Pedir cotización';

  @override
  String solicitudPasoDeTotal(int paso, int total) {
    return 'Paso $paso de $total';
  }

  @override
  String get solicitudPaso1 => '¿Qué necesitas?';

  @override
  String get solicitudPaso2 => '¿Qué pasa?';

  @override
  String get solicitudPaso3 => '¿Cuándo y dónde?';

  @override
  String get solicitudModalidadDomicilio => 'Va a tu domicilio';

  @override
  String get solicitudModalidadTaller => 'Llevas tu auto al taller';

  @override
  String get solicitudDescripcion => 'Describe el problema';

  @override
  String get solicitudDescripcionAyuda =>
      'Cuéntale al técnico qué pasa, desde cuándo y qué ya intentaste.';

  @override
  String get solicitudDescripcionCorta => 'Escribe al menos 8 caracteres.';

  @override
  String get solicitudDescripcionLarga => 'Escribe como máximo 500 caracteres.';

  @override
  String solicitudFotos(int cantidad) {
    return 'Fotos ($cantidad de 5)';
  }

  @override
  String get solicitudFotoFalta =>
      'Agrega al menos una foto: le dice al técnico qué llevar';

  @override
  String get solicitudFotoMaximo => 'Ya tienes 5 fotos, el máximo.';

  @override
  String get solicitudFotoTomar => 'Tomar foto';

  @override
  String get solicitudFotoElegir => 'Elegir de la galería';

  @override
  String solicitudFotoEtiqueta(int numero, int total) {
    return 'Foto $numero de $total';
  }

  @override
  String solicitudFotoQuitar(int numero) {
    return 'Quitar foto $numero';
  }

  @override
  String get solicitudFotoNoValida =>
      'Esa foto es muy pesada o no es JPG ni PNG. Elige otra.';

  @override
  String get solicitudDia => 'Día';

  @override
  String get solicitudHoy => 'Hoy';

  @override
  String get solicitudFranja => 'Horario';

  @override
  String get solicitudFranjaManana => 'Mañana';

  @override
  String get solicitudFranjaTarde => 'Tarde';

  @override
  String get solicitudFranjaNoche => 'Noche';

  @override
  String get solicitudFaltaDiaYFranja => 'Elige el día y el horario.';

  @override
  String get solicitudTallerAviso => 'Llevarás tu auto al taller';

  @override
  String get solicitudDireccion => 'Calle y número';

  @override
  String get solicitudDireccionAyuda => 'Solo la verá el técnico que elijas.';

  @override
  String get solicitudDireccionCorta => 'Escribe al menos 8 caracteres.';

  @override
  String get solicitudDireccionLarga => 'Escribe como máximo 200 caracteres.';

  @override
  String get solicitudSinZona =>
      'Elige tu zona en Mi cuenta para poder enviar tu solicitud.';

  @override
  String get solicitudSiguiente => 'Siguiente';

  @override
  String get solicitudAtras => 'Atrás';

  @override
  String get solicitudEnviar => 'Enviar solicitud';

  @override
  String get solicitudEnviando => 'Enviando…';

  @override
  String get solicitudEnviada => 'Solicitud enviada';

  @override
  String get solicitudDescartar => 'Descartar borrador';

  @override
  String solicitudEspera(int segundos) {
    return 'Hiciste muchos intentos. Espera $segundos segundos.';
  }

  @override
  String get solicitudErrorContenidoRechazado =>
      'No se permite este tipo de contenido (groserías, ofensas o datos personales), por eso no se envió. Cámbialo e inténtalo de nuevo.';

  @override
  String get solicitudErrorModeracion =>
      'No pudimos revisar tu descripción en este momento. Intenta de nuevo en unos minutos.';

  @override
  String get moderacionRechazadoAlGuardar =>
      'No se permite este tipo de contenido (groserías, ofensas o datos personales), por eso no se guardó. Cámbialo e inténtalo de nuevo.';

  @override
  String get moderacionNoDisponibleAlGuardar =>
      'No pudimos revisar tu texto en este momento, por eso no se guardó. Intenta de nuevo en unos minutos.';

  @override
  String get moderacionLimite =>
      'Hiciste muchos cambios seguidos y no los pudimos revisar. Espera unos minutos y vuelve a guardar.';

  @override
  String get solicitudErrorOpcionNoDisponible =>
      'Ese oficio o esa colonia ya no están disponibles. Elige otra opción.';

  @override
  String get solicitudNoDisponible => 'Esta solicitud ya no está disponible.';

  @override
  String get solicitudDetalleTitulo => 'Tu solicitud';

  @override
  String get solicitudEstadoEnviada => 'Enviada';

  @override
  String get solicitudEstadoCotizando => 'Recibiendo cotizaciones';

  @override
  String get solicitudEstadoCita => 'Cita confirmada';

  @override
  String get solicitudEstadoTerminada => 'Terminada';

  @override
  String get solicitudEstadoCancelada => 'Cancelada';

  @override
  String get solicitudEstadoVencida => 'Vencida';

  @override
  String get solicitudEstadoEnProceso => 'En proceso';

  @override
  String solicitudCuando(String dia, String franja) {
    return '$dia, $franja';
  }

  @override
  String solicitudTotalFotos(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String get solicitudVolverActividad => 'Volver a Actividad';

  @override
  String solicitudVerCotizaciones(int cantidad) {
    return 'Ver y elegir ($cantidad)';
  }

  @override
  String get cotizacionTitulo => 'Cotizaciones';

  @override
  String get cotizacionOrdenRecomendadas => 'Recomendadas';

  @override
  String get cotizacionOrdenPrecio => 'Menor precio';

  @override
  String get cotizacionOrdenCalificacion => 'Mejor calificadas';

  @override
  String get cotizacionOrdenPronto => 'Más pronto';

  @override
  String cotizacionMostrandoDe(int mostradas, int total) {
    return 'Te mostramos $mostradas de $total';
  }

  @override
  String get cotizacionTiposMixtos =>
      'Las cotizaciones cubren cosas distintas: revisa qué incluye cada una';

  @override
  String cotizacionPrecioFijo(String precio) {
    return '$precio';
  }

  @override
  String cotizacionPrecioRango(String minimo, String maximo) {
    return 'De $minimo a $maximo';
  }

  @override
  String cotizacionPrecioVisita(String precio) {
    return 'Visita: $precio';
  }

  @override
  String cotizacionTope(String tope) {
    return 'Hasta $tope';
  }

  @override
  String get cotizacionRequiereAprobacion =>
      'Si el precio sube, el técnico te pedirá tu aprobación';

  @override
  String get cotizacionEtiquetaVerificado => 'Verificado';

  @override
  String get cotizacionEtiquetaMejorPrecio => 'Mejor precio';

  @override
  String get cotizacionEtiquetaPronto => 'Puede ir más pronto';

  @override
  String get cotizacionSinCalificaciones => 'Sin calificaciones';

  @override
  String cotizacionCalificacion(String calificacion) {
    return '$calificacion de 5';
  }

  @override
  String cotizacionNivelVerificacion(String nivel) {
    return 'Verificación $nivel';
  }

  @override
  String cotizacionCuando(String dia, String hora) {
    return '$dia a las $hora';
  }

  @override
  String get cotizacionMotivoSinCotizaciones =>
      'Todavía no hay cotizaciones. Te avisaremos cuando llegue la primera.';

  @override
  String get cotizacionMotivoVencida =>
      'Esta solicitud venció. Puedes pedir una nueva.';

  @override
  String get cotizacionMotivoCancelada => 'Esta solicitud se canceló.';

  @override
  String get cotizacionYaElegida =>
      'Ya elegiste una cotización para esta solicitud.';

  @override
  String get cotizacionVerMiVisita => 'Ver mi visita';

  @override
  String get cotizacionElegir => 'Elegir';

  @override
  String cotizacionConfirmarTitulo(String tecnico) {
    return '¿Eliges a $tecnico?';
  }

  @override
  String get cotizacionConfirmarAvisoContacto =>
      'Al elegir, verás el teléfono del técnico y él verá la dirección de tu servicio. Las demás cotizaciones se cerrarán.';

  @override
  String get cotizacionConfirmar => 'Confirmar elección';

  @override
  String get cotizacionCancelar => 'Cancelar';

  @override
  String get cotizacionEligiendo => 'Confirmando tu elección…';

  @override
  String get cotizacionCitaConfirmada => 'Cita confirmada';

  @override
  String cotizacionTelefono(String telefono) {
    return 'Teléfono: $telefono';
  }

  @override
  String cotizacionWhatsapp(String whatsapp) {
    return 'WhatsApp: $whatsapp';
  }

  @override
  String get cotizacionSinTelefono =>
      'Este técnico no publicó un teléfono. Podrás escribirle por el chat cuando esté disponible';

  @override
  String cotizacionLugar(String direccion) {
    return 'Lugar: $direccion';
  }

  @override
  String get cotizacionListo => 'Listo';

  @override
  String get cotizacionRetirada =>
      'Esta cotización ya no está disponible. Elige otra.';

  @override
  String get cotizacionErrorEleccion =>
      'No pudimos confirmar tu elección. Intenta de nuevo.';

  @override
  String get visitaTitulo => 'Tu visita';

  @override
  String get visitaVerificado => 'Verificado';

  @override
  String get visitaSinVerificar => 'Sin verificar';

  @override
  String visitaCuando(String dia, String hora) {
    return '$dia a las $hora';
  }

  @override
  String get visitaCodigoTitulo => 'Tu código';

  @override
  String visitaCodigoRegla(String tecnico) {
    return 'Pídele a $tecnico que te diga este código en la puerta. Si no lo sabe, no abras.';
  }

  @override
  String visitaCodigoEtiqueta(String digitos) {
    return 'Código: $digitos';
  }

  @override
  String get visitaOcultarCodigo => 'Ocultar código';

  @override
  String get visitaMostrarCodigo => 'Mostrar código';

  @override
  String get visitaCodigoOculto => 'Código oculto';

  @override
  String get visitaMotivoUsado =>
      'El técnico ya confirmó su llegada con este código.';

  @override
  String get visitaMotivoVencido => 'Este código ya venció.';

  @override
  String get visitaMotivoBloqueada =>
      'Esta visita quedó bloqueada por seguridad. El equipo de Knock la revisará.';

  @override
  String get visitaMotivoNoAplica => 'Esta cita no necesita código.';

  @override
  String get visitaTaller => 'Cita en el taller';

  @override
  String visitaDireccionTaller(String direccion) {
    return 'Dirección: $direccion';
  }

  @override
  String get visitaComoLlegar => 'Cómo llegar';

  @override
  String get visitaSinMapas =>
      'No encontramos una app de mapas. Copia la dirección para buscarla.';

  @override
  String get visitaLlamar => 'Llamar';

  @override
  String get visitaWhatsapp => 'WhatsApp';

  @override
  String visitaNoSePudoAbrir(String numero) {
    return 'No se pudo abrir la app. El número es $numero.';
  }

  @override
  String get visitaAvisar => 'Avisar a alguien de confianza';

  @override
  String get visitaNoDisponible => 'Esta visita ya no está disponible.';

  @override
  String get visitaSinConexion =>
      'Sin conexión. Te mostramos los datos guardados de tu visita.';

  @override
  String get visitaEstadoConfirmada => 'Confirmada';

  @override
  String get visitaEstadoEnCurso => 'En curso';

  @override
  String get visitaEstadoTerminada => 'Terminada';

  @override
  String get visitaEstadoCancelada => 'Cancelada';

  @override
  String get avisoTitulo => 'Avisar a alguien de confianza';

  @override
  String get avisoVistaPrevia => 'Así llegará tu mensaje';

  @override
  String get avisoElige => '¿A quién le avisas?';

  @override
  String get avisoSinContactos =>
      'Agrega a alguien de confianza para avisarle cuando tengas una visita';

  @override
  String get avisoPrivacidad =>
      'Tus contactos se guardan solo en este teléfono';

  @override
  String get avisoAgregarContacto => 'Agregar contacto';

  @override
  String get avisoEditarContacto => 'Editar contacto';

  @override
  String cuentaVersionDeLaApp(String version) {
    return 'Knock · versión $version';
  }

  @override
  String avisoBorrarContacto(String nombre) {
    return 'Borrar a $nombre';
  }

  @override
  String avisoEditarA(String nombre) {
    return 'Editar a $nombre';
  }

  @override
  String get avisoNombre => 'Nombre';

  @override
  String get avisoCelular => 'Celular (10 dígitos)';

  @override
  String get avisoGuardar => 'Guardar';

  @override
  String get avisoCancelar => 'Cancelar';

  @override
  String get avisoErrorNombre => 'Escribe un nombre de 2 a 40 caracteres';

  @override
  String get avisoErrorCelular => 'Escribe los 10 números del celular';

  @override
  String get avisoErrorRepetido => 'Ese celular ya está en tu lista';

  @override
  String get avisoErrorLleno =>
      'Ya tienes 10 contactos. Borra uno para agregar otro.';

  @override
  String get avisoEnviarSms => 'Enviar por SMS';

  @override
  String get avisoEnviarWhatsapp => 'Enviar por WhatsApp';

  @override
  String get avisoCompartir => 'Compartir sin guardar';

  @override
  String get avisoSinApp =>
      'No encontramos una app para enviar. Usa «Compartir».';

  @override
  String get avisoNoPermitido => 'Esta visita ya no permite avisos';

  @override
  String get avisoSinRegistro =>
      'No pudimos registrar el aviso; puedes enviarlo de todos modos';

  @override
  String get avisoSinDatos =>
      'No pudimos preparar el aviso. Intenta de nuevo con conexión.';

  @override
  String get avisoLocalEncabezado => 'Hoy recibo a un técnico de Knock.';

  @override
  String avisoLocalVerificado(String nombre) {
    return 'Se llama $nombre y está verificado por Knock.';
  }

  @override
  String avisoLocalSinVerificar(String nombre) {
    return 'Se llama $nombre; todavía no está verificado.';
  }

  @override
  String avisoLocalCuando(String dia, String hora) {
    return 'Viene el $dia a las $hora.';
  }

  @override
  String get avisoLocalRecomendacion =>
      'Le pediré el código en la puerta antes de abrir.';

  @override
  String get cuentaContactosConfianza => 'Contactos de confianza';

  @override
  String get avisoCerrar => 'Cerrar';

  @override
  String get cuentaDescargarTitulo => 'Descargar mis datos';

  @override
  String get cuentaDescargarNoDisponible =>
      'La descarga de tus datos todavía no está disponible en esta versión.';

  @override
  String get cuentaDescargarCargando => 'Revisando tu archivo…';

  @override
  String get cuentaDescargarSinPedir =>
      'Aún no has pedido tu archivo. Lo preparamos en un máximo de 48 horas.';

  @override
  String get cuentaDescargarEnPreparacion =>
      'Estamos preparando tu archivo. Puede tardar hasta 48 horas.';

  @override
  String cuentaDescargarLista(String fecha) {
    return 'Tu archivo está listo. El enlace vence el $fecha.';
  }

  @override
  String get cuentaDescargarVencida =>
      'Tu archivo anterior venció. Puedes pedirlo otra vez.';

  @override
  String get cuentaDescargarPedir => 'Pedir mi archivo';

  @override
  String get cuentaActualizar => 'Actualizar';

  @override
  String get cuentaDescargarAbrir => 'Descargar';

  @override
  String get cuentaDescargarPedida =>
      'Pedimos tu archivo. Puede tardar hasta 48 horas.';

  @override
  String get cuentaDescargarYaEnCurso => 'Ya estamos preparando tu archivo.';

  @override
  String get cuentaDescargarNoAbrio => 'No pudimos abrir el enlace.';

  @override
  String get cuentaReintentar => 'Reintentar';

  @override
  String get cuentaVerificacionNoDisponible =>
      'No pudimos consultar tu verificación ahora';

  @override
  String get cuentaConsentimientosCargando => 'Cargando tus consentimientos…';

  @override
  String get cuentaConsentimientosVacio =>
      'No hay consentimientos para mostrar.';

  @override
  String get cuentaConsentimientoPromociones => 'Promociones y novedades';

  @override
  String get cuentaConsentimientoPromocionesDetalle =>
      'Ofertas de expertos y noticias de Knock';

  @override
  String get cuentaConsentimientoEncuestas => 'Encuestas para mejorar Knock';

  @override
  String get cuentaConsentimientoEncuestasDetalle =>
      'Preguntas cortas después de un servicio';

  @override
  String get cuentaConsentimientoRecomendaciones =>
      'Recomendaciones personalizadas';

  @override
  String get cuentaConsentimientoRecomendacionesDetalle =>
      'Sugerencias según tu casa y tu auto';

  @override
  String get cuentaConsentimientoAviso => 'Aviso de privacidad';

  @override
  String get cuentaConsentimientoTerminos => 'Términos y condiciones';

  @override
  String get cuentaConsentimientoOtro => 'Otro consentimiento';

  @override
  String get cuentaConsentimientoObligatorio =>
      'Obligatorio: no se puede apagar';

  @override
  String cuentaConsentimientoRegistro(String version, String fecha) {
    return 'Versión $version · $fecha';
  }

  @override
  String get opinionesTitulo => 'Opiniones';

  @override
  String get actividadEnCurso => 'En curso';

  @override
  String get actividadTerminados => 'Terminados';

  @override
  String actividadCotizacionesListas(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total cotizaciones listas',
      one: '1 cotización lista',
    );
    return '$_temp0';
  }

  @override
  String get actividadVerYElegir => 'Ver y elegir';

  @override
  String get actividadVerVisita => 'Ver visita';

  @override
  String get actividadVerDetalle => 'Ver detalle';

  @override
  String get actividadCalificada => 'Calificada';

  @override
  String get actividadVaciaServiciosTitulo => 'Aún no tienes servicios';

  @override
  String get actividadPedirPrimera => 'Pedir mi primera cotización';

  @override
  String get actividadCargarMas => 'Cargar más';

  @override
  String actividadErrorLimite(int segundos) {
    return 'Hiciste muchos intentos. Espera $segundos segundos.';
  }

  @override
  String get actividadErrorServidor =>
      'Algo salió mal de nuestro lado. Intenta de nuevo.';

  @override
  String get actividadSesionVencida => 'Tu sesión venció. Entra de nuevo.';

  @override
  String get actividadDatosInvalidos => 'Recibimos datos que no entendimos.';

  @override
  String get actividadMensajesError => 'No pudimos cargar tus mensajes.';

  @override
  String get actividadMensajesReintentar => 'Reintentar mensajes';

  @override
  String get solicitudVolverAPedir => 'Volver a pedir';

  @override
  String get avisosBandejaNoDisponible => 'Ese aviso ya no está disponible.';

  @override
  String get avisosBandejaCargando => 'Cargando tus avisos…';

  @override
  String get avisosBandejaError => 'No pudimos cargar tus avisos.';

  @override
  String get avisosBandejaVaciaTitulo => 'Sin avisos por ahora';

  @override
  String get avisosBandejaVaciaDetalle =>
      'Aquí verás cuando te lleguen cotizaciones o se confirme una visita.';

  @override
  String get avisosBandejaMarcarLeidos => 'Marcar leídos';

  @override
  String get avisosBandejaNuevo => 'Nuevo';

  @override
  String get avisosPreferenciasCargando => 'Cargando tus preferencias…';

  @override
  String get avisosPreferenciasError => 'No pudimos cargar tus preferencias.';

  @override
  String get avisosSiempreActivo => 'Siempre activo';

  @override
  String get avisosTipoCotizaciones => 'Nuevas cotizaciones';

  @override
  String get avisosTipoCotizacionesDetalle =>
      'Cuando un experto responde tu solicitud';

  @override
  String get avisosTipoMensajes => 'Mensajes';

  @override
  String get avisosTipoMensajesDetalle => 'De las personas con las que hablas';

  @override
  String get avisosTipoVisitas => 'Visitas y citas';

  @override
  String get avisosTipoVisitasDetalle => 'Confirmaciones, cambios y llegada';

  @override
  String get avisosTipoSolicitudes => 'Solicitudes';

  @override
  String get avisosTipoSolicitudesDetalle => 'Solicitudes nuevas y sus cambios';

  @override
  String get avisosTipoOpiniones => 'Opiniones y respuestas';

  @override
  String get avisosTipoOpinionesDetalle => 'Cuando opinan o responden';

  @override
  String get avisosTipoVerificaciones => 'Verificación';

  @override
  String get avisosTipoVerificacionesDetalle => 'El estado de tu verificación';

  @override
  String get avisosTipoSeguridad => 'Seguridad';

  @override
  String get avisosTipoSeguridadDetalle => 'Avisos de tu cuenta';

  @override
  String get avisosTipoPromociones => 'Promociones y novedades';

  @override
  String get avisosTipoPromocionesDetalle => 'Ofertas y noticias de Knock';

  @override
  String get avisosTipoOtros => 'Otros avisos';

  @override
  String get avisosTipoOtrosDetalle => 'Avisos de Knock';

  @override
  String get conversacionesSinConexion => 'Sin conexión';

  @override
  String get conversacionesGlobo => 'Mensajes';

  @override
  String conversacionesGloboConTotal(String total) {
    return 'Mensajes, $total';
  }

  @override
  String get conversacionesCargando => 'Cargando conversaciones…';

  @override
  String get conversacionesVacias =>
      'Aún no tienes conversaciones. El chat se abre al recibir cotizaciones.';

  @override
  String conversacionesNoLeidos(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total mensajes sin leer',
      one: '1 mensaje sin leer',
    );
    return '$_temp0';
  }

  @override
  String get chatEnvioCampo => 'Escribe un mensaje';

  @override
  String get chatEnvioEnviar => 'Enviar';

  @override
  String get chatEnvioPendiente => 'Enviando…';

  @override
  String get chatEnvioFallido => 'No se envió';

  @override
  String get chatEnvioReintentar => 'Reintentar';

  @override
  String get chatEnvioDescartar => 'Descartar';

  @override
  String get chatEnvioMuyLargo => 'El mensaje admite hasta 1000 caracteres.';

  @override
  String get chatEnvioCaracterNoPermitido =>
      'El mensaje tiene caracteres que no se pueden enviar.';

  @override
  String get chatEnvioErrorContenido =>
      'No se permite este tipo de contenido (groserías u ofensas), por eso no se envió. Cámbialo e inténtalo de nuevo.';

  @override
  String chatEnvioErrorLimite(int segundos) {
    return 'Enviaste muchos mensajes. Espera $segundos segundos.';
  }

  @override
  String get chatEnvioErrorNoDisponible =>
      'No pudimos enviar el mensaje. Intenta de nuevo en un momento.';

  @override
  String get chatEnvioConversacionNoDisponible =>
      'Esta conversación ya no está disponible.';

  @override
  String get conversacionCerradaPorEliminacion =>
      'Esta persona eliminó su cuenta. Ya no se puede seguir la conversación.';

  @override
  String get conversacionCuentaEliminada => 'Cuenta eliminada';

  @override
  String get cotizarHoraAyuda =>
      'Escribe solo los números en 24 horas: 1745 es 17:45.';

  @override
  String get chatEnvioCerrada => 'La conversación está cerrada.';

  @override
  String get conversacionAtras => 'Atrás';

  @override
  String get conversacionTitulo => 'Conversación';

  @override
  String get conversacionCargando => 'Cargando conversación…';

  @override
  String get conversacionSinMensajes => 'Escribe el primer mensaje.';

  @override
  String get conversacionSinEnVivo => 'Sin conexión en vivo';

  @override
  String get conversacionActualizar => 'Actualizar';

  @override
  String get conversacionVerAnteriores => 'Ver mensajes anteriores';

  @override
  String get conversacionTu => 'Tú';

  @override
  String get conversacionCerradaCancelada =>
      'La solicitud se canceló; la conversación está cerrada.';

  @override
  String get conversacionCerradaVencida =>
      'La solicitud venció; la conversación está cerrada.';

  @override
  String get conversacionCerradaOtraElegida =>
      'Se eligió otra cotización; la conversación está cerrada.';

  @override
  String get conversacionCerradaDescartada =>
      'La solicitud se descartó; la conversación está cerrada.';

  @override
  String get conversacionPreguntar => 'Preguntar';

  @override
  String get conversacionChatear => 'Chatear';

  @override
  String get conversacionAbrirError =>
      'No pudimos abrir el chat. Intenta de nuevo en un momento.';

  @override
  String get conversacionMenu => 'Más opciones';

  @override
  String get conversacionVerPerfil => 'Ver su perfil';

  @override
  String get conversacionReportar => 'Reportar';

  @override
  String get conversacionBloquear => 'Bloquear';

  @override
  String get conversacionRapidaFoto => '¿Me manda una foto?';

  @override
  String get conversacionRapidaColonia => '¿Cuál es su colonia?';

  @override
  String get conversacionRapidaDia => '¿Qué día le acomoda?';

  @override
  String get conversacionRapidaMateriales => 'Llevo los materiales';

  @override
  String get conversacionRapidaCuando => '¿Cuándo puede venir?';

  @override
  String get conversacionRapidaIncluye => '¿Incluye materiales?';

  @override
  String get conversacionRapidaTarda => '¿Cuánto tarda?';

  @override
  String get conversacionRapidaEnCamino => '¿Ya viene en camino?';

  @override
  String get conversacionRapidaGracias => 'Gracias';

  @override
  String get chatContactoOculto =>
      'El número se comparte al elegir una cotización; te sugerimos no compartirlo antes.';

  @override
  String reputacionNivel(String nivel) {
    return 'Nivel: $nivel';
  }

  @override
  String get reputacionNuevo => 'Nuevo';

  @override
  String get reputacionConfiable => 'Confiable';

  @override
  String get reputacionDestacado => 'Destacado';

  @override
  String get trabajoProximasVisitas => 'Próximas visitas';

  @override
  String get trabajoErrorServidor =>
      'Algo salió mal de nuestro lado. Intenta de nuevo.';

  @override
  String get trabajoSinConexion =>
      'Sin conexión. Desliza hacia abajo para intentar de nuevo.';

  @override
  String trabajoEspera(int segundos) {
    return 'Hiciste muchos intentos. Espera $segundos segundos.';
  }

  @override
  String get trabajoVerificacionPendiente =>
      'Verifica tu perfil para completar tu información de técnico.';

  @override
  String get trabajoVisitasVacio =>
      'Cuando te elijan, tus visitas aparecerán aquí';

  @override
  String get trabajoEnviadasVacio => 'Aquí verás las cotizaciones que envíes';

  @override
  String get trabajoCanceladaPorCliente => 'Cancelada por el cliente';

  @override
  String get trabajoTerminadasTitulo => 'Terminadas';

  @override
  String get trabajoTerminadasVacio => 'Aquí verás tus trabajos terminados';

  @override
  String get trabajoResumenTitulo => 'Resumen';

  @override
  String get trabajoCargarMas => 'Cargar más';

  @override
  String get trabajoCargandoMas => 'Cargando más trabajos…';

  @override
  String get trabajoYaLlegue => 'Ya llegué';

  @override
  String trabajoTrabajosTerminados(int total) {
    return 'Trabajos terminados: $total';
  }

  @override
  String trabajoCalificacion(double nota) {
    final intl.NumberFormat notaNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String notaString = notaNumberFormat.format(nota);

    return 'Calificación: $notaString';
  }

  @override
  String get trabajoVerificacion => 'Mi verificación';

  @override
  String get trabajoReputacion => 'Mi reputación';

  @override
  String get trabajoDisponibleCargando => 'Cargando tu disponibilidad…';

  @override
  String trabajoHola(String nombre) {
    return 'Hola, $nombre';
  }

  @override
  String get trabajoHolaSinNombre => 'Hola';

  @override
  String trabajoAtencion(String atencion) {
    String _temp0 = intl.Intl.selectLogic(atencion, {
      'domicilio': 'A domicilio',
      'taller': 'En taller',
      'ambos': 'En taller y a domicilio',
      'other': 'Sin modalidad',
    });
    return '$_temp0';
  }

  @override
  String get trabajoSinOficio => 'Sin oficio';

  @override
  String get trabajoEstasDisponible => 'Estás disponible hoy';

  @override
  String get trabajoNoEstasDisponible => 'No estás disponible hoy';

  @override
  String get trabajoDisponibleSi => 'Te llegan solicitudes de tu zona';

  @override
  String get trabajoDisponibleNo => 'Actívalo para empezar a recibir trabajos';

  @override
  String trabajoSeccionConTotal(String titulo, int total) {
    return '$titulo ($total)';
  }

  @override
  String get trabajoNueva => 'Nueva';

  @override
  String trabajoHaceMinutos(int minutos) {
    String _temp0 = intl.Intl.pluralLogic(
      minutos,
      locale: localeName,
      other: 'Hace $minutos min',
      zero: 'Hace un momento',
    );
    return '$_temp0';
  }

  @override
  String trabajoHaceHoras(int horas) {
    return 'Hace $horas h';
  }

  @override
  String trabajoHaceDias(int dias) {
    String _temp0 = intl.Intl.pluralLogic(
      dias,
      locale: localeName,
      other: 'Hace $dias días',
      one: 'Hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get trabajoConsejoResponder =>
      'Si respondes en menos de 15 minutos, es más probable que te elijan.';

  @override
  String get trabajoCerrarConsejo => 'Cerrar aviso';

  @override
  String get trabajoSoloColonia =>
      'Solo ves la colonia. La dirección exacta aparece cuando el cliente acepta tu cotización.';

  @override
  String get trabajoContadorEnviadas => 'cotizaciones enviadas';

  @override
  String get trabajoContadorAceptadas => 'aceptadas';

  @override
  String get trabajoContadorTerminados => 'trabajos terminados';

  @override
  String trabajoContadorMas(int total) {
    return '$total+';
  }

  @override
  String get trabajoNivelDetalle => 'Mira tu reputación y responde opiniones';

  @override
  String get visitaAusenteBoton => 'El cliente no estaba';

  @override
  String get visitaAusenteExplicacion =>
      'Se registra que el cliente no estaba. A ti no se te penaliza. Solo se puede dentro de la ventana de la cita.';

  @override
  String get visitaAusenteConfirmar => 'Registrar que no estaba';

  @override
  String get visitaAusenteRegistrada => 'Registramos que el cliente no estaba.';

  @override
  String get visitaAusenteFueraDeVentana =>
      'Ahora no se puede registrar: solo dentro de la ventana de la cita.';

  @override
  String get visitaTecnicoAusenteBoton => 'El técnico no se presentó';

  @override
  String get visitaTecnicoAusenteExplicacion =>
      'Confirma solo si el técnico no llegó. Se puede registrar desde 15 minutos hasta 2 horas después de la hora de la cita.';

  @override
  String get visitaTecnicoAusenteConfirmar => 'Registrar que no llegó';

  @override
  String get visitaTecnicoAusenteRegistrada =>
      'Registraste que el técnico no se presentó.';

  @override
  String get visitaTerminarBoton => 'Terminar servicio';

  @override
  String get visitaTerminarFotos => 'Fotos del trabajo terminado (de 1 a 5)';

  @override
  String get visitaTerminarDescripcion => '¿Qué hiciste?';

  @override
  String get visitaTerminarDescripcionAyuda => 'De 8 a 500 caracteres.';

  @override
  String get visitaTerminarRecomendacion =>
      'Recomendación para el cliente (opcional)';

  @override
  String get visitaTerminarSinSubida =>
      'La subida de fotos todavía no está disponible, así que no puedes terminar el servicio desde la app.';

  @override
  String get visitaTerminarNoEnCurso =>
      'Esta visita no está en curso: no se puede terminar.';

  @override
  String get visitaTerminarHecho => 'Servicio terminado.';

  @override
  String get llegadaTitulo => 'Confirmar llegada';

  @override
  String get llegadaCargando => 'Cargando tu visita…';

  @override
  String get llegadaInstruccion =>
      'Pide en la puerta el código de 4 dígitos y escríbelo aquí.';

  @override
  String get llegadaCodigo => 'Código de 4 dígitos';

  @override
  String get llegadaConfirmar => 'Ya llegué';

  @override
  String get llegadaConfirmando => 'Confirmando…';

  @override
  String get llegadaConfirmada =>
      'Llegada confirmada. La visita está en curso.';

  @override
  String llegadaHora(String hora) {
    return 'Hora de llegada: $hora';
  }

  @override
  String get llegadaIncorrecto =>
      'El código no coincide. Confirma que estás en la dirección correcta.';

  @override
  String llegadaIntentos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Te quedan $n intentos',
      one: 'Te queda 1 intento',
    );
    return '$_temp0';
  }

  @override
  String get llegadaCuatroDigitos => 'Escribe los 4 dígitos.';

  @override
  String get llegadaBloqueada =>
      'Esta visita quedó bloqueada por seguridad. El equipo de Knock la revisará.';

  @override
  String get llegadaYaUsado => 'Este código ya se usó.';

  @override
  String get llegadaVencido => 'El código de esta visita ya venció.';

  @override
  String get llegadaCancelada => 'Esta visita se canceló.';

  @override
  String get errorFueraDeVentana =>
      'Podrás confirmar la llegada el día de la cita, desde las 00:00.';

  @override
  String get errorVisitaNoVigente => 'Esta visita ya no está vigente.';

  @override
  String get llegadaTaller => 'Esta cita es en el taller y no necesita código.';

  @override
  String get llegadaNoTecnico =>
      'Solo el técnico de la visita puede confirmar la llegada.';

  @override
  String get llegadaNoDisponible => 'Esta visita ya no está disponible.';

  @override
  String get llegadaAunNo => 'Podrás confirmar tu llegada el día de la cita.';

  @override
  String get llegadaReintentoCuenta =>
      'Si el código era incorrecto, este reintento cuenta como intento.';

  @override
  String llegadaEspera(int segundos) {
    return 'Hiciste muchos intentos. Espera $segundos segundos.';
  }

  @override
  String get agendaCargando => 'Cargando tu agenda…';

  @override
  String get agendaError => 'No pudimos cargar tu agenda.';

  @override
  String get agendaVacia => 'No tienes visitas próximas.';

  @override
  String get agendaSinMapa =>
      'La ubicación de las visitas no está disponible en el mapa.';

  @override
  String get agendaVerMas => 'Ver más visitas';

  @override
  String agendaEstado(String estado) {
    String _temp0 = intl.Intl.selectLogic(estado, {
      'confirmada': 'Confirmada',
      'en_curso': 'En curso',
      'terminada': 'Terminada',
      'cancelada': 'Cancelada',
      'no_presentado': 'No se presentó',
      'other': 'Estado no disponible',
    });
    return '$_temp0';
  }

  @override
  String agendaModalidad(String modalidad) {
    String _temp0 = intl.Intl.selectLogic(modalidad, {
      'domicilio': 'A domicilio',
      'taller': 'En taller',
      'other': 'Modalidad no disponible',
    });
    return '$_temp0';
  }

  @override
  String get opinionesCargando => 'Cargando las opiniones…';

  @override
  String get opinionesError => 'No pudimos cargar las opiniones.';

  @override
  String get opinionesNoDisponible => 'Ese técnico ya no está disponible.';

  @override
  String get opinionesReintentar => 'Reintentar';

  @override
  String get opinionesVacio =>
      'Aún sin opiniones. Las primeras llegan después de su primer servicio por Knock.';

  @override
  String opinionesCopia(String fecha) {
    return 'Sin conexión. Es lo que viste el $fecha; puede estar desactualizado.';
  }

  @override
  String opinionesPromedio(String promedio) {
    return '★ $promedio de 5';
  }

  @override
  String opinionesTotal(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total opiniones',
      one: '1 opinión',
    );
    return '$_temp0';
  }

  @override
  String opinionesEstrellas(int estrellas, int total) {
    return '$estrellas estrellas: $total';
  }

  @override
  String get opinionesVerTodas => 'Ver las opiniones';

  @override
  String get opinionesVerMas => 'Ver más';

  @override
  String get opinionesServicioVerificado => 'Servicio verificado';

  @override
  String get opinionesAnonima => 'Usuario eliminado';

  @override
  String opinionesRespuesta(String texto) {
    return 'Respuesta del técnico: $texto';
  }

  @override
  String get opinionesPuntualidad => 'Puntualidad';

  @override
  String get opinionesCalidad => 'Calidad';

  @override
  String get opinionesPrecioJusto => 'Precio justo';

  @override
  String get opinionesTrato => 'Trato';

  @override
  String get opinionesCalificarTitulo => 'Califica el servicio';

  @override
  String get opinionesCalificarPregunta => '¿Cómo te fue?';

  @override
  String get opinionesCalificarBoton => 'Calificar el servicio';

  @override
  String opinionesEstrellaBoton(int estrella) {
    return '$estrella de 5 estrellas';
  }

  @override
  String opinionesParteBoton(String parte, int estrella) {
    return '$parte: $estrella de 5 estrellas';
  }

  @override
  String get opinionesPorPartes => 'Por partes (opcional)';

  @override
  String get opinionesComentario => 'Cuéntale a otros cómo fue';

  @override
  String get opinionesGuardarConfianza =>
      'Guardar en mis técnicos de confianza';

  @override
  String get opinionesPublicar => 'Publicar opinión';

  @override
  String get opinionesPublicando => 'Publicando…';

  @override
  String get opinionesElige => 'Elige cuántas estrellas para continuar';

  @override
  String get opinionesEnviada => 'Recibimos tu opinión. ¡Gracias!';

  @override
  String get opinionesErrorNoPermitida =>
      'Esta visita ya no se puede calificar: ya opinaste o pasaron los 30 días.';

  @override
  String get opinionesErrorYaRespondida => 'Esta opinión ya tiene respuesta.';

  @override
  String get opinionesVisitaNoDisponible => 'Esa visita ya no está disponible.';

  @override
  String get opinionesResponder => 'Responder';

  @override
  String get opinionesRespuestaCampo => 'Tu respuesta';

  @override
  String get opinionesRespuestaPublicar => 'Publicar respuesta';

  @override
  String get opinionesRespuestaPublicada => 'Publicamos tu respuesta.';

  @override
  String get cuentaPendientesCargando => 'Revisando lo que tienes pendiente…';

  @override
  String get cuentaPendientesVacio =>
      'No tienes citas ni cotizaciones abiertas.';

  @override
  String get cuentaPendientesTitulo => 'Lo que tienes pendiente';

  @override
  String cuentaPendientesCitas(int total) {
    return 'Citas abiertas: $total';
  }

  @override
  String cuentaPendientesCotizaciones(int total) {
    return 'Cotizaciones abiertas: $total';
  }

  @override
  String get cuentaPendientesNota =>
      'Al programar la eliminación se cancelan tus solicitudes abiertas y las cotizaciones pendientes, y avisamos a las personas involucradas.';

  @override
  String get cuentaEliminarTitulo => 'Eliminar cuenta';

  @override
  String get cuentaEliminarPregunta =>
      '¿Seguro que quieres eliminar tu cuenta?';

  @override
  String get cuentaEliminarGracia =>
      'Tu cuenta quedará programada para eliminarse en 7 días y puedes cancelarlo antes.';

  @override
  String get cuentaEliminarEscribe => 'Escribe ELIMINAR para confirmar';

  @override
  String get cuentaEliminarVerifica =>
      'Por seguridad, confirma tu celular con un código por SMS.';

  @override
  String get cuentaEliminarCelular => 'Tu celular (10 dígitos)';

  @override
  String get cuentaEliminarEnviarCodigo => 'Enviarme el código';

  @override
  String get cuentaEliminarCodigo => 'Código de 6 dígitos';

  @override
  String get cuentaEliminarVerificacionRechazada =>
      'No pudimos confirmar tu identidad con ese número. Usa el celular de esta cuenta y pide otro código.';

  @override
  String get cuentaEliminarNoPermitida =>
      'No se puede eliminar ahora: ya está programada o tienes una visita en curso.';

  @override
  String get cuentaEliminarEnviando => 'Un momento…';

  @override
  String get cuentaEliminarBoton => 'Eliminar mi cuenta';

  @override
  String get cuentaEliminarMejorNo => 'Mejor no';

  @override
  String get cuentaEliminarOpcionProgramada => 'Eliminar en 7 días';

  @override
  String get cuentaEliminarOpcionProgramadaSub =>
      'Puedes cancelarlo antes de que se cumpla el plazo.';

  @override
  String get cuentaEliminarOpcionAhora => 'Eliminar ahora';

  @override
  String get cuentaEliminarOpcionAhoraSub =>
      'Definitiva: no se puede cancelar ni deshacer.';

  @override
  String get cuentaEliminarAhoraPierdes =>
      'Se borra de inmediato: tu perfil y tu foto, tu historial de trabajos, tus mensajes, tu casa y tu auto, y tus técnicos de confianza.';

  @override
  String get cuentaEliminarAhoraConserva =>
      'Se conserva: tus opiniones, pero sin tu nombre (aparecen como «Usuario eliminado»), y los reportes de seguridad: 730 días desde que se deciden, y los abiertos o en apelación hasta resolverse.';

  @override
  String get cuentaEliminarAhoraSinPlazo =>
      'No hay plazo para arrepentirte: al confirmar cerramos tu sesión y no podrás recuperar la cuenta.';

  @override
  String get cuentaEliminarAhoraBoton => 'Eliminar mi cuenta ahora';

  @override
  String get cuentaEliminadaAhora =>
      'Tu cuenta se eliminó. Estamos terminando de borrar tus datos.';

  @override
  String get tecnicoDejarTitulo => 'Dejar de ser técnico';

  @override
  String get tecnicoDejarPregunta => '¿Dejar de ser técnico?';

  @override
  String get tecnicoDejarSub => 'Conservas tu cuenta de cliente';

  @override
  String get tecnicoDejarOculta =>
      'Se ocultan tu perfil, tus servicios y tus fotos de trabajo.';

  @override
  String get tecnicoDejarCotizaciones =>
      'Se retiran tus cotizaciones y se cancelan tus visitas confirmadas; avisamos a tus clientes.';

  @override
  String get tecnicoDejarConserva =>
      'Tu cuenta de cliente se conserva y no se cierra tu sesión.';

  @override
  String get tecnicoDejarEscribe => 'Escribe ELIMINAR para confirmar';

  @override
  String get tecnicoDejarBoton => 'Dejar de ser técnico';

  @override
  String get tecnicoDejarMejorNo => 'Mejor no';

  @override
  String get tecnicoDejarNoPermitido =>
      'No puedes dejar de ser técnico ahora: tienes una visita en curso. Termínala e inténtalo de nuevo.';

  @override
  String get tecnicoDejarListo =>
      'Dejaste de ser técnico. Sigues con tu cuenta de cliente.';

  @override
  String get usoYaHayTexto => 'Ya escribiste algo';

  @override
  String get usoYaHayTextoDetalle =>
      '¿Quieres reemplazarlo con el texto sugerido o agregarlo al final?';

  @override
  String get usoReemplazar => 'Reemplazar';

  @override
  String get usoAgregar => 'Agregar al final';

  @override
  String get usoCancelar => 'Cancelar';

  @override
  String get usoEnSolicitud => 'Usar en mi solicitud';

  @override
  String get usoSolicitudListo =>
      'Pusimos el texto en tu solicitud. Puedes editarlo; no se envió nada.';

  @override
  String get usoBorrador => 'Usar borrador';

  @override
  String get usoBorradorListo =>
      'Pusimos el borrador en el formulario. Revísalo y envía cuando quieras; no se envió nada.';

  @override
  String get usoBorradorAjustado =>
      'El precio del borrador se ajustó a lo que permite la app.';

  @override
  String get usoBorradorReferencia => 'Del borrador de IA (no se envía)';

  @override
  String get usoIrACotizar => 'Ir a cotizar con este borrador';

  @override
  String get usoSugerir => 'Sugerir respuesta';

  @override
  String get usoSugerenciaTitulo => 'Respuesta sugerida';

  @override
  String get usoSugerenciaNota =>
      'Se pondrá en el campo del mensaje y no se envía hasta que toques Enviar.';

  @override
  String get usoEnMensaje => 'Usar en el mensaje';

  @override
  String get usoSugerenciaSinChat =>
      'Todavía no hay mensajes en los que basar una respuesta.';

  @override
  String get cuentaEliminacionProgramada =>
      'Tu cuenta está programada para eliminarse';

  @override
  String cuentaEliminacionProgramadaEl(String fecha) {
    return 'Tu cuenta se eliminará el $fecha';
  }

  @override
  String get cuentaEliminacionDetalle =>
      'Tienes 7 días para arrepentirte: antes de que termine el plazo puedes cancelar la eliminación.';

  @override
  String get cuentaEliminacionCargando => 'Revisando tu cuenta…';

  @override
  String get cuentaEliminacionNinguna => 'No tienes una eliminación programada';

  @override
  String get cuentaEliminacionCancelar => 'Cancelar la eliminación';

  @override
  String get cuentaEliminacionCancelada =>
      'Cancelaste la eliminación de tu cuenta';

  @override
  String get cuentaEliminacionNadaQueCancelar =>
      'No hay una eliminación programada que cancelar.';

  @override
  String get cuentaEliminacionIrACuenta => 'Ir a Mi cuenta';

  @override
  String get cuentaEliminacionSalir => 'Salir';

  @override
  String get bloqueosMotivoAcoso => 'Acoso';

  @override
  String get bloqueosMotivoFraude => 'Fraude';

  @override
  String get bloqueosMotivoMalServicio => 'Mal servicio';

  @override
  String get bloqueosMotivoComportamiento => 'Comportamiento inapropiado';

  @override
  String get bloqueosMotivoPeligro => 'Peligro';

  @override
  String get bloqueosMotivoOtro => 'Otra cosa';

  @override
  String get bloqueosTitulo => 'Reportar un problema';

  @override
  String get bloqueosCargando => 'Cargando…';

  @override
  String get bloqueosNoDisponible =>
      'No es posible reportar desde esta visita.';

  @override
  String get bloqueosReintentar => 'Reintentar';

  @override
  String get bloqueosAviso911 => 'Si estás en peligro, llama al 911.';

  @override
  String get bloqueosRecibido => 'Recibimos tu reporte';

  @override
  String get bloqueosVolver => 'Volver';

  @override
  String get bloqueosQuePaso => '¿Qué pasó?';

  @override
  String get bloqueosDescripcion =>
      'Cuéntanos qué pasó (de 8 a 500 caracteres)';

  @override
  String get bloqueosEnviando => 'Enviando…';

  @override
  String get bloqueosEnviar => 'Enviar reporte';

  @override
  String get bloqueosFalta => 'Elige qué pasó y escribe al menos 8 caracteres';

  @override
  String get bloqueosMios => 'Mis reportes';

  @override
  String get bloqueosCargandoLista => 'Cargando tus reportes…';

  @override
  String get bloqueosErrorLista => 'No pudimos cargar tus reportes.';

  @override
  String get bloqueosVacio => 'No has hecho reportes.';

  @override
  String get bloqueosVerMas => 'Ver más';

  @override
  String get bloqueosApelacionEnviada => 'Enviamos tu apelación';

  @override
  String get bloqueosEstadoAbierto => 'En revisión';

  @override
  String get bloqueosEstadoDecidido => 'Decidido';

  @override
  String get bloqueosEstadoEnApelacion => 'En apelación';

  @override
  String get bloqueosEstadoOtro => 'Estado no disponible';

  @override
  String get bloqueosApelar => 'Apelar la decisión';

  @override
  String get bloqueosApelacionTexto =>
      'Explica por qué apelas (de 8 a 500 caracteres)';

  @override
  String get bloqueosEnviarApelacion => 'Enviar apelación';

  @override
  String get bloqueosErrorYaBloqueado => 'Ya habías bloqueado a esta persona.';

  @override
  String get bloqueosErrorApelacion => 'Este reporte ya no se puede apelar.';

  @override
  String get bloqueosPantallaBloquear => 'Bloquear a una persona';

  @override
  String get bloqueosPersonasTitulo => 'Personas bloqueadas';

  @override
  String get bloqueosPersonasCargando => 'Cargando a quién bloqueaste…';

  @override
  String get bloqueosPersonasError => 'No pudimos cargar tus bloqueos.';

  @override
  String get bloqueosPersonasVacio => 'No has bloqueado a nadie.';

  @override
  String get bloqueosBloqueadaEl => 'Bloqueada el';

  @override
  String get bloqueosDesbloquear => 'Desbloquear';

  @override
  String get bloqueosDesbloqueando => 'Desbloqueando…';

  @override
  String get bloqueosDesbloqueada => 'Desbloqueaste a esta persona.';

  @override
  String get bloqueosBloquear => 'Bloquear a esta persona';

  @override
  String get bloqueosBloqueando => 'Bloqueando…';

  @override
  String get bloqueosBloqueada => 'Bloqueaste a esta persona.';

  @override
  String get bloqueosBloquearAviso =>
      'Ya no podrá escribirte ni verte en las búsquedas.';

  @override
  String get bloqueosConfirmarBloqueoTitulo => '¿Bloquear a esta persona?';

  @override
  String get bloqueosConfirmarBloqueo => 'Sí, bloquear';

  @override
  String get bloqueosCancelar => 'Cancelar';

  @override
  String get bloqueosDeshacer => 'Deshacer';

  @override
  String get bloqueosNoEncontrada => 'Esa persona ya no está disponible.';

  @override
  String get bloqueosErrorYaNoBloqueada =>
      'Esa persona ya no estaba bloqueada.';

  @override
  String get bloqueosErrorNoBloquearse => 'No puedes bloquearte a ti mismo.';

  @override
  String get direccionesTitulo => 'Mis direcciones';

  @override
  String get direccionesCargando => 'Cargando tus direcciones…';

  @override
  String get direccionesError => 'No pudimos cargar tus direcciones.';

  @override
  String get direccionesReintentar => 'Reintentar';

  @override
  String get direccionesVacio => 'Aún no tienes direcciones guardadas.';

  @override
  String get direccionesAgregar => 'Agregar dirección';

  @override
  String get direccionesEditar => 'Editar';

  @override
  String get direccionesEliminar => 'Eliminar';

  @override
  String get direccionesPrincipal => 'Principal';

  @override
  String get direccionesSinReferencias => 'Sin referencias';

  @override
  String get direccionesNueva => 'Nueva dirección';

  @override
  String get direccionesEditarTitulo => 'Editar dirección';

  @override
  String get direccionesCalle => 'Calle y número';

  @override
  String get direccionesColoniaCampo => 'Colonia';

  @override
  String get direccionesColoniaAyuda =>
      'Escribe tu colonia: sin ella no se puede guardar la dirección.';

  @override
  String get direccionesReferencias => 'Referencias (opcional)';

  @override
  String direccionesColonia(String colonia) {
    return 'Colonia: $colonia';
  }

  @override
  String direccionesCambiarColonia(String colonia) {
    return 'Usar mi colonia actual: $colonia';
  }

  @override
  String get direccionesMarcarPrincipal => 'Usar como principal';

  @override
  String get direccionesGuardar => 'Guardar dirección';

  @override
  String get direccionesGuardando => 'Guardando…';

  @override
  String get direccionesCancelar => 'Cancelar';

  @override
  String get direccionesConfirmarEliminar => '¿Eliminar esta dirección?';

  @override
  String get direccionesNoDisponible => 'Esa dirección ya no está disponible.';

  @override
  String get visitaReprogramar => 'Reprogramar la cita';

  @override
  String get visitaCancelar => 'Cancelar el servicio';

  @override
  String get visitaCambioPendiente =>
      'Hay un cambio de fecha esperando respuesta. Mientras tanto, la cita actual sigue en pie.';

  @override
  String visitaPropuestaRecibida(String fecha, String hora) {
    return 'Proponen mover la cita al $fecha a las $hora.';
  }

  @override
  String visitaPropuestaEnviada(String fecha, String hora) {
    return 'Propusiste mover la cita al $fecha a las $hora. Esperando respuesta.';
  }

  @override
  String get visitaPropuestaAceptar => 'Aceptar';

  @override
  String get visitaPropuestaRechazar => 'Rechazar';

  @override
  String get visitaPropuestaCerrada => 'Esa propuesta ya no está vigente.';

  @override
  String get visitaCancelarTitulo => '¿Cancelar el servicio?';

  @override
  String get visitaCancelarConfirmar => 'Sí, cancelar';

  @override
  String get visitaCancelarAviso =>
      'Con más de 24 h de anticipación es sin costo. Con menos, queda como cancelación tardía y avisamos de inmediato.';

  @override
  String get visitaCancelarMotivo => '¿Por qué cancelas?';

  @override
  String get visitaMotivoResuelto => 'Ya lo resolví';

  @override
  String get visitaMotivoPlanes => 'Cambié de planes';

  @override
  String get visitaMotivoOtraOpcion => 'Encontré otra opción';

  @override
  String get visitaMotivoOtro => 'Otro motivo';

  @override
  String get visitaCancelada => 'Cancelaste el servicio';

  @override
  String get visitaCanceladaTardia =>
      'Cancelaste el servicio. Quedó como cancelación tardía.';

  @override
  String get visitaYaCerrada => 'Esta visita ya terminó o ya estaba cancelada.';

  @override
  String get visitaReprogramarEnviar => 'Enviar cambio';

  @override
  String get visitaReprogramarExplicacion =>
      'Elige otro día y hora. La otra parte tiene que confirmarlo; mientras tanto la cita actual sigue en pie.';

  @override
  String get visitaDia => 'Día';

  @override
  String get visitaHora => 'Hora';

  @override
  String get visitaFechaMuyCercana =>
      'Elige una hora con al menos 2 horas de anticipación.';

  @override
  String get visitaReprogramacionEnviada =>
      'Enviaste el cambio de fecha. Falta que lo confirmen.';

  @override
  String get visitaNoReprogramable =>
      'Esta cita ya no se puede reprogramar: ya empezó o terminó, hay un cambio pendiente o ya se cambió dos veces.';

  @override
  String get visitaNoTerminadoBoton => 'No se terminó el trabajo';

  @override
  String get visitaNoTerminadoTitulo => '¿No se terminó el trabajo?';

  @override
  String get visitaNoTerminadoCampo => '¿Qué quedó pendiente?';

  @override
  String get visitaNoTerminadoAyuda =>
      'Escribe al menos 8 caracteres. Puedes reportarlo una sola vez, hasta 7 días después.';

  @override
  String get visitaNoTerminadoEnviar => 'Enviar reporte';

  @override
  String get visitaNoTerminadoEnviado =>
      'Enviaste tu reporte. Pasa a revisión.';

  @override
  String get visitaReporteCerrado =>
      'Ya no se puede reportar: pasaron más de 7 días o ya lo reportaste.';

  @override
  String get visitaEnviando => 'Enviando…';

  @override
  String get cotizacionFinalTitulo => 'Cotización final';

  @override
  String get cotizacionFinalExplicacion =>
      'Si la apruebas, el trabajo sigue con este precio. Si la rechazas, pagas solo la visita.';

  @override
  String get cotizacionFinalAprobada => 'Aprobaste la cotización final.';

  @override
  String get cotizacionFinalRechazada =>
      'Rechazaste la cotización final: pagas solo la visita.';

  @override
  String get cotizacionFinalVencida =>
      'La cotización final venció sin respuesta.';

  @override
  String get cotizacionFinalYaDecidida =>
      'Esta cotización final ya se decidió o venció.';

  @override
  String get cotizacionAjusteTitulo => 'Cambio de precio por aprobar';

  @override
  String get cotizacionAjusteExplicacion =>
      'Si lo rechazas, el precio se queda en el tope que ya aprobaste.';

  @override
  String get cotizacionAjusteAprobado => 'Aprobaste el nuevo precio.';

  @override
  String get cotizacionAjusteRechazado => 'Rechazaste el cambio de precio.';

  @override
  String get cotizacionAjusteYaDecidido =>
      'Este cambio de precio ya se decidió o venció.';

  @override
  String cotizacionRespondeAntes(String fecha) {
    return 'Responde antes del $fecha';
  }

  @override
  String get cotizacionAprobar => 'Aprobar';

  @override
  String get cotizacionRechazar => 'Rechazar';

  @override
  String get cotizacionActualizar => 'Actualizar';

  @override
  String get cotizacionCargandoPrecio =>
      'Revisando si hay un precio por aprobar…';

  @override
  String get cotizacionFinalNoDisponible =>
      'La cotización final no está disponible.';

  @override
  String get cotizacionSinAjustes => 'No hay cambios de precio pendientes.';

  @override
  String serviciosPrecioDesde(int precio) {
    return 'Desde \$$precio';
  }

  @override
  String get serviciosSinPerfil => 'Todavía no tienes perfil de técnico.';

  @override
  String get serviciosNoExiste => 'Ese servicio ya no existe.';

  @override
  String get serviciosLimite =>
      'Ya tienes el máximo de 50 servicios. Quita uno para agregar otro.';

  @override
  String get serviciosOficioNoValido => 'Ese oficio no es uno de los tuyos.';

  @override
  String get serviciosOficioMecanica => 'Mecánica';

  @override
  String get serviciosOficioPlomeria => 'Plomería';

  @override
  String get serviciosOficioElectricidad => 'Electricidad';

  @override
  String get serviciosTituloPropio => 'Servicios y precio de referencia';

  @override
  String get serviciosCrearPerfil => 'Crear mi perfil de técnico';

  @override
  String get serviciosCargandoPropios => 'Cargando tus servicios…';

  @override
  String get serviciosErrorPropios => 'No pudimos cargar tus servicios.';

  @override
  String get serviciosReintentar => 'Reintentar';

  @override
  String get serviciosListaParcial =>
      'Por ahora no podemos consultar los servicios que ya tienes guardados. Aquí ves los cambios que hagas ahora.';

  @override
  String get serviciosVacioPropios => 'Aún no agregas servicios.';

  @override
  String get serviciosEditar => 'Editar';

  @override
  String get serviciosQuitar => 'Quitar';

  @override
  String get serviciosAgregar => 'Agregar servicio';

  @override
  String get serviciosErrorNombre => 'Escribe el nombre del servicio';

  @override
  String serviciosErrorNombreMax(int maximo) {
    return 'El nombre admite hasta $maximo caracteres';
  }

  @override
  String serviciosErrorDetalleMax(int maximo) {
    return 'El detalle admite hasta $maximo caracteres';
  }

  @override
  String get serviciosErrorPrecio =>
      'Escribe un precio en pesos, sin decimales y mayor que cero';

  @override
  String get serviciosErrorOficio => 'Elige el oficio';

  @override
  String get serviciosNombre => 'Nombre del servicio';

  @override
  String get serviciosNombreEjemplo => 'Ej. Cambio de llave';

  @override
  String get serviciosDetalle => 'Detalle';

  @override
  String get serviciosPrecio => 'Precio de referencia (pesos)';

  @override
  String get serviciosOficioPregunta => '¿De qué oficio es?';

  @override
  String get serviciosGuardar => 'Guardar servicio';

  @override
  String get serviciosCancelar => 'Cancelar';

  @override
  String get serviciosTituloPublico => 'Servicios y precios';

  @override
  String get serviciosCargandoPublicos => 'Cargando sus servicios…';

  @override
  String get serviciosNoDisponible => 'Ese técnico ya no está disponible.';

  @override
  String get serviciosErrorPublicos => 'No pudimos cargar sus servicios.';

  @override
  String serviciosCopia(String fecha) {
    return 'Sin conexión. Es la copia del $fecha y puede estar desactualizada.';
  }

  @override
  String get serviciosVacioPublico => 'Todavía no publica servicios.';

  @override
  String get serviciosReferencia =>
      'Precios de referencia: no son una cotización.';

  @override
  String get pedirCargandoOpciones => 'Cargando opciones…';

  @override
  String get pedirOficioNoDisponible =>
      'Este oficio ya no está disponible. Puedes escribir lo que pasa.';

  @override
  String get pedirSinOpciones =>
      'No pudimos cargar las opciones. Puedes escribir lo que pasa.';

  @override
  String get pedirOpcionesVacias =>
      'No hay opciones sugeridas: escribe lo que pasa.';

  @override
  String get pedirReintentar => 'Reintentar';

  @override
  String pedirCopiaGuardada(String fecha) {
    return 'Sin conexión: opciones guardadas el $fecha, pueden estar desactualizadas.';
  }

  @override
  String pedirOficioNuevoFallo(String motivo) {
    return 'Tu oficio quedó en tu perfil, pero no pudimos avisar a Knock. $motivo';
  }

  @override
  String get solicitudesAmpliar => 'Pedir también a otros';

  @override
  String get solicitudesAmpliarExplicacion =>
      'Puedes seguir esperando o pedir también a otros expertos cerca.';

  @override
  String get solicitudesAmpliada => 'Listo: pedimos cotización a más expertos.';

  @override
  String get solicitudesNoAmpliable => 'Esta solicitud ya no se puede ampliar.';

  @override
  String get solicitudesNoDisponible => 'Esta solicitud ya no está disponible.';

  @override
  String get cuentaNumeroTitulo => 'Cambiar mi número';

  @override
  String get cuentaRecuperarTitulo => 'Recuperar mi cuenta';

  @override
  String get cuentaNumeroExplicacion =>
      'Te mandaremos un código por SMS al número nuevo. Tu cuenta, tus trabajos y tus mensajes se quedan igual.';

  @override
  String get cuentaRecuperarExplicacion =>
      'Escribe tu número anterior, qué cuenta es y tu número nuevo. Te mandaremos un código al número nuevo.';

  @override
  String get cuentaNumeroAnterior => 'Tu número anterior (10 dígitos)';

  @override
  String get cuentaNumeroNuevo => 'Número nuevo (10 dígitos)';

  @override
  String get cuentaTipoCliente => 'Soy cliente';

  @override
  String get cuentaTipoTecnico => 'Soy técnico';

  @override
  String get cuentaNumeroCodigo => 'Código de 6 números';

  @override
  String get cuentaNumeroEnviarCodigo => 'Enviarme el código';

  @override
  String get cuentaNumeroConfirmar => 'Confirmar';

  @override
  String get cuentaNumeroEntendido => 'Entendido';

  @override
  String get cuentaNumeroOtro => 'Usar otro número';

  @override
  String get cuentaNumeroEnUso => 'Ese número ya pertenece a otra cuenta.';

  @override
  String get cuentaNumeroCambiado => 'Tu número cambió.';

  @override
  String get cuentaRecuperarRecibida =>
      'Recibimos tu solicitud. Una persona del equipo la revisará.';

  @override
  String get verificacionCargando => 'Cargando tu verificación…';

  @override
  String get verificacionReintentar => 'Reintentar';

  @override
  String get verificacionSinVerificar => 'Sin verificar';

  @override
  String get verificacionSinVerificarDetalle =>
      'La verificación es opcional y le da más confianza a tus clientes.';

  @override
  String get verificacionFotosBorradas =>
      'Tus fotos se borraron porque no se revisaron a tiempo. Puedes enviarlas de nuevo.';

  @override
  String get verificacionEnRevision => 'En revisión';

  @override
  String get verificacionEnRevisionDetalle => 'Revisamos en menos de 24 h';

  @override
  String get verificacionVerificadoBasico => 'Verificado: básica';

  @override
  String get verificacionVerificadoCompleto => 'Verificado: completa';

  @override
  String get verificacionVerificadoDetalle =>
      'Tu perfil muestra la insignia de verificado.';

  @override
  String get verificacionNoVerificado => 'No se pudo verificar';

  @override
  String get verificacionSinMotivo => 'No se indicó el motivo.';

  @override
  String verificacionEnviadaEl(String fecha) {
    return 'Enviada el $fecha';
  }

  @override
  String get verificacionEnvioNoDisponible =>
      'Enviar tus fotos desde la app todavía no está disponible.';

  @override
  String get tecnicosMapaCargando => 'Cargando expertos en el mapa…';

  @override
  String get tecnicosMapaError => 'No pudimos cargar los expertos del mapa.';

  @override
  String get tecnicosMapaVacio => 'No hay expertos en esta zona del mapa.';

  @override
  String get tecnicosOrdenRecomendados => 'Recomendados';

  @override
  String get tecnicosOrdenCalificacion => 'Mejor calificados';

  @override
  String get tecnicosOrdenDistancia => 'Más cercanos';

  @override
  String tecnicosRadio(int km) {
    return 'Hasta $km km';
  }

  @override
  String get tecnicosSugerenciasCargando => 'Buscando sugerencias…';

  @override
  String get tecnicosSinSugerencias => 'No hay sugerencias para ese texto.';

  @override
  String get tecnicosReintentarSugerencias => 'Reintentar sugerencias';

  @override
  String get tecnicosOficiosCargando => 'Cargando los oficios…';

  @override
  String get tecnicosOficiosVacio => 'Todavía no hay oficios disponibles.';

  @override
  String get tecnicosSinTrabajos =>
      'Todavía no hay fotos de trabajos terminados.';

  @override
  String get tecnicosTusOficios => 'Tus oficios';

  @override
  String tecnicosCercaDeTi(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n expertos cerca de ti',
      one: '1 experto cerca de ti',
    );
    return '$_temp0';
  }

  @override
  String get tecnicosMapaVerExpertos => 'Ver dónde están los expertos';

  @override
  String get visitaSinCodigoTaller =>
      'Cita en el taller: no usa código de llegada.';

  @override
  String get visitaCodigoElDia => 'Podrás validar el código el día de la cita.';

  @override
  String get visitaCodigoNoDisponible =>
      'El código de esta cita ya no se puede validar.';

  @override
  String get tecnicosListadoTitulo => 'Expertos';

  @override
  String get asistenteNoDisponible =>
      'El asistente de IA no está disponible. Puedes seguir sin él.';

  @override
  String get asistenteEjemplo => 'Esto es un ejemplo: no lo generó una IA.';

  @override
  String get asistenteLimite =>
      'Llegaste al límite de uso del asistente. Inténtalo más tarde.';

  @override
  String get asistenteCargando => 'Consultando al asistente…';

  @override
  String get asistenteReintentar => 'Reintentar';

  @override
  String get asistenteGeneradoPorIa =>
      'Generado por IA. Revísalo antes de usarlo.';

  @override
  String get asistenteDePlantilla =>
      'Respuesta automática de plantilla: no la generó una IA.';

  @override
  String get asistenteTitulo => 'Asistente Knock';

  @override
  String get asistenteEscribe => '¿Qué necesitas arreglar?';

  @override
  String get asistenteSinTurno => 'Cuéntale tu problema al asistente.';

  @override
  String get asistenteEnviar => 'Enviar';

  @override
  String get asistentePideFoto => 'Agrega una foto al armar tu solicitud.';

  @override
  String get asistenteArmarSolicitud => 'Revisar y editar mi solicitud';

  @override
  String get asistenteResumenTitulo => 'Resumen de la conversación';

  @override
  String get asistenteResumenVacio => 'Todavía no hay nada que resumir.';

  @override
  String get asistenteSabe => 'Lo que sabes';

  @override
  String get asistentePorConfirmar => 'Por confirmar';

  @override
  String get asistenteQueLlevar => 'Qué llevar';

  @override
  String get asistenteBorradorTitulo => 'Borrador de cotización';

  @override
  String get asistentePrecio => 'Precio sugerido (MXN)';

  @override
  String get asistenteTiempo => 'Tiempo estimado';

  @override
  String get asistenteDia => 'Día';

  @override
  String get asistenteNota => 'Nota para el cliente';

  @override
  String get asistenteNadaSeEnvia =>
      'Es un borrador: nada se envía desde aquí.';

  @override
  String get asistenteRangoTitulo => 'Rango de precio';

  @override
  String get asistenteRangoVacio =>
      'Todavía no hay referencia de precio para este trabajo.';

  @override
  String get asistenteBitacoraTitulo => 'Bitácora del trabajo';

  @override
  String get asistenteBitacoraVacia =>
      'Aún no guardas bitácora para este trabajo.';

  @override
  String get asistenteUnoPorLinea =>
      'Un elemento por línea, hasta 10 de 200 caracteres.';

  @override
  String get asistenteGuardar => 'Guardar en bitácora';

  @override
  String get asistenteGuardada => 'Bitácora guardada.';

  @override
  String asistenteRango(String minimo, String maximo) {
    return 'De $minimo a $maximo MXN';
  }

  @override
  String asistenteMuestras(String n, String fuente) {
    return 'Muestras: $n. Fuente: $fuente.';
  }

  @override
  String asistenteCopia(String fecha) {
    return 'Sin conexión. Esta es la copia del $fecha; puede estar desactualizada.';
  }

  @override
  String get cotizarSinPerfil =>
      'Necesitas un perfil de técnico para ver esto.';

  @override
  String get cotizarYaNoSeCotiza => 'Esta solicitud ya no admite cotizaciones.';

  @override
  String get cotizarYaCotizada =>
      'Ya enviaste una cotización para esta solicitud.';

  @override
  String get cotizarCupoLleno =>
      'Esta solicitud ya tiene el máximo de cotizaciones.';

  @override
  String get cotizarTitulo => 'Cotizar';

  @override
  String get trabajoDescartar => 'Descartar';

  @override
  String get trabajoDescartarTitulo => '¿Descartar esta solicitud?';

  @override
  String get trabajoDescartarExplicacion => 'Ya no la verás en tu lista.';

  @override
  String get trabajoConservarSolicitud => 'Conservar solicitud';

  @override
  String get trabajoConfirmarDescarte => 'Sí, descartar';

  @override
  String get trabajoNoDescartable => 'Esta solicitud ya no se puede descartar.';

  @override
  String get cotizarNuevas => 'Solicitudes nuevas';

  @override
  String cotizarPrefiere(String cuando) {
    return 'Prefiere: $cuando';
  }

  @override
  String get cotizarNuevasVacio => 'No tienes solicitudes nuevas.';

  @override
  String get cotizarVer => 'Ver y cotizar';

  @override
  String get cotizarVerPropia => 'Ver mi cotización';

  @override
  String get cotizarEnviadas => 'Cotizaciones enviadas';

  @override
  String get cotizarEnviadasVacio => 'Todavía no has enviado cotizaciones.';

  @override
  String get cotizarCargando => 'Cargando…';

  @override
  String get cotizarTipoLabel => 'Tipo de precio';

  @override
  String get cotizarPrecio => 'Precio en pesos';

  @override
  String get cotizarPrecioVisita => 'Precio de la visita en pesos';

  @override
  String get cotizarPrecioMin => 'Mínimo en pesos';

  @override
  String get cotizarPrecioMax => 'Máximo en pesos';

  @override
  String get cotizarDia => 'Día de la visita';

  @override
  String get cotizarHora => 'Hora (HH:mm)';

  @override
  String cotizarPrecioVisitaRango(int minimo, int maximo) {
    return 'De $minimo a $maximo pesos.';
  }

  @override
  String cotizarErrorMontoVisita(int minimo, int maximo) {
    return 'Escribe un número entero de $minimo a $maximo.';
  }

  @override
  String get cotizarSinDias =>
      'Ya no quedan días disponibles para esta solicitud.';

  @override
  String get cotizarErrorMonto => 'Escribe un número entero de 1 a 200 000.';

  @override
  String get cotizarErrorMaximo =>
      'El máximo debe ser un entero mayor que el mínimo, hasta 200 000.';

  @override
  String get cotizarErrorDia => 'Elige un día.';

  @override
  String get cotizarErrorHora => 'Escribe la hora como 09:30.';

  @override
  String get cotizarEnviar => 'Enviar cotización';

  @override
  String get cotizarEnviada => 'Cotización enviada';

  @override
  String get cotizarRequiereAprobacion =>
      'El cliente tendrá que aprobar el precio final.';

  @override
  String get cotizarSinAprobacion => 'No requiere otra aprobación del cliente.';

  @override
  String cotizarFotoDe(int numero) {
    return 'Foto $numero de la solicitud';
  }

  @override
  String cotizarTope(int monto) {
    return 'Tope: \$$monto';
  }

  @override
  String cotizarMonto(int monto) {
    return '\$$monto';
  }

  @override
  String cotizarRango(int min, int max) {
    return '\$$min a \$$max';
  }

  @override
  String cotizarCuando(String dia, String franja) {
    return '$dia · $franja';
  }

  @override
  String cotizarTipo(String tipo) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'fijo': 'Precio fijo',
      'rango': 'Rango',
      'visita': 'Por visita',
      'other': '$tipo',
    });
    return '$_temp0';
  }

  @override
  String cotizarFranja(String franja) {
    String _temp0 = intl.Intl.selectLogic(franja, {
      'manana': 'Mañana',
      'tarde': 'Tarde',
      'noche': 'Noche',
      'other': '$franja',
    });
    return '$_temp0';
  }

  @override
  String cotizarEstado(String estado) {
    String _temp0 = intl.Intl.selectLogic(estado, {
      'enviada': 'Esperando respuesta',
      'aceptada': 'Aceptada',
      'rechazada': 'Rechazada',
      'retirada': 'Retirada',
      'other': '$estado',
    });
    return '$_temp0';
  }

  @override
  String get precioFinalBoton => 'Enviar cotización final';

  @override
  String get precioAjusteBoton => 'Proponer otro precio';

  @override
  String get precioFinalExplicacion =>
      'Solo aplica a las visitas de diagnóstico. El cliente la aprueba o la rechaza.';

  @override
  String get precioFinalMonto => 'Precio final en pesos';

  @override
  String get precioFinalDescripcion => '¿Qué incluye?';

  @override
  String get precioDescripcionAyuda => 'De 8 a 500 caracteres.';

  @override
  String get precioMontoAyuda => 'Pesos sin centavos, mayor que cero.';

  @override
  String get precioFinalEnviar => 'Enviar al cliente';

  @override
  String get precioFinalEnviada =>
      'Enviamos tu cotización final. Falta que el cliente la apruebe.';

  @override
  String get precioFinalNoPermitida =>
      'Ahora no se puede enviar: solo una vez, con la visita de diagnóstico en curso.';

  @override
  String get precioAjusteCargando => 'Buscando tu cotización aceptada…';

  @override
  String get precioAjusteSinCotizacion =>
      'No encontramos la cotización aceptada de esta visita.';

  @override
  String get precioAjusteMonto => 'Nuevo precio total en pesos';

  @override
  String precioAjusteMinimo(int monto) {
    return 'Mínimo $monto pesos.';
  }

  @override
  String get precioAjusteMotivo => '¿Por qué cambia el precio?';

  @override
  String get precioAjusteMotivoAyuda => 'De 10 a 300 caracteres.';

  @override
  String get precioAjusteEnviar => 'Proponer al cliente';

  @override
  String get precioAjusteEnviado =>
      'Enviamos tu propuesta. Falta que el cliente la apruebe.';

  @override
  String get precioAjusteMotivoRechazado =>
      'No se permite este tipo de contenido (groserías, ofensas o datos personales), por eso no se envió. Cambia el motivo.';

  @override
  String get precioAjusteSinRevision =>
      'No pudimos revisar el motivo en este momento. Intenta de nuevo en unos minutos.';

  @override
  String get precioAjusteNoPermitido =>
      'Ahora no se puede proponer: la visita debe estar en curso y sin otro cambio pendiente.';

  @override
  String get visitaPermisoFotosTitulo => 'Fotos del trabajo';

  @override
  String get visitaPermisoFotosCasilla =>
      'Permitir que estas fotos se muestren en el perfil del técnico y en Explorar';

  @override
  String get visitaPermisoFotosDetalle =>
      'Es opcional. Solo se muestran con tu permiso y después de una revisión de contenido. Puedes cambiar tu respuesta.';

  @override
  String get visitaPermisoFotosGuardado => 'Guardamos tu respuesta.';

  @override
  String get visitaPermisoFotosCargando => 'Cargando tu respuesta…';

  @override
  String get suspensionApelar => 'Apelar la suspensión';

  @override
  String get suspensionTitulo => 'Tu apelación';

  @override
  String get suspensionDetalle =>
      'Verifica tu número con un código por SMS. Esto no inicia sesión.';

  @override
  String get suspensionEnviarCodigo => 'Enviarme el código';

  @override
  String get suspensionVerificar => 'Verificar';

  @override
  String get suspensionSinConsulta =>
      'No hay una apelación disponible para consultar. Si quieres apelar, escribe tus motivos.';

  @override
  String get suspensionTexto => 'Tus motivos';

  @override
  String get suspensionTextoAyuda => 'Escribe entre 8 y 500 caracteres.';

  @override
  String get suspensionPresentar => 'Enviar apelación';

  @override
  String get suspensionNoDisponible => 'No hay una apelación disponible.';

  @override
  String get suspensionNoPermitida => 'No se puede presentar otra apelación.';

  @override
  String get suspensionVerificarOtraVez =>
      'Verifica tu número otra vez con un código por SMS.';

  @override
  String get suspensionVolver => 'Volver';

  @override
  String suspensionEstado(String estado) {
    String _temp0 = intl.Intl.selectLogic(estado, {
      'pendiente': 'Tu apelación está en revisión.',
      'aceptada': 'Tu apelación fue aceptada.',
      'rechazada': 'Tu apelación fue rechazada.',
      'other': 'Estado de tu apelación: $estado',
    });
    return '$_temp0';
  }

  @override
  String suspensionPresentadaEl(String fecha) {
    return 'Presentada el $fecha';
  }

  @override
  String suspensionResueltaEl(String fecha) {
    return 'Resuelta el $fecha';
  }

  @override
  String get cotizarReferenciaTitulo => 'Referencia de mercado';

  @override
  String cotizarReferenciaRango(int p25, int p75, int mediana) {
    return 'Otros técnicos cobran de \$$p25 a \$$p75. Lo más común: \$$mediana.';
  }

  @override
  String get cotizarReferenciaCategoria => 'Referencia general del oficio.';

  @override
  String get cotizarReferenciaSinDatos =>
      'Todavía no hay suficientes datos para darte una referencia.';

  @override
  String get cotizarReferenciaUsarRango => 'Usar este rango';

  @override
  String get bloqueoChatConfirmarTexto =>
      'No podrán escribirse. No se le avisa que la bloqueaste. Puedes deshacerlo.';

  @override
  String get bloqueoChatDeshecho =>
      'Desbloqueaste a esta persona. Puede tardar hasta un minuto en poder escribirse de nuevo.';

  @override
  String get bloqueoChatNoDisponible =>
      'Esta conversación ya no está disponible.';

  @override
  String get bloqueoChatErrorServicio =>
      'No pudimos bloquear ahora; no se cambió nada. Intenta de nuevo en un momento.';

  @override
  String get bloqueoChatSeccion => 'Bloqueadas desde un chat';

  @override
  String get bloqueoChatVacio => 'No has bloqueado a nadie desde un chat.';

  @override
  String get sugerenciaOficioBoton => 'Sugerir oficio con mi foto';

  @override
  String get sugerenciaOficioAvisoTitulo =>
      '¿Usar tu foto para sugerirte el oficio?';

  @override
  String get sugerenciaOficioAvisoTexto =>
      'Para sugerirte un oficio, Knock enviará esta foto a un servicio de inteligencia artificial de Microsoft (Azure) que la analiza fuera de México. Solo se envía si aceptas ahora y Knock no la guarda para esto.';

  @override
  String get sugerenciaOficioEnviar => 'Enviar la foto';

  @override
  String get sugerenciaOficioNoEnviar => 'No enviar';

  @override
  String get sugerenciaOficioRotuloAzure =>
      'Sugerencia automática a partir de tu foto, hecha con inteligencia artificial de Microsoft. Puede equivocarse; tú eliges.';

  @override
  String get sugerenciaOficioRotuloReglas =>
      'Coincide con las palabras de tu descripción. No es un análisis de tu foto. Tú eliges.';

  @override
  String get sugerenciaOficioSinSugerencia =>
      'No estamos seguros. Elige el oficio que mejor describa tu problema.';

  @override
  String get sugerenciaOficioFotoNoUsable =>
      'No pudimos usar esa foto. Prueba con otra o elige el oficio.';

  @override
  String get sugerenciaOficioNoSePudo =>
      'No pudimos pedir la sugerencia. Revisa tu descripción y tu foto.';

  @override
  String sugerenciaOficioEspera(int segundos) {
    return 'Hiciste muchas consultas. Espera $segundos segundos.';
  }

  @override
  String get sugerenciaOficioNoDisponible =>
      'La sugerencia no está disponible. Puedes elegir el oficio.';

  @override
  String get consentimientoTitulo => 'Antes de tomar las fotos';

  @override
  String get consentimientoDetalle =>
      'Para verificarte pedimos tu CURP y fotos de tu INE y de tu cara. La verificación es opcional.';

  @override
  String get consentimientoAviso =>
      'Tu CURP y tus fotos se usan para verificar tu identidad. Las fotos se guardan cifradas y, si nadie las revisa en 7 días, se borran. El detalle está en el aviso de privacidad.';

  @override
  String get consentimientoVerAviso => 'Ver el aviso de privacidad';

  @override
  String get consentimientoCasilla =>
      'Acepto que Knock use mis datos biométricos (fotos de mi INE y de mi cara) para verificar mi identidad.';

  @override
  String get consentimientoFalta =>
      'Para tomar las fotos necesitamos tu permiso. Marca la casilla para continuar.';

  @override
  String get consentimientoContinuar => 'Continuar';

  @override
  String get consentimientoCurp => 'Tu CURP';

  @override
  String get verificacionCurpInvalida => 'Revisa tu CURP: son 18 caracteres';

  @override
  String get verificacionEmpezar => 'Verificar mi identidad';

  @override
  String get verificacionIntentarDeNuevo => 'Intentar de nuevo';

  @override
  String get verificacionSubirNivel => 'Subir a completa';

  @override
  String get fotoIneFrente => 'INE frente';

  @override
  String get fotoIneReverso => 'INE reverso';

  @override
  String get fotoSelfie => 'Selfie';

  @override
  String get fotoInstruccionIne =>
      'Pon tu INE en una superficie lisa, con el teléfono en horizontal y buena luz.';

  @override
  String get fotoInstruccionSelfie =>
      'Mira de frente a la cámara, con buena luz y la cara completa.';

  @override
  String get fotoTomar => 'Tomar foto';

  @override
  String get fotoRepetir => 'Repetir';

  @override
  String fotoRepetirDe(String foto) {
    return 'Repetir $foto';
  }

  @override
  String fotoLista(String foto) {
    return '$foto, lista';
  }

  @override
  String get fotoVertical =>
      'La foto quedó en vertical. Pon el teléfono en horizontal y tómala de nuevo.';

  @override
  String get fotoMuyPequena => 'La foto es muy pequeña. Tómala de nuevo.';

  @override
  String get fotoMuyOscura =>
      'La foto está muy oscura. Busca más luz y tómala de nuevo.';

  @override
  String get fotoReflejo =>
      'La foto tiene un reflejo o demasiada luz. Cambia el ángulo y tómala de nuevo.';

  @override
  String get fotoBorrosa =>
      'La foto salió borrosa. Sostén firme el teléfono y tómala de nuevo.';

  @override
  String get fotoIlegible => 'No pudimos usar esa foto. Tómala de nuevo.';

  @override
  String get fotoSinCamara => 'No pudimos abrir la cámara de este teléfono.';

  @override
  String get verificacionRevisar => 'Revisa tus fotos';

  @override
  String get verificacionEnviar => 'Enviar';

  @override
  String verificacionSubiendo(int numero, int total) {
    return 'Subiendo foto $numero de $total…';
  }

  @override
  String get verificacionEnlaceVencido =>
      'Tu captura venció. Vuelve a tomar las fotos.';

  @override
  String get verificacionEnRevisionAviso => 'Tus fotos ya están en revisión.';

  @override
  String get verificacionVolver => 'Volver a mi verificación';

  @override
  String get verificacionErrorEnRevision =>
      'Ya tienes una verificación en revisión';

  @override
  String get verificacionErrorSoporte =>
      'No pudimos continuar con esta CURP. Escríbenos a soporte para revisarlo.';

  @override
  String get verificacionErrorYaVerificada => 'Ya tienes esta verificación';

  @override
  String get verificacionErrorYaCompleta =>
      'Ya tienes la verificación completa';

  @override
  String get verificacionErrorContenido =>
      'Esa foto no se pudo usar. Tómala de nuevo.';

  @override
  String get verificacionErrorFaltaFoto =>
      'Falta una foto. Tómala para enviar.';

  @override
  String get verificacionErrorEliminacion =>
      'Tu cuenta está por eliminarse; no puedes verificarla ahora.';

  @override
  String get verificacionErrorAviso =>
      'Necesitamos que aceptes el aviso vigente';

  @override
  String get verificacionErrorServidor =>
      'Algo salió mal de nuestro lado. Intenta de nuevo.';

  @override
  String get verificacionErrorSinConexion =>
      'Sin conexión. Intenta de nuevo cuando tengas señal.';

  @override
  String get verificacionErrorNoEncontrada =>
      'No encontramos esa captura. Vuelve a tomar las fotos.';

  @override
  String verificacionEspera(int segundos) {
    return 'Hiciste muchos intentos. Espera $segundos segundos.';
  }

  @override
  String get zonaTitulo => '¿Dónde buscas expertos?';

  @override
  String get zonaDetalle =>
      'Solo guardamos tu colonia y tu código postal, nunca tu ubicación exacta.';

  @override
  String get zonaBuscar => 'Buscar';

  @override
  String get zonaColonias => 'Elige tu colonia';

  @override
  String zonaCodigoPostalCorto(String cp) {
    return 'C.P. $cp';
  }

  @override
  String zonaResumen(String colonia, String cp) {
    return '$colonia, C.P. $cp';
  }

  @override
  String get zonaConfirmar => 'Confirmar';

  @override
  String get zonaCambiar => 'Cambiar';

  @override
  String get zonaAhoraNo => 'Ahora no';

  @override
  String get zonaCodigoPostalAviso => 'Código postal para avisarte';

  @override
  String get zonaMunicipio => 'Municipio (opcional)';

  @override
  String get zonaMunicipioInvalido =>
      'Revisa el municipio: solo letras, espacios, punto, guion o apóstrofo';

  @override
  String get zonaAvisame => 'Avísame cuando lleguen';

  @override
  String get zonaListaRegistrado =>
      '¡Listo! Te avisaremos cuando lleguemos a tu zona.';

  @override
  String get zonaListaYaEstaba => 'Ya estabas en la lista. Te avisaremos.';

  @override
  String zonaDemasiadosIntentos(int segundos) {
    return 'Hiciste muchos intentos. Espera $segundos segundos.';
  }

  @override
  String get zonaNoGuardada =>
      'No pudimos guardar esa colonia. Elígela otra vez o toca «Ahora no».';

  @override
  String get inicioTuZonaCambiar => 'Cambiar zona';

  @override
  String get avisoSolicitudNuevaTitulo => 'Tienes una solicitud nueva';

  @override
  String get avisoSolicitudNuevaCuerpo =>
      'Revísala y cotiza antes de que venza.';

  @override
  String get avisoCotizacionNuevaTitulo => 'Recibiste una cotización';

  @override
  String get avisoCotizacionNuevaCuerpo => 'Ábrela para compararla.';

  @override
  String get avisoCotizacionAceptadaTitulo => 'Te eligieron para un trabajo';

  @override
  String get avisoCotizacionAceptadaCuerpo =>
      'Revisa el día y la hora de la visita.';

  @override
  String get avisoSolicitudSinTecnicosTitulo =>
      'Todavía no hay técnicos disponibles';

  @override
  String get avisoSolicitudSinTecnicosCuerpo =>
      'Tu solicitud sigue abierta. Revisa el detalle.';

  @override
  String get avisoCotizacionVencidaTitulo =>
      'Una solicitud que cotizaste venció';

  @override
  String get avisoCotizacionVencidaCuerpo => 'El cliente no eligió a tiempo.';

  @override
  String get avisoMensajeNuevoTitulo => 'Tienes un mensaje nuevo';

  @override
  String get avisoMensajeNuevoCuerpo => 'Ábrelo en Knock.';

  @override
  String get avisoOpinionNuevaTitulo => 'Tienes una opinión nueva';

  @override
  String get avisoOpinionNuevaCuerpo => 'Léela en tu reputación.';

  @override
  String get avisoVisitaBloqueadaTitulo => 'Visita bloqueada';

  @override
  String get avisoVisitaBloqueadaCuerpo =>
      'Hubo tres intentos fallidos al confirmar la llegada y la visita quedó bloqueada. Revísala en la app.';

  @override
  String get avisoVer => 'Ver';

  @override
  String get avisoPublico => 'Tienes un aviso nuevo';

  @override
  String get avisoCanalCotizaciones => 'Cotizaciones y solicitudes';

  @override
  String get avisoCanalMensajes => 'Mensajes';

  @override
  String get avisoCanalVisitas => 'Visitas y citas';

  @override
  String get avisoCanalSistema => 'Cuenta y seguridad';

  @override
  String get zonaSinColonias =>
      'Aún no tenemos ese código postal. Revisa los 5 números.';

  @override
  String get zonaAtribucion =>
      'Códigos postales y colonias: GeoNames (CC BY 4.0)';

  @override
  String get tecnicosSinZona => 'Aún no hay técnicos en tu zona';

  @override
  String get previaSinTecnicos => 'Aún no hay técnicos en tu zona';

  @override
  String get validacionObligatorio =>
      'Este dato es obligatorio. Escríbelo para continuar.';

  @override
  String validacionLimite(int max) {
    return 'Máximo $max caracteres. Acorta el texto.';
  }

  @override
  String validacionLimiteAlcanzado(int max) {
    return 'Llegaste al máximo de $max caracteres.';
  }

  @override
  String get validacionSoloNumeros =>
      'Escribe solo números, sin letras ni símbolos.';

  @override
  String get validacionCelular =>
      'Escribe los 10 números de tu celular, sin espacios ni letras.';

  @override
  String get validacionCodigo => 'Escribe los 6 números del código.';

  @override
  String get validacionCodigoPostal =>
      'Escribe los 5 números de tu código postal.';

  @override
  String get validacionCorreo =>
      'Escribe un correo válido, como nombre@correo.com.';

  @override
  String get validacionNombre =>
      'Usa solo letras, espacios, apóstrofo, guion o punto.';

  @override
  String get validacionMonto => 'Escribe un monto mayor a cero, solo números.';

  @override
  String get validacionHora => 'Escribe la hora como 09:30 (de 00:00 a 23:59).';

  @override
  String get validacionCaracteres =>
      'Quita los caracteres especiales que no se pueden usar.';

  @override
  String get validacionCompletaParaEnviar =>
      'Completa los datos marcados para poder enviar.';

  @override
  String get reporteRespuestaBoton => 'Reportar respuesta';

  @override
  String get reporteRespuestaTitulo => 'Reportar esta respuesta';

  @override
  String get reporteRespuestaQue => '¿Qué pasó con la respuesta?';

  @override
  String get reporteRespuestaOfensiva => 'Es ofensiva';

  @override
  String get reporteRespuestaPeligrosa => 'Es peligrosa';

  @override
  String get reporteRespuestaIncorrecta => 'Es incorrecta';

  @override
  String get reporteRespuestaOtro => 'Otra cosa';

  @override
  String get reporteRespuestaComentario =>
      'Comentario (opcional, hasta 500 caracteres)';

  @override
  String get reporteRespuestaEnviar => 'Enviar reporte';

  @override
  String get reporteRespuestaGracias => 'Gracias, lo revisaremos';

  @override
  String get avisoNoFuiYo => 'No fui yo';

  @override
  String get avisoRecuperacionRechazada => 'Rechazamos la solicitud';

  @override
  String get avisoRecuperacionSolicitadaTitulo => 'Piden recuperar tu cuenta';

  @override
  String get avisoRecuperacionSolicitadaCuerpo =>
      'Si no fuiste tú, recházalo desde tus avisos.';

  @override
  String get bloqueoAjusteTitulo =>
      'Bloquear Knock con el desbloqueo de tu teléfono';

  @override
  String get bloqueoAjusteExplicacion =>
      'Knock pedirá tu huella, rostro o PIN al abrirla. Tu biometría la guarda y la verifica tu teléfono; Knock no la recibe.';

  @override
  String get bloqueoSinDesbloqueo =>
      'Primero configura un PIN, patrón o huella en tu teléfono.';

  @override
  String get bloqueoTitulo => 'Knock está bloqueado';

  @override
  String get bloqueoDesbloquear => 'Desbloquear';

  @override
  String get bloqueoMotivo => 'Confirma que eres tú para abrir Knock.';

  @override
  String get dispositivoAvisoTitulo =>
      'Este teléfono o esta app parecen modificados';

  @override
  String get dispositivoAvisoCuerpo =>
      'Por tu seguridad, algunas acciones con datos personales no están disponibles aquí. Instala Knock desde Google Play en un teléfono sin modificar.';

  @override
  String get dispositivoAccionNoDisponible =>
      'No disponible en un teléfono modificado';

  @override
  String get visitaPermisoFotosRevisa =>
      'Estas son las fotos que se publicarían. Tócalas para verlas completas.';

  @override
  String get visitaPermisoFotosTexto => 'Texto que aparecería con ellas';

  @override
  String get visitaPermisoFotosSinVista =>
      'No pudimos cargar las fotos. Para autorizar primero necesitas verlas.';

  @override
  String get explorarPerfilNoDisponible =>
      'No pudimos abrir el perfil de este experto.';

  @override
  String get explorarTecnicoNuevo => 'Nuevo';
}
