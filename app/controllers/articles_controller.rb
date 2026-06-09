class ArticlesController < ApplicationController
  before_action :authenticate_user!, except: %i[ index show ]
  before_action :set_article, only: %i[ show edit update destroy report ]
  before_action :authorize_user!, only: %i[ edit update destroy ]

  def index
    # Only show public (non-archived) articles
    @articles = Article.where(archived: false)
  end

  def show
  end

  def new
    @article = current_user.articles.build
  end

  def create
    @article = current_user.articles.build(article_params)

    if @article.save
      redirect_to @article, notice: "Article was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @article.update(article_params)
      redirect_to @article, notice: "Article was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @article.destroy
    redirect_to articles_path, notice: "Article was successfully destroyed."
  end

  # handle reporting
  def report
    @article.reports_count += 1
    @article.save
    
    redirect_to articles_path, notice: "Article reported."
  end

  private

  def set_article
    @article = Article.find(params[:id])
  end

  def authorize_user!
    unless @article.user == current_user
      redirect_to articles_path, alert: "You can only edit or delete your own articles."
    end
  end

  def article_params
    # We explicitly EXCLUDE reports_count and archived so users can't hack the form
    params.expect(article: [ :title, :body, :image ])
  end
end