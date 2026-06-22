# Busca notícias reais do Hacker News de forma síncrona (no job, isso roda no Sidekiq).
puts "Buscando notícias do Hacker News..."
articles = NewsFetcher.call(limit: 20)
puts "Artigos no feed: #{Article.count} (#{articles.size} buscados nesta rodada)"
