class ArticlesController < ApplicationController
  before_action :set_article, only: %i[ show report ]
  before_action :authenticate_user!, except: %i[ index show ]
  before_action :set_personal_article, only: %i[ edit update destroy ]
  # GET /articles or /articles.json
  def index
    @articles = Article.where(archived: false)
  end

  # GET /articles/1 or /articles/1.json
  def show
    if @article.archived? && (!user_signed_in? || @article.user_id != current_user.id)
      redirect_to articles_path, alert: "This article is archived and no longer public."
    end
  end

  # GET /articles/new
  def new
    @article = Article.new
  end

  # GET /articles/1/edit
  def edit
  end

  # POST /articles or /articles.json
  def create
    @article = current_user.articles.new(article_params)

    respond_to do |format|
      if @article.save
        format.html { redirect_to @article, notice: "Article was successfully created." }
        format.json { render :show, status: :created, location: @article }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @article.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /articles/1 or /articles/1.json
  def update
    respond_to do |format|
      if @article.update(article_params)
        format.html { redirect_to @article, notice: "Article was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @article }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @article.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /articles/1 or /articles/1.json
  def destroy
    @article.destroy!

    respond_to do |format|
      format.html { redirect_to articles_path, notice: "Article was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  def report
    if @article.user_id == current_user.id
      redirect_to @article, alert: "You cannot report your own article."
    else
      @article.reports_count += 1
      @article.save
      redirect_to @article, notice: "Article was successfully reported."
    end
  end


  private
    # Use callbacks to share common setup or constraints between actions.
    def set_article
      @article = Article.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def article_params
      params.expect(article: [ :title, :body, :image])
    end

    def set_personal_article
      @article = current_user.articles.find(params[:id])
    end
end
