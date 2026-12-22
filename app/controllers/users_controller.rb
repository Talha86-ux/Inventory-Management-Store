class UsersController < ApplicationController
  before_action :set_user, only: [:show, :edit, :destroy]

  def index
    @users = User.all.order(:name)
  end

  def show
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      redirect_to root_path, notice: "Manager was successfully added."
    else
      render :new
    end
  end

  def edit
  end

  def update
    @user = User.find_by(id: params[:id].presence || params.dig(:user, :id))
    if @user&.update(user_params)
      redirect_to root_path, notice: "User was successfully updated."
    elsif @user
      render :edit
    else
      redirect_to root_path, alert: "User could not be found."
    end
  end

  def destroy
    @user.destroy
    redirect_to root_path, notice: "User was successfully deleted."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:name, :email, :role, :id, :password, :password_confirmation)
  end
end
