class FeedController < ApplicationController
  def index
    @articles = Article.ranked.limit(30)
    @last_updated = Article.maximum(:updated_at)
  end

  # Dispara a atualização em segundo plano (Sidekiq) e responde na hora.
  def refresh
    FetchNewsJob.perform_later
    redirect_to root_path, notice: "Atualização agendada — as notícias serão buscadas em segundo plano."
  end
end
