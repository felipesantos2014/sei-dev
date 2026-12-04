#!/bin/bash
# Gera dados/sei.dump e dados/sip.dump a partir de um container Postgres em execução.
# Uso: scripts/exportar.sh [container]   (padrão: postgres)
set -euo pipefail
cd "$(dirname "$0")/.."
ORIGEM=${1:-postgres}

# exportar <banco> <tabelas que vão sem dados...>
exportar() {
    local banco=$1; shift
    echo "Exportando $banco de '$ORIGEM'..."
    docker exec "$ORIGEM" pg_dump -U postgres -E UTF8 -Fc "${@/#/--exclude-table-data=public.}" "$banco" > "dados/$banco.dump.tmp"
    mv "dados/$banco.dump.tmp" "dados/$banco.dump"
}

# Logs e monitoramento: só volume
exportar sei infra_log infra_auditoria monitoramento_servico

# Também ficam de fora as credenciais: LDAP, SSO, 2FA e sessões de login
exportar sip infra_log infra_auditoria \
    servidor_autenticacao rel_orgao_autenticacao \
    servico_sso rel_sistema_servico_sso login_sso \
    codigo_acesso codigo_bloqueio dispositivo_acesso usuario_historico login usuario_login login_mem_old

(cd dados && sha256sum sei.dump sip.dump > SHA256SUMS)
ls -lh dados
