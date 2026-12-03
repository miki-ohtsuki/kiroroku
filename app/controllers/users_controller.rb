class UsersController < ApplicationController
  # 会員新規登録画面の表示
  def new
    @user = User.new
  end
end
