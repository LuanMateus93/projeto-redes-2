# Laboratório de Serviços de Rede — AngelCorp (`lab-servicos`)

Projeto único que integra os quatro roteiros da disciplina:

| Roteiro | O que entra no projeto |
|---|---|
| `roteiro_projeto.pdf` (Lab 1) | Docker, Portainer e o container Cliente |
| `roteiro_dns.pdf` (Lab 2) | DNS autoritativo BIND9 para `angelcorp.com.br` (direta + reversa) |
| `roteiro_web.pdf` (Lab 3) | Nginx com HTTPS, virtual hosts, `auth_basic`, proxy reverso e `limit_req` |
| `roteiro_ftp.pdf` (Lab 4) | vsftpd (FTP → FTPS), OpenSSH (SFTP/SCP) e a pasta `uploads` servida pelo site |

Este diretório já está no **estado final** (ao fim do Lab 4), com os desafios 1 e 2 do Lab DNS incluídos.

## Topologia (rede `labnet`, 172.30.0.0/24)

| Container | Função | IP | Portas no Windows |
|---|---|---|---|
| `lab-dns` | BIND9 | 172.30.0.10 | 5354 (tcp/udp) |
| `lab-web` | Nginx (www, portal, srvintra1, srvintra2) | 172.30.0.20 | 8080, 8443, 8081 |
| `lab-api` | Backend do proxy reverso | 172.30.0.21 | — (só pela rede interna) |
| `lab-ftp` | vsftpd FTP/FTPS | 172.30.0.30 | 2121, 30000-30005 |
| `lab-sftp` | OpenSSH SFTP/SCP | 172.30.0.31 | 2222 |
| `lab-portainer` | Gerenciamento | 172.30.0.50 | 9443, 9000 |
| `lab-cliente` | netshoot + lftp, ssh, sshpass | 172.30.0.100 | — |

```
.
├── docker-compose.yml
├── dns/        named.conf, db.angelcorp.com.br, db.172.30.0, rndc.key*
├── web/
│   ├── conf.d/ www/srvintra1/srvintra2 .conf, .htpasswd*
│   ├── certs/  angelcorp.crt, angelcorp.key*
│   ├── html/   www/, srvintra1/, srvintra2/
│   ├── api/    index.html (backend)
│   └── logs/   logs do Nginx (gerados)
├── ftp/
│   ├── Dockerfile.vsftpd, Dockerfile.sftp, vsftpd.conf, sshd_config
│   ├── certs/  ftp.crt, ftp.key*
│   └── data/uploads/   ← compartilhada por lab-ftp, lab-sftp e lab-web
├── cliente/Dockerfile
└── testes/camada1.sh
```

Os arquivos marcados com `*` são **segredos gerados localmente**: não entregue nem compartilhe esses arquivos. Por isso eles **não estão no repositório**: depois de clonar, gere-os com os comandos de [Gerar os segredos](#gerar-os-segredos-obrigatório-depois-de-clonar) antes do primeiro `docker compose up`.

---

## 1. Subir o laboratório

Com o Docker Desktop aberto, no terminal, dentro desta pasta:

```bash
docker compose build
docker compose up -d
docker compose ps          # 7 containers "Up"
```

Verificações rápidas:

```bash
docker exec lab-dns rndc status      # deve terminar em "server is up and running"
docker exec lab-web nginx -t         # "syntax is ok"
```

### Gerar os segredos (obrigatório depois de clonar)

Também serve para regerar, se você apagar algum deles.

Rode **no Git Bash** (não no PowerShell), na raiz do projeto:

```bash
export MSYS_NO_PATHCONV=1      # impede o Git Bash de reescrever caminhos como /dns
W="$(pwd -W)"

# rndc.key + permissão 644 aplicada pelo lado Linux (o chmod do Windows não vale)
docker run --rm -v "$W/dns:/dns" --entrypoint rndc-confgen internetsystemsconsortium/bind9:9.18 -a -c /dns/rndc.key
docker run --rm -v "$W/dns:/dns" alpine:3.20 chmod 644 /dns/rndc.key

# certificados
openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout web/certs/angelcorp.key -out web/certs/angelcorp.crt \
  -subj "/C=BR/ST=SC/L=Videira/O=AngelCorp/OU=TI/CN=www.angelcorp.com.br" \
  -addext "subjectAltName=DNS:www.angelcorp.com.br,DNS:portal.angelcorp.com.br"
openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout ftp/certs/ftp.key -out ftp/certs/ftp.crt \
  -subj "/C=BR/ST=SC/L=Videira/O=AngelCorp/OU=TI/CN=ftp.angelcorp.com.br" \
  -addext "subjectAltName=DNS:ftp.angelcorp.com.br"

# senha da área restrita
docker run --rm httpd:2.4-alpine htpasswd -nb aluno 'AngelCorp2026' > web/conf.d/.htpasswd

docker compose up -d --force-recreate
```

---

## 2. Testar

### Camada 1: dentro da rede (o teste que vale)

Um script roda todos os testes dos Labs 2, 3 e 4 (33 verificações):

```bash
docker cp testes/camada1.sh lab-cliente:/tmp/camada1.sh
docker exec lab-cliente bash /tmp/camada1.sh
```

Resultado esperado: `Resultado: 33 OK, 0 FALHA`. Para o portfólio, rode os comandos **um a um** no console do Portainer (Containers → lab-cliente → Console → Connect), como pedem os roteiros, e tire prints.

### Camadas 2 e 3: pelo Windows

| Teste | Esperado |
|---|---|
| Navegador: `http://localhost:8080` | redireciona para `https://localhost:8443` |
| Navegador: `https://localhost:8443` | site oficial (aceite o aviso do certificado) |
| Navegador: `http://localhost:8081` | serviço interno (srvintra1) |
| Navegador: `https://localhost:8443/uploads/` | lista `enviado.html` e `scp.txt` |
| `curl -i -H "Host: srvintra2.angelcorp.com.br" http://localhost:8080/` | 401 |
| `curl -k --resolve www.angelcorp.com.br:8443:127.0.0.1 https://www.angelcorp.com.br:8443/api/` | página do backend |

**Arquivo hosts (você precisa fazer):** abra o Bloco de Notas **como administrador**, edite `C:\Windows\System32\drivers\etc\hosts` e acrescente:

```
127.0.0.1 www.angelcorp.com.br
127.0.0.1 portal.angelcorp.com.br
127.0.0.1 srvintra1.angelcorp.com.br
127.0.0.1 srvintra2.angelcorp.com.br
127.0.0.1 ftp.angelcorp.com.br
127.0.0.1 sftp.angelcorp.com.br
```

Depois acesse `http://srvintra2.angelcorp.com.br:8080` (caixa de senha: `aluno` / `AngelCorp2026`), `http://srvintra1.angelcorp.com.br:8081` e `https://www.angelcorp.com.br:8443`. No Windows não existe rota para 172.30.0.0/24, então o FTP pelo nome usa `:2121` e o SFTP usa `-P 2222`. **Ao fim da disciplina, remova essas linhas.**

### Limite de requisições (Lab 3, 7.2)

Rode **de dentro do lab-cliente**. No Windows, os 50 `curl` não saem ao mesmo tempo e o resultado fica distorcido.

```bash
docker exec lab-cliente sh -c 'seq 1 50 | xargs -P 50 -I{} curl -k -s -o /dev/null -w "%{http_code}\n" https://www.angelcorp.com.br/api/ | sort | uniq -c'
docker exec lab-web tail -1 /var/log/nginx/www_error.log
```

Resultado obtido: `12 × 200` e `38 × 503`, com `limiting requests ... zone "login"` no log.

---

## 3. Demonstração FTP em texto claro → FTPS (Lab 4, Passos 9 a 15)

O `ftp/vsftpd.conf` está no estado final (`ssl_enable=YES`). Para a captura da senha:

1. Em `ftp/vsftpd.conf`, troque `ssl_enable=YES` por `ssl_enable=NO` e rode `docker compose restart ftp`.
2. Console 1 do lab-cliente: `tcpdump -A -nn -i any -s0 port 21`
3. Console 2: `lftp -u aluno,AngelCorp2026 ftp://ftp.angelcorp.com.br -e "set net:max-retries 1; ls; bye"`
4. No console 1 aparecem `USER aluno` e `PASS AngelCorp2026`. Para o Wireshark, grave com `-w /tmp/ftp.pcap port 21 or portrange 30000-30005` e copie com `docker cp lab-cliente:/tmp/ftp.pcap .`
5. Volte para `ssl_enable=YES`, rode `docker compose restart ftp` e repita com
   `curl -v -k --ssl-reqd -u aluno:AngelCorp2026 ftp://ftp.angelcorp.com.br/`. Agora só aparece `AUTH TLS` / `234 Proceed with negotiation` e o resto vai cifrado.

**Wireshark (Passo 11, você precisa fazer):** escolha a interface *Adapter for loopback traffic capture* (Npcap), filtro de captura `tcp port 2121`, e conecte com `curl -s ftp://127.0.0.1:2121/ -u aluno:AngelCorp2026` (com `ssl_enable=NO`). Use *Decode As… → FTP* e depois *Follow → TCP Stream*.

---

## 4. Ajustes em relação aos roteiros (problemas reais encontrados)

| Problema | Causa | O que foi feito |
|---|---|---|
| `lab-ftp` caía depois de **cada** sessão (exit 139, segfault), e os comandos seguintes davam `Connection refused` | O vsftpd rodava como PID 1 do container. Processos órfãos das sessões eram adotados por ele, e ao receber o SIGCHLD de um PID desconhecido ele quebrava | `init: true` no serviço `ftp` do compose: um init mínimo vira o PID 1 |
| `rndc status` → `bad auth` / log `rndc.key: permission denied` | `rndc-confgen` cria a chave com modo 600 (root), e o `named` roda como `bind`. No Windows, `chmod 644` pelo Git Bash não chega ao container | `chmod 644` aplicado de dentro de um container descartável |
| Logs do BIND não aparecem em `docker logs lab-dns` | A imagem 9.18 grava em arquivo (`-L /var/log/bind/default.log`) | Ler com `docker exec lab-dns tail -f /var/log/bind/default.log` (vale também para o `rndc querylog`) |
| `htpasswd ... > .htpasswd` no PowerShell 5.1 | O `>` grava em UTF-16 e o Nginx não entende | Gere no Git Bash |
| Caminhos como `/dns` viram `C:/Program Files/Git/dns` | Conversão automática de caminhos do Git Bash | `export MSYS_NO_PATHCONV=1` |
| `cliente/Dockerfile` citado no Lab 4, mas sem conteúdo no roteiro | — | `FROM nicolaka/netshoot` + `lftp openssh-client sshpass` |

Também foi incluído `ftpd_banner=Welcome to the AngelCorp FTP service`, que é a saudação que aparece no exemplo do Wireshark do roteiro.

---

## 5. Desafios: respostas verificadas neste laboratório

**DNS 1 e 2:** já estão na zona: `TXT "v=spf1 mx -all"` e `mail CNAME smtp`. Teste com `dig TXT angelcorp.com.br @172.30.0.10` e `dig mail.angelcorp.com.br @172.30.0.10`.

**DNS 3: registro A no `portal` (que já é CNAME).** O BIND **recusa a zona inteira**: `portal.angelcorp.com.br: CNAME and other data` → `not loaded due to errors`. Pela RFC 1034, um CNAME significa que o nome é apenas um apelido. Se ele também tivesse um A, o resolvedor não saberia qual dos dois é a verdade.

**Web 5: `http://172.30.0.20/` pelo IP.** Responde o *catch-all* (`listen 80 default_server`), com `301` para `https://172.30.0.20:8443/`. O `Host` é um IP, que não combina com nenhum `server_name`, então vale o `default_server`.

**FTP 7: `openssl s_client -starttls ftp -tls1_1` contra `-tls1_2`.** O TLS 1.1 falha com `no protocols available` e o 1.2 negocia `Protocol: TLSv1.2`. O piso vem do OpenSSL 3, cuja configuração padrão desabilita TLS < 1.2, e não do `vsftpd.conf`.

---

## 6. Evidências para o portfólio (checklist)

- [ ] `docker compose ps` com os 7 containers
- [ ] Portainer: lista de containers e console do lab-cliente
- [ ] `rndc status` com `server is up and running`
- [ ] `nslookup` / `dig`: A, AAAA, CNAME, PTR, MX, TXT e NXDOMAIN
- [ ] `curl -sI http://www...` (301), site HTTPS, srvintra2 401/200, `/api/`
- [ ] Linha do `docker logs lab-api` com o X-Forwarded-For (`"172.30.0.100"`)
- [ ] Resultado do rate limit + linha `limiting requests` do `www_error.log`
- [ ] `tcpdump` mostrando `PASS AngelCorp2026` (FTP) e a mesma captura ilegível (FTPS)
- [ ] `ftp.pcap` e `ftps.pcap` abertos lado a lado no Wireshark
- [ ] Linha `227 Entering Passive Mode (172,30,0,30,...)` e o teste do `pasv_address=127.0.0.1` (Passo 12)
- [ ] Sessão SFTP + SCP e `https://localhost:8443/uploads/` mostrando os arquivos

## Comandos úteis

```bash
docker compose ps                         # estado
docker compose logs -f web                # logs de um serviço
docker exec lab-dns rndc reload           # recarregar zonas (aumente o serial antes!)
docker exec lab-web nginx -s reload       # recarregar o Nginx (rode nginx -t antes)
docker compose restart ftp                # aplicar mudança no vsftpd.conf
docker compose down                       # parar tudo (mantém o volume do Portainer)
```
