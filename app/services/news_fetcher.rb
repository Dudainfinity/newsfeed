require "net/http"
require "json"

# Busca as principais notícias da API pública do Hacker News (sem chave) e
# faz upsert em Article. É o trabalho "pesado" que roda em background via Sidekiq:
# várias chamadas HTTP que não devem bloquear a requisição do usuário.
class NewsFetcher
  BASE = "https://hacker-news.firebaseio.com/v0".freeze

  def self.call(limit: 20)
    new(limit:).call
  end

  def initialize(limit: 20)
    @limit = limit
  end

  def call
    ids = top_story_ids.first(@limit)
    ids.filter_map { |id| fetch_item(id) }.map { |item| upsert(item) }.compact
  end

  private

  def top_story_ids
    Array(get_json("#{BASE}/topstories.json"))
  end

  def fetch_item(id)
    item = get_json("#{BASE}/item/#{id}.json")
    return nil unless item && item["title"] # ignora itens removidos/sem título
    item
  end

  def upsert(item)
    article = Article.find_or_initialize_by(external_id: item["id"].to_s)
    article.assign_attributes(
      title: item["title"],
      url: item["url"],
      source: "Hacker News",
      points: item["score"].to_i,
      posted_at: item["time"] ? Time.at(item["time"]) : Time.current
    )
    article.save
    article
  end

  def get_json(url)
    uri = URI(url)
    res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 3, read_timeout: 5) do |http|
      http.get(uri.request_uri)
    end
    return nil unless res.is_a?(Net::HTTPSuccess)
    JSON.parse(res.body)
  rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, JSON::ParserError
    nil
  end
end
