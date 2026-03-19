@echo off
REM Script para descargar el archivo WAR de OpenMaint en Windows
setlocal enabledelayedexpansion

set CMDBUILD_URL=https://sourceforge.net/projects/cmdbuild/files/4.1.0/cmdbuild-4.1.0.war/download
set OUTPUT_FILE=files\cmdbuild.war

echo Descargando CMDBuild WAR...
echo URL: %CMDBUILD_URL%
echo Destino: %OUTPUT_FILE%
echo.

REM Crea el directorio files si no existe
if not exist files mkdir files

REM Intenta usar curl primero (incluido en Windows 10+)
where curl >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo Usando curl...
    curl -L -o "%OUTPUT_FILE%" "%CMDBUILD_URL%"
    set DOWNLOAD_RESULT=!ERRORLEVEL!
) else (
    echo Usando PowerShell con WebClient...
    powershell -Command "& {$client = New-Object System.Net.WebClient; $client.Headers.Add('User-Agent', 'Mozilla/5.0'); $client.DownloadFile('%CMDBUILD_URL%', (Resolve-Path .).Path + '\%OUTPUT_FILE%')}"
    set DOWNLOAD_RESULT=!ERRORLEVEL!
)

if !DOWNLOAD_RESULT! EQU 0 (
    echo.
    echo [OK] Descarga completada exitosamente
    if exist "%OUTPUT_FILE%" (
        dir "%OUTPUT_FILE%"
        echo.
        echo Ahora puedes construir la imagen con: docker build -t cmdbuild:4.1.0 .
    ) else (
        echo [ERROR] El archivo no se creo correctamente
        exit /b 1
    )
) else (
    echo.
    echo [ERROR] Error al descargar el archivo
    exit /b 1
)

endlocal