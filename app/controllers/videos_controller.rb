# app/controllers/videos_controller.rb
class VideosController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show, :trending]
  before_action :set_video, only: [:show, :edit, :update, :destroy, :like, :comment]

  def index
    if params[:hashtag]
      @hashtag = Hashtag.find_by(name: params[:hashtag].downcase)
      @videos = @hashtag.videos.includes(:user).order(created_at: :desc).page(params[:page]).per(10)
    elsif params[:user_id]
      @user = User.find(params[:user_id])
      @videos = @user.videos.order(created_at: :desc).page(params[:page]).per(10)
    else
      @videos = Video.trending.page(params[:page]).per(10)
    end

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def feed
    @videos = current_user.feed_videos.includes(:user).page(params[:page]).per(10)

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def show
    @video.increment_views!
    @comments = @video.comments.includes(:user).order(created_at: :desc)
    @comment = Comment.new

    respond_to do |format|
      format.html
      format.json { render json: @video }
    end
  end

  def new
    @video = Video.new
  end

  def create
    @video = current_user.videos.new(video_params)

    respond_to do |format|
      if @video.save
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.prepend("videos", partial: "videos/video", locals: { video: @video }),
            turbo_stream.replace("new_video", partial: "videos/form", locals: { video: Video.new })
          ]
        end
        format.html { redirect_to @video, notice: "Vídeo publicado! 🎉" }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def like
    if @video.liked_by?(current_user)
      @video.likes.where(user: current_user).destroy_all
      liked = false
    else
      @video.likes.create(user: current_user)
      liked = true
    end

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "video_#{@video.id}_likes",
          partial: "videos/like_button",
          locals: { video: @video, liked: liked }
        )
      end
      format.json { render json: { likes_count: @video.likes.count, liked: liked } }
    end
  end

  def comment
    @comment = @video.comments.new(comment_params.merge(user: current_user))

    respond_to do |format|
      if @comment.save
        format.turbo_stream
        format.html { redirect_to @video, notice: "Comentário adicionado!" }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "comment_form_#{@video.id}",
            partial: "comments/form",
            locals: { video: @video, comment: @comment }
          )
        end
      end
    end
  end

  private

  def set_video
    @video = Video.find(params[:id])
  end

  def video_params
    params.require(:video).permit(:title, :description, :video_url, :music)
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end
