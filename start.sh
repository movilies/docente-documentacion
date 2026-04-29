#!/bin/sh

# Generar bundles (archivo unico sin $ref externos) para Swagger UI
echo "Generando bundles de las APIs..."
swagger-cli bundle apis/docente/api-docente.yaml -o apis/docente/api-docente.bundled.yaml -t yaml

# Iniciar los mocks de Mockoon CLI en segundo plano
echo "Iniciando Mockoon CLI mocks..."
# Cada API tiene asignado un puerto interno unico. Al agregar una nueva API, usa el siguiente puerto disponible.
mockoon-cli start --data apis/docente/docente-mockoon.json --port 3021 --hostname 127.0.0.1 &

# Dar tiempo a que arranquen los servidores
sleep 5

# Render te inyecta la variable de entorno $PORT dinámicamente.
# Si no la envía, asumiremos puerto 80 por defecto.
export PORT="${PORT:-80}"
echo "Configurando Nginx para usar el puerto $PORT..."

# Remplazar variable $PORT en la configuración de Nginx
envsubst '${PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

echo "Iniciando Nginx en el puerto $PORT..."
# Iniciar Nginx en primer plano, esto mantiene activo el contenedor Docker
exec nginx -g 'daemon off;'