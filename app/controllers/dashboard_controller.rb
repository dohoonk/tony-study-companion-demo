class DashboardController < ApplicationController
  def show
    @student = current_user&.student
  end
end
