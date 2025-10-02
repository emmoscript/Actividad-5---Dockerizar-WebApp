#!/bin/bash

# Script de despliegue para SecurePass Generator
# Uso: ./deploy.sh [build|push|deploy|clean]

set -e

# Configuración
IMAGE_NAME="securepass-generator"
DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:-tuusuario}"  # Cambiar por tu usuario de Docker Hub
VERSION="1.0"

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para mostrar ayuda
show_help() {
    echo -e "${BLUE}SecurePass Generator - Script de Despliegue${NC}"
    echo ""
    echo "Uso: $0 [comando]"
    echo ""
    echo "Comandos disponibles:"
    echo "  build    - Construir la imagen Docker"
    echo "  push     - Publicar la imagen en Docker Hub"
    echo "  deploy   - Desplegar con Docker Compose"
    echo "  clean    - Limpiar imágenes y contenedores"
    echo "  help     - Mostrar esta ayuda"
    echo ""
    echo "Variables de entorno:"
    echo "  DOCKERHUB_USERNAME - Tu nombre de usuario en Docker Hub"
    echo ""
    echo "Ejemplos:"
    echo "  DOCKERHUB_USERNAME=miusuario $0 build"
    echo "  $0 deploy"
}

# Función para construir la imagen
build_image() {
    echo -e "${BLUE}🔨 Construyendo imagen Docker...${NC}"
    docker build -t ${IMAGE_NAME}:latest .
    docker tag ${IMAGE_NAME}:latest ${IMAGE_NAME}:${VERSION}
    docker tag ${IMAGE_NAME}:latest ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest
    docker tag ${IMAGE_NAME}:latest ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${VERSION}
    echo -e "${GREEN}✅ Imagen construida exitosamente${NC}"
    docker images | grep ${IMAGE_NAME}
}

# Función para publicar en Docker Hub
push_image() {
    echo -e "${BLUE}🚀 Publicando imagen en Docker Hub...${NC}"
    
    if [ "$DOCKERHUB_USERNAME" = "tuusuario" ]; then
        echo -e "${RED}❌ Error: Debes configurar tu nombre de usuario de Docker Hub${NC}"
        echo -e "${YELLOW}💡 Usa: DOCKERHUB_USERNAME=tunombre $0 push${NC}"
        exit 1
    fi
    
    echo "Iniciando sesión en Docker Hub..."
    docker login
    
    echo "Publicando imagen..."
    docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest
    docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${VERSION}
    
    echo -e "${GREEN}✅ Imagen publicada exitosamente${NC}"
    echo -e "${BLUE}🔗 Tu imagen está disponible en: https://hub.docker.com/r/${DOCKERHUB_USERNAME}/${IMAGE_NAME}${NC}"
}

# Función para desplegar con Docker Compose
deploy_app() {
    echo -e "${BLUE}🚀 Desplegando aplicación con Docker Compose...${NC}"
    
    # Crear directorio de logs si no existe
    mkdir -p logs
    
    # Detener contenedores existentes
    echo "Deteniendo contenedores existentes..."
    docker-compose down || true
    
    # Construir y ejecutar
    echo "Construyendo y ejecutando contenedores..."
    docker-compose up -d --build
    
    # Verificar estado
    echo -e "${GREEN}✅ Aplicación desplegada${NC}"
    echo ""
    echo -e "${YELLOW}📊 Estado de los contenedores:${NC}"
    docker-compose ps
    
    echo ""
    echo -e "${YELLOW}📝 Logs de la aplicación:${NC}"
    docker-compose logs --tail=10
    
    echo ""
    echo -e "${GREEN}🌐 Tu aplicación está disponible en:${NC}"
    echo -e "${BLUE}   http://localhost${NC}"
    echo ""
    echo -e "${YELLOW}💡 Para ver logs en tiempo real: docker-compose logs -f${NC}"
    echo -e "${YELLOW}💡 Para detener: docker-compose down${NC}"
}

# Función para limpiar
clean_all() {
    echo -e "${BLUE}🧹 Limpiando imágenes y contenedores...${NC}"
    
    # Detener y eliminar contenedores
    docker-compose down || true
    
    # Eliminar imágenes
    docker rmi ${IMAGE_NAME}:latest ${IMAGE_NAME}:${VERSION} || true
    docker rmi ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest || true
    docker rmi ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${VERSION} || true
    
    # Limpiar sistema Docker
    docker system prune -f
    
    echo -e "${GREEN}✅ Limpieza completada${NC}"
}

# Función para verificar Docker
check_docker() {
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}❌ Docker no está instalado${NC}"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        echo -e "${RED}❌ Docker Compose no está instalado${NC}"
        exit 1
    fi
    
    if ! docker info &> /dev/null; then
        echo -e "${RED}❌ Docker no está ejecutándose${NC}"
        exit 1
    fi
}

# Función principal
main() {
    check_docker
    
    case "${1:-help}" in
        "build")
            build_image
            ;;
        "push")
            push_image
            ;;
        "deploy")
            deploy_app
            ;;
        "clean")
            clean_all
            ;;
        "help"|"--help"|"-h")
            show_help
            ;;
        *)
            echo -e "${RED}❌ Comando no reconocido: $1${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# Ejecutar función principal
main "$@"
