FROM ubuntu:20.04

# ১. এনভায়রনমেন্ট ভেরিয়েবল সেটআপ
ENV DEBIAN_FRONTEND=noninteractive \
    PORT=8080 \
    BRAND_NAME="Dark Killer"

# ২. শুধুমাত্র হালকা প্রয়োজনীয় প্যাকেজ ও ttyd ইনস্টল (নো GUI, নো VNC, নো Firefox)
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        socat && \
    curl -fsSL "https://github.com/tsl0922/ttyd/releases/latest/download/ttyd.x86_64" -o /usr/local/bin/ttyd && \
    chmod +x /usr/local/bin/ttyd && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# ৩. টার্মিনাল ব্র্যান্ডিং (Dark Killer)
RUN echo 'export PS1="\[\e[1;31m\][Dark-Killer]\[\e[0m\]:\w# "' >> /root/.bashrc && \
    echo 'echo -e "\n============================================\n   Welcome to Dark Killer Root Terminal\n============================================\n"' >> /root/.bashrc

# ৪. এন্ট্রি-পয়েন্ট স্ক্রিপ্ট (ডাইরেক্ট রুট শেল ও পোর্ট ফরওয়ার্ডিং)
RUN echo '#!/bin/bash\n\
MAIN_PORT="${PORT:-8080}"\n\
\n\
# অতিরিক্ত পোর্টগুলো মেইন পোর্টে ফরওয়ার্ড করা\n\
EXTRA_PORTS="8081 8082 8083 8084 8085 8086 8087 8088 8089 6080"\n\
for p in $EXTRA_PORTS; do\n\
    if [ "$p" != "$MAIN_PORT" ]; then\n\
        socat TCP-LISTEN:${p},fork,reuseaddr TCP:127.0.0.1:${MAIN_PORT} 2>/dev/null &\n\
    fi\n\
done\n\
\n\
# সরাসরি root bash ওয়েব টার্মিনাল চালু (-W দিয়ে টাইপ/ইনপুট সক্রিয়)\n\
exec ttyd -W -p "${MAIN_PORT}" -i 0.0.0.0 -t "titleFixed=Dark Killer Terminal" bash -l\n' > /entrypoint.sh && \
    chmod +x /entrypoint.sh

# ৫. পোর্ট EXPOSE
EXPOSE 8080 8081 8082 8083 8084 8085 8086 8087 8088 8089 6080

# ৬. কন্টেইনার স্টার্টআপ কমান্ড
CMD ["/entrypoint.sh"]
