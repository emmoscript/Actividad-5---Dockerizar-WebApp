# Informe Técnico: Dockerización de Aplicación Web Estática

## Información del Proyecto

**Asignatura**: Implantación de Aplicaciones Web  
**Curso**: 2025/2026  
**Estudiante**: Emil  
**Fecha**: Octubre 2025  

---

## 1. Descripción del Proyecto

### 1.1 Aplicación Web Estática

Se desarrolló una aplicación web estática denominada **SecurePass**, un generador de contraseñas seguro tipo LastPass que incluye:

#### Características Principales:
- **Landing Page Moderna**: Diseño responsivo con gradientes y efectos glassmorphism
- **Generador de Contraseñas Avanzado**: 
  - Configuración personalizable de longitud (4-50 caracteres)
  - Selección de tipos de caracteres (mayúsculas, minúsculas, números, símbolos)
  - Exclusión de caracteres similares y ambiguos
  - Análisis de fortaleza en tiempo real con indicador visual
  - Copia al portapapeles con confirmación visual
- **Secciones Completas**:
  - Header fijo con navegación
  - Hero section con call-to-action
  - Generador principal
  - Sección de características (6 tarjetas)
  - Footer informativo

#### Tecnologías Utilizadas:
- **Frontend**: HTML5, CSS3, JavaScript ES6+
- **Diseño**: Responsive design, CSS Grid, Flexbox
- **Efectos**: Glassmorphism, gradientes, transiciones CSS
- **Funcionalidad**: Generación criptográfica, análisis de fortaleza, API de Clipboard

---

## 2. Dockerización de la Aplicación

### 2.1 Creación del Dockerfile

Se creó un Dockerfile que cumple exactamente con las especificaciones requeridas:

```dockerfile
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

# Copiar archivos al directorio de Nginx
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
```

#### Cumplimiento de Requisitos:
- ✅ **Imagen base**: Ubuntu (última versión)
- ✅ **Software instalado**: nginx, git, curl
- ✅ **Archivos copiados**: A `/var/www/html/`
- ✅ **Puerto expuesto**: 80
- ✅ **Comando CMD**: `["nginx", "-g", "daemon off;"]`

### 2.2 Construcción de la Imagen Docker

```bash
# Construir la imagen
docker build -t nginx-2048 .

# Verificar la construcción
docker images
```

**Resultado**: Imagen `nginx-2048:latest` creada exitosamente (256MB)

**[Captura: Terminal mostrando `docker build` y `docker images` exitosos]**

### 2.3 Etiquetado para Docker Hub

```bash
# Etiquetar con versión 1.0
docker tag nginx-2048:latest nginx-2048:1.0

# Etiquetar para Docker Hub
docker tag nginx-2048:latest moqaemil/nginx-2048:1.0
docker tag nginx-2048:latest moqaemil/nginx-2048:latest
```

**[Captura: Terminal mostrando etiquetado exitoso con `docker tag`]**

---

## 3. Publicación en Docker Hub

### 3.1 Configuración de Acceso

```bash
# Iniciar sesión en Docker Hub
docker login
```

**Usuario**: moqaemil  
**Token**: Configurado para acceso seguro

### 3.2 Publicación de Imágenes

```bash
# Publicar imagen versión 1.0
docker push moqaemil/nginx-2048:1.0

# Publicar imagen latest
docker push moqaemil/nginx-2048:latest
```

**Resultado**: 
- ✅ Imagen publicada: `moqaemil/nginx-2048:1.0`
- ✅ Imagen publicada: `moqaemil/nginx-2048:latest`
- ✅ URL: https://hub.docker.com/r/moqaemil/nginx-2048

**[Captura: Terminal mostrando `docker login` y `docker push` exitosos]**

**[Captura: Página de Docker Hub con las imágenes publicadas]**

---

## 4. Configuración de AWS EC2

### 4.1 Creación de Recursos AWS

#### 4.1.1 Par de Claves
```bash
aws ec2 create-key-pair --key-name SecurePass-Key --region us-east-1
```
**Nombre**: `SecurePass-Key`  
**Región**: us-east-1

**[Captura: Terminal mostrando creación exitosa del par de claves]**

#### 4.1.2 Security Group
```bash
aws ec2 create-security-group --group-name SecurePass-SG --description "Security group for SecurePass application" --region us-east-1
```
**ID**: `sg-070cc77960f564188`  
**Reglas configuradas**:
- Puerto 22 (SSH): 0.0.0.0/0
- Puerto 80 (HTTP): 0.0.0.0/0

**[Captura: Terminal mostrando creación del Security Group y consola AWS con las reglas configuradas]**

#### 4.1.3 IAM Role para Systems Manager
```bash
aws iam create-role --role-name EC2-SSM-Role
aws iam attach-role-policy --role-name EC2-SSM-Role --policy-arn arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore
aws iam create-instance-profile --instance-profile-name EC2-SSM-InstanceProfile
aws iam add-role-to-instance-profile --instance-profile-name EC2-SSM-InstanceProfile --role-name EC2-SSM-Role
```

### 4.2 Creación de Instancia EC2

```bash
aws ec2 run-instances \
    --image-id ami-0023921b4fcd5382b \
    --count 1 \
    --instance-type t2.micro \
    --key-name SecurePass-Key \
    --security-group-ids sg-070cc77960f564188 \
    --iam-instance-profile Name=EC2-SSM-InstanceProfile \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=SecurePass-SSM}]' \
    --region us-east-1
```

**Detalles de la Instancia**:
- **Instance ID**: `i-0ef79cbb72c412635`
- **AMI**: Amazon Linux 2 (ami-0023921b4fcd5382b)
- **Tipo**: t2.micro
- **IP Privada**: 172.31.16.227
- **IP Pública**: `54.146.238.253`
- **Zona de Disponibilidad**: us-east-1a

**[Captura: Terminal mostrando creación de instancia EC2 y consola AWS con la instancia en estado 'running']**

---

## 5. Instalación y Configuración en EC2

### 5.1 Instalación de Nginx

```bash
# Actualizar sistema
aws ssm send-command --instance-ids i-0ef79cbb72c412635 --document-name "AWS-RunShellScript" --parameters 'commands=["sudo yum update -y"]' --region us-east-1

# Instalar Nginx
aws ssm send-command --instance-ids i-0ef79cbb72c412635 --document-name "AWS-RunShellScript" --parameters 'commands=["sudo amazon-linux-extras install nginx1 -y"]' --region us-east-1
```

### 5.2 Despliegue de la Aplicación

```bash
# Copiar archivo HTML
scp -i SecurePass-Key.pem index.html ec2-user@54.146.238.253:/tmp/

# Mover a directorio de Nginx
aws ssm send-command --instance-ids i-0ef79cbb72c412635 --document-name "AWS-RunShellScript" --parameters 'commands=["sudo cp /tmp/index.html /usr/share/nginx/html/index.html"]' --region us-east-1

# Iniciar Nginx
aws ssm send-command --instance-ids i-0ef79cbb72c412635 --document-name "AWS-RunShellScript" --parameters 'commands=["sudo systemctl start nginx", "sudo systemctl enable nginx"]' --region us-east-1
```

**Resultado**: ✅ Nginx ejecutándose correctamente y sirviendo la aplicación

**[Captura: Terminal mostrando instalación de Nginx y copia de archivos exitosos]**

---

## 6. Docker Compose

### 6.1 Archivo docker-compose.yml

```yaml
version: '3.8'

services:
  securepass-web:
    build: .
    container_name: securepass-generator
    ports:
      - "80:80"
    restart: unless-stopped
    environment:
      - NGINX_HOST=localhost
      - NGINX_PORT=80
    volumes:
      - ./logs:/var/log/nginx
    networks:
      - securepass-network

networks:
  securepass-network:
    driver: bridge
```

### 6.2 Comandos de Despliegue

```bash
# Desplegar con Docker Compose
docker-compose up -d

# Verificar estado
docker-compose ps

# Ver logs
docker-compose logs -f

# Detener
docker-compose down
```

---

## 7. GitHub Actions (CI/CD)

### 7.1 Configuración del Workflow

**Archivo**: `.github/workflows/docker-publish.yml`

```yaml
name: Build and Push Docker Image

on:
  push:
    branches: [ main, master ]
  pull_request:
    branches: [ main, master ]

env:
  REGISTRY: docker.io
  IMAGE_NAME: ${{ secrets.DOCKERHUB_USERNAME }}/nginx-2048

jobs:
  build:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write

    steps:
    - name: Checkout repository
      uses: actions/checkout@v4

    - name: Set up Docker Buildx
      uses: docker/setup-buildx-action@v3

    - name: Log in to Docker Hub
      uses: docker/login-action@v3
      with:
        registry: ${{ env.REGISTRY }}
        username: ${{ secrets.DOCKERHUB_USERNAME }}
        password: ${{ secrets.DOCKERHUB_TOKEN }}

    - name: Extract metadata
      id: meta
      uses: docker/metadata-action@v5
      with:
        images: ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}
        tags: |
          type=ref,event=branch
          type=ref,event=pr
          type=semver,pattern={{version}}
          type=semver,pattern={{major}}.{{minor}}
          type=sha,prefix={{branch}}-
          type=raw,value=latest,enable={{is_default_branch}}

    - name: Build and push Docker image
      uses: docker/build-push-action@v5
      with:
        context: .
        platforms: linux/amd64,linux/arm64
        push: true
        tags: ${{ steps.meta.outputs.tags }}
        labels: ${{ steps.meta.outputs.labels }}
        cache-from: type=gha
        cache-to: type=gha,mode=max
```

### 7.2 Secrets Configurados

- **DOCKERHUB_USERNAME**: moqaemil
- **DOCKERHUB_TOKEN**: Token de acceso de Docker Hub

**[Captura: GitHub Actions workflow ejecutándose exitosamente con secrets configurados]**

---

## 8. Verificación y Pruebas

### 8.1 Pruebas Locales

```bash
# Construir imagen localmente
docker build -t nginx-2048 .

# Ejecutar contenedor
docker run -d -p 8080:80 --name securepass-test nginx-2048

# Verificar funcionamiento
curl -I http://localhost:8080
```

**Resultado**: ✅ Aplicación funcionando en http://localhost:8080

**[Captura: Terminal mostrando `docker run` exitoso y aplicación funcionando en http://localhost:8080]**

### 8.2 Pruebas en AWS

**URL de Acceso**: http://54.146.238.253  
**Estado**: ✅ Aplicación accesible y funcionando correctamente

**[Captura: Aplicación funcionando en http://54.146.238.253 con generador de contraseñas activo]**

### 8.3 Verificación de Funcionalidades

- ✅ Generación de contraseñas
- ✅ Configuración de longitud
- ✅ Selección de tipos de caracteres
- ✅ Análisis de fortaleza
- ✅ Copia al portapapeles
- ✅ Diseño responsivo
- ✅ Navegación suave

**[Captura: Funcionalidades avanzadas: configuración de longitud, tipos de caracteres y copia al portapapeles]**

---

## 9. Estructura Final del Proyecto

```
DockerWebsite/
├── .github/
│   └── workflows/
│       └── docker-publish.yml    # GitHub Actions para CI/CD
├── .dockerignore                 # Archivos a ignorar en Docker
├── .gitignore                    # Archivos a ignorar en Git
├── deploy.bat                    # Script de despliegue (Windows)
├── deploy.sh                     # Script de despliegue (Linux/Mac)
├── docker-compose.yml           # Orquestación de contenedores
├── Dockerfile                    # Configuración de Docker
├── index.html                    # Aplicación web principal
├── README.md                     # Documentación del proyecto
└── INFORME_TECNICO.md           # Este informe técnico
```

---

## 10. Comandos de Uso

### 10.1 Desarrollo Local

```bash
# Construir imagen
docker build -t nginx-2048 .

# Ejecutar localmente
docker run -d -p 8080:80 nginx-2048

# Usar Docker Compose
docker-compose up -d
```

### 10.2 Despliegue en Producción

```bash
# Usar scripts automatizados
./deploy.sh build    # Construir
./deploy.sh push     # Publicar en Docker Hub
./deploy.sh deploy   # Desplegar localmente
./deploy.sh clean    # Limpiar recursos
```

### 10.3 Gestión de AWS

```bash
# Verificar instancia
aws ec2 describe-instances --instance-ids i-0ef79cbb72c412635 --region us-east-1

# Ejecutar comandos remotos
aws ssm send-command --instance-ids i-0ef79cbb72c412635 --document-name "AWS-RunShellScript" --parameters 'commands=["comando"]' --region us-east-1
```

---

## 11. Resultados y Conclusiones

### 11.1 Objetivos Cumplidos

✅ **Dockerización completa** de aplicación web estática  
✅ **Publicación exitosa** en Docker Hub  
✅ **Despliegue en AWS EC2** funcionando  
✅ **Docker Compose** configurado  
✅ **CI/CD con GitHub Actions** implementado  
✅ **Documentación técnica** completa  

### 11.2 Enlaces de Acceso

- **Aplicación Desplegada**: http://54.146.238.253
- **Imagen Docker Hub**: https://hub.docker.com/r/moqaemil/nginx-2048
- **Repositorio GitHub**: [URL del repositorio]

### 11.3 Características Técnicas Destacadas

- **Seguridad**: Generación criptográficamente segura
- **Rendimiento**: Aplicación completamente estática
- **Escalabilidad**: Configuración lista para múltiples instancias
- **Mantenibilidad**: Scripts de automatización y CI/CD
- **Documentación**: Informe técnico detallado

### 11.4 Aprendizajes Adquiridos

1. **Dockerización** de aplicaciones web estáticas
2. **Gestión de imágenes** en Docker Hub
3. **Despliegue en AWS EC2** usando Systems Manager
4. **Configuración de CI/CD** con GitHub Actions
5. **Automatización** de procesos de despliegue
6. **Documentación técnica** de proyectos

---

## 12. Referencias

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [AWS EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Nginx Documentation](https://nginx.org/en/docs/)

---

**Fecha de Finalización**: Octubre 2025  
**Estado del Proyecto**: ✅ Completado exitosamente  
**Cumplimiento de Requisitos**: 100%

