# Nexus Ubuntu Control

Painel web para gerenciar **usuários do próprio painel** e **contas reais do Ubuntu**, preparado para Ubuntu Server 20.04.x. A aplicação usa Flask, PostgreSQL, Gunicorn, Nginx e um helper root de superfície mínima.

## Recursos

- Login com Argon2, CSRF, cookies seguros, CSP e limitação de tentativas.
- Perfis: **Administrador**, **Operador** e **Leitor**.
- Cadastro, edição, ativação e exclusão de usuários do painel.
- Criação, edição, bloqueio, desbloqueio e remoção de contas Ubuntu.
- Senha temporária e troca obrigatória no primeiro acesso.
- Proteção automática de contas de sistema e grupos privilegiados.
- Auditoria com responsável, IP, alvo, data e detalhes não sensíveis.
- PostgreSQL, migrações, health check, logs JSON, systemd e backup diário.
- Nginx como proxy e HTTPS automático com Let's Encrypt quando há domínio.
- Layout responsivo, sem CDN ou dependências de frontend.

## Instalação no Ubuntu 20.04.x

Aponte um domínio para o IP do servidor e execute:

```bash
git clone <seu-repositorio> ubuntu-user-panel
cd ubuntu-user-panel
sudo bash deploy/install.sh \
  --domain painel.exemplo.com \
  --email admin@exemplo.com \
  --admin-user admin \
  --admin-name "Administrador"
```

O instalador gera e mostra uma senha inicial forte. Para fornecer a sua sem gravá-la no script:

```bash
ADMIN_PASSWORD='UmaSenha!MuitoForte2026' sudo -E bash deploy/install.sh \
  --domain painel.exemplo.com --email admin@exemplo.com
```

Sem domínio, o painel funciona por HTTP no IP para homologação:

```bash
sudo bash deploy/install.sh
```

> Para produção, use domínio + HTTPS. Libere as portas 80 e 443 no firewall/security group. O instalador não altera regras de firewall existentes.

## Papéis

| Papel | Painel | Contas Ubuntu | Exclusão Ubuntu | Auditoria |
|---|---|---|---|---|
| Administrador | CRUD completo | CRUD completo | Sim | Leitura |
| Operador | Sem acesso ao cadastro | Criar, editar e bloquear | Não | Leitura |
| Leitor | Sem acesso ao cadastro | Somente leitura | Não | Leitura |

## Modelo de segurança das contas Ubuntu

A aplicação web roda como o usuário sem privilégios `userpanel`. Ela **não executa shell livre**. Para uma ação no sistema:

1. O Flask envia um JSON de até 64 KiB pelo `stdin`.
2. O `sudoers` permite somente `/usr/local/sbin/usermgr-system-helper`, sem argumentos.
3. O helper, pertencente ao root, valida novamente todos os campos.
4. Apenas comandos absolutos e com argumentos separados são chamados (`useradd`, `usermod`, `passwd`, `chage`, `userdel`).
5. A senha passa pelo `stdin` e nunca entra em argumentos, logs ou auditoria.

São recusados: `root`, UIDs fora da faixa humana de `/etc/login.defs` e contas ligadas a grupos privilegiados como `sudo`, `adm`, `shadow`, `disk`, `docker` e `lxd`. A exclusão também falha se a conta tiver processos ativos.

## Operação

```bash
# Estado
sudo systemctl status userpanel nginx postgresql

# Logs da aplicação
sudo journalctl -u userpanel -f

# Teste de saúde
curl -fsS https://painel.exemplo.com/healthz

# Backup manual
sudo /usr/local/sbin/userpanel-backup

# Reinício
sudo systemctl restart userpanel
```

Backups PostgreSQL em formato custom ficam em `/var/backups/userpanel` por 14 dias. Teste a restauração periodicamente:

```bash
sudo -u postgres createdb userpanel_restore_test
sudo -u postgres pg_restore -d userpanel_restore_test /var/backups/userpanel/userpanel-AAAA.dump
sudo -u postgres dropdb userpanel_restore_test
```

## Atualização

Depois de atualizar os arquivos no diretório do projeto:

```bash
sudo bash deploy/update.sh
```

O script cria um backup, sincroniza arquivos, instala dependências, aplica migrações e reinicia o serviço.

## Desenvolvimento local

```bash
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements-dev.txt
export APP_ENV=development
export SESSION_COOKIE_SECURE=false
export SYSTEM_HELPER_MODE=mock
flask --app wsgi db upgrade
ADMIN_PASSWORD='TesteForte!2026' flask --app wsgi create-admin \
  --username admin --name "Administrador"
flask --app wsgi run --host=0.0.0.0 --port=5000 --debug
```

O modo `mock` simula contas Ubuntu em um arquivo JSON e **não pode ser ativado em produção**. A configuração de produção recusa inicialização sem PostgreSQL, chave secreta forte e helper em modo `sudo`.

## Testes

```bash
pip install -r requirements-dev.txt
pytest -q
ruff check .
```

## Estrutura

```text
app/                    aplicação Flask, templates e assets
system-helper/          helper root validado e sem shell livre
deploy/                 instalador, systemd, Nginx, sudoers e backup
migrations/             versões do banco PostgreSQL
tests/                  testes de autenticação, papéis e operações
vpsmanager/             instalador WebPainel Gestor (Squid + SSH + gestão de usuários)
```

## WebPainel Gestor (instalador VPS)

Instalador de servidor para conexões SSH via proxy Squid, derivado do projeto
[VPS Manager 2.0](https://github.com/marceloccms/ssh) de marceloccms (créditos
ao autor original), adaptado e distribuído a partir deste repositório.

O que o instalador faz:

- Instala e configura o proxy Squid nas portas **80, 3128, 8080 e 8799**.
- Configura o OpenSSH para rodar nas portas **22 e 443**.
- Instala os comandos de gestão de usuários: `criarusuario`, `remover`,
  `mudardata`, `expcleaner`, `sshlimiter`, `sshmonitor`, `alterarsenha`,
  `alterarlimite`, `addhost`, `delhost` e `ajuda`.

### Instalação (Ubuntu com root)

```bash
wget https://raw.githubusercontent.com/Alefsousa5/painel-web-plus/main/vpsmanager/webpainelgestor-setup.sh && bash webpainelgestor-setup.sh
```

Durante a instalação confirme o IP do servidor. Ao final, use o comando
`ajuda` para listar os comandos disponíveis.

> Nota: se o conteúdo ainda não estiver no branch `main`, ajuste
> `REPO_BRANCH="main"` para o branch desejado dentro do arquivo
> `vpsmanager/webpainelgestor-setup.sh`.

## Antes de expor à internet

- Use HTTPS e confirme a renovação com `sudo certbot renew --dry-run`.
- Restrinja 22/80/443 no firewall conforme sua rede.
- Troque a senha inicial e mantenha poucos administradores.
- Monitore `journalctl`, backups e espaço em disco.
- Atualize o Ubuntu e as dependências regularmente.
- Se o painel puder ser privado, limite o acesso no Nginx por VPN ou faixa de IP.
