class MypagesController < ApplicationController
  # マイページ系専用レイアウトの適用
  layout "mypage"

  # マイページへのアクセスはログイン必須
  before_action :require_login

  # マイページ（岐路カード一覧）の表示
  def show
    @kiroroku = current_user.kiroroku
    @crossroads = @kiroroku.crossroads.chronological
  end
end
