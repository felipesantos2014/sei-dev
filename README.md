# Ambiente de desenvolvimento do SEI

Sobe o SEI 5 e o SIP na sua máquina, com uma cópia local do banco. Nada do que você fizer aqui afeta o ambiente de teste ou outros desenvolvedores.

## Pré-requisitos

- Linux ou WSL2, com Docker, Docker Compose v2, `make` e `git`
- Cerca de 15 GB livres em disco
- Acesso por SSH aos repositórios `SJ0937_SEI` e `SJ0937_SIP` da `prodam-gen2`
- Portas 8000, 5432, 8983 e 1080 livres

## Instalação

1. Clone este repositório.
2. Peça ao responsável pelo ambiente os arquivos `sei.dump`, `sip.dump` e `SHA256SUMS` e coloque-os na pasta `dados/`.
3. Rode:

   ```bash
   make setup
   ```

Ele clona o código do SEI e do SIP ao lado desta pasta, restaura os bancos e sobe tudo.

| O quê | Endereço |
|---|---|
| SEI | http://localhost:8000/sei |
| SIP | http://localhost:8000/sip |
| E-mails enviados pelo sistema | http://localhost:1080 |
| Banco (`sei` e `sip`) | `localhost:5432`, usuários `sei_user` e `sip_user`, senha igual ao usuário |

Entre com o usuário **teste**, senha **teste**, órgão **PMSP**. Ele é administrador na unidade TESTE.

## Dia a dia

Edite o código em `../SJ0937_SEI` e `../SJ0937_SIP`; basta recarregar a página. O Xdebug usa a porta 9003.

| Comando | O que faz |
|---|---|
| `make up` / `make down` | Sobe / para o ambiente, mantendo os dados |
| `make logs` | Mostra os logs da aplicação |
| `make bash` | Abre um terminal no container da aplicação |
| `make restaurar` | Volta os bancos para o dump. **Apaga suas alterações no banco** |

Para mudar as configurações do SEI e do SIP, edite `config/`, e não os `Configuracao*.php` dos repositórios de código, que são os do deploy. Depois rode `docker compose restart httpd`.

## Bom saber

- **Agendamentos** vêm desligados, porque alguns geram edições do Diário Oficial e enviam e-mails. Para ligar, use `AGENDAMENTOS=S` no `.env` e rode `make up`.
- **Anexos** antigos não abrem: os arquivos não fazem parte do dump.
- **Pesquisa** só encontra o que for indexado no seu Solr local.
- **Trechos anonimizados (LGPD)** em documentos antigos não podem ser revelados, porque cada máquina tem sua própria chave.
- **Certificado do Diário Oficial** não é distribuído. Se precisar assinar PDFs, use um certificado de teste em `volumes/Diario_Oficial_Aberto/certificado`.
- **Não aponte este ambiente para o banco de teste.** Ao iniciar, o container grava `localhost` nas URLs e troca as chaves de acesso do SIP, o que derruba o login de todos.

Os dumps têm dados reais. Não os envie para o Git nem para fora da equipe.

## Atualizar o dump (responsável pelo ambiente)

```bash
make exportar origem=postgres    # nome do container Postgres de origem
```

Os arquivos saem em `dados/`, sem logs e sem as credenciais de LDAP, SSO e 2FA do SIP.
