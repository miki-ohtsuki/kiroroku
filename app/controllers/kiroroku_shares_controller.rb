class KirorokuSharesController < ApplicationController
  before_action :require_login
  layout "mypage"

  def show
    @kiroroku = current_user.kiroroku
    @share_url = public_kiroroku_url(share_token: @kiroroku.share_token)

    # 岐路録全体が公開状態の場合のみ、公開岐路カードを時系列順に取得する
    if @kiroroku.published?
      @crossroads = @kiroroku.crossroads.published.order(year: :asc, id: :asc)
    end
  end
end
