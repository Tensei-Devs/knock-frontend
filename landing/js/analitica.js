/* Consentimiento y medicion con Google Analytics 4 (spec 004, GA-01..GA-06).
 * Un solo script propio del mismo origen, sin codigo en linea. Si /js/config.js
 * no trae un ID de medicion valido no hace nada: ni aviso ni peticiones. */
(function () {
  'use strict';

  var ID = String(window.KNOCK_GA_ID || '').trim();
  if (!/^G-[A-Z0-9]{4,20}$/.test(ID)) { return; }

  var CLAVE = 'knock-medicion';
  var ACEPTADA = 'aceptada';
  var RECHAZADA = 'rechazada';
  var activa = false;

  window.dataLayer = window.dataLayer || [];
  function gtag() { window.dataLayer.push(arguments); }
  window.gtag = gtag;

  /* Todo denegado por omision (modo de consentimiento v2). */
  gtag('consent', 'default', {
    analytics_storage: 'denied',
    ad_storage: 'denied',
    ad_user_data: 'denied',
    ad_personalization: 'denied'
  });

  function leer() {
    try { return window.localStorage.getItem(CLAVE); } catch (e) { return null; }
  }

  function guardar(valor) {
    try { window.localStorage.setItem(CLAVE, valor); } catch (e) { /* sin almacenamiento: se pregunta de nuevo */ }
  }

  /* Sin consulta ni fragmento. */
  function paginaLimpia() {
    return window.location.origin + window.location.pathname;
  }

  function cargarGtag() {
    var s = document.createElement('script');
    s.async = true;
    s.src = 'https://www.googletagmanager.com/gtag/js?id=' + encodeURIComponent(ID);
    document.head.appendChild(s);
  }

  function activar() {
    if (activa) { return; }
    activa = true;
    window['ga-disable-' + ID] = false;
    gtag('consent', 'update', { analytics_storage: 'granted' });
    gtag('js', new Date());
    gtag('config', ID, {
      page_location: paginaLimpia(),
      allow_google_signals: false,
      allow_ad_personalization_signals: false
    });
    cargarGtag();
  }

  function borrarCookies() {
    var host = window.location.hostname.split('.');
    var dominios = [null, window.location.hostname];
    for (var i = 1; i < host.length - 1; i += 1) { dominios.push('.' + host.slice(i).join('.')); }
    document.cookie.split(';').forEach(function (c) {
      var nombre = c.split('=')[0].trim();
      if (nombre.indexOf('_ga') !== 0) { return; }
      dominios.forEach(function (d) {
        document.cookie = nombre + '=; expires=Thu, 01 Jan 1970 00:00:00 GMT; path=/;' + (d ? ' domain=' + d + ';' : '');
      });
    });
  }

  function desactivar() {
    activa = false;
    window['ga-disable-' + ID] = true;
    gtag('consent', 'update', { analytics_storage: 'denied' });
    borrarCookies();
  }

  /* ---- Aviso de consentimiento: mismo peso para Aceptar y Rechazar ---- */
  var aviso = null;
  var enlacePreferencias = document.getElementById('preferencias-medicion');

  function cerrar() {
    if (aviso && aviso.parentNode) { aviso.parentNode.removeChild(aviso); }
    aviso = null;
  }

  function elegir(valor) {
    guardar(valor);
    cerrar();
    if (valor === ACEPTADA) { activar(); } else { desactivar(); }
    if (enlacePreferencias) { enlacePreferencias.focus(); }
  }

  function boton(texto, valor) {
    var b = document.createElement('button');
    b.type = 'button';
    b.className = 'medicion-boton';
    b.textContent = texto;
    b.addEventListener('click', function () { elegir(valor); });
    return b;
  }

  function mostrarAviso(conFoco) {
    if (aviso) { return; }
    aviso = document.createElement('div');
    aviso.className = 'medicion-aviso';
    aviso.setAttribute('role', 'dialog');
    aviso.setAttribute('aria-labelledby', 'medicion-titulo');
    aviso.setAttribute('aria-describedby', 'medicion-texto');
    var titulo = document.createElement('p');
    titulo.id = 'medicion-titulo';
    titulo.className = 'medicion-titulo';
    titulo.textContent = 'Medición de visitas';
    var texto = document.createElement('p');
    texto.id = 'medicion-texto';
    texto.appendChild(document.createTextNode('Con tu permiso usamos Google Analytics para contar visitas y descargas. Sin tu permiso no medimos nada. Más información en el '));
    var enlace = document.createElement('a');
    enlace.href = '/privacidad/sitio/';
    enlace.textContent = 'aviso de privacidad del sitio web';
    texto.appendChild(enlace);
    texto.appendChild(document.createTextNode('.'));
    var acciones = document.createElement('div');
    acciones.className = 'medicion-acciones';
    var aceptar = boton('Aceptar', ACEPTADA);
    acciones.appendChild(aceptar);
    acciones.appendChild(boton('Rechazar', RECHAZADA));
    aviso.appendChild(titulo);
    aviso.appendChild(texto);
    aviso.appendChild(acciones);
    document.body.insertBefore(aviso, document.body.firstChild);
    if (conFoco) { aceptar.focus(); }
  }

  /* ---- Eventos (GA-05): solo estos, sin datos personales ---- */
  var REDES = { 'instagram.com': 'instagram', 'tiktok.com': 'tiktok', 'x.com': 'x', 'facebook.com': 'facebook' };
  var PAGINAS = { '/privacidad/': 'ver_privacidad', '/terminos/': 'ver_terminos', '/eliminar-cuenta/': 'ver_eliminar_cuenta' };

  function eventoDe(a) {
    var url;
    try { url = new URL(a.href, window.location.origin); } catch (e) { return null; }
    if (url.hostname === 'play.google.com') {
      return ['descarga_play', { boton: url.pathname.indexOf('/apps/testing/') === 0 ? 'beta_web' : 'tienda' }];
    }
    var red = REDES[url.hostname.replace(/^www\./, '')];
    if (red) { return ['clic_red_social', { red: red }]; }
    if (url.origin === window.location.origin && PAGINAS[url.pathname]) { return [PAGINAS[url.pathname], {}]; }
    return null;
  }

  document.addEventListener('click', function (e) {
    var a = e.target && e.target.closest ? e.target.closest('a') : null;
    if (!a) { return; }
    if (a === enlacePreferencias) {
      e.preventDefault();
      mostrarAviso(true);
      return;
    }
    if (!activa) { return; }
    var ev = eventoDe(a);
    if (ev) {
      ev[1].transport_type = 'beacon';
      gtag('event', ev[0], ev[1]);
    }
  });

  /* ---- Arranque ---- */
  if (enlacePreferencias && enlacePreferencias.parentNode) { enlacePreferencias.parentNode.hidden = false; }
  var elegida = leer();
  if (elegida === ACEPTADA) { activar(); } else if (elegida !== RECHAZADA) { mostrarAviso(false); }
})();
