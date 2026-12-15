FROM nvidia/cuda:12.8.1-runtime-ubuntu22.04

RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates xz-utils \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://github.com/OneZeroMiner/onezerominer/releases/download/v1.8.6/onezerominer-linux-1.8.6.tar.gz | tar xz -C /opt \
    && mkdir -p /opt/xmrig-zecnero \
    && curl -fsSL https://downloads.zecnero.org/mainnet-v1.0.0/xmrig-zecnero-linux-x86_64.tar.xz | tar xJ -C /opt/xmrig-zecnero \
    && chmod +x /opt/xmrig-zecnero/xmrig-zecnero

COPY run.sh run-xmr.sh run-both.sh xmr-config.json /opt/
RUN chmod +x /opt/run.sh /opt/run-xmr.sh /opt/run-both.sh

CMD ["sh", "/opt/run.sh"]
