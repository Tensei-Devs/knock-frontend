# Landing de Knock (TT-WEB-01): nginx sin root en el puerto 8080.
FROM nginxinc/nginx-unprivileged:1.30.6-alpine@sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03

# Aplica los parches de Alpine que la imagen base aún no trae (Trivy, 2026-11-02:
# brotli-libs, curl, libcurl y libexpat con versión corregida) y quita las
# páginas de ejemplo de nginx (index.html y 50x.html).
USER root
RUN apk upgrade --no-cache brotli-libs curl libcurl libexpat \
    && rm -rf /usr/share/nginx/html/*

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html 404.html robots.txt sitemap.xml favicon.ico favicon.svg apple-touch-icon.png icon-192.png icon-512.png /usr/share/nginx/html/
# Verificación de la propiedad en Google Search Console: Google pide este archivo, tal cual, en la raíz del sitio.
COPY google396257bea473c2b6.html /usr/share/nginx/html/
COPY css /usr/share/nginx/html/css
COPY js /usr/share/nginx/html/js
COPY fonts /usr/share/nginx/html/fonts
COPY img /usr/share/nginx/html/img
COPY privacidad /usr/share/nginx/html/privacidad
COPY eliminar-cuenta /usr/share/nginx/html/eliminar-cuenta
COPY terminos /usr/share/nginx/html/terminos

# GA-04: el ID de medicion llega por la variable GA_MEASUREMENT_ID del servicio de
# Railway en la construccion; vacio o con otro formato, no hay aviso ni medicion.
# El ID nunca se escribe en el repositorio (js/config.js trae el valor vacio).
ARG GA_MEASUREMENT_ID=""
RUN if printf '%s' "$GA_MEASUREMENT_ID" | grep -Eq '^G-[A-Z0-9]{4,20}$'; then ID="$GA_MEASUREMENT_ID"; else ID=""; fi \
    && printf 'window.KNOCK_GA_ID = "%s";\n' "$ID" > /usr/share/nginx/html/js/config.js

USER 101
EXPOSE 8080
