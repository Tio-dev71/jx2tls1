# DOCKERFILE CHO MÁY CHỦ OFFLINE JX2 (LINUX X86_64 / MULTIARCH)
# Kiến trúc: linux/amd64 chạy trên macOS Apple Silicon qua Rosetta 2
FROM --platform=linux/amd64 debian:12-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8

# Kích hoạt multiarch i386 để hỗ trợ cả binary 64-bit và 32-bit legacy
RUN dpkg --add-architecture i386 && \
    apt-get update && apt-get install -y --no-install-recommends \
    libc6 libc6:i386 \
    libstdc++6 libstdc++6:i386 \
    libgcc-s1 libgcc-s1:i386 \
    zlib1g zlib1g:i386 \
    mariadb-server \
    mariadb-client \
    procps \
    net-tools \
    gdb \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /server

# Cổng dịch vụ loopback
EXPOSE 3306 8000 5001 5632 5003 6660 6661 6662 6663 6664 6665 6666

CMD ["/bin/bash", "/server/scripts/start-server.sh"]
