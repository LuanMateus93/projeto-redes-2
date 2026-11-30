# Cliente de diagnóstico do laboratório.
# Base: netshoot (Alpine) — já traz dig, nslookup, curl, tcpdump, openssl.
# Acrescenta os clientes usados no Lab 4, para não precisar de
# "apk add" a cada vez que o container for recriado.
FROM nicolaka/netshoot
RUN apk add --no-cache lftp openssh-client sshpass
