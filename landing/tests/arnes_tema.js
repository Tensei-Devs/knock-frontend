// Arnés de js/tema.js con un navegador simulado (spec 004, PRO-01, CA-004-E01).
// Uso: node arnes_tema.js <ruta de tema.js>. Imprime un JSON {caso: booleano}.
'use strict';
const fs = require('fs');
const vm = require('vm');

const codigo = fs.readFileSync(process.argv[2], 'utf8');

function boton(valor) {
  const attrs = { 'data-tema-opcion': valor, 'aria-checked': 'false' };
  const oyentes = {};
  return {
    tabIndex: -1,
    enfocado: false,
    getAttribute: (n) => (n in attrs ? attrs[n] : null),
    setAttribute: (n, v) => { attrs[n] = String(v); },
    addEventListener: (t, f) => { oyentes[t] = f; },
    click: () => oyentes.click(),
    focus() { this.enfocado = true; },
  };
}

function entorno(opciones) {
  const attrs = {};
  const almacen = Object.assign({}, opciones.almacen || {});
  const registro = { guardados: [], borrados: [] };
  const botones = ['sistema', 'claro', 'oscuro'].map(boton);
  const oyentesGrupo = {};
  const grupo = {
    hidden: true,
    querySelectorAll: () => botones,
    addEventListener: (t, f) => { oyentesGrupo[t] = f; },
  };
  const oyentesDoc = {};
  const oyentesWin = {};
  const oyentesMedia = {};
  const documento = {
    readyState: 'loading',
    documentElement: {
      setAttribute: (n, v) => { attrs[n] = String(v); },
      removeAttribute: (n) => { delete attrs[n]; },
      getAttribute: (n) => (n in attrs ? attrs[n] : null),
    },
    querySelector: () => grupo,
    addEventListener: (t, f) => { oyentesDoc[t] = f; },
  };
  const localStorage = opciones.bloqueado
    ? { getItem() { throw new Error('bloqueado'); }, setItem() { throw new Error('bloqueado'); }, removeItem() { throw new Error('bloqueado'); } }
    : {
      getItem: (k) => (k in almacen ? almacen[k] : null),
      setItem: (k, v) => { almacen[k] = v; registro.guardados.push([k, v]); },
      removeItem: (k) => { delete almacen[k]; registro.borrados.push(k); },
    };
  const ventana = {
    localStorage,
    addEventListener: (t, f) => { oyentesWin[t] = f; },
    matchMedia: () => ({ addEventListener: (t, f) => { oyentesMedia[t] = f; } }),
  };
  vm.runInNewContext(codigo, { window: ventana, document: documento });
  return { attrs, almacen, registro, botones, grupo, oyentesGrupo, oyentesDoc, oyentesWin, oyentesMedia };
}

const r = {};

// Antes de que exista el cuerpo (sin DOMContentLoaded) ya está el tema guardado.
r.aplica_oscuro_guardado = entorno({ almacen: { 'knock-tema': 'oscuro' } }).attrs['data-tema'] === 'oscuro';
r.aplica_claro_guardado = entorno({ almacen: { 'knock-tema': 'claro' } }).attrs['data-tema'] === 'claro';
r.sistema_sin_guardado = !('data-tema' in entorno({}).attrs);
r.valor_desconocido_es_sistema = !('data-tema' in entorno({ almacen: { 'knock-tema': 'morado' } }).attrs);

let sinError = true;
let bloqueado;
try { bloqueado = entorno({ bloqueado: true }); } catch (e) { sinError = false; }
r.tolera_localstorage_bloqueado = sinError && !('data-tema' in bloqueado.attrs);

// El selector nace oculto y solo lo muestra el script.
const a = entorno({ almacen: { 'knock-tema': 'oscuro' } });
r.selector_oculto_hasta_iniciar = a.grupo.hidden === true;
a.oyentesDoc.DOMContentLoaded();
r.selector_visible_con_js = a.grupo.hidden === false;
r.refleja_la_eleccion = a.botones.map((b) => b.getAttribute('aria-checked')).join() === 'false,false,true'
  && a.botones.map((b) => b.tabIndex).join() === '-1,-1,0';

// Elegir guarda; Sistema borra la clave y quita data-tema.
a.botones[1].click();
r.claro_se_guarda = a.almacen['knock-tema'] === 'claro' && a.attrs['data-tema'] === 'claro';
a.botones[0].click();
r.sistema_borra_la_clave = !('knock-tema' in a.almacen) && a.registro.borrados.includes('knock-tema') && !('data-tema' in a.attrs);
r.sistema_no_guarda_nada = a.registro.guardados.every(([, v]) => v !== 'sistema');

// Teclado: flechas, Inicio y Fin, con foco en la opción elegida.
const tecla = (e, key) => { let evitado = false; e.oyentesGrupo.keydown({ key, preventDefault() { evitado = true; } }); return evitado; };
const b = entorno({});
b.oyentesDoc.DOMContentLoaded();
const evitado = tecla(b, 'ArrowRight');
r.flecha_derecha_elige_claro = evitado && b.attrs['data-tema'] === 'claro' && b.botones[1].enfocado;
tecla(b, 'ArrowDown');
r.flecha_abajo_elige_oscuro = b.attrs['data-tema'] === 'oscuro';
tecla(b, 'ArrowRight');
r.da_la_vuelta = !('data-tema' in b.attrs);
tecla(b, 'ArrowLeft');
r.flecha_izquierda_da_la_vuelta = b.attrs['data-tema'] === 'oscuro';
tecla(b, 'Home');
r.inicio_elige_sistema = !('data-tema' in b.attrs);
tecla(b, 'End');
r.fin_elige_oscuro = b.attrs['data-tema'] === 'oscuro';
r.otras_teclas_no_hacen_nada = !tecla(b, 'a');

// Con Sistema reacciona al sistema y a otra pestaña.
r.escucha_prefers_color_scheme = typeof entorno({}).oyentesMedia.change === 'function';
const c = entorno({});
c.oyentesDoc.DOMContentLoaded();
c.almacen['knock-tema'] = 'claro';
c.oyentesWin.storage({ key: 'knock-tema' });
r.sigue_a_otra_pestana = c.attrs['data-tema'] === 'claro' && c.botones[1].getAttribute('aria-checked') === 'true';

console.log(JSON.stringify(r));
