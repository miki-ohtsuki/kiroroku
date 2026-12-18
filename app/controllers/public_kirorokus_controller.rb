class PublicKirorokusController < ApplicationController
  def show
    # 共有トークンに一致する公開状態の岐路録を取得する
    @kiroroku = Kiroroku.published.find_by!(share_token: params[:share_token])

    # 公開状態の岐路カードのみを時系列順に取得する
    @crossroads = @kiroroku.crossroads.published.order(year: :asc, id: :asc)
  end
end
