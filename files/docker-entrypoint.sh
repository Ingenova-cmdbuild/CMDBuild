#!/bin/bash
set -e

# Configura el archivo database.conf
DB_CONF_FILE="$CATALINA_HOME/conf/cmdbuild/database.conf"
echo "Configurando $DB_CONF_FILE"

# Verifica si el archivo existe y tiene contenido
if [ ! -s "$DB_CONF_FILE" ]; then
    # Archivo vacío o no existe, crear todo el contenido
    echo "Archivo vacío o inexistente, creando nuevo contenido..."
    {
        echo "db.url=jdbc:postgresql://$POSTGRES_HOST:$POSTGRES_PORT/$POSTGRES_DB"
        echo "db.username=$POSTGRES_USER"
        echo "db.password=$POSTGRES_PASS"
        echo "db.admin.username=$POSTGRES_USER"
        echo "db.admin.password=$POSTGRES_PASS"
    } > "$DB_CONF_FILE"
else
    # Archivo tiene contenido, reemplazar solo las líneas específicas
    echo "Archivo existe, actualizando variables específicas..."
    
    # Función para actualizar o agregar una propiedad
    update_property() {
        local prop_name="$1"
        local prop_value="$2"
        
        if grep -q "^${prop_name}=" "$DB_CONF_FILE"; then
            # La propiedad existe, reemplazarla
            sed -i "s|^${prop_name}=.*|${prop_name}=${prop_value}|" "$DB_CONF_FILE"
        else
            # La propiedad no existe, agregarla
            echo "${prop_name}=${prop_value}" >> "$DB_CONF_FILE"
        fi
    }
    
    # Actualizar cada propiedad
    update_property "db.url" "jdbc:postgresql://$POSTGRES_HOST:$POSTGRES_PORT/$POSTGRES_DB"
    update_property "db.username" "$POSTGRES_USER"
    update_property "db.password" "$POSTGRES_PASS"
    update_property "db.admin.username" "$POSTGRES_USER"
    update_property "db.admin.password" "$POSTGRES_PASS"
fi

# Espera a que PostgreSQL esté disponible
echo "Esperando PostgreSQL en $POSTGRES_HOST:$POSTGRES_PORT..."
while ! timeout 1 bash -c "echo > /dev/tcp/$POSTGRES_HOST/$POSTGRES_PORT"; do
    >&2 echo "PostgreSQL no está disponible - esperando..."
    sleep 5
done

# Verifica si la base de datos ya tiene datos
echo "Verificando estado de la base de datos..."
export PGPASSWORD="$POSTGRES_PASS"
TABLE_COUNT=$(psql -h "$POSTGRES_HOST" -p "$POSTGRES_PORT" -U "$POSTGRES_USER" -d "$POSTGRES_DB" -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public' AND table_type = 'BASE TABLE';" 2>/dev/null | xargs || echo "0")

# Asegura que TABLE_COUNT sea un número válido
if [ -z "$TABLE_COUNT" ]; then
    TABLE_COUNT=0
fi

if [ "$TABLE_COUNT" -gt 0 ]; then
    echo "=========================================="
    echo "Base de datos ya existe con datos ($TABLE_COUNT tablas encontradas)"
    echo "Omitiendo inicialización de la base de datos"
    echo "Si desea reiniciar, use 'dbconfig recreate' o 'dbconfig drop'"
    echo "=========================================="
else
    # Inicializa la base de datos (si es necesario)
    echo "Inicializando la base de datos (primera vez)..."
    {
        $CATALINA_HOME/webapps/cmdbuild/cmdbuild.sh dbconfig create $CMDBUILD_DUMP -configfile $CATALINA_HOME/conf/cmdbuild/database.conf
        echo "Base de datos inicializada correctamente"
    } || {
        echo "Error al inicializar la base de datos. Verifique los logs."
        exit 1
    }
fi

# Ejecuta el comando pasado como argumento (por defecto CMD en Dockerfile)
echo "Iniciando..."
exec "$@"