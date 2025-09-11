# frozen_string_literal: true

class RecommendationsController < ApplicationController
  before_action :set_user

  def show
    engine = Recommendation::Engine.new
    recommended_products = engine.recommend_for_user(@user)

    message = Recommendation::LLMPresenter.new(@user, recommended_products).present

    respond_to do |format|
      format.json do
        render json: {
          user: {
            id: @user.id,
            name: @user.name,
            email: @user.email
          },
          recommendations: recommended_products.map do |p|
            {
              id: p.id,
              name: p.name,
              sku: p.sku,
              price: p.price.to_f
            }
          end,
          llm_summary: message
        }
      end

      format.html do
        @recommended_products = recommended_products
        @message = message
        render :show
      end
    end
  end

  private

  def set_user
    @user = User.find(params[:user_id])
  end
end
