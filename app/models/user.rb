# app/models/user.rb
class User < ApplicationRecord
  has_secure_password
  has_one_attached :avatar

  # Relacionamentos
  has_many :videos, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy

  # Seguidores/Seguindo
  has_many :followed_users, foreign_key: :follower_id, class_name: 'Follow'
  has_many :followees, through: :followed_users
  has_many :following_users, foreign_key: :following_id, class_name: 'Follow'
  has_many :followers, through: :following_users

  # Validações
  validates :username, presence: true, uniqueness: true, format: { without: /\s/ }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  # Métodos
  def follow!(user)
    followees << user unless following?(user)
  end

  def unfollow!(user)
    followees.delete(user)
  end

  def following?(user)
    followees.include?(user)
  end

  # Para exibição
  def avatar_url
    if avatar.attached?
      avatar
    else
      "https://ui-avatars.com/api/?name=#{username}&background=random&color=fff&size=200"
    end
  end

  # Feed do usuário
  def feed_videos
    Video.where(user_id: followee_ids + [id]).order(created_at: :desc)
  end
end
