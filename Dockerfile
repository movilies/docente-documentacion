# Usa una imagen base ligera con Node.js
FROM node:18-alpine

# Limita el consumo de memoria de Node durante el arranque
ENV NODE_OPTIONS="--max-old-space-size=64"

# Instala Nginx y la utilidad envsubst (parte de gettext)
RUN apk add --no-cache nginx gettext

# Instala Mockoon CLI de forma global
RUN NODE_OPTIONS="--max-old-space-size=512" npm install -g @mockoon/cli

# Crea el directorio de trabajo
WORKDIR /app

# Instala swagger-cli para generar los bundles durante el arranque
RUN npm install -g @apidevtools/swagger-cli

# Copia toda la carpeta open-api/ (incluye subdirectorios: paths, schemas, parameters, examples)
COPY open-api/ apis/

# Copia los archivos estáticos de la interfaz (Swagger UI)
COPY public/ public/

# Copia los archivos de configuración
COPY nginx.conf.template /etc/nginx/nginx.conf.template
COPY start.sh start.sh

# Asegurar terminaciones de línea LF (Linux) y dar permisos
RUN sed -i 's/\r$//' start.sh && chmod +x start.sh

# Exponemos el puerto
EXPOSE 80

# Comando para ejecutar cuando se inicie el contenedor
CMD ["./start.sh"]