FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends osmium-tool \
    && rm -rf /var/lib/apt/lists/*
COPY extract.sh /extract.sh
ENTRYPOINT ["sh", "/extract.sh"]
