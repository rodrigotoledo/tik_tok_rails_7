# app/models/video.rb
class Video < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy
  has_many :likes, as: :likeable, dependent: :destroy
  has_many :video_hashtags, dependent: :destroy
  has_many :hashtags, through: :video_hashtags

  # Active Storage para vídeos (simplificado)
  has_one_attached :video_file

  # Validações
  validates :title, presence: true
  validates :video_url, presence: true

  # Callbacks para broadcasting
  after_create_commit -> { broadcast_prepend_to "videos" }
  after_update_commit -> { broadcast_replace_to "video_#{id}" }
  after_destroy_commit -> { broadcast_remove_to "videos" }

  # Scopes
  scope :trending, -> { order(views_count: :desc).limit(50) }
  scope :following_feed, -> (user) { where(user_id: user.followee_ids).order(created_at: :desc) }
  scope :with_hashtag, -> (tag) { joins(:hashtags).where(hashtags: { name: tag.downcase }) }

  # Métodos
  def liked_by?(user)
    likes.exists?(user: user)
  end

  def increment_views!
    increment!(:views_count)
  end

  def video_preview_url
    # Simulação - na prática você usaria FFmpeg para gerar thumbnail
    "https://picsum.photos/seed/#{id}/720/1280"
  end

  # Parse hashtags da descrição
  before_save :extract_hashtags

  private

  def extract_hashtags
    return unless description.present?

    hashtag_names = description.scan(/#(\w+)/).flatten
    self.hashtags = hashtag_names.map do |name|
      Hashtag.find_or_create_by(name: name.downcase)
    end
  end
end
