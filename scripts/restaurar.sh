#!/bin/bash
# Recria os bancos sei e sip a partir de dados/*.dump. Apaga o que houver nos bancos locais.
set -euo pipefail
cd "$(dirname "$0")/.."

for f in sei.dump sip.dump SHA256SUMS; do
    [ -f "dados/$f" ] || { echo "Falta dados/$f. Peça os arquivos ao responsável pelo ambiente (veja o README)."; exit 1; }
done
(cd dados && sha256sum -c SHA256SUMS)

docker compose stop httpd
docker compose up -d --wait database
PSQL="docker compose exec -T database psql -U postgres -v ON_ERROR_STOP=1 -q"
for banco in sei sip; do
    echo "Restaurando $banco..."
    $PSQL -c "drop database if exists $banco with (force)" -c "create database $banco"
    docker compose exec -T database pg_restore -U postgres -d "$banco" -j 4 --exit-on-error "/dados/$banco.dump"
    $PSQL -d "$banco" -c "analyze"
done

# Ajustes do ambiente local: sem LDAP e com o usuário "teste" ativo e administrador
$PSQL -d sip <<'SQL'
update orgao set sin_autenticar='N';
update usuario set sin_ativo='S' where sigla='teste' and id_orgao=0;
insert into permissao (id_perfil, id_sistema, id_usuario, id_unidade, id_tipo_permissao, dta_inicio, sin_subunidades)
select pf.id_perfil, pf.id_sistema, p.id_usuario, p.id_unidade, p.id_tipo_permissao, p.dta_inicio, p.sin_subunidades
from perfil pf
join sistema s on s.id_sistema = pf.id_sistema
join usuario u on u.sigla='teste' and u.id_orgao=0
join permissao p on p.id_usuario = u.id_usuario and p.id_sistema = pf.id_sistema
join unidade un on un.id_unidade = p.id_unidade and un.sigla='TESTE'
join perfil b on b.id_perfil = p.id_perfil and b.nome like 'B_sico'
where (s.sigla, pf.nome) in (('SEI','Administrador'), ('SIP','Administrador SIP'))
on conflict do nothing;
SQL
$PSQL -d sei -c "update usuario set sin_ativo='S' where sigla='teste' and sta_tipo='0'"
echo "Bancos restaurados."
