class Admin::ImportsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!

  def new
    @import = Import.new
  end

  def create
    @import = Import.new(import_params)

    if @import.save
      ImportUsersJob.perform_later(@import.id, current_user.id)
      redirect_to admin_import_path(@import), notice: "Import started!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @import = Import.find(params[:id])
  end

  private

  def import_params
    params.require(:import).permit(:file)
  end
end

