class KirorokusController < ApplicationController
  before_action :require_login
  layout "mypage"

  def edit
    @kiroroku = current_user.kiroroku
  end

  def update
    @kiroroku = current_user.kiroroku

    if @kiroroku.update(kiroroku_params)
      redirect_to mypage_path, notice: "岐路録の設定を更新しました", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def kiroroku_params
    params.require(:kiroroku).permit(:title, :description, :publication_status)
  end
end
