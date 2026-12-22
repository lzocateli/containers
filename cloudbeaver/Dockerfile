ARG CLOUDBEAVER_VERSION=26.1.4
ARG CLOUDBEAVER_DIGEST=sha256:e2a39623f2ab617c1c88e6edf92219dac24e876f2fa79b242113c03107ac6d5d

FROM docker.io/dbeaver/cloudbeaver:${CLOUDBEAVER_VERSION}@${CLOUDBEAVER_DIGEST}

ARG CLOUDBEAVER_VERSION
ARG DRIVER_VERSION=3.22.0
ARG DRIVER_SHA256=e4f22e29a5cb66a1a212604734f5ae3eb23a7f9cd0e1f79af92d8959b04822fb
ARG BOUNCYCASTLE_BASE_VERSION=1.84
ARG BOUNCYCASTLE_VERSION=1.85
ARG BCPROV_SHA256=20af26bf6060bb8005cc2389916812c1e0e998dc48d2ced7131b89461b54cff7
ARG BCPKIX_SHA256=c9f82b2d4e99c4bbdfccf684e52cc06ea06a0b567bfd0d08f9c5a3f417055996
ARG BCUTIL_SHA256=590f55ed5d68529239898a4a5c4f730b6e37f45d1cfa3fbe51f8485abe32c42d
ARG BCPG_SHA256=39426367dc247dfaae9b1253457a39298b6b9a6c28a39b908bca829e315323dd
ARG GUAVA_BASE_VERSION=33.6.0
ARG GUAVA_VERSION=33.7.2
ARG GUAVA_SHA256=b530942257fb935f8b2cfaa5f8eb5bd59c555fd8e8d01b8ce98912e077ea606c
ARG LZ4_JAVA_VERSION=1.11.4
ARG LZ4_JAVA_SHA256=58c8e0b813960d2a248e050c353baea73139b48a2ffc55382d42c69707e17325
ARG HTTPCORE5_VERSION=5.4.4
ARG HTTPCORE5_SHA256=b08e3c3a440fec2029e89980134c7c787dd6796454641ad1eafb81478d7e8b0b
ARG HTTPCORE5_H2_SHA256=9a61441889f9b222ce99581977cc549b4dfca7ac9d2841582c1e57a31fa65b48
# httpclient5 5.6.x exige httpcore5 5.4.3 ou mais novo (instalado acima como 5.4.4).
ARG HTTPCLIENT5_VERSION=5.6.4
ARG HTTPCLIENT5_SHA256=bdef5f8841145cd76c4c605ff301bc840eea0d5292332b7b892a93316c0d8ee1
ARG Env_HttpProxy
ARG Env_HttpsProxy
ARG Env_NoProxy

ENV http_proxy=${Env_HttpProxy} \
    https_proxy=${Env_HttpsProxy} \
    HTTP_PROXY=${Env_HttpProxy} \
    HTTPS_PROXY=${Env_HttpsProxy} \
    no_proxy=${Env_NoProxy} \
    NO_PROXY=${Env_NoProxy}

USER root

# Aplica atualizações de segurança do Ubuntu e instala iproute2 para permitir configuração de rotas no entrypoint.
# Se proxy estiver configurado, usa -o Acquire para passar com scheme http://.
# Se não houver proxy (ex: pipeline Azure), roda apt-get direto.
RUN if [ -n "${Env_HttpProxy}" ]; then \
        apt-get update -o Acquire::http::Proxy="http://${Env_HttpProxy}" \
                       -o Acquire::https::Proxy="http://${Env_HttpsProxy}"; \
    else \
        apt-get update; \
    fi \
    && apt-get upgrade -y --no-install-recommends \
    && apt-get install -y --no-install-recommends iproute2 openssl libssl3t64 \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/cloudbeaver/drivers/snowflake

ADD https://repo.maven.apache.org/maven2/net/snowflake/snowflake-jdbc/${DRIVER_VERSION}/snowflake-jdbc-${DRIVER_VERSION}.jar \
    /opt/cloudbeaver/drivers/snowflake/

RUN echo "${DRIVER_SHA256}  /opt/cloudbeaver/drivers/snowflake/snowflake-jdbc-${DRIVER_VERSION}.jar" | sha256sum -c - \
    && chmod 644 /opt/cloudbeaver/drivers/snowflake/snowflake-jdbc-${DRIVER_VERSION}.jar

# Remove driver Databend herdado para reduzir superfície com dependências vulneráveis (Jackson 2.15.x).
RUN rm -rf /opt/cloudbeaver/drivers/databend

# O PostgreSQL JDBC (42.7.13) e o Jetty (12.1.11) da imagem base já estão corrigidos.
# Não substitua jars dentro dos bundles OSGi: o Bundle-ClassPath referencia os nomes originais.

# Atualiza os bundles OSGi do BouncyCastle (bcprov 1.84 tem CVE CRITICAL).
# O config.ini do Equinox referencia os arquivos pelo nome, então o conteúdo é trocado
# mantendo bc*_${BOUNCYCASTLE_BASE_VERSION}.0.jar. Os quatro bundles sobem juntos porque
# bcpkix/bcutil/bcpg importam o bcprov na faixa [versão,versão+0.01).
ADD https://repo1.maven.org/maven2/org/bouncycastle/bcprov-jdk18on/${BOUNCYCASTLE_VERSION}/bcprov-jdk18on-${BOUNCYCASTLE_VERSION}.jar /tmp/bc/bcprov.jar
ADD https://repo1.maven.org/maven2/org/bouncycastle/bcpkix-jdk18on/${BOUNCYCASTLE_VERSION}/bcpkix-jdk18on-${BOUNCYCASTLE_VERSION}.jar /tmp/bc/bcpkix.jar
ADD https://repo1.maven.org/maven2/org/bouncycastle/bcutil-jdk18on/${BOUNCYCASTLE_VERSION}/bcutil-jdk18on-${BOUNCYCASTLE_VERSION}.jar /tmp/bc/bcutil.jar
ADD https://repo1.maven.org/maven2/org/bouncycastle/bcpg-jdk18on/${BOUNCYCASTLE_VERSION}/bcpg-jdk18on-${BOUNCYCASTLE_VERSION}.jar /tmp/bc/bcpg.jar
RUN printf '%s  %s\n' \
        "${BCPROV_SHA256}" /tmp/bc/bcprov.jar \
        "${BCPKIX_SHA256}" /tmp/bc/bcpkix.jar \
        "${BCUTIL_SHA256}" /tmp/bc/bcutil.jar \
        "${BCPG_SHA256}" /tmp/bc/bcpg.jar | sha256sum -c - \
    && for bundle in bcprov bcpkix bcutil bcpg; do \
        target="/opt/cloudbeaver/server/plugins/${bundle}_${BOUNCYCASTLE_BASE_VERSION}.0.jar"; \
        test -f "$target" || { echo "Bundle ausente: $target" >&2; exit 1; }; \
        install -m 644 "/tmp/bc/${bundle}.jar" "$target"; \
    done \
    && rm -rf /tmp/bc

# Atualiza Guava (bundle OSGi, mesmo nome de arquivo) e as dependências vulneráveis do
# driver ClickHouse. O driver carrega todos os jars da pasta drivers/clickhouse_com,
# então ali os arquivos antigos são removidos e os novos entram com o nome do Maven.
ADD https://repo1.maven.org/maven2/com/google/guava/guava/${GUAVA_VERSION}-jre/guava-${GUAVA_VERSION}-jre.jar /tmp/java-deps/
ADD https://repo1.maven.org/maven2/at/yawk/lz4/lz4-java/${LZ4_JAVA_VERSION}/lz4-java-${LZ4_JAVA_VERSION}.jar /tmp/java-deps/
ADD https://repo1.maven.org/maven2/org/apache/httpcomponents/core5/httpcore5/${HTTPCORE5_VERSION}/httpcore5-${HTTPCORE5_VERSION}.jar /tmp/java-deps/
ADD https://repo1.maven.org/maven2/org/apache/httpcomponents/core5/httpcore5-h2/${HTTPCORE5_VERSION}/httpcore5-h2-${HTTPCORE5_VERSION}.jar /tmp/java-deps/
ADD https://repo1.maven.org/maven2/org/apache/httpcomponents/client5/httpclient5/${HTTPCLIENT5_VERSION}/httpclient5-${HTTPCLIENT5_VERSION}.jar /tmp/java-deps/
RUN cd /tmp/java-deps \
    && printf '%s  %s\n' \
        "${GUAVA_SHA256}" "guava-${GUAVA_VERSION}-jre.jar" \
        "${LZ4_JAVA_SHA256}" "lz4-java-${LZ4_JAVA_VERSION}.jar" \
        "${HTTPCORE5_SHA256}" "httpcore5-${HTTPCORE5_VERSION}.jar" \
        "${HTTPCORE5_H2_SHA256}" "httpcore5-h2-${HTTPCORE5_VERSION}.jar" \
        "${HTTPCLIENT5_SHA256}" "httpclient5-${HTTPCLIENT5_VERSION}.jar" | sha256sum -c - \
    && guava_bundle="/opt/cloudbeaver/server/plugins/com.google.guava_${GUAVA_BASE_VERSION}.jre.jar" \
    && test -f "$guava_bundle" \
    && install -m 644 "guava-${GUAVA_VERSION}-jre.jar" "$guava_bundle" \
    && clickhouse_dir=/opt/cloudbeaver/drivers/clickhouse_com \
    && for old in 'guava-*.jar' 'lz4-java-*.jar' 'httpcore5-[0-9]*.jar' 'httpcore5-h2-*.jar' 'httpclient5-[0-9]*.jar'; do \
        set -- "$clickhouse_dir"/$old; test -f "$1" || { echo "Jar ausente: $clickhouse_dir/$old" >&2; exit 1; }; \
        rm -f "$@"; \
    done \
    && install -m 644 ./*.jar "$clickhouse_dir"/ \
    && rm -rf /tmp/java-deps

# Registra o driver Snowflake como habilitado no CloudBeaver CE.
# Modifica o plugin.xml dentro do JAR de drivers base, adicionando snowflake.
COPY snowflake-driver-plugin.xml /tmp/snowflake-driver-plugin.xml
RUN DRIVERS_JAR=$(find /opt/cloudbeaver/server/plugins -name "io.cloudbeaver.resources.drivers.base_*.jar") && \
    cd /tmp && \
    jar xf "$DRIVERS_JAR" plugin.xml && \
    sed -i '/<\/plugin>/d' plugin.xml && \
    echo '' >> plugin.xml && \
    echo '    <!-- Snowflake driver registration (added by custom build) -->' >> plugin.xml && \
    echo '    <extension point="org.jkiss.dbeaver.resources">' >> plugin.xml && \
    echo '        <resource name="drivers/snowflake"/>' >> plugin.xml && \
    echo '    </extension>' >> plugin.xml && \
    echo '    <extension point="org.jkiss.dbeaver.product.bundles">' >> plugin.xml && \
    echo '        <bundle id="drivers.snowflake" label="Snowflake drivers"/>' >> plugin.xml && \
    echo '    </extension>' >> plugin.xml && \
    echo '    <extension point="io.cloudbeaver.driver">' >> plugin.xml && \
    echo '        <driver id="snowflake:snowflake_jdbc"/>' >> plugin.xml && \
    echo '    </extension>' >> plugin.xml && \
    echo '</plugin>' >> plugin.xml && \
    jar uf "$DRIVERS_JAR" plugin.xml && \
    rm -f /tmp/plugin.xml /tmp/snowflake-driver-plugin.xml

# Limpa variáveis de proxy para não vazar na imagem final
ENV http_proxy="" \
    https_proxy="" \
    HTTP_PROXY="" \
    HTTPS_PROXY="" \
    no_proxy="" \
    NO_PROXY=""

LABEL org.opencontainers.image.title="lzocateli/cloudbeaver" \
  org.opencontainers.image.description="CloudBeaver com driver JDBC do Snowflake pré-instalado." \
  org.opencontainers.image.source="https://github.com/lzocateli/containers" \
  org.opencontainers.image.documentation="https://github.com/lzocateli/containers/tree/main/cloudbeaver" \
  org.opencontainers.image.url="https://hub.docker.com/r/lzocateli/cloudbeaver" \
  org.opencontainers.image.version="${CLOUDBEAVER_VERSION}-v2"

# Entrypoint wrapper: corrige permissões do workspace bind-montado antes de iniciar
# o servidor (necessário no Docker Desktop Windows — NTFS ACLs ignoram chmod do WSL).
# O entrypoint original da imagem base é ./launch-product.sh (relativo ao WORKDIR).
COPY entrypoint.sh /opt/cloudbeaver/custom-entrypoint.sh
RUN chmod +x /opt/cloudbeaver/custom-entrypoint.sh

EXPOSE 8978

ENTRYPOINT ["./custom-entrypoint.sh"]
