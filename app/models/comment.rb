# app/models/comment.rb
class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :video
  has_many :likes, as: :likeable, dependent: :destroy

  validates :body, presence: true, length: { maximum: 300 }

  after_create_commit :broadcast_comment

  private

  def broadcast_comment
    broadcast_append_to(
      "video_#{video_id}_comments",
      target: "comments_for_video_#{video_id}",
      partial: "comments/comment",
      locals: { comment: self }
    )

    broadcast_update_to(
      "video_#{video_id}",
      target: "video_#{video_id}_comment_count",
      html: video.comments_count
    )
  end
end
