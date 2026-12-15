# Joyería El Loro — Rivera, Uruguay

![Logo de Joyería El Loro](site/assets/logo.jpg)

![HTML5](https://img.shields.io/badge/HTML5-estático-E34F26?logo=html5&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-ready-2496ED?logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-Alpine-009639?logo=nginx&logoColor=white)
![Coolify](https://img.shields.io/badge/Deploy-Coolify-6B16ED)

Sitio web comercial de Joyería El Loro, con catálogo de productos, servicios de joyería, relojería y cerrajería, galería de Instagram y carrito de pedidos por WhatsApp. Diseño adaptable a celulares y escritorio, con identidad visual en negro y dorado.

## Características

- Catálogo interactivo con filtros, cantidades y total estimado del pedido.
- Envío del pedido por WhatsApp, sin pasarela de pago ni registro de usuarios.
- Galería con enlaces a publicaciones originales de Instagram.
- 12 fotografías y recursos visuales originales, almacenados como archivos JPEG.
- SEO local mediante metadatos y datos estructurados Schema.org (`JewelryStore`).
- Open Graph para compartir enlaces en WhatsApp, Facebook y otras redes; Twitter/X Cards.
- Imagen social de 1200 × 630 px, favicon ICO, favicon PNG de 32 × 32 px y Apple Touch Icon de 180 × 180 px.
- Canonical, sitemap.xml y robots.txt con URLs absolutas del dominio público.

Los precios publicados son de referencia. La disponibilidad, el importe final, el pago y el envío se coordinan con el comercio.

## Arquitectura

HTML5, CSS y JavaScript sin framework. Nginx sirve los archivos estáticos en el puerto 80. No se necesita Node.js, npm, base de datos ni volúmenes persistentes. Las fuentes tipográficas se cargan desde Google Fonts.

```text
.
├── Dockerfile              # Compilación de gráficos y servidor Nginx
├── nginx.conf              # Configuración HTTP y health check
├── startup.sh              # Metadatos y sitemap según el dominio
├── .dockerignore
├── README.md
└── site/
    ├── index.html          # HTML, estilos y lógica del catálogo
    └── assets/             # Logo y fotografías originales
```

El Dockerfile utiliza una primera etapa Alpine 3.22 con ImageMagick y su módulo JPEG para generar los recursos sociales; la imagen final utiliza Nginx stable-alpine, sin ImageMagick.

## Despliegue en Coolify

1. Crear un recurso de aplicación desde **Public Repository**.
2. Seleccionar el servidor y configurar los siguientes valores.
3. Asignar el dominio público HTTPS y guardar la configuración.
4. Definir la variable de entorno `SITE_URL` para el entorno de ejecución.
5. Ejecutar **Deploy** y comprobar el estado de salud y los recursos públicos.

| Parámetro | Valor |
| --- | --- |
| Repository URL | `https://github.com/jm181987/joyeriaelloro` |
| Branch | `main` |
| Build Pack | Dockerfile |
| Base Directory | `/` |
| Dockerfile Location | `/Dockerfile` |
| Ports Exposes | `80` |
| Health Check Path | `/healthz` |
| Health Check Port | `80` |
| Auto Deploy | Opcional |

### Dominio y variables de entorno

```dotenv
SITE_URL=https://tu-dominio.uy
```

Sustituir el dominio de ejemplo por el real. Configurar la variable para **runtime**, no únicamente para build. Debe ser una URL HTTP(S) absoluta sin ruta ni parámetros. El script elimina las barras finales.

Orden de prioridad: `SITE_URL` → primera URL de `COOLIFY_URL` → `http://localhost:8080` (desarrollo local). Es recomendable definir explícitamente `SITE_URL` en producción, especialmente si hay varios dominios.

Al iniciar el contenedor, `startup.sh` reemplaza los marcadores de URL en la plantilla HTML y genera sitemap.xml y robots.txt. Así los rastreadores sociales reciben metadatos desde el HTML inicial, sin depender de JavaScript.

### Actualizaciones

Después de un cambio en GitHub, ejecutar **Redeploy** en Coolify (o configurar el despliegue automático). Verificar que el despliegue utilice el commit más reciente de `main`. Si cambia el dominio, actualizar `SITE_URL` y volver a desplegar.

## Desarrollo y pruebas locales

Requisitos: Docker y Git.

```bash
git clone https://github.com/jm181987/joyeriaelloro.git
cd joyeriaelloro
docker build -t joyeriaelloro .
docker run --rm -p 8080:80 \
  -e SITE_URL=http://localhost:8080 \
  joyeriaelloro
```

Abrir [http://localhost:8080](http://localhost:8080).

### Verificación después del deploy

| Ruta | Resultado esperado |
| --- | --- |
| `/` | Sitio web y catálogo |
| `/healthz` | HTTP 200, texto `ok` |
| `/og-image.jpg` | JPEG de 1200 × 630 px |
| `/favicon.ico` | Favicon multirresolución |
| `/favicon-32.png` | PNG de 32 × 32 px |
| `/apple-touch-icon.png` | PNG de 180 × 180 px |
| `/robots.txt` | Directivas de rastreo y URL del sitemap |
| `/sitemap.xml` | URL canónica del sitio |

```bash
BASE=http://localhost:8080
curl -fsS "$BASE/healthz"
curl -fsS "$BASE/" | grep -E 'og:|twitter:|canonical'
curl -fsSI "$BASE/og-image.jpg"
curl -fsS "$BASE/sitemap.xml"
```

Para producción, cambiar `BASE` por el dominio HTTPS real. Comprobar también los pedidos por WhatsApp, la navegación móvil y la vista previa al compartir el enlace. Las plataformas sociales pueden conservar imágenes en caché; utilizar sus herramientas de inspección cuando corresponda.

## Solución de problemas

### ImageMagick: no decode delegate for this image format

Si el build falla al leer `/src/logo.jpg`, revisar que la etapa de gráficos incluya el módulo JPEG:

```dockerfile
FROM alpine:3.22 AS graphics
RUN apk add --no-cache imagemagick imagemagick-jpeg
```

Esta corrección está incluida desde el commit [ea381da](https://github.com/jm181987/joyeriaelloro/commit/ea381daadd10623487930e1f275def43d3ee4c89). Volver a desplegar desde `main`; si persiste el error con una versión anterior, comprobar el commit seleccionado y reconstruir sin caché.

### Metadatos con localhost o dominio incorrecto

Definir `SITE_URL` con el dominio público correcto, sin rutas, y volver a desplegar. Comprobar `og:url`, `og:image` y canonical en el HTML recibido.

### Error al iniciar por SITE_URL inválida

Utilizar una URL como `https://tu-dominio.uy`, sin ruta, query string ni fragmento. Consultar los logs de arranque en Coolify.

## Mantenimiento

Editar `site/index.html` para actualizar productos, precios, textos, servicios y enlaces. Conservar los nombres de los archivos de imagen o actualizar sus referencias. El logo y la foto de la cadena con medalla se utilizan durante el build para generar los favicons y la imagen OG.

## Contacto

- Dirección: Sarandí 689, Rivera, Uruguay.
- WhatsApp: [+598 98 640 406](https://wa.me/59898640406).
- Instagram: [@el_loro.joyeria.rivera](https://www.instagram.com/el_loro.joyeria.rivera/).
