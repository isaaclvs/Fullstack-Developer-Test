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

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:full_name, :email, :role, :avatar, :avatar_image, :password, :password_confirmation)
  end
end
