
# app/controllers/users_controller.rb
class UsersController < ApplicationController
  before_action :set_user, only: [:show, :follow, :unfollow]

  def show
    @videos = @user.videos.order(created_at: :desc).page(params[:page]).per(12)
    @is_following = current_user&.following?(@user)
  end

  def follow
    current_user.follow!(@user)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "follow_button_#{@user.id}",
          partial: "users/follow_button",
          locals: { user: @user, is_following: true }
        )
      end
      format.html { redirect_to @user }
    end
  end

  def unfollow
    current_user.unfollow!(@user)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "follow_button_#{@user.id}",
          partial: "users/follow_button",
          locals: { user: @user, is_following: false }
        )
      end
      format.html { redirect_to @user }
    end
  end

  private

  def set_user
    @user = User.find_by!(username: params[:username])
  end
end
