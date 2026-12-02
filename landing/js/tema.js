/* Tema del sitio: Sistema (predeterminado), Claro u Oscuro (spec 004, PRO-01).
 * Un solo script propio del mismo origen, sin codigo en linea. Va en el <head>,
 * antes de la hoja de estilos y sin defer ni async, para poner data-tema en
 * <html> antes del primer pintado. Guarda la eleccion en localStorage
 * ("knock-tema": "claro" u "oscuro"); con Sistema no guarda nada. Sin
 * JavaScript o sin almacenamiento rige prefers-color-scheme y el selector
 * (que nace oculto) no se muestra. */
(function () {
  'use strict';

  var CLAVE = 'knock-tema';
  var OPCIONES = ['sistema', 'claro', 'oscuro'];
  var raiz = document.documentElement;

  function leer() {
    try {
      var valor = window.localStorage.getItem(CLAVE);
      return valor === 'claro' || valor === 'oscuro' ? valor : 'sistema';
    } catch (e) {
      return 'sistema';
    }
  }

  function guardar(valor) {
    try {
      if (valor === 'sistema') { window.localStorage.removeItem(CLAVE); } else { window.localStorage.setItem(CLAVE, valor); }
    } catch (e) { /* sin almacenamiento: la eleccion vale solo en esta pagina */ }
  }

  /* Con Sistema no hay data-tema y manda prefers-color-scheme en el CSS. */
  function aplicar(valor) {
    if (valor === 'sistema') { raiz.removeAttribute('data-tema'); } else { raiz.setAttribute('data-tema', valor); }
  }

  var actual = leer();
  aplicar(actual);

  /* ---- Selector: se muestra solo con JavaScript ---- */
  var grupo = null;
  var botones = [];

  function marcar(valor) {
    botones.forEach(function (b) {
      var activo = b.getAttribute('data-tema-opcion') === valor;
      b.setAttribute('aria-checked', activo ? 'true' : 'false');
      b.tabIndex = activo ? 0 : -1;
    });
  }

  function elegir(valor, conFoco) {
    actual = valor;
    aplicar(valor);
    guardar(valor);
    marcar(valor);
    if (conFoco) {
      botones.forEach(function (b) { if (b.getAttribute('data-tema-opcion') === valor) { b.focus(); } });
    }
  }

  function alTeclado(e) {
    var i = OPCIONES.indexOf(actual);
    var destino = null;
    if (e.key === 'ArrowRight' || e.key === 'ArrowDown') { destino = OPCIONES[(i + 1) % OPCIONES.length]; }
    if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') { destino = OPCIONES[(i + OPCIONES.length - 1) % OPCIONES.length]; }
    if (e.key === 'Home') { destino = OPCIONES[0]; }
    if (e.key === 'End') { destino = OPCIONES[OPCIONES.length - 1]; }
    if (destino === null) { return; }
    e.preventDefault();
    elegir(destino, true);
  }

  function iniciar() {
    grupo = document.querySelector('[role="radiogroup"]');
    if (!grupo) { return; }
    botones = Array.prototype.slice.call(grupo.querySelectorAll('[role="radio"]'));
    botones.forEach(function (b) {
      b.addEventListener('click', function () { elegir(b.getAttribute('data-tema-opcion'), false); });
    });
    grupo.addEventListener('keydown', alTeclado);
    marcar(actual);
    grupo.hidden = false;
  }

  if (document.readyState === 'loading') { document.addEventListener('DOMContentLoaded', iniciar); } else { iniciar(); }

  /* Con Sistema la pagina sigue al sistema (el CSS reacciona a prefers-color-scheme);
   * aqui solo se mantiene el estado al cambiar el sistema o la eleccion en otra pestana. */
  function resincronizar() {
    actual = leer();
    aplicar(actual);
    marcar(actual);
  }

  if (window.matchMedia) {
    var consulta = window.matchMedia('(prefers-color-scheme: dark)');
    if (consulta.addEventListener) { consulta.addEventListener('change', resincronizar); }
  }
  window.addEventListener('storage', function (e) { if (e.key === CLAVE || e.key === null) { resincronizar(); } });
})();
