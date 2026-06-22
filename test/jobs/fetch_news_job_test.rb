require "test_helper"

class FetchNewsJobTest < ActiveJob::TestCase
  test "enfileira o job" do
    assert_enqueued_with(job: FetchNewsJob) do
      FetchNewsJob.perform_later
    end
  end

  test "perform delega ao NewsFetcher" do
    BASE = "https://hacker-news.firebaseio.com/v0"
    stub_request(:get, "#{BASE}/topstories.json")
      .to_return(status: 200, body: [ 10 ].to_json, headers: { "Content-Type" => "application/json" })
    stub_request(:get, "#{BASE}/item/10.json")
      .to_return(status: 200, body: { id: 10, title: "Notícia", url: "https://x.com", score: 5, time: 1_700_000_000 }.to_json,
                 headers: { "Content-Type" => "application/json" })

    assert_difference("Article.count", 1) do
      FetchNewsJob.perform_now(limit: 1)
    end
  end
end
