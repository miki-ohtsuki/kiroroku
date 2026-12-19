class UsersController < ApplicationController
  # マイページ系専用レイアウトの適用
  layout "mypage", only: [ :edit, :update ]

  # 会員情報の編集・更新はログイン必須
  before_action :require_login, only: [ :edit, :update ]

  # ログイン済みユーザーの新規登録を制限する
  before_action :redirect_if_logged_in, only: [ :new, :create ]

  # 会員新規登録画面の表示
  def new
    @user = User.new
  end

  # 会員新規登録処理
  def create
    @user = User.new(user_params)
    @user.save!

    # 登録成功時はログイン画面へ遷移
    redirect_to login_path, notice: "新規登録が完了しました。ログインしてください。"
  rescue ActiveRecord::RecordInvalid => e
    if e.record.is_a?(Kiroroku)
      # 岐路録の生成失敗時はエラーを追加する
      @user.errors.add(:base, "岐路録の生成に失敗しました。もう一度お試しください。")
    elsif e.record != @user
      raise
    end

    # 登録失敗時は新規登録画面を再表示
    render :new, status: :unprocessable_entity
  end

  # 会員情報設定画面の表示
  def edit
    @user = current_user
  end

  # 会員情報の更新処理
  def update
    @user = User.find(current_user.id)

    if @user.update(user_update_params)
      # 更新成功時
      redirect_to mypage_path, notice: "会員情報を更新しました。", status: :see_other
    else
      # 更新失敗時は会員情報設定画面を再表示
      flash.now[:alert] = "会員情報の更新に失敗しました。"
      render :edit, status: :unprocessable_entity
    end
  end

  private

  # ストロングパラメータ
  # 登録時に受け取るパラメータを制限
  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end

  # 会員情報更新時に受け取るパラメータを制限
  def user_update_params
    params.require(:user).permit(:name)
  end
end
