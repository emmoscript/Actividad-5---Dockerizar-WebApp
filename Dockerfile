# Usar la última versión de Ubuntu como imagen base
FROM ubuntu:latest

# Actualizar el sistema y instalar las dependencias necesarias
RUN apt-get update && apt-get install -y \
    nginx \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Crear el directorio de trabajo
WORKDIR /var/www/html

# Clonar el repositorio (en este caso, copiamos nuestros archivos locales)
# Como estamos usando archivos locales en lugar del repositorio de GitHub,
# copiamos directamente los archivos
COPY index.html /var/www/html/

# Configurar Nginx
RUN echo "server {" > /etc/nginx/sites-available/default && \
    echo "    listen 80;" >> /etc/nginx/sites-available/default && \
    echo "    server_name localhost;" >> /etc/nginx/sites-available/default && \
    echo "    root /var/www/html;" >> /etc/nginx/sites-available/default && \
    echo "    index index.html;" >> /etc/nginx/sites-available/default && \
    echo "    location / {" >> /etc/nginx/sites-available/default && \
    echo "        try_files \$uri \$uri/ =404;" >> /etc/nginx/sites-available/default && \
    echo "    }" >> /etc/nginx/sites-available/default && \
    echo "}" >> /etc/nginx/sites-available/default

# Exponer el puerto 80
EXPOSE 80

# Comando que se ejecutará al iniciar el contenedor
CMD ["nginx", "-g", "daemon off;"]

