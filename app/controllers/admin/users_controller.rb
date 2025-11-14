class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user, only: [:show, :edit, :update, :destroy, :toggle_role]

  def index
    @users = policy_scope(User)
    authorize User
  end

  def new
    @user = User.new
    authorize @user
  end

  def create
    @user = User.new(user_params)
    authorize @user

    if @user.save
      redirect_to admin_users_path, notice: "User created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @user
  end

  def update
    authorize @user

    if @user.update(user_params)
      redirect_to admin_users_path, notice: "User updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @user

    @user.destroy
    redirect_to admin_users_path, notice: "User successfully removed."
  end

  def show
    authorize @user
  end
  
  def toggle_role
    authorize @user

    @user.admin? ? @user.user! : @user.admin!
    redirect_to admin_users_path, notice: "Updated user role."
  end

  def import
    authorize User
    
    if params[:file].blank?
      redirect_to admin_users_path, alert: "Please select a file to import."
      return
    end

    # Validate file type
    allowed_types = ['text/csv', 'application/vnd.ms-excel', 
                     'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                     'application/csv', 'text/comma-separated-values']
    unless params[:file].content_type.in?(allowed_types) || 
           ['.csv', '.xls', '.xlsx'].include?(File.extname(params[:file].original_filename).downcase)
      redirect_to admin_users_path, alert: "Invalid file type. Please upload a CSV or Excel file."
      return
    end

    # Save uploaded file temporarily
    file_extension = File.extname(params[:file].original_filename)
    temp_file = Tempfile.new(['user_import', file_extension])
    temp_file.binmode
    temp_file.write(params[:file].read)
    temp_file.rewind
    file_path = temp_file.path
    temp_file.close

    # Enqueue job
    UserImportJob.perform_later(file_path, current_user.id)

    redirect_to admin_users_path, notice: "Import started. Users will be created in the background."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:full_name, :email, :role, :avatar, :avatar_image, :password, :password_confirmation)
  end
end
