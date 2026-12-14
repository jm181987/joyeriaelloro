# Joyería El Loro — Rivera

Sitio estático de joyería, relojería y cerrajería. Catálogo, carrito y pedidos por WhatsApp. Imágenes originales extraídas del HTML y almacenadas en `site/assets/`.

## Despliegue en Coolify

- Recurso: Public Repository (GitHub).
- Repositorio: https://github.com/jm181987/joyeriaelloro
- Rama: `main`.
- Build Pack: Dockerfile.
- Base Directory: `/`.
- Dockerfile Location: `/Dockerfile`.
- Ports Exposes: `80`.
- Domains: configurar el dominio HTTPS real.
- Environment Variables: `SITE_URL` (runtime), URL pública HTTPS sin ruta, por ejemplo `https://tu-dominio.uy`. Si no se define, se toma la primera URL de `COOLIFY_URL`; para desarrollo sin ambas variables se usa `http://localhost:8080`.

Al arrancar, se generan el HTML con URLs absolutas de Open Graph, Twitter Cards, canonical y JSON-LD, además de robots.txt y sitemap.xml. El Dockerfile crea los favicons y la imagen social JPEG 1200 × 630 a partir del logo y la foto originales. Nginx sirve el sitio en el puerto 80; la ruta /healthz devuelve HTTP 200.

## Prueba local

```sh
docker build -t joyeriaelloro .
docker run --rm -p 8080:80 -e SITE_URL=http://localhost:8080 joyeriaelloro
```

Abrir http://localhost:8080 y comprobar /og-image.jpg, /favicon.ico, /sitemap.xml y /healthz. Tras publicar, probar el dominio HTTPS y los previews sociales.

## Contacto

Sarandí 689, Rivera, Uruguay. WhatsApp: +598 98 640 406. Instagram: @el_loro.joyeria.rivera.
Los precios del catálogo son de referencia; confirmar por WhatsApp.
