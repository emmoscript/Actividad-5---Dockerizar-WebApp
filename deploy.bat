@echo off
REM Script de despliegue para SecurePass Generator (Windows)
REM Uso: deploy.bat [build|push|deploy|clean]

setlocal enabledelayedexpansion

REM Configuración
set IMAGE_NAME=securepass-generator
set DOCKERHUB_USERNAME=%DOCKERHUB_USERNAME%
if "%DOCKERHUB_USERNAME%"=="" set DOCKERHUB_USERNAME=tuusuario
set VERSION=1.0

if "%1"=="help" goto :show_help
if "%1"=="--help" goto :show_help
if "%1"=="-h" goto :show_help
if "%1"=="" goto :show_help

REM Verificar Docker
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker no está instalado
    exit /b 1
)

docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker Compose no está instalado
    exit /b 1
)

if "%1"=="build" goto :build_image
if "%1"=="push" goto :push_image
if "%1"=="deploy" goto :deploy_app
if "%1"=="clean" goto :clean_all

echo ❌ Comando no reconocido: %1
echo.
goto :show_help

:show_help
echo 🔵 SecurePass Generator - Script de Despliegue
echo.
echo Uso: %0 [comando]
echo.
echo Comandos disponibles:
echo   build    - Construir la imagen Docker
echo   push     - Publicar la imagen en Docker Hub
echo   deploy   - Desplegar con Docker Compose
echo   clean    - Limpiar imágenes y contenedores
echo   help     - Mostrar esta ayuda
echo.
echo Variables de entorno:
echo   DOCKERHUB_USERNAME - Tu nombre de usuario en Docker Hub
echo.
echo Ejemplos:
echo   set DOCKERHUB_USERNAME=miusuario ^&^& %0 build
echo   %0 deploy
goto :eof

:build_image
echo 🔨 Construyendo imagen Docker...
docker build -t %IMAGE_NAME%:latest .
docker tag %IMAGE_NAME%:latest %IMAGE_NAME%:%VERSION%
docker tag %IMAGE_NAME%:latest %DOCKERHUB_USERNAME%/%IMAGE_NAME%:latest
docker tag %IMAGE_NAME%:latest %DOCKERHUB_USERNAME%/%IMAGE_NAME%:%VERSION%
echo ✅ Imagen construida exitosamente
docker images | findstr %IMAGE_NAME%
goto :eof

:push_image
echo 🚀 Publicando imagen en Docker Hub...

if "%DOCKERHUB_USERNAME%"=="tuusuario" (
    echo ❌ Error: Debes configurar tu nombre de usuario de Docker Hub
    echo 💡 Usa: set DOCKERHUB_USERNAME=tunombre ^&^& %0 push
    exit /b 1
)

echo Iniciando sesión en Docker Hub...
docker login

echo Publicando imagen...
docker push %DOCKERHUB_USERNAME%/%IMAGE_NAME%:latest
docker push %DOCKERHUB_USERNAME%/%IMAGE_NAME%:%VERSION%

echo ✅ Imagen publicada exitosamente
echo 🔗 Tu imagen está disponible en: https://hub.docker.com/r/%DOCKERHUB_USERNAME%/%IMAGE_NAME%
goto :eof

:deploy_app
echo 🚀 Desplegando aplicación con Docker Compose...

REM Crear directorio de logs si no existe
if not exist logs mkdir logs

REM Detener contenedores existentes
echo Deteniendo contenedores existentes...
docker-compose down

REM Construir y ejecutar
echo Construyendo y ejecutando contenedores...
docker-compose up -d --build

REM Verificar estado
echo ✅ Aplicación desplegada
echo.
echo 📊 Estado de los contenedores:
docker-compose ps

echo.
echo 📝 Logs de la aplicación:
docker-compose logs --tail=10

echo.
echo 🌐 Tu aplicación está disponible en:
echo    http://localhost
echo.
echo 💡 Para ver logs en tiempo real: docker-compose logs -f
echo 💡 Para detener: docker-compose down
goto :eof

:clean_all
echo 🧹 Limpiando imágenes y contenedores...

REM Detener y eliminar contenedores
docker-compose down

REM Eliminar imágenes
docker rmi %IMAGE_NAME%:latest %IMAGE_NAME%:%VERSION% 2>nul
docker rmi %DOCKERHUB_USERNAME%/%IMAGE_NAME%:latest 2>nul
docker rmi %DOCKERHUB_USERNAME%/%IMAGE_NAME%:%VERSION% 2>nul

REM Limpiar sistema Docker
docker system prune -f

echo ✅ Limpieza completada
goto :eof
