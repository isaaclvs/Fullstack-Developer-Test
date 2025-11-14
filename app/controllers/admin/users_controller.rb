class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!
  before_action :set_user, only: [:show, :edit, :update, :destroy, :toggle_role]

  def index
    @user = User.all
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      redirect_to admin_users_path, notice: "Usuário criado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @user.update(user_params)
      redirect_to admin_users_path, notice: "Usuário atualizado com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    redirect_to admin_users_path, notice: "Usuário removido com sucesso."
  end

  def show
  end
  
  def toggle_role
    @user.admin? ? @user.user! : @user.admin!
    redirect_to admin_users_path, notice: "Papel do usuário atualizado."
  end

  private

  def set_user
    @user = User.params([:id])
  end

  def user_params
    params.require(:user).permit(:full_name, :email, :role, :password, :password_confirmation)
  end

  def require_admin?
    redirect_to root_path, alert:"Acesso negado." unless current_user.admin?
  end
end
