# app/models/like.rb
class Like < ApplicationRecord
  belongs_to :user
  belongs_to :likeable, polymorphic: true

  validates :user_id, uniqueness: { scope: [:likeable_type, :likeable_id] }

  after_create_commit :broadcast_like
  after_destroy_commit :broadcast_like

  private

  def broadcast_like
    if likeable_type == 'Video'
      broadcast_replace_to(
        likeable,
        target: "video_#{likeable.id}_likes",
        partial: "videos/like_button",
        locals: { video: likeable }
      )
    end
  end
end
