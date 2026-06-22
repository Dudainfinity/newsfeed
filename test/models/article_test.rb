require "test_helper"

class ArticleTest < ActiveSupport::TestCase
  test "exige external_id único e título" do
    Article.create!(external_id: "1", title: "A")
    dup = Article.new(external_id: "1", title: "B")
    assert_not dup.valid?
    assert_not Article.new(external_id: "2", title: "").valid?
  end

  test "ranked ordena por pontos desc" do
    Article.create!(external_id: "1", title: "Baixo", points: 10)
    Article.create!(external_id: "2", title: "Alto", points: 99)
    assert_equal "Alto", Article.ranked.first.title
  end

  test "domain extrai o host da url" do
    a = Article.new(title: "x", url: "https://www.example.com/post/1")
    assert_equal "example.com", a.domain
  end
end
