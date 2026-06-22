class Article < ApplicationRecord
  validates :external_id, presence: true, uniqueness: true
  validates :title, presence: true

  scope :ranked, -> { order(points: :desc, posted_at: :desc) }

  def domain
    return source if url.blank?
    URI.parse(url).host&.sub(/\Awww\./, "") || source
  rescue URI::InvalidURIError
    source
  end

  def age_in_words
    return "" if posted_at.blank?
    "#{ActionController::Base.helpers.time_ago_in_words(posted_at)} atrás"
  end
end
