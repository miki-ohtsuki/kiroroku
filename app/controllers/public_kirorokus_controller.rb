class PublicKirorokusController < ApplicationController
  layout "public_kiroroku"

  before_action :set_privacy_headers
  before_action :set_kiroroku

  def show
    # 公開状態の岐路カードのみを時系列順に取得する
    @crossroads = @kiroroku.crossroads.published.order(year: :asc, id: :asc)
  end

  def detail
    # 対象の岐路録に所属する公開状態の岐路カードを取得する
    @crossroad = @kiroroku.crossroads.published.find_by(id: params[:id])

    # 非公開・所属外・存在しない岐路カードへのアクセスは404を返す
    render_not_found unless @crossroad
  end

  private

  # 共有トークンに一致する公開状態の岐路録を取得する
  def set_kiroroku
    @kiroroku = Kiroroku.published.find_by(share_token: params[:share_token])

    # 非公開または存在しない岐路録へのアクセスは404を返す
    render_not_found unless @kiroroku
  end

  # 404ページを表示する
  def render_not_found
    render file: Rails.root.join("public/404.html"), status: :not_found, layout: false
  end

  # 検索エンジンへの登録とキャッシュへの保存を抑制する
  def set_privacy_headers
    response.headers["X-Robots-Tag"] = "noindex"
    no_store
  end
end
