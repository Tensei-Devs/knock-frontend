/// Límites de entrada de la app (guía de la persona; el servidor manda).
///
/// Si una spec ya fija otro límite para un campo, ese campo conserva el de la
/// spec y aquí solo se usa para lo que la spec no dice.
library;

/// Dígitos de un celular de México sin el prefijo +52.
const int limiteCelular = 10;

/// Dígitos del código que llega por SMS.
const int limiteCodigoSms = 6;

/// Nombre y apellidos.
const int limiteNombre = 80;

/// Correo electrónico (RFC 5321).
const int limiteCorreo = 254;

/// Texto corto: título, alias, referencias cortas, nombre de oficio, etc.
const int limiteTextoCorto = 100;

/// Calle de una dirección.
const int limiteCalle = 120;

/// Número exterior o interior.
const int limiteNumero = 20;

/// Colonia.
const int limiteColonia = 80;

/// Código postal de México.
const int limiteCodigoPostal = 5;

/// Referencias de una dirección.
const int limiteReferencias = 200;

/// Descripción de solicitud, opinión, reporte o mensaje al asistente.
const int limiteTextoLargo = 500;

/// Mensaje de chat (spec 047, CA-05).
const int limiteMensajeChat = 1000;

/// Notas de una cotización.
const int limiteNotasCotizacion = 1000;

/// Texto de una búsqueda.
const int limiteBusqueda = 100;

/// Dígitos máximos de un monto en pesos enteros (hasta 9 999 999).
const int limiteDigitosMonto = 7;
