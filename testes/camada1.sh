#!/bin/bash
# =====================================================================
# Testes da Camada 1 (dentro da labnet) — Labs 2, 3 e 4
# Roda DENTRO do lab-cliente:
#   docker cp testes/camada1.sh lab-cliente:/tmp/camada1.sh
#   docker exec lab-cliente bash /tmp/camada1.sh
# =====================================================================

OK=0; FALHA=0
check() {  # check "descrição" "valor obtido" "trecho esperado"
    if printf '%s' "$2" | grep -q -- "$3"; then
        printf '  [OK]    %s\n' "$1"; OK=$((OK+1))
    else
        printf '  [FALHA] %s\n          esperado: %s\n          obtido:   %s\n' "$1" "$3" "$(printf '%s' "$2" | head -3 | tr '\n' ' ')"
        FALHA=$((FALHA+1))
    fi
}
DNS=172.30.0.10
CRED="aluno:AngelCorp2026"

echo "=== Lab 2 — DNS (BIND9) ==="
for par in dns:172.30.0.10 www:172.30.0.20 smtp:172.30.0.25 imap:172.30.0.26 \
           ftp:172.30.0.30 sftp:172.30.0.31 srvintra1:172.30.0.20 srvintra2:172.30.0.20; do
    nome=${par%%:*}; ip=${par#*:}
    check "A    $nome.angelcorp.com.br -> $ip" "$(dig +short A $nome.angelcorp.com.br @$DNS)" "^$ip$"
done
check "AAAA smtp -> 2001:db8:30::25"            "$(dig +short AAAA smtp.angelcorp.com.br @$DNS)" "2001:db8:30::25"
check "CNAME portal -> www"                     "$(dig portal.angelcorp.com.br @$DNS +noall +answer)" "CNAME.*www.angelcorp.com.br"
check "CNAME mail -> smtp (desafio)"            "$(dig +short mail.angelcorp.com.br @$DNS)" "smtp.angelcorp.com.br"
check "MX  angelcorp.com.br -> 10 smtp"         "$(dig +short MX angelcorp.com.br @$DNS)" "10 smtp.angelcorp.com.br"
check "TXT angelcorp.com.br (SPF, desafio)"     "$(dig +short TXT angelcorp.com.br @$DNS)" "v=spf1 mx -all"
check "PTR 172.30.0.25 -> smtp"                 "$(dig +short -x 172.30.0.25 @$DNS)" "smtp.angelcorp.com.br"
check "PTR 172.30.0.31 -> sftp"                 "$(dig +short -x 172.30.0.31 @$DNS)" "sftp.angelcorp.com.br"
check "NXDOMAIN para naoexiste"                 "$(dig naoexiste.angelcorp.com.br @$DNS)" "status: NXDOMAIN"
check "Resolvedor do container usa o BIND9"     "$(nslookup www.angelcorp.com.br 2>&1)" "172.30.0.20"

echo
echo "=== Lab 3 — Web (Nginx, TLS, auth, proxy reverso) ==="
r=$(curl -sI http://www.angelcorp.com.br/)
check "HTTP www -> 301"                          "$r" "301"
check "HTTP www -> Location https://www..."      "$r" "Location: https://www.angelcorp.com.br/"
check "HTTPS www -> site oficial"                "$(curl -k -s https://www.angelcorp.com.br/)" "Site Oficial"
check "HTTPS www -> cabeçalho X-Frame-Options"   "$(curl -k -sI https://www.angelcorp.com.br/)" "X-Frame-Options: SAMEORIGIN"
check "HTTPS portal (CNAME) -> 200"              "$(curl -k -sI https://portal.angelcorp.com.br/)" "200"
check "srvintra1:8080 -> serviço interno"        "$(curl -s http://srvintra1.angelcorp.com.br:8080/)" "Serviço Interno"
check "srvintra2 sem senha -> 401"               "$(curl -sI http://srvintra2.angelcorp.com.br/)" "401"
check "srvintra2 com senha -> área restrita"     "$(curl -s -u $CRED http://srvintra2.angelcorp.com.br/)" "Área Restrita"
check "Proxy /api/ -> backend lab-api"           "$(curl -k -s https://www.angelcorp.com.br/api/)" "Backend AngelCorp"
check "TLS 1.1 recusado pelo Nginx"              "$(echo | openssl s_client -connect 172.30.0.20:443 -tls1_1 2>&1)" "alert\|error\|no protocols"

echo
echo "=== Lab 4 — FTP / FTPS / SFTP / SCP ==="
check "FTP sem TLS -> 530 (TLS obrigatório)"     "$(curl -s -v -u $CRED ftp://ftp.angelcorp.com.br/ 2>&1)" "530"
check "FTPS (AUTH TLS) lista o home"             "$(curl -s -k --ssl-reqd -u $CRED ftp://ftp.angelcorp.com.br/)" "uploads"

cat > /tmp/enviado.html <<'EOF'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>AngelCorp — Enviado por FTPS</title>
</head>
<body style="font-family: Arial; text-align: center; margin-top: 60px;">
    <h1>Este arquivo chegou por FTPS</h1>
    <p>Ele foi enviado ao servidor de arquivos e é servido pelo Nginx.</p>
</body>
</html>
EOF
curl -s -k --ssl-reqd -T /tmp/enviado.html -u $CRED ftp://ftp.angelcorp.com.br/uploads/enviado.html
check "Upload FTPS listado no FTP"               "$(curl -s -k --ssl-reqd -u $CRED ftp://ftp.angelcorp.com.br/uploads/)" "enviado.html"
check "Arquivo FTPS servido pelo Nginx (HTTPS)" "$(curl -k -s https://www.angelcorp.com.br/uploads/enviado.html)" "chegou por FTPS"

echo "Arquivo enviado via SCP." > /tmp/scp.txt
SSHOPT="-o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/tmp/known_hosts -o LogLevel=ERROR"
sshpass -p AngelCorp2026 scp $SSHOPT -P 22 /tmp/scp.txt aluno@172.30.0.31:uploads/
check "SFTP lista uploads/scp.txt" \
      "$(echo 'ls uploads' | sshpass -p AngelCorp2026 sftp $SSHOPT -o BatchMode=no -b - aluno@172.30.0.31 2>&1)" "scp.txt"
check "Arquivo SCP servido pelo Nginx (HTTPS)"  "$(curl -k -s https://www.angelcorp.com.br/uploads/scp.txt)" "via SCP"

echo
echo "Resultado: $OK OK, $FALHA FALHA"
[ "$FALHA" -eq 0 ]
