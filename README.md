# Linux Projeto 2 — Provisionamento de Servidor Web (Apache)

Script em Bash para provisionamento automatizado de um servidor web **Apache** em ambientes Linux (Debian/Ubuntu), realizando instalação de dependências, download da aplicação estática, publicação e validação de disponibilidade.

## O que este projeto faz

* Atualiza os pacotes do sistema de forma não interativa (`DEBIAN_FRONTEND=noninteractive`).
* Instala `apache2`, `unzip` e `curl`.
* Baixa e extrai a aplicação em um diretório temporário isolado (`mktemp -d`), com limpeza automática via `trap`.
* Publica os arquivos em `/var/www/html` e ajusta as permissões para o usuário/grupo `www-data` (`755` para diretórios e `644` para arquivos).
* Habilita e inicia o serviço `apache2` via `systemctl`.
* Executa um *health check* local via `curl` para confirmar que o servidor está respondendo.

## Melhorias aplicadas sobre o escopo base

* **Boas práticas Bash:** `set -euo pipefail`, validação de privilégios `root` e limpeza automática de arquivos temporários com `trap`.
* **Parametrização:** a URL do repositório pode ser sobrescrita via variável de ambiente `APP_REPO_URL`.
* **Detecção dinâmica:** localiza automaticamente a pasta raiz extraída do `.zip`, evitando dependência de nomes fixos de branch.
* **Observabilidade básica:** verificação do código de status HTTP ao final do deploy.

## Como executar

```bash
chmod +x iac2-apache.sh
sudo ./iac2-apache.sh
```

Para fazer deploy de outro repositório `.zip`:

```bash
sudo APP_REPO_URL="[https://github.com/SEU-USUARIO/SEU-SITE/archive/refs/heads/main.zip](https://github.com/SEU-USUARIO/SEU-SITE/archive/refs/heads/main.zip)" ./iac2-apache.sh
```
