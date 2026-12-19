class PublicKirorokusController < ApplicationController
  layout "public_kiroroku"

  before_action :set_privacy_headers

  def show
    # 共有トークンに一致する公開状態の岐路録を取得する
    @kiroroku = Kiroroku.published.find_by(share_token: params[:share_token])

    # 非公開または存在しない岐路録へのアクセスは404を返す
    return render file: Rails.root.join("public/404.html"), status: :not_found, layout: false unless @kiroroku

    # 公開状態の岐路カードのみを時系列順に取得する
    @crossroads = @kiroroku.crossroads.published.order(year: :asc, id: :asc)
  end

  private

  # 検索エンジンへの登録とキャッシュへの保存を抑制する
  def set_privacy_headers
    response.headers["X-Robots-Tag"] = "noindex"
    no_store
  end
end
