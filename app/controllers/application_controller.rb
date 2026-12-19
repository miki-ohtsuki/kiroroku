class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  # 未ログインユーザーのアクセス時の処理
  def not_authenticated
    redirect_to login_path, alert: "ログインしてください。", status: :see_other
  end

  # ログイン済みユーザーをマイページへ遷移させる
  def redirect_if_logged_in
    return unless logged_in?

    redirect_to mypage_path, notice: "すでにログインしています。", status: :see_other
  end
end
