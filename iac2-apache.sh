#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Provisionamento de Servidor Web Apache (IaC) - Linux
# Atualiza pacotes, instala dependências, faz deploy da aplicação e valida HTTP.
# ==============================================================================

# 1. Valida execução como root
if [[ "$EUID" -ne 0 ]]; then
  echo "Erro: este script precisa ser executado como root (use sudo)." >&2
  exit 1
fi

# 2. Variáveis configuráveis via ambiente
APP_REPO_URL="${APP_REPO_URL:-https://github.com/denilsonbonatti/linux-site-dio/archive/refs/heads/main.zip}"
WEB_ROOT="/var/www/html"
TMP_DIR="$(mktemp -d)"

# Garante limpeza do diretório temporário ao sair (mesmo em caso de erro)
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "[1/5] Atualizando índices e pacotes do sistema..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get upgrade -y

echo "[2/5] Instalando Apache2, unzip e curl..."
apt-get install -y apache2 unzip curl

echo "[3/5] Baixando e extraindo arquivos da aplicação..."
curl -fsSL "$APP_REPO_URL" -o "$TMP_DIR/app.zip"
unzip -q "$TMP_DIR/app.zip" -d "$TMP_DIR/extracted"

# Identifica dinamicamente a pasta extraída (independente do nome da branch/commit)
SOURCE_DIR="$(find "$TMP_DIR/extracted" -mindepth 1 -maxdepth 1 -type d | head -n 1)"

if [[ -z "$SOURCE_DIR" ]]; then
  echo "Erro: não foi possível localizar os arquivos extraídos." >&2
  exit 1
fi

echo "[4/5] Publicando aplicação em $WEB_ROOT..."
rm -rf "${WEB_ROOT:?}"/*
cp -R "$SOURCE_DIR"/* "$WEB_ROOT"/

# Ajusta propriedade e permissões padrão do Apache
chown -R www-data:www-data "$WEB_ROOT"
find "$WEB_ROOT" -type d -exec chmod 755 {} \;
find "$WEB_ROOT" -type f -exec chmod 644 {} \;

echo "[5/5] Habilitando serviço Apache e verificando resposta HTTP..."
systemctl enable --now apache2

if curl -fsS -o /dev/null -w "%{http_code}" http://localhost | grep -qE "^(200|301|302)$"; then
  echo "Deploy concluído! Servidor web respondendo normalmente em http://localhost"
else
  echo "Aviso: Apache iniciado, mas o health check local não retornou HTTP 200/301/302." >&2
  exit 1
fi
