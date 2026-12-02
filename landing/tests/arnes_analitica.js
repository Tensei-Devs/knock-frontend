// Arnés de la prueba CA-E03 de test_terminos_y_ga4.py: corre js/analitica.js contra un navegador
// simulado (sin red) y escribe en la salida estándar un JSON {caso: true|false}.
'use strict';
const fs = require('fs');
const vm = require('vm');

const codigo = fs.readFileSync(process.argv[2], 'utf8');

function elemento(tag) {
  const e = { tag, children: [], listeners: {}, attrs: {}, textContent: '', hidden: false, parentNode: null };
  e.appendChild = (h) => { h.parentNode = e; e.children.push(h); return h; };
  e.insertBefore = (h) => { h.parentNode = e; e.children.unshift(h); return h; };
  e.removeChild = (h) => { e.children = e.children.filter((x) => x !== h); h.parentNode = null; };
  e.setAttribute = (k, v) => { e.attrs[k] = v; };
  e.addEventListener = (t, f) => { e.listeners[t] = f; };
  e.createTextNode = undefined;
  e.focus = () => {};
  return e;
}

function todos(raiz) {
  return [raiz, ...(raiz.children || []).flatMap(todos)];
}

function escenario(id, guardado, ruta) {
  const almacen = {};
  if (guardado) { almacen['knock-medicion'] = guardado; }
  const cuerpo = elemento('body');
  const cabeza = elemento('head');
  const pie = elemento('p');
  pie.hidden = true;
  const preferencias = elemento('a');
  preferencias.parentNode = pie;
  const escuchas = {};
  const documento = {
    body: cuerpo,
    head: cabeza,
    cookie: '',
    createElement: elemento,
    createTextNode: (t) => ({ nodeValue: t, parentNode: null }),
    getElementById: (i) => (i === 'preferencias-medicion' ? preferencias : null),
    addEventListener: (t, f) => { escuchas[t] = f; },
  };
  const ventana = {
    KNOCK_GA_ID: id,
    location: { origin: 'https://knock.example', pathname: ruta || '/', hostname: 'knock.example', search: '?utm_x=1&tel=555', hash: '#frag', href: 'https://knock.example/?utm_x=1&tel=555#frag' },
    localStorage: { getItem: (k) => (k in almacen ? almacen[k] : null), setItem: (k, v) => { almacen[k] = v; } },
  };
  ventana.window = ventana;
  const contexto = vm.createContext({ window: ventana, document: documento, URL, encodeURIComponent, Date, String, Array, RegExp });
  vm.runInContext(codigo, contexto);
  const capa = () => (ventana.dataLayer || []).map((x) => Array.from(x));
  const hojas = () => todos(cabeza).filter((e) => e.tag === 'script');
  const botones = () => todos(cuerpo).filter((e) => e.tag === 'button');
  const pulsa = (texto) => botones().find((b) => b.textContent === texto).listeners.click();
  const enlace = (href) => escuchas.click({ target: { closest: () => ({ href }) }, preventDefault() {} });
  return { ventana, capa, hojas, botones, pulsa, enlace, almacen, cuerpo, preferencias, pie, escuchas };
}

const r = {};
const ID = 'G-ABCDE';
const eventos = (s) => s.capa().filter((x) => x[0] === 'event');

let s = escenario('', null);
r.id_vacio_sin_aviso_ni_peticiones = s.botones().length === 0 && s.hojas().length === 0 && !s.ventana.dataLayer && !s.escuchas.click && s.pie.hidden === true;

s = escenario('no-es-un-id', null);
r.id_con_formato_invalido_no_hace_nada = s.botones().length === 0 && s.hojas().length === 0;

s = escenario(ID, null);
const defecto = s.capa()[0];
r.consentimiento_denegado_por_omision = defecto[0] === 'consent' && defecto[1] === 'default'
  && ['analytics_storage', 'ad_storage', 'ad_user_data', 'ad_personalization'].every((k) => defecto[2][k] === 'denied');
r.sin_eleccion_hay_aviso_con_dos_botones = s.botones().map((b) => b.textContent).join() === 'Aceptar,Rechazar';
r.los_dos_botones_comparten_clase = new Set(s.botones().map((b) => b.className)).size === 1;
r.sin_eleccion_no_se_carga_gtag = s.hojas().length === 0 && s.capa().length === 1;
r.sin_eleccion_los_clics_no_envian = (s.enlace('https://play.google.com/apps/testing/app.knock.mobile'), eventos(s).length === 0);
r.el_enlace_del_pie_se_muestra_con_id = s.pie.hidden === false;

s.pulsa('Aceptar');
r.aceptar_guarda_y_carga_gtag = s.almacen['knock-medicion'] === 'aceptada' && s.hojas().length === 1
  && s.hojas()[0].src === 'https://www.googletagmanager.com/gtag/js?id=' + ID && s.botones().length === 0;
const config = s.capa().find((x) => x[0] === 'config');
r.config_sin_consulta_ni_fragmento_ni_senales = !!config && config[2].page_location === 'https://knock.example/'
  && config[2].allow_google_signals === false && config[2].allow_ad_personalization_signals === false;
const actualizacion = s.capa().find((x) => x[0] === 'consent' && x[1] === 'update');
r.solo_analitica_se_concede = actualizacion[2].analytics_storage === 'granted' && Object.keys(actualizacion[2]).length === 1;

s.enlace('https://play.google.com/apps/testing/app.knock.mobile');
s.enlace('https://play.google.com/store/apps/details?id=app.knock.mobile');
s.enlace('https://www.instagram.com/knock.mx/');
s.enlace('https://x.com/knock_mx');
s.enlace('https://knock.example/privacidad/');
s.enlace('https://knock.example/terminos/');
s.enlace('https://knock.example/eliminar-cuenta/');
s.enlace('https://knock.example/privacidad/sitio/');
s.enlace('https://otro.example/');
const enviados = eventos(s).map((x) => [x[1], JSON.stringify(Object.assign({}, x[2], { transport_type: undefined }))]);
r.eventos_correctos = JSON.stringify(enviados) === JSON.stringify([
  ['descarga_play', '{"boton":"beta_web"}'],
  ['descarga_play', '{"boton":"tienda"}'],
  ['clic_red_social', '{"red":"instagram"}'],
  ['clic_red_social', '{"red":"x"}'],
  ['ver_privacidad', '{}'],
  ['ver_terminos', '{}'],
  ['ver_eliminar_cuenta', '{}'],
]);

// Retirar desde el pie: vuelve el aviso, Rechazar deja de enviar.
s.escuchas.click({ target: { closest: () => s.preferencias }, preventDefault() {} });
r.el_pie_reabre_el_aviso = s.botones().length === 2;
s.pulsa('Rechazar');
const antes = eventos(s).length;
s.enlace('https://play.google.com/apps/testing/app.knock.mobile');
r.tras_retirar_no_se_envia_nada = s.almacen['knock-medicion'] === 'rechazada' && eventos(s).length === antes
  && s.ventana['ga-disable-' + ID] === true;

// Rechazar de entrada: nunca se carga gtag.
s = escenario(ID, null);
s.pulsa('Rechazar');
s.enlace('https://play.google.com/store/apps/details?id=app.knock.mobile');
r.rechazar_no_carga_gtag_ni_envia = s.hojas().length === 0 && eventos(s).length === 0;

// Elección guardada.
s = escenario(ID, 'rechazada');
r.rechazada_guardada_no_pregunta_ni_carga = s.botones().length === 0 && s.hojas().length === 0;
s = escenario(ID, 'aceptada');
r.aceptada_guardada_carga_sin_preguntar = s.botones().length === 0 && s.hojas().length === 1;

console.log(JSON.stringify(r));
