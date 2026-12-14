#!/bin/sh
set -eu
url="${SITE_URL:-${COOLIFY_URL:-http://localhost:8080}}"
url="$(printf '%s' "$url" | cut -d ',' -f 1 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//;s:/*$::')"
if ! printf '%s\n' "$url" | grep -Eq '^https?://[A-Za-z0-9.-]+(:[0-9]+)?$'; then
  echo "SITE_URL debe ser una URL http(s) absoluta sin ruta." >&2
  exit 1
fi
root=/usr/share/nginx/html
sed "s|__SITE_URL__|$url|g" /opt/index.html.template > "$root/index.html"
printf 'User-agent: *\nAllow: /\nSitemap: %s/sitemap.xml\n' "$url" > "$root/robots.txt"
printf '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><url><loc>%s/</loc></url></urlset>\n' "$url" > "$root/sitemap.xml"
