FROM ubuntu:18.04 AS build
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl build-essential libssl-dev libdb++-dev libboost-all-dev && rm -rf /var/lib/apt/lists/*
RUN curl --fail --silent --show-error --location --retry 3 https://www.openssl.org/source/old/1.0.2/openssl-1.0.2u.tar.gz -o /tmp/openssl.tar.gz \
    && echo 'ecd0c6ffb493dd06707d38b14bb4d8c2288bb7033735606569d8f90f89669d16  /tmp/openssl.tar.gz' | sha256sum --check --strict \
    && mkdir /tmp/openssl && tar -xzf /tmp/openssl.tar.gz -C /tmp/openssl --strip-components=1 \
    && cd /tmp/openssl && ./config no-shared no-ssl2 no-ssl3 --prefix=/opt/openssl --openssldir=/opt/openssl \
    && make -j4 depend && make -j4 && make install_sw
WORKDIR /src
RUN curl --fail --silent --show-error --location --retry 3 https://codeload.github.com/arqop/BlockChainCoinX/tar.gz/refs/tags/v1.1.1.1x -o /tmp/xccx.tar.gz \
    && echo '4e5cfa10751d2a146ac9c9d150518b0276db24fb394f7ec9022490842bb4765c  /tmp/xccx.tar.gz' | sha256sum --check --strict \
    && tar -xzf /tmp/xccx.tar.gz --strip-components=1
RUN make -C src -f makefile.unix -j4 USE_UPNP=- OPENSSL_INCLUDE_PATH=/opt/openssl/include OPENSSL_LIB_PATH=/opt/openssl/lib \
    && install -Dm755 src/blockchaincoinxd /out/usr/local/bin/blockchaincoinxd

FROM ubuntu:18.04
LABEL org.opencontainers.image.source="https://github.com/arqop/docker-blockchaincoinx" \
      org.opencontainers.image.revision="eafb9053be9829982d335e3fc93a8b22750513f5" \
      org.opencontainers.image.version="1.1.1.1x"
ENV DEBIAN_FRONTEND=noninteractive HOME=/home/xccx
RUN apt-get update && apt-get install -y --no-install-recommends libdb5.3++ libboost-system1.65.1 libboost-filesystem1.65.1 libboost-program-options1.65.1 libboost-thread1.65.1 ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 --user-group --shell /usr/sbin/nologin xccx
COPY --from=build /out/usr/local/bin/blockchaincoinxd /usr/local/bin/blockchaincoinxd
USER xccx
WORKDIR /home/xccx
COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["-printtoconsole", "-server=1", "-port=33090", "-rpcport=33091", "-staking=0"]
