require "test_helper"

class NewsFetcherTest < ActiveSupport::TestCase
  BASE = "https://hacker-news.firebaseio.com/v0".freeze

  def stub_story(id, attrs)
    stub_request(:get, "#{BASE}/item/#{id}.json")
      .to_return(status: 200, headers: { "Content-Type" => "application/json" },
                 body: { id: id }.merge(attrs).to_json)
  end

  setup do
    stub_request(:get, "#{BASE}/topstories.json")
      .to_return(status: 200, body: [ 1, 2, 3 ].to_json, headers: { "Content-Type" => "application/json" })
    stub_story(1, title: "Rails 8 lançado", url: "https://rubyonrails.org", score: 320, time: 1_700_000_000)
    stub_story(2, title: "Go 1.23 release", url: "https://go.dev", score: 210, time: 1_700_000_100)
    stub_story(3, title: nil) # item removido / sem título
  end

  test "busca e salva os artigos com título" do
    assert_difference("Article.count", 2) do
      NewsFetcher.call(limit: 3)
    end
    a = Article.find_by(external_id: "1")
    assert_equal "Rails 8 lançado", a.title
    assert_equal 320, a.points
    assert_equal "Hacker News", a.source
  end

  test "ignora itens sem título" do
    NewsFetcher.call(limit: 3)
    assert_nil Article.find_by(external_id: "3")
  end

  test "é idempotente: rodar duas vezes não duplica" do
    NewsFetcher.call(limit: 3)
    assert_no_difference("Article.count") do
      NewsFetcher.call(limit: 3)
    end
  end

  test "respeita o limite de itens" do
    NewsFetcher.call(limit: 1)
    assert_equal 1, Article.count
  end
end
