class FetchNewsJob < ApplicationJob
  queue_as :default

  # Processado pelo Sidekiq: busca as notícias em segundo plano para que a
  # requisição do usuário responda na hora, sem esperar as chamadas externas.
  def perform(limit: 20)
    NewsFetcher.call(limit: limit)
  end
end
