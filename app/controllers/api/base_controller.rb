class Api::BaseController < ApplicationController
  skip_before_action :verify_authenticity_token
  skip_before_action :require_login
  before_action :authenticate_user!

  private

  def authenticate_user!
    unless current_user&.student
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end

  def current_student
    current_user&.student
  end
end

