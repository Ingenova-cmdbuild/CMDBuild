#!/bin/bash
# Script para descargar el archivo WAR de CMDBuild

CMDBUILD_URL="https://sourceforge.net/projects/cmdbuild/files/4.1.0/cmdbuild-4.1.0.war/download"
OUTPUT_FILE="files/cmdbuild.war"

echo "Descargando CMDBuild WAR..."
echo "URL: $CMDBUILD_URL"
echo "Destino: $OUTPUT_FILE"
echo ""

# Crea el directorio files si no existe
mkdir -p files

# Descarga el archivo (curl sigue redirecciones de SourceForge correctamente)
if command -v curl &> /dev/null; then
    curl -L -o "$OUTPUT_FILE" "$CMDBUILD_URL"
elif command -v wget &> /dev/null; then
    wget --content-disposition --trust-server-names -O "$OUTPUT_FILE" "$CMDBUILD_URL"
else
    echo "Error: curl o wget no están instalados"
    exit 1
fi

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Descarga completada exitosamente"
    echo "Tamaño del archivo: $(du -h "$OUTPUT_FILE" | cut -f1)"
    echo ""
    echo "Ahora puedes construir la imagen con: docker build -t cmdbuild:4.1.0 ."
else
    echo ""
    echo "✗ Error al descargar el archivo"
    exit 1
fi