class Admin::DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_admin!

  def index
    @total_users = User.count
    @users_by_role = User.group(:role).count
    @import = Import.new
  end

  private

  def authorize_admin!
    raise Pundit::NotAuthorizedError unless current_user.admin?
  end
end

