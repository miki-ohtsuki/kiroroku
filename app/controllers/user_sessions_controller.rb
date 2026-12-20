class UserSessionsController < ApplicationController
  # ログイン済みユーザーの再ログインを制限する
  before_action :redirect_if_logged_in, only: [ :new, :create ]

  def new
  end

  def create
    if login(params[:email], params[:password])
      redirect_to mypage_path, notice: "ログインしました"
    else
      flash.now[:alert] = "メールアドレスまたはパスワードが正しくありません"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    logout
    redirect_to root_path, notice: "ログアウトしました", status: :see_other
  end
end
