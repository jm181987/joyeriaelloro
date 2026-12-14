FROM alpine:3.22 AS graphics
RUN apk add --no-cache imagemagick imagemagick-jpeg
COPY site/assets/logo.jpg site/assets/cadena-medalla-oro.jpg /src/
RUN mkdir /out && \
    magick /src/logo.jpg -resize 32x32 /out/favicon-32.png && \
    magick /src/logo.jpg -resize 180x180 /out/apple-touch-icon.png && \
    magick /src/logo.jpg -define icon:auto-resize=64,48,32,16 /out/favicon.ico && \
    magick -size 1200x630 xc:'#0c0a07' \
      \( /src/logo.jpg -resize 520x520 \) -geometry +35+55 -composite \
      \( /src/cadena-medalla-oro.jpg -resize '600x630^' -gravity center -extent 600x630 \) \
      -gravity northwest -geometry +600+0 -composite -quality 88 /out/og-image.jpg

FROM nginx:stable-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY site/ /usr/share/nginx/html/
RUN mv /usr/share/nginx/html/index.html /opt/index.html.template
COPY --from=graphics /out/ /usr/share/nginx/html/
COPY startup.sh /docker-entrypoint.d/40-site-metadata.sh
RUN chmod +x /docker-entrypoint.d/40-site-metadata.sh
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 CMD wget -q -O /dev/null http://127.0.0.1/healthz || exit 1
