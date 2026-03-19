# CMDBuild con Docker Compose

<!-- Badges - Descomenta y personaliza cuando publiques -->

<!--
[![Docker Pulls](https://img.shields.io/docker/pulls/jairo2020/cmdbuild)](https://hub.docker.com/r/jairo2020/cmdbuild)
[![GitHub Release](https://img.shields.io/github/v/release/Ingenova-cmdbuild/CMDBuild)](https://github.com/Ingenova-cmdbuild/CMDBuild/releases)
[![License](https://img.shields.io/github/license/Ingenova-cmdbuild/CMDBuild)](LICENSE)
[![Build Status](https://img.shields.io/github/actions/workflow/status/Ingenova-cmdbuild/CMDBuild/docker-publish.yml)](https://github.com/Ingenova-cmdbuild/CMDBuild/actions)
-->

> Nota sobre documentación: Este es el README completo para GitHub con guías de desarrollo, publicación y configuración avanzada. Para una guía más simple enfocada en el uso de la imagen Docker, ver `README-DOCKERHUB.md`.

Este repositorio contiene un ambiente Docker Compose para ejecutar CMDBuild, una plataforma de gestión de activos e información. El ambiente incluye:

- CMDBuild (versión según `VERSION`)
- Tomcat 10 + JDK 17 (Eclipse Temurin)
- PostgreSQL 17 con PostGIS 3.6

> Nota: Esta implementación usa una imagen personalizada con descargas automáticas del WAR de CMDBuild y configuración de Tomcat/PostgreSQL lista para producción.

## Características

- Configuración Docker completamente contenedorizada
- PostgreSQL 17 con PostGIS 3.6-alpine optimizado
- Construcción personalizada desde Dockerfile
- Healthcheck para garantizar disponibilidad de la base de datos
- Reinicio automático de contenedores
- Volúmenes persistentes para datos y configuración
- Red personalizada para comunicación entre servicios

## Estructura del Proyecto

```
.
├── docker-compose.yml              # Configuración de servicios
├── Dockerfile                      # Imagen personalizada de CMDBuild
├── .env                            # Variables de entorno (no incluir en Git)
├── example.env                     # Ejemplo de variables de entorno
├── README.md                       # Documentación principal (GitHub)
├── README-DOCKERHUB.md            # Documentación para Docker Hub
├── LICENSE                         # Licencia MIT
├── VERSION                         # Versión actual
├── .gitignore                      # Archivos ignorados por Git
├── .dockerignore                   # Archivos ignorados por Docker
├── .github/
│   └── workflows/
│       └── docker-publish.yml      # CI/CD para Docker Hub
└── files/
    ├── context.xml                 # Configuración de contexto de Tomcat
    ├── database.conf               # Configuración de base de datos
    ├── docker-entrypoint.sh        # Script de inicialización
    └── tomcat-users.xml            # Usuarios de Tomcat
```

## Requisitos Previos

Antes de comenzar, asegúrate de tener instalado:

- Docker
- Docker Compose

## Guía de Instalación

### Paso 1: Clonar el Repositorio

```bash
git clone https://github.com/Ingenova-cmdbuild/CMDBuild.git
cd CMDBuild
```

### Paso 2: Configurar Variables de Entorno

Crea un archivo `.env` basado en `example.env`:

```bash
cp example.env .env
```

Edita el archivo `.env` según tus necesidades:

```env
# Nombre del proyecto Docker Compose
COMPOSE_PROJECT_NAME=cmdbuild-apps

# Configuración de PostgreSQL
POSTGRES_USER=postgres
POSTGRES_PASSWORD=tu_contrasena_segura
POSTGRES_PORT=5432
POSTGRES_HOST=postgres
POSTGRES_DB=postgres

# Configuración de CMDBuild
CMDBUILD_PORT=8082
CMDBUILD_POSTGRES_DB=cmdbuild
JAVA_OPTS=-Xmx4000m -Xms2000m
CMDBUILD_DUMP=demo.dump.xz
```

### Consideraciones Importantes de Configuración

Base de Datos PostgreSQL:

1. La base de datos de CMDBuild no debe existir previamente. CMDBuild la creará automáticamente durante la inicialización.
2. POSTGRES_DB vs CMDBUILD_POSTGRES_DB:
POSTGRES_DB: Base de datos del usuario de PostgreSQL (generalmente `postgres`).
CMDBUILD_POSTGRES_DB: Base de datos que creará CMDBuild (debe ser `cmdbuild`).
Importante: Estos nombres deben ser diferentes para evitar conflictos.
3. Primera ejecución: en el primer inicio, CMDBuild conectará a PostgreSQL usando POSTGRES_DB, creará la base de datos especificada en CMDBUILD_POSTGRES_DB y restaurará el dump seleccionado (`demo.dump.xz` o `empty.dump.xz`).

Opciones de CMDBUILD_DUMP:

- `demo.dump.xz`: Base de datos con datos de demostración (recomendado para pruebas)
- `empty.dump.xz`: Base de datos vacía (recomendado para producción)

Nota: En el `docker-compose.yml` de este repositorio el puerto 5433 está expuesto. Si no lo necesitas, comenta la sección `ports` del servicio `postgres`.

### Paso 3: Construir e Iniciar los Contenedores

Construye la imagen y levanta los servicios:

```bash
docker-compose up -d --build
```

Este comando:

1. Construye la imagen de CMDBuild desde el Dockerfile
2. Descarga la imagen de PostgreSQL 17 con PostGIS
3. Crea los volúmenes necesarios
4. Configura la red personalizada
5. Inicia los contenedores en segundo plano

### Paso 4: Verificar el Estado de los Contenedores

Verifica que los contenedores estén corriendo:

```bash
docker-compose ps
```

### Paso 5: Verificar los Logs

Para verificar que la inicialización fue exitosa:

```bash
# Ver logs de CMDBuild
docker-compose logs -f cmdbuild

# Ver logs de PostgreSQL
docker-compose logs -f postgres
```

### Paso 6: Acceder a CMDBuild

Abre tu navegador y accede a:

```
http://localhost:8082/cmdbuild
```

Credenciales por defecto:

- Usuario: `admin`
- Contraseña: `admin`

## Gestión de Contenedores

### Detener los Contenedores

```bash
docker-compose down
```

### Detener y Eliminar Volúmenes (elimina todos los datos)

```bash
docker-compose down -v
```

### Reiniciar los Servicios

```bash
docker-compose restart
```

### Reconstruir la Imagen

Si modificas el Dockerfile:

```bash
docker-compose up -d --build
```

## Acceso a la Base de Datos

### Conexión desde el Host

Puedes conectarte a PostgreSQL desde tu máquina host usando:

```bash
# Usando psql
psql -h localhost -p 5432 -U postgres -d cmdbuild
```

### Conexión desde el Contenedor de CMDBuild

Desde el contenedor de CMDBuild, la base de datos es accesible mediante:

```
Host: postgres
Port: 5432
```

## Configuración Avanzada

### Ajustar Memoria de Java

Modifica la variable `JAVA_OPTS` en tu archivo `.env`:

```env
# Para servidores con más recursos
JAVA_OPTS=-Xmx8000m -Xms4000m

# Para servidores con menos recursos
JAVA_OPTS=-Xmx2000m -Xms1000m
```

### Cambiar Puerto de CMDBuild

Modifica `CMDBUILD_PORT` en el archivo `.env`:

```env
CMDBUILD_PORT=8090
```

Luego reinicia:

```bash
docker-compose up -d
```

### Configuración de PostgreSQL

El docker-compose está configurado con:

- `max_connections=300`: Permite hasta 300 conexiones simultáneas
- `log_min_messages=LOG`: Nivel de logging

Puedes modificar estos parámetros en `docker-compose.yml`:

```yaml
command: postgres -c max_connections=500 -c log_min_messages=DEBUG
```

## Solución de Problemas

### CMDBuild no Inicia

1. Verificar logs:

```bash
docker-compose logs cmdbuild
```

2. Verificar que PostgreSQL esté saludable:

```bash
docker-compose ps
```

3. Reiniciar los servicios:

```bash
docker-compose restart
```

### Error de Conexión a la Base de Datos

1. Verificar variables de entorno:

```bash
docker-compose config
```

2. Verificar que el contenedor de PostgreSQL esté corriendo:

```bash
docker ps | grep postgres
```

3. Probar conexión manual:

```bash
docker exec -it postgres-sql psql -U postgres -d cmdbuild
```

### Problemas de Memoria

Si encuentras errores de `OutOfMemoryError`, aumenta los valores de `JAVA_OPTS`:

```env
JAVA_OPTS=-Xmx6000m -Xms3000m
```

### Base de Datos Corrupta

Para reinicializar completamente:

```bash
# Eliminar todo (se perderán todos los datos)
docker-compose down -v

# Iniciar nuevamente
docker-compose up -d --build
```

## Arquitectura del Sistema

### Servicios

- postgres: Imagen `postgis/postgis:17-3.6-alpine`, puerto 5432, volumen `cmdbuild-db`, healthcheck configurado.
- cmdbuild: Imagen construida localmente desde Dockerfile, puerto 8080, volumen `cmdbuild-tomcat`, depende de postgres con condición de health.

### Red

Los servicios se comunican mediante la red `cmdbuild-network` (bridge).

### Volúmenes

- `cmdbuild-db`: Datos de PostgreSQL
- `cmdbuild-tomcat`: Configuración y datos de Tomcat/CMDBuild

## Proceso de Inicialización

El script `files/docker-entrypoint.sh` realiza:

1. Configura el archivo `database.conf` con las variables de entorno
2. Espera a que PostgreSQL esté disponible
3. Inicializa la base de datos con el dump especificado (`CMDBUILD_DUMP`)
4. Inicia Tomcat con CMDBuild

## Backups

### Backup de la Base de Datos

```bash
# Backup usando pg_dump
docker exec postgres-sql pg_dump -U postgres cmdbuild > backup_$(date +%Y%m%d).sql

# Backup comprimido
docker exec postgres-sql pg_dump -U postgres cmdbuild | gzip > backup_$(date +%Y%m%d).sql.gz
```

### Restaurar Backup

```bash
# Restaurar desde backup SQL
cat backup_20260319.sql | docker exec -i postgres-sql psql -U postgres -d cmdbuild

# Restaurar desde backup comprimido
gunzip -c backup_20260319.sql.gz | docker exec -i postgres-sql psql -U postgres -d cmdbuild
```

## Actualización de Versión

Para actualizar CMDBuild a una nueva versión:

1. Modifica la variable `CMDBUILD_URL` en `Dockerfile` con la nueva URL
2. Reconstruye la imagen:

```bash
docker-compose build --no-cache
docker-compose up -d
```

## Publicación en Docker Hub (Opcional)

Si deseas publicar la imagen:

1. Crea un repositorio (ej: `jairo2020/cmdbuild`)
2. Construye y etiqueta la imagen:

```bash
docker build -t jairo2020/cmdbuild:X.Y.Z-rN .
```

3. Publica los tags:

```bash
docker push jairo2020/cmdbuild:X.Y.Z-rN
```

4. En `docker-compose.yml`, cambia `build` por `image` si quieres usar la imagen publicada.

## Seguridad

Recomendaciones para producción:

1. Cambiar contraseñas por defecto
2. No exponer PostgreSQL externamente
3. Usar HTTPS con proxy reverso (nginx/traefik)
4. Backups regulares
5. Limitar recursos de CPU y memoria

## Enlaces Útiles

- CMDBuild: https://www.cmdbuild.org/
- PostgreSQL: https://www.postgresql.org/
- PostGIS: https://postgis.net/
- Docker: https://www.docker.com/
- Docker Compose: https://docs.docker.com/compose/
- Apache Tomcat: https://tomcat.apache.org/

## Licencia

Este proyecto está bajo la licencia MIT. Ver el archivo LICENSE para más detalles.

## Nota Legal

CMDBuild es una marca registrada de Tecnoteca srl. Esta implementación Docker no está afiliada ni respaldada oficialmente por Tecnoteca srl.

Ultima actualización: Marzo 2026
