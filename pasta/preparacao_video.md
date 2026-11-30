# Preparação para o Vídeo Final (baseado no `video.pdf`)

Todos os comandos que a professora pede foram **testados no seu laboratório**. Onde o resultado sai diferente do PDF, há uma marca ⚠️ com a explicação. Essas diferenças são ótimas para o vídeo, porque mostram que você entende o que está acontecendo.

> Este arquivo é para **estudar antes**. Durante a gravação ele precisa estar **fechado**: segundo monitor ou roteiro visível invalida o vídeo. Na gravação, use só o `cartao_gravacao.html` impresso, em papel (abra no navegador e use `Ctrl+P`).

---

## 1. O que invalida o vídeo (e como evitar)

| Desqualificador | Como evitar |
|---|---|
| Ler texto corrido | Só palavras-chave em papel. Fale com suas palavras. |
| Corte dentro de uma demonstração | Corte **só** nos 3 pontos da seção 2. |
| Comandos que aparecem já digitados | **Digite tudo ao vivo.** Nada de `Ctrl+V` nem de `↑` para puxar comando antigo. Treine a digitação antes. |
| Rosto ausente | Webcam no canto da tela em **todas** as tomadas. |
| Sem identificadores únicos | Os 5 checkpoints da seção 4 (marcados com 🔑). |
| Sem as 15 respostas | Antes de responder, diga o número: *"Pergunta 7: ..."*. Isso facilita a correção. |

Fale enquanto executa: silêncio longo parece consulta a algo fora da tela.

---

## 2. Os 3 cortes: onde e por quê

São 7 blocos e só 3 cortes, então os blocos viram **4 tomadas contínuas**:

| Tomada | Blocos | Tempo-alvo |
|---|---|---|
| **A** | 1 Identificação + 2 Arquitetura + 3 DNS | ~10 min |
| ✂️ **Corte 1** | | |
| **B** | 4 Web | ~7 min |
| ✂️ **Corte 2** | | |
| **C** | 5 FTP / FTPS | ~8 min |
| ✂️ **Corte 3** | | |
| **D** | 6 Erros e decisões + 7 Fechamento | ~3,5 min |
| | **Total** | **~27 min** (o limite é 30) |

**Por que esses três pontos:**
1. **Cada demonstração arriscada fica numa tomada própria.** Se algo falhar no FTP, você regrava só a tomada C, e não o vídeo inteiro.
2. **Os cortes caem onde o laboratório precisa mudar de estado.** Antes do FTP, o servidor precisa voltar para o modo sem TLS e você precisa abrir dois consoles. Fazer isso fora da câmera economiza tempo e evita erro.
3. **O corte 3 marca a troca de formato:** sai das demonstrações e entra na conversa olhando para a câmera.
4. **Entre 1→2→3 e entre 6→7 não muda nada no laboratório**, então cortar ali seria desperdício.

**O que fazer em cada corte:**
- **Corte 1:** dê `clear` nos terminais, abra o `web/conf.d/www.angelcorp.com.br.conf` no VS Code e feche as abas antigas do navegador.
- **Corte 2:**
  1. No VS Code, em `ftp/vsftpd.conf`, troque para `ssl_enable=NO` e confira `pasv_address=172.30.0.30`.
  2. No Git Bash, rode `docker compose restart ftp`.
  3. Abra **dois consoles** do lab-cliente no Portainer (duas abas, ambas com *Connect*) e dê `clear` nos dois.
  4. Confira que `ftp/data/uploads/` está vazia.
- **Corte 3:** aumente a webcam no OBS (o bloco 6 é falado, olhando para a câmera), respire e olhe as palavras-chave.

**Como gravar com 3 cortes:** no OBS, grave **4 arquivos separados** (um por tomada). Depois junte os 4 no **Clipchamp** (já vem no Windows 11), na ordem, cortando só o silêncio do começo e do fim de cada arquivo. **Nunca corte no meio.** Se errar dentro de uma tomada, regrave aquela tomada inteira.

---

## 3. Antes de gravar (no dia)

1. **Docker Desktop** aberto e `docker compose ps` com os 7 containers *Up*. Rode na **pasta do projeto** (`C:\Users\luanc\Documents\Projeto Redes 2`, onde está o `docker-compose.yml`). Nessa conferência, antes de gravar, o PowerShell também serve.
2. **Portainer com o admin já criado.** Isso não precisa aparecer no vídeo. Se der *timed out*, rode `docker compose restart portainer` e pegue o token em `docker logs lab-portainer`.
3. **Terminal: use o Git Bash**, na pasta do projeto, com fonte de **16 pt ou mais**. Os comandos da professora (`ls -l --time-style`, `cat`, `head`, `seq | xargs`) não existem no PowerShell, e lá `curl` é outro comando. Fora da câmera, rode uma vez:
   ```bash
   export MSYS_NO_PATHCONV=1
   ```
   Isso impede o Git Bash de transformar `/var/log/...` em `C:/Program Files/Git/var/log/...`.
4. **Zoom do Portainer** no navegador (`Ctrl +`) até o console ficar legível.
5. **OBS:** captura de tela + webcam no canto + microfone, em 1080p. Deixe a **barra de tarefas com o relógio visível**: a professora pede o relógio do sistema.
6. **Notificações:** ative o modo *Não incomodar* e feche WhatsApp, Discord e o e-mail.
7. **YouTube:** vídeos com **mais de 15 minutos** exigem conta verificada. Verifique antes em `youtube.com/verify` (pede um código por SMS).
8. Defina a **data de gravação** para o serial da zona, no formato `AAAAMMDD01` (ex.: `2026113001`).

---

## 4. Bloco a bloco

### Bloco 1 — Identificação (2 min) · Tomada A

Rosto enquadrado. Diga seu nome completo, matrícula e turma, e:
> "Executei os quatro laboratórios na máquina **Sense**, com **Windows 11 Home**, Docker Desktop 29.8 sobre WSL2."

Git Bash:
```bash
hostname
whoami
docker compose ps
ls -l --time-style=long-iso docker-compose.yml dns/ web/conf.d/ ftp/
```
🔑 **Checkpoint Docker:** `hostname` (Sense), `whoami` (luanc), os 7 containers e as datas dos arquivos. Aponte o relógio na barra de tarefas.

### Bloco 2 — Arquitetura (3 min) · Tomada A

**Sem executar nada.** Deixe o `docker-compose.yml` aberto no VS Code e vá apontando.

- **7 containers:**
  - `lab-dns`: BIND9, traduz nomes.
  - `lab-web`: Nginx, com os sites e o proxy.
  - `lab-api`: backend escondido atrás do proxy.
  - `lab-ftp`: vsftpd, FTP/FTPS.
  - `lab-sftp`: OpenSSH, SFTP/SCP.
  - `lab-portainer`: gerencia tudo pelo navegador.
  - `lab-cliente`: netshoot, o "computador do funcionário" dentro da rede.
- **Por que os IPs são fixos (labnet 172.30.0.0/24):** a zona DNS aponta para IPs escritos à mão (`www → 172.30.0.20`). O `proxy_pass` aponta para `172.30.0.21`, e o `pasv_address` anuncia `172.30.0.30`. Se o Docker sorteasse IPs, tudo isso quebraria a cada recriação.
- **Por que o lab-api não publica porta e o lab-web publica:** o backend só deve ser alcançável **através do proxy**. Assim TLS, cabeçalhos de segurança e limite de requisições ficam centralizados num único ponto, e a superfície de ataque diminui. O lab-web é a "porta da frente".
- **Por que o DNS usa a porta 5354 do host:** na sua máquina a **porta UDP 53 já está ocupada** pelo serviço **ICS (Compartilhamento de Conexão com a Internet)**, que o Windows usa como DNS da rede do WSL/Hyper-V. Mapear a 53 daria `address already in use`. A 5354 também isola o laboratório do DNS do seu sistema.

**Pergunta 1. Se derrubar o DNS, o site abre pelo IP? E pelo nome? Por quê?** *(testado: `docker stop lab-dns`)*
- **Pelo IP, abre** (`https://172.30.0.20/` → 200). O Nginx não depende do DNS: o DNS só traduz nome em IP. Isso é camada de aplicação × camada de rede.
- **Pelo nome, não abre** (`curl: Could not resolve host`). Sem o BIND, ninguém conhece `angelcorp.com.br`.
- **Detalhe que aparece no teste:** o lab-cliente tem um segundo DNS (`1.1.1.1`). Com o BIND fora, a consulta cai nele, e ele responde **NXDOMAIN**, porque a internet pública não conhece esse nome. Se o domínio existisse lá fora, o cliente iria parar **no site errado**.
- **No navegador do Windows** (`localhost:8443`), continua abrindo, porque `localhost` nunca passou pelo nosso DNS.

### Bloco 3 — DNS (6 min) · Tomada A

**Mostrar e explicar** (sem recitar) no VS Code:
- `dns/named.conf`:
  - `recursion no`: o servidor é autoritativo, só responde pelo que conhece. Recursão aberta vira arma de **amplificação DNS**.
  - `allow-transfer { none; }`: bloqueia a transferência de zona, que é a primeira coisa que um invasor tenta para mapear a rede.
  - `dnssec-validation no`: validar DNSSEC exigiria cadeia de confiança e chaves que o laboratório não tem. Em produção fica ligado.
- `dns/db.angelcorp.com.br`:
  - **SOA**: identidade da zona e o **serial**, a versão, que sobe a cada edição.
  - **NS**: quem é a autoridade.
  - **MX 10**: para onde vai o e-mail.
  - **A/AAAA**: IPv4 e IPv6 (o prefixo `2001:db8::/32` é reservado para documentação).
  - **CNAME** `portal → www`.
  - O **ponto final** marca o nome absoluto.
- `dns/db.172.30.0`: zona reversa com PTRs, onde só aparece o último octeto.

**Console do lab-cliente:**
```sh
nslookup www.angelcorp.com.br 172.30.0.10
nslookup portal.angelcorp.com.br 172.30.0.10
nslookup 172.30.0.25 172.30.0.10
dig AAAA smtp.angelcorp.com.br @172.30.0.10
nslookup naoexiste.angelcorp.com.br 172.30.0.10
```

**Git Bash** (🔑 **checkpoint DNS**, sem mostrar o conteúdo da chave):
```bash
ls -l dns/rndc.key
docker exec lab-dns rndc status
docker exec lab-dns rndc zonestatus angelcorp.com.br | grep serial
```

**Edição ao vivo:** abra `dns/db.angelcorp.com.br` no VS Code.
1. Troque o serial `2026112701` pela **data de hoje** (ex.: `2026113001`).
2. Faça uma mudança **sua**. Sugestão: a zona reversa tem PTR para `cliente` (.100) e `portainer` (.50), mas a zona direta **não tem o A** deles. É uma inconsistência que você corrige acrescentando:
   ```
   cliente         IN A    172.30.0.100
   portainer       IN A    172.30.0.50
   ```
3. Salve e recarregue no Git Bash:
```bash
docker exec lab-dns rndc reload
docker exec lab-dns rndc zonestatus angelcorp.com.br | grep "last loaded"
```
4. Prove no lab-cliente: `nslookup cliente.angelcorp.com.br 172.30.0.10` → `172.30.0.100`.

⚠️ O `last loaded` aparece em **GMT**, 3 horas à frente do relógio do Brasil. Diga isso para não parecer que o horário está errado.

**Perguntas 2 a 6:**
2. **Por que `0.30.172.in-addr.arpa`?** O DNS lê a hierarquia **da direita para a esquerda**, do mais geral para o mais específico (`.br` → `com.br` → `angelcorp`). No IP é o contrário: o mais geral (172) vem à esquerda. Invertendo os octetos, a rede vira o "domínio pai" e cada host vira um nome dentro dele, debaixo da árvore especial `in-addr.arpa`.
3. **Registro A no `portal` (que é CNAME)?** O BIND **recusa a zona inteira**: `CNAME and other data` → `not loaded due to errors`. Um CNAME significa que o nome é *só* um apelido. Se também tivesse um A, o resolvedor teria duas verdades. Pior: um erro desses derruba **todos** os nomes da zona. *(Teste você mesmo antes, seção 5C.)*
4. **`nslookup nome 172.30.0.10` × `nslookup nome`?**
   - O primeiro pergunta **direto ao BIND** e ignora a configuração do sistema.
   - O segundo usa o **resolvedor do container** (`/etc/resolv.conf` → `127.0.0.11`, o DNS interno do Docker), que encaminha para a lista `dns:` do compose: primeiro o BIND, depois o 1.1.1.1.
   - Por isso o segundo pode dar resposta diferente: com o BIND fora, ele respondeu NXDOMAIN pelo 1.1.1.1.
5. **NXDOMAIN num nome inventado?** É o servidor dizendo **com autoridade** que o nome não existe na zona: ele funcionou corretamente. A resposta vem com o SOA, e o cliente pode guardar essa negativa em cache pelo *negative TTL* (3600 s, o último campo do SOA).
6. **Por que não compartilhar o `rndc.key`?** É um **segredo compartilhado HMAC-SHA256**. Quem tem a chave **manda no servidor**: recarrega, para, liga e desliga o log. Não existe senha: a chave é a autenticação. E cada aluno gera a sua, então ela também prova que o laboratório é seu.

### Bloco 4 — Web (7 min) · Tomada B

**Arquivos e decisões** (VS Code, `web/conf.d/www.angelcorp.com.br.conf`):
- **Os três blocos `server`:**
  1. *catch-all* `default_server` na porta 80: qualquer Host desconhecido é redirecionado para `https://...:8443`.
  2. `www` e `portal` em HTTP: `301` para HTTPS.
  3. O site em HTTPS (443), com o certificado, TLS 1.2/1.3, cabeçalhos de segurança, `/uploads/`, `/api/` e `limit_req`.
- **`location /api/`:** `proxy_pass http://172.30.0.21/;` repassa a requisição ao backend, mandando junto `X-Forwarded-For` com o IP real do cliente.
- **`srvintra2`:** `auth_basic` faz o navegador pedir usuário e senha, conferidos contra o `.htpasswd`. **Não pode ser gerado com `-B`** (bcrypt), porque o Nginx desta imagem não entende bcrypt e a autenticação falha com erro **500**. O formato aceito é o `$apr1$` (MD5 do Apache).

**Console do lab-cliente (Camada 1, prova que a configuração está certa):**
```sh
curl -sI http://www.angelcorp.com.br/ | head -4
curl -k -s https://www.angelcorp.com.br/ | head -6
curl -sI http://srvintra2.angelcorp.com.br/ | head -3
curl -s -u aluno:AngelCorp2026 http://srvintra2.angelcorp.com.br/ | head -6
curl -k -s https://www.angelcorp.com.br/api/ | head -8
```
Resultados esperados: **301 → HTML do site → 401 → área restrita → backend**.

**Navegador (Camada 2, prova o mapeamento de portas)**, digitando cada endereço:
- `http://localhost:8080` redireciona para `https://localhost:8443`.
- No aviso de certificado: ele é autoassinado. Em produção viria de uma autoridade como o Let's Encrypt.
- `http://localhost:8081` mostra o serviço interno.

**Git Bash (Camada 3, ponte: o cabeçalho Host decide):**
```bash
curl -i -H "Host: srvintra2.angelcorp.com.br" http://localhost:8080/ | head -5
docker logs --tail 5 lab-api
```
- A URL diz `localhost`, mas o cabeçalho diz `srvintra2`. O Nginx obedece o cabeçalho e responde **401**.
- No log do lab-api, a linha começa com `172.30.0.20` (o proxy) e termina com `"172.30.0.100"` (o cliente real, vindo do `X-Forwarded-For`).

**Limite de requisições.** Primeiro o comando da professora, no Git Bash:
```bash
seq 1 50 | xargs -P 50 -I{} curl -k -s -o /dev/null -w "%{http_code}\n" https://www.angelcorp.com.br:8443/api/ --resolve www.angelcorp.com.br:8443:127.0.0.1 | sort | uniq -c
```
⚠️ **No seu Windows passam ~35, e não 11** (testado 3 vezes: 36/34/37 respostas 200). **Explique:** o Windows leva uns **5 segundos** para criar os 50 processos `curl`. Nesse tempo o balde é reabastecido: 10 de burst + 5/s × 5 s ≈ 35. A conta fecha.

Para ver as requisições chegando juntas de verdade, rode **de dentro do lab-cliente** (Linux):
```sh
seq 1 50 | xargs -P 50 -I{} curl -k -s -o /dev/null -w "%{http_code}\n" https://www.angelcorp.com.br/api/ | sort | uniq -c
```
O resultado é **~11 respostas 200 e ~39 respostas 503** (testado: 12/38). Espere 2 s entre uma execução e outra.

Git Bash (🔑 **checkpoint Web**):
```bash
docker exec lab-web tail -2 /var/log/nginx/www_error.log
cat web/conf.d/.htpasswd
docker exec lab-web nginx -T | grep -A3 "location /uploads"
```
O log mostra `limiting requests ... zone "login"`. O hash é único da sua máquina. O `nginx -T` prova que a configuração está **carregada no servidor**, não só escrita no arquivo.

**Perguntas 7 a 10:**
7. **Por que o `default_server` na porta 80?** Quando nenhum `server_name` combina com o Host (`localhost`, um IP), o Nginx usa o servidor padrão da porta. Sem a marcação, o padrão seria o **primeiro bloco carregado**, e os arquivos são lidos em ordem alfabética: o `srvintra2`. Quem abrisse `localhost:8080` cairia na **caixa de senha**. Com o `default_server` no catch-all do www, o desconhecido vai para o site oficial.
8. **E se remover a barra final do `proxy_pass`?**
   - Com `http://172.30.0.21/`, o Nginx **substitui** o `/api/` por `/`, e o backend recebe `GET /`.
   - Sem a barra, repassa o caminho **original**, e o backend recebe `GET /api/`.
   - O backend não tem a pasta `/api/` e devolve **404**.
9. **Por que o log do lab-api mostra o IP do proxy?** O proxy **abre uma nova conexão TCP** até o backend. Para o backend, quem conectou foi o `172.30.0.20`. O IP do cliente original só chega porque o proxy o escreve no cabeçalho `X-Forwarded-For`, que aparece no último campo do log. É a mesma lógica de um NAT.
10. **Token bucket com suas palavras:**
    - Um balde com **10 fichas** (`burst`). Cada requisição gasta uma.
    - O balde ganha **5 fichas por segundo** (`rate`) e nunca passa de 10.
    - Balde vazio → **503** na hora (`nodelay`).
    - A contagem é **por IP** (`$binary_remote_addr`), para que um abusador não derrube os outros.

### Bloco 5 — FTP, FTPS (8 min) · Tomada C

O servidor começa **sem TLS** (preparado no corte 2). Explique que deixou assim para reproduzir a fase 1.

⚠️ **Mudança de ordem, e por quê:** faça o experimento do modo passivo (5.3) **antes** de ligar o TLS (5.2). Diga no vídeo o motivo: *"com TLS ligado, a resposta 227 vai cifrada e o tcpdump não consegue mostrá-la."* Isso mostra raciocínio próprio.

**Explicar (VS Code):**
- **Dois canais:** o de **controle** (porta 21) leva comandos e respostas e fica aberto a sessão toda. O de **dados** é uma **nova conexão para cada `ls`, `get` ou `put`**.
- **Ativo × passivo:**
  - No **ativo**, o servidor conecta no cliente, e o firewall do cliente bloqueia.
  - No **passivo**, o cliente conecta numa porta que o servidor abriu (30000-30005) e anunciou na resposta `227`. É o padrão hoje.
- **`background=NO`** (`vsftpd.conf`): sem isso o vsftpd se separa do terminal e o processo principal termina. Um container vive enquanto o processo principal vive, então ele **morreria na hora**.
- **Cópia para `/run`** (`Dockerfile.vsftpd`): o vsftpd **exige** que o arquivo de configuração pertença ao **root** e não seja gravável por outros. O arquivo montado do Windows chega com dono e permissão errados (`500 OOPS: config file not owned by correct user`). A cópia é criada pelo próprio processo root, com `chmod 600`.
- **`init: true`** (`docker-compose.yml`): a correção do erro do bloco 6.

**5.1 FTP em texto claro.** No console 1:
```sh
tcpdump -A -nn -i any -s0 port 21
```
No console 2:
```sh
lftp -u aluno,AngelCorp2026 ftp://ftp.angelcorp.com.br -e "set net:max-retries 1; ls; bye"
```
No console 1, `Ctrl+C` e aponte **`PASS AngelCorp2026`** e `227 Entering Passive Mode (172,30,0,30,117,48)` → 117×256+48 = **30000**. 🔑 **Checkpoint FTP, parte 1.**

**5.3 Modo passivo** (antes do TLS):
1. No VS Code, troque para `pasv_address=127.0.0.1` e salve.
2. No Git Bash, aplique e confira:
```bash
docker compose restart ftp
docker exec lab-ftp grep pasv_address /run/vsftpd.conf
```
3. Console 1: `tcpdump -A -nn -i any -s0 port 21`
4. Console 2:
```sh
lftp -u aluno,AngelCorp2026 ftp://ftp.angelcorp.com.br -e "set ftp:fix-pasv-address false; set net:max-retries 1; ls; bye"
```
   ⚠️ O PDF traz também `set ftp:use-epsv false;`, mas essa variável não existe no lftp 4.9.3: daria `no such variable`. Lá ela se chama `ftp:prefer-epsv` e já vem desligada. Por isso o comando acima não tem esse trecho. Se perguntarem, essa é a explicação.

O resultado é `ls: Fatal error: max-retries exceeded (Connection refused)`. No console 1, `Ctrl+C` mostra **`227 Entering Passive Mode (127,0,0,1,117,xx)`** (testado).
- **Explique:** o cliente obedeceu o endereço anunciado e tentou conectar **em si mesmo**, onde não há nada escutando. O login funcionou porque passa pelo canal de controle; **só o canal de dados quebrou**.
- O **425** é a resposta do servidor quando o canal de dados nunca chega. Aqui o lftp desistiu antes, com *Connection refused*.
- O lftp padrão (sem `fix-pasv-address false`) teria listado normalmente: ele ignora o IP anunciado e usa o do controle, como defesa contra o *FTP bounce*.

5. No VS Code, **volte para `pasv_address=172.30.0.30`** e, na mesma edição, **troque `ssl_enable=YES`**. Salve.

**5.2 FTPS.** Git Bash:
```bash
docker compose restart ftp
openssl x509 -in ftp/certs/ftp.crt -noout -subject -ext subjectAltName
```
- **Por que não reaproveitar o certificado do www:** um certificado **prova um nome**. O cliente conecta em `ftp.angelcorp.com.br` e receberia um certificado de `www`. O nome não bate e o cliente recusa. Além disso, chaves separadas fazem com que vazar uma não comprometa o outro serviço.
- **`force_local_logins_ssl=YES`:** recusa login em texto claro, porque sem isso o cliente poderia simplesmente não pedir TLS.
- **`force_local_data_ssl=YES`:** cifra também o canal de **dados**, senão os arquivos passariam em claro.
- **`require_ssl_reuse=NO`:** por padrão o vsftpd exige que o canal de dados **reaproveite a sessão TLS** do controle. Clientes modernos não fazem isso e a transferência falha, então desligar é o recomendado.

Console 1: `tcpdump -A -i any -s0 port 21`. Console 2:
```sh
curl -v -k --ssl-reqd -u aluno:AngelCorp2026 ftp://ftp.angelcorp.com.br/
```
No console 1, `Ctrl+C`: aparecem `AUTH TLS` e `234 Proceed with negotiation`, e depois **só bytes**. Sem USER, sem PASS. 🔑 **Checkpoint FTP, parte 2.**

A recusa, no console 2:
```sh
curl -v -u aluno:AngelCorp2026 ftp://ftp.angelcorp.com.br/
```
O resultado é **`530 Non-anonymous sessions must use encryption`**.

**5.4 Fechar o ciclo.** No console 2 (use seu nome **sem acento**, para virar marcador único):
```sh
echo '<h1>Enviado por FTPS por SEU NOME em 30/11/2026</h1>' > /tmp/enviado.html
curl -k --ssl-reqd -T /tmp/enviado.html -u aluno:AngelCorp2026 ftp://ftp.angelcorp.com.br/uploads/enviado.html
```
No navegador, digite `https://localhost:8443/uploads/` e depois clique em `enviado.html`. 🔑 **Checkpoint de integração.**

**Explique:** a pasta `./ftp/data/uploads` do Windows está montada **ao mesmo tempo em dois containers**: no lab-ftp (`/home/aluno/uploads`), onde o FTPS grava, e no lab-web (`/var/www/uploads`, **somente leitura**), de onde o Nginx serve. É a mesma pasta, então o arquivo aparece no site sem nenhuma cópia. (O lab-sftp também enxerga a pasta, porque monta `./ftp/data` inteira, mas o PDF só pede os dois.)

**Perguntas 11 a 14:**
11. **Quantas conexões TCP o FTP abre?** No mínimo **duas**:
    - a de **controle** (porta 21), durante toda a sessão, para comandos e respostas;
    - a de **dados**, uma **nova para cada listagem ou arquivo**, na porta passiva anunciada no `227`.
12. **Por que o `pasv_address` muda conforme o cliente?** É o endereço que o servidor **manda o cliente usar** para o canal de dados, e ele precisa ser **alcançável de onde o cliente está**:
    - dentro da labnet, `172.30.0.30`;
    - do Windows pela porta publicada, `127.0.0.1`;
    - da internet atrás de NAT, o IP público.

    Não existe valor universal, existe o valor certo para cada posição da rede. Na sua máquina, o `curl` do Windows listou mesmo com o servidor anunciando `172.30.0.30`, porque o curl moderno também ignora o IP do PASV.
13. **Por que o FTPS mantém os problemas de firewall e o SFTP não?**
    - O FTPS é o **mesmo FTP**: dois canais, portas de dados dinâmicas e o IP dentro da resposta `227`.
    - E fica **pior**: com o controle cifrado, firewall e NAT não conseguem mais ler o `227` para abrir a porta sozinhos (os *helpers* de FTP). Você precisa liberar a faixa inteira manualmente.
    - O SFTP é um **subsistema do SSH**: **uma única conexão TCP na porta 22**, com tudo multiplexado dentro, e nunca anuncia um segundo endereço.
14. **O que o `tcpdump -A` mostrou antes e depois do TLS?**
    - **Antes:** tudo legível — `220` (boas-vindas), `USER aluno`, `331`, **`PASS AngelCorp2026`**, `230 Login successful`, o `227` com IP e porta e os comandos. Capturando o canal de dados, até o **conteúdo dos arquivos**.
    - **Depois:** só a saudação, `AUTH TLS` e `234 Proceed with negotiation` em claro, e daí em diante bytes do handshake TLS e dados cifrados.

### Bloco 6 — Erros, decisões e diagnóstico (3 min) · Tomada D

Fale **olhando para a câmera**, sem comandos e sem ler.

> **Honestidade primeiro:** a professora quer o **seu** relato, e diz que resposta honesta vale mais que decorada. Fale só do que você **viveu e entende**. Este laboratório foi montado e diagnosticado com ajuda de uma IA (eu). Se for falar desses erros, **conte como foi de verdade**. Algo como *"usei uma IA para ajudar a investigar; o raciocínio foi este..."* é honesto. Apresentar como descoberta só sua não é. Confira também se a disciplina tem regra sobre uso de IA. Para que o relato seja seu de fato, **reproduza os erros você mesmo antes de gravar** (seção 5): aí você terá visto a mensagem e feito o diagnóstico com as próprias mãos.

**Erros reais que aconteceram no seu laboratório:**

| Erro | Mensagem exata | Causa e diagnóstico |
|---|---|---|
| **Servidor FTP caía após cada sessão** (o mais difícil) | No cliente: `curl: (56) Recv failure: Connection reset by peer` e depois `Failed to connect ... Could not connect to server`. No Docker: `die exitCode=139` | Veja a cadeia de diagnóstico logo abaixo da tabela. |
| `rndc status` não funcionava | `rndc: connection to remote host closed ... bad auth`; no log: `open: /etc/bind/rndc.key: permission denied` | O `docker logs lab-dns` vinha **vazio**, porque a imagem grava em `/var/log/bind/default.log`. O `ls -ln` mostrou a chave com `-rw-------` do root, e o `named` roda como `bind`. O `chmod 644` do Git Bash não chega ao container no Windows, então foi aplicado de dentro de um container. |
| Portainer bloqueado (**você viveu este**) | `the Portainer instance timed out for security purposes` | Ninguém criou o admin em 5 minutos. A solução é reiniciar o container e usar o token novo. |
| Testes de DNS colados no PowerShell (**você viveu este**, em 28/11) | `Não é possível usar o operador '@' para referenciar variáveis em uma expressão. '@172' pode ser usado apenas como um argumento para um comando.` | Nenhum dos 5 comandos rodou: o PowerShell analisa o bloco colado inteiro antes de executar, e no PowerShell o `@` é operador, não texto. Mesmo com o `@` entre aspas, havia mais dois problemas: o `dig` não existe no Windows, e o host não alcança `172.30.0.10`, porque a rede do lab fica dentro da VM do WSL2. **Decisão:** rodar os testes no console do lab-cliente, que está na mesma rede do DNS e é o lugar que o roteiro indica (Passo 9). |
| Variável inexistente no lftp | `ftp:use-epsv: no such variable` | A versão 4.9.3 usa `ftp:prefer-epsv`. |
| Limite de requisições "errado" no Windows | 35 respostas 200 em vez de 11 | Criar processos no Windows é lento e o balde reabastece no meio (veja o bloco 4). |

**Cadeia de diagnóstico do erro do FTP:**
1. O upload funcionava sozinho, mas falhava em sequência. Então o problema não era permissão de escrita.
2. A porta 21 fechava depois da 1ª sessão. Então o servidor estava **caindo**.
3. O contador de reinícios subia, e o `exitCode=139` = 128 + 11 = **SIGSEGV** (falha de memória).
4. Um container de teste mostrou que trocar `isolate=NO` não resolvia.
5. **Hipótese:** o vsftpd era o **PID 1** do container. Ao fim de cada sessão, processos órfãos eram adotados por ele, que recebia um aviso de término de um processo que não conhecia e quebrava.
6. O teste com `--init` deu 5 sessões seguidas sem queda, com `docker-init` como PID 1.
7. A correção foi `init: true` no compose.

**Uma decisão própria** (escolha uma que você **concorda e sabe justificar**):
- `init: true` no FTP;
- rodar o teste de limite de dentro do lab-cliente;
- fazer o experimento do passivo antes do TLS;
- o certificado separado para o ftp;
- o volume de uploads como `:ro` no Nginx;
- os registros A de `cliente` e `portainer` (se fizer no bloco 3);
- rodar os testes de DNS no console do lab-cliente, e não no PowerShell do Windows (veja a tabela acima).

**O que faria diferente** (pense na sua resposta). Algumas ideias:
- usar `init: true` em todo serviço que roda daemon;
- montar pastas, e não arquivos soltos;
- configurar logs para a saída do container desde o início;
- criar um script de testes desde a primeira aula.

**Pergunta 15** é a pergunta deste bloco: qual erro levou mais tempo e como chegou à causa.

### Bloco 7 — Fechamento (1 min) · Tomada D

*"Qual protocolo você indicaria hoje?"* Argumente; não decore. O fio do raciocínio:
- **SFTP** como padrão: cifra credenciais e dados, usa **uma porta só** (firewall simples), aceita **chave pública** no lugar de senha e já vem em qualquer servidor Linux com SSH.
- **SCP** para cópias pontuais e scripts (backup no cron), mas sem gerenciar arquivos.
- **FTPS** só quando um parceiro ou sistema legado exige FTP. É seguro, mas caro de operar: faixa de portas e `pasv_address` por posição de rede.
- **FTP puro**: nunca com credenciais. Você viu a própria senha no tcpdump. Só em equipamento legado isolado.

---

## 5. Ensaios antes de gravar (fora da câmera)

Rode no **Git Bash**, na pasta do projeto, com `export MSYS_NO_PATHCONV=1`.

### 5A. Reproduzir o erro do FTP (para viver o diagnóstico do bloco 6)
```bash
# 1) No docker-compose.yml, comente a linha "init: true" (ponha # na frente) e recrie:
docker compose up -d ftp
docker exec lab-ftp ps                    # PID 1 = vsftpd
# 2) No console do lab-cliente, rode duas vezes seguidas:
#    curl -k --ssl-reqd -u aluno:AngelCorp2026 ftp://ftp.angelcorp.com.br/
# 3) Veja o servidor caindo:
docker inspect lab-ftp --format '{{.RestartCount}}'
docker events --filter container=lab-ftp --filter event=die --since 10m --until 0s
# 4) Descomente "init: true" e recrie:
docker compose up -d ftp
docker exec lab-ftp ps                    # PID 1 = docker-init
```

### 5B. Reproduzir o erro do rndc
```bash
docker run --rm -v "$(pwd -W)/dns:/dns" alpine:3.20 chmod 600 /dns/rndc.key
docker compose restart dns
docker exec lab-dns rndc status           # bad auth
docker exec lab-dns grep "rndc.key" /var/log/bind/default.log | tail -2
docker exec lab-dns ls -ln /etc/bind/rndc.key
docker run --rm -v "$(pwd -W)/dns:/dns" alpine:3.20 chmod 644 /dns/rndc.key
docker compose restart dns
docker exec lab-dns rndc status           # server is up and running
```

### 5C. Testar a Pergunta 3 (A no CNAME) sem estragar a zona
```bash
docker run --rm -v "$(pwd -W)/dns:/z:ro" --entrypoint sh internetsystemsconsortium/bind9:9.18 \
  -c 'cp /z/db.angelcorp.com.br /tmp/z && echo "portal IN A 172.30.0.20" >> /tmp/z && named-checkzone angelcorp.com.br /tmp/z'
```

### 5D. Ensaio geral
Faça **uma passada completa** cronometrando cada tomada e digitando tudo. Depois volte o laboratório ao ponto de partida:
- a zona DNS sem a sua edição e com o serial antigo (ou mantenha e use um serial maior no vídeo);
- `ssl_enable` e `pasv_address` como no corte 2;
- a pasta `uploads` vazia.

Se quiser, me peça e eu deixo tudo pronto.

---

## 6. Depois de gravar

1. Junte as 4 tomadas no Clipchamp e exporte em **1080p**.
2. No YouTube, use o título **`Nome_Matricula_VideoFinal`** e a descrição do modelo do PDF.
3. Em privacidade, escolha **NÃO LISTADO** (nunca Privado). Não marque "Feito para crianças".
4. Espere o processamento chegar em **720p ou mais**.
5. **Teste o link numa janela anônima** antes de enviar só o link (`https://youtu.be/...`).
