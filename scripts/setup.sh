#!/bin/bash
# Prepara a máquina: .env, código-fonte, pastas e Prince. Pode ser rodado de novo sem perder nada.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
    cp .env.example .env
    # Os 8 primeiros caracteres (crc) identificam o sistema e são fixos
    sed -i "s|^SEI_CHAVE_ACESSO=.*|SEI_CHAVE_ACESSO=7babf862$(openssl rand -hex 32)|
            s|^SIP_CHAVE_ACESSO=.*|SIP_CHAVE_ACESSO=d27791b8$(openssl rand -hex 32)|
            s|^SEI_CHAVE_LGPD=.*|SEI_CHAVE_LGPD=$(openssl rand -hex 32)|" .env
    echo ".env criado."
fi
set -a; . ./.env; set +a

clonar() {
    [ -d "$3" ] || git clone -b "$2" "$1" "$3"
}
clonar "$SEI_REPO" "$SEI_BRANCH" "$SEI_PATH"
clonar "$SIP_REPO" "$SIP_BRANCH" "$SIP_PATH"

# A imagem muda a permissão do pdfboxmerge.jar; sem isto ele aparece no git status
git -C "$SEI_PATH" config core.fileMode false

mkdir -p volumes/prince volumes/boletim volumes/Diario_Oficial_Aberto/{certificado,csv,html,json,pdf,xml}
chmod -R a+rwX volumes/boletim volumes/Diario_Oficial_Aberto 2>/dev/null || true

PRINCE=volumes/prince/prince.tar.gz
if [ ! -f $PRINCE ]; then
    echo "Baixando o Prince (gerador de PDF)..."
    curl -fsSL --retry 3 -o $PRINCE.tmp https://www.princexml.com/download/prince-16.2-linux-generic-x86_64.tar.gz
    echo "131eece0b07ee832adef8291c6056156b3d04bfebc11ca40274948f8e40a8bbc  $PRINCE.tmp" | sha256sum -c -
    mv $PRINCE.tmp $PRINCE
fi
