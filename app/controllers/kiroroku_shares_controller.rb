class KirorokuSharesController < ApplicationController
  before_action :require_login
  layout "mypage"

  def show
    @kiroroku = current_user.kiroroku
    @share_url = public_kiroroku_url(share_token: @kiroroku.share_token)
  end
end
