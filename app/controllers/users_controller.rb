class UsersController < ApplicationController
  # 会員新規登録画面の表示
  def new
    @user = User.new
  end

  # 会員新規登録処理
  def create
    @user = User.new(user_params)

    if @user.save
      # 登録成功時の処理
      # ログイン機能実装時にroot_pathをlogin_pathへ変更する
      redirect_to root_path, notice: "新規登録が完了しました。ログインしてください。"
    else
      # 登録失敗時は新規登録画面を再表示
      render :new, status: :unprocessable_entity
    end
  end

  private

  # ストロングパラメータ
  # 登録時に受け取るパラメータを制限
  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
end
