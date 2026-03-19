FROM tomcat:10-jdk17-temurin

WORKDIR $CATALINA_HOME

# Variáveis de ambiente com valores padrão
ENV CMDBUILD_URL=https://sourceforge.net/projects/cmdbuild/files/4.1.0/cmdbuild-4.1.0.war/download \
    CMDBUILD_DUMP=demo.dump.xz

# Metadata labels
LABEL maintainer="jairo2020" \
    version="4.1.0-r1" \
    description="CMDBuild 4.1.0 con Tomcat 10, JDK 17 y PostgreSQL Client 17" \
    org.opencontainers.image.version="4.1.0-r1" \
    org.opencontainers.image.title="CMDBuild Docker" \
    org.opencontainers.image.description="CMDBuild 4.1.0 con Tomcat 10 + PostgreSQL 17 + PostGIS 3.6"

# Instala dependencias, crea usuario y configura directorios
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    wget \
    gnupg \
    lsb-release \
    ca-certificates \
    && install -d /usr/share/postgresql-common/pgdg \
    && wget -qO /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc https://www.postgresql.org/media/keys/ACCC4CF8.asc \
    && echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
    maven \
    bash \
    unzip \
    postgresql-client-17 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd tomcat \
    && useradd -s /bin/false -g tomcat -d $CATALINA_HOME tomcat \
    && mkdir -p $CATALINA_HOME/conf/cmdbuild/ $CATALINA_HOME/webapps/cmdbuild/

# Copia arquivos de configuração
COPY files/tomcat-users.xml $CATALINA_HOME/conf/tomcat-users.xml
COPY files/context.xml $CATALINA_HOME/webapps/manager/META-INF/context.xml
COPY files/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

# Intenta copiar WAR local si existe (usa bracket para que no falle si no existe)
COPY files/cmdbuild.wa[r] /tmp/

# Descarga/configura CMDBuild y ajusta permisos
RUN set -x \
    && chmod +x /usr/local/bin/docker-entrypoint.sh \
    && cd /tmp \
    && (test -f cmdbuild.war && echo "Usando WAR local") || \
    (wget --no-check-certificate \
    --timeout=60 \
    --tries=3 \
    --progress=dot:giga \
    -O cmdbuild.war \
    "$CMDBUILD_URL" && echo "WAR descargado") \
    && unzip -q cmdbuild.war -d cmdbuild \
    && mv cmdbuild.war $CATALINA_HOME/webapps/cmdbuild.war \
    && mv cmdbuild/* $CATALINA_HOME/webapps/cmdbuild/ \
    && chmod +x $CATALINA_HOME/webapps/cmdbuild/cmdbuild.sh \
    && chown -R tomcat:tomcat $CATALINA_HOME \
    && rm -rf /tmp/*

EXPOSE 8080

USER tomcat

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]

CMD ["catalina.sh", "run"]