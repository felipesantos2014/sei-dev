SHELL := /bin/bash
.DEFAULT_GOAL := help

help: ## Lista os comandos
	@grep -hE '^[a-z-]+:.*##' $(MAKEFILE_LIST) | sed -E 's/:.*## /\t/' | expand -t 14

setup: ## Primeira instalação: prepara a máquina, restaura os bancos e sobe o SEI
	./scripts/setup.sh
	./scripts/restaurar.sh
	$(MAKE) up

up: ## Sobe o ambiente
	docker compose up -d
	@echo "Aguardando o SEI responder..."
	@for i in $$(seq 60); do \
		if docker compose exec -T httpd curl -sfL http://localhost:8000/sei/ 2>/dev/null | grep -q txtUsuario; then \
			echo "Pronto: http://localhost:8000/sei"; exit 0; fi; sleep 3; done; \
	echo "O SEI não respondeu. Veja: make logs"; exit 1

down: ## Para o ambiente (mantém os dados)
	docker compose down

logs: ## Acompanha os logs da aplicação
	docker compose logs -f httpd

bash: ## Abre um terminal no container da aplicação
	docker compose exec httpd bash

restaurar: ## Volta os bancos para o dump (apaga as alterações locais)
	./scripts/restaurar.sh
	$(MAKE) up

exportar: ## Gera um novo dump. Uso: make exportar origem=nome-do-container
	./scripts/exportar.sh $(origem)

.PHONY: help setup up down logs bash restaurar exportar
