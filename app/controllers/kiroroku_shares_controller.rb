class KirorokuSharesController < ApplicationController
  before_action :require_login
  layout "mypage"

  def show
    @kiroroku = current_user.kiroroku
  end
end
