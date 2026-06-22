<div align="center">
  <h1>NewsPulse — Agregador de notícias</h1>
  <p><strong>Feed de notícias alimentado por jobs em segundo plano com Sidekiq, em Ruby on Rails 8.</strong></p>
</div>

<div align="center">
  <img src="docs/feed.png" alt="Feed de notícias" width="680" />
</div>

---

## Visão geral

Um agregador que busca notícias da API pública do **Hacker News** e as exibe em um feed
ordenado por relevância. O ponto central é o **processamento assíncrono**: as chamadas
externas (dezenas de requisições HTTP) rodam em **segundo plano com Sidekiq**, então a
interface responde instantaneamente e o trabalho pesado não bloqueia o usuário —
exatamente o que separa uma aplicação júnior de uma pleno.

## Arquitetura assíncrona

```
  Usuário clica "Atualizar"  ──►  FeedController#refresh
                                      │  FetchNewsJob.perform_later
                                      ▼
                                  Redis (fila)  ──►  Sidekiq worker
                                                        │  NewsFetcher.call
                                                        ▼
                            Hacker News API  ──►  upsert em Article  ──►  feed atualizado
```

- **`NewsFetcher`** ([app/services/news_fetcher.rb](app/services/news_fetcher.rb)) — faz
  as chamadas HTTP e o *upsert* das notícias (idempotente: rodar de novo não duplica).
- **`FetchNewsJob`** ([app/jobs/fetch_news_job.rb](app/jobs/fetch_news_job.rb)) — Active Job
  processado pelo **Sidekiq**, que delega ao serviço.
- A controller só enfileira (`perform_later`) e responde na hora.

## Funcionalidades

- Feed de notícias ranqueado por pontos
- Atualização em segundo plano (Sidekiq) sem travar a interface
- Upsert idempotente por `external_id`
- Painel do Sidekiq em `/sidekiq`
- Pronto para agendamento periódico (exemplo de cron comentado em `config/sidekiq.yml`)

## Como rodar

Pré-requisitos: Ruby 3.2+ e **Redis** rodando (`redis-server`).

```bash
git clone https://github.com/Dudainfinity/newsfeed.git
cd newsfeed
bundle install
bin/rails db:prepare db:seed     # busca as notícias iniciais

# Em um terminal, o worker do Sidekiq:
bundle exec sidekiq

# Em outro, a aplicação:
bin/rails server
```

Acesse `http://localhost:3000`. O botão **Atualizar agora** enfileira um job; com o
Sidekiq rodando, as notícias são atualizadas em segundo plano. O painel fica em
`http://localhost:3000/sidekiq`.

## Testes

```bash
bin/rails test
```

Usam **WebMock** para simular a API do Hacker News (sem rede real) e cobrem: a busca e o
upsert, o descarte de itens sem título, a **idempotência**, o respeito ao limite, o
enfileiramento do job (`assert_enqueued_with`) e o `perform`.

## Stack

| Camada           | Tecnologia               |
|------------------|--------------------------|
| Framework        | Ruby on Rails 8.1        |
| Jobs/Background   | Sidekiq + Redis          |
| Fonte de dados   | Hacker News API (pública)|
| Banco            | SQLite                   |
| Testes           | Minitest + WebMock       |

---

Desenvolvido por [Dudainfinity](https://github.com/Dudainfinity).
