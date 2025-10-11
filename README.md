
# Desafio C2S – Processador de E-mails

Sistema Web para processar arquivos .eml, parsear informações e salvar resultados no banco de dados.

## Requisitos

- Ruby 3.3.1
- Rails 8.x
- Docker e Docker Compose

## Rodando localmente

1. Clone o repositório:
	```sh
	git clone https://github.com/gustavomgama/Desafio-C2S.git
	cd Desafio-C2S
	```
2. Use docker para maior facilidade:
	```sh
	docker-compose up --build
	```

## Como enviar um arquivo .eml para processamento

1. Acesse [http://localhost:3000/emails/new](http://localhost:3000/emails/new)
2. Faça upload de um arquivo `.eml` (exemplos em `spec/emails/`).
3. O processamento será feito em background (Sidekiq/Redis).

## Como visualizar os resultados

- **Clientes criados:** [http://localhost:3000/customers](http://localhost:3000/customers)
- **Logs de processamento:** [http://localhost:3000/process_logs](http://localhost:3000/process_logs)

## Estrutura e arquitetura

- **EmailProcessor:** serviço que recebe o .eml, seleciona o parser e cria registros.
- **BaseParser:** classe base para parsers.
- **ProviderAParser/PartnerBParser:** exemplos de parsers específicos.
- **ProcessLog:** armazena logs e o arquivo .eml para reprocessamento.
- **Background jobs:** Sidekiq + Redis para processamento e limpeza periódica de logs.
- **Extensível:** adicione novos parsers criando uma nova classe em `app/services/parsers/`.

## Testes automatizados

Execute a suíte de testes (RSpec):

```sh
docker-compose run --rm test
```
Ou, localmente:
```sh
bundle exec rspec
```
