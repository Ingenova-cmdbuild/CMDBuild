# CMDBuild con Docker

[![Docker Pulls](https://img.shields.io/docker/pulls/jairo2020/cmdbuild)](https://hub.docker.com/r/jairo2020/cmdbuild)
[![Docker Image Size](https://img.shields.io/docker/image-size/jairo2020/cmdbuild)](https://hub.docker.com/r/jairo2020/cmdbuild)

CMDBuild es una plataforma de gestión de activos e información.

Incluye: CMDBuild (versión según `VERSION`) • Tomcat 10 • JDK 17 • PostgreSQL Client 17

## Inicio Rápido

1. Crea un archivo `.env`:

```env
COMPOSE_PROJECT_NAME=cmdbuild-apps
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_PORT=5432
POSTGRES_HOST=postgres
POSTGRES_DB=postgres
CMDBUILD_PORT=8082
CMDBUILD_POSTGRES_DB=cmdbuild
JAVA_OPTS=-Xmx4000m -Xms2000m
CMDBUILD_DUMP=demo.dump.xz
```

2. Crea un archivo `docker-compose.yml`:

```yaml
services:
  postgres:
    image: postgis/postgis:17-3.6-alpine
    container_name: postgres-sql
    volumes:
      - cmdbuild-db:/var/lib/postgresql/data
    # Descomente las líneas siguientes solo si desea exponer el puerto de PostgreSQL al host.
    # Esto puede ser útil para desarrollo o administración directa, pero no es recomendado para producción.
    # ports:
    #   - "5433:5432"
    environment:
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_DB: ${POSTGRES_DB}
    command: postgres -c max_connections=300 -c log_min_messages=LOG
    restart: always
    networks:
      - cmdbuild-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -d $$POSTGRES_DB -U $$POSTGRES_USER"]
      interval: 10s
      timeout: 3s
      retries: 3
      start_period: 5s

  cmdbuild:
    image: jairo2020/cmdbuild:4.1.0-r1
    container_name: cmdbuild
    restart: always
    depends_on:
      postgres:
        condition: service_healthy
    ports:
      - "${CMDBUILD_PORT}:8080"
    volumes:
      - cmdbuild-tomcat:/usr/local/tomcat
    environment:
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASS: ${POSTGRES_PASSWORD}
      POSTGRES_PORT: ${POSTGRES_PORT}
      POSTGRES_HOST: ${POSTGRES_HOST}
      POSTGRES_DB: ${CMDBUILD_POSTGRES_DB}
      JAVA_OPTS: ${JAVA_OPTS}
      CMDBUILD_DUMP: ${CMDBUILD_DUMP}
    networks:
      - cmdbuild-network

volumes:
  cmdbuild-db:
  cmdbuild-tomcat:

networks:
  cmdbuild-network:
    name: cmdbuild-network
    driver: bridge
```

3. Inicia los servicios:

```bash
docker-compose up -d
```

Accede a CMDBuild en: `http://localhost:8082/cmdbuild`

Credenciales por defecto: `admin` / `admin`

## Variables de Entorno

| Variable                 | Descripción                                        | Valor por defecto       |
| ------------------------ | --------------------------------------------------- | ----------------------- |
| `POSTGRES_USER`        | Usuario de PostgreSQL                               | `postgres`            |
| `POSTGRES_PASSWORD`    | Contraseña de PostgreSQL                           | `postgres`            |
| `POSTGRES_HOST`        | Host de PostgreSQL                                  | `postgres`            |
| `POSTGRES_PORT`        | Puerto de PostgreSQL                                | `5432`                |
| `POSTGRES_DB`          | Base de datos inicial                               | `postgres`            |
| `CMDBUILD_POSTGRES_DB` | Base de datos de CMDBuild                           | `cmdbuild`            |
| `JAVA_OPTS`            | Opciones de memoria Java                            | `-Xmx4000m -Xms2000m` |
| `CMDBUILD_DUMP`        | Dump inicial (`demo.dump.xz` o `empty.dump.xz`) | `demo.dump.xz`        |

Importante: La base de datos `cmdbuild` no debe existir previamente. CMDBuild la creará automáticamente. `POSTGRES_DB` y `CMDBUILD_POSTGRES_DB` deben ser diferentes.

## Seguridad para Producción

1. Cambia las contraseñas por defecto
2. No expongas PostgreSQL externamente
3. Usa HTTPS con proxy reverso (nginx/traefik)
4. Configura backups automáticos
5. Limita recursos de CPU y memoria

## Requisitos

- Mínimos: 2 CPU cores, 6GB RAM, 20GB disco
- Recomendados: 4+ CPU cores, 8GB+ RAM

## Enlaces

- CMDBuild: https://www.cmdbuild.org/
- Repositorio GitHub: https://github.com/Ingenova-cmdbuild/CMDBuild

## Licencia

MIT License

## Nota Legal

CMDBuild es una marca registrada de Tecnoteca srl. Esta implementación Docker no está afiliada ni respaldada oficialmente por Tecnoteca srl.
