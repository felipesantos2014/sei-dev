#!/bin/bash
# Roda dentro do container httpd, antes da inicialização padrão da imagem.

if [ "$AGENDAMENTOS" != "S" ]; then
    rm -f /etc/cron.d/sei
fi

mkdir -p /cripto
cp /opt/sei/web/modulos/pmsp/publicacoes/criptografia/sei-pub-teste.pem /cripto/sei-pub.pem
chmod -R 777 /cripto

if ! command -v prince >/dev/null; then
    mkdir -p /tmp/prince
    tar -xzf /sei-dev/prince/prince.tar.gz -C /tmp/prince --strip-components=1 \
        && (cd /tmp/prince && ./install.sh /usr/local </dev/null)
fi

# Grava no SIP as chaves de acesso do .env desta máquina
XDEBUG_MODE=off php /sei-dev/chaves.php || exit 1

exec /command.sh
