class CrossroadsController < ApplicationController
  # マイページ系専用レイアウトの適用
  layout "mypage"

  # 岐路カード作成にはログイン必須
  before_action :require_login

  # 岐路カード新規作成画面の表示
  def new
    @crossroad = current_user.kiroroku.crossroads.build
  end

  # 岐路カードの保存処理
  def create
    @crossroad = current_user.kiroroku.crossroads.build(crossroad_params)
    @crossroad.publication_status = :unpublished

    if @crossroad.save
      redirect_to mypage_path, notice: "岐路カードを登録しました。", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  # 岐路カードの登録を許可するパラメータ
  def crossroad_params
    params.require(:crossroad).permit(
      :year,
      :age,
      :choice_a,
      :choice_b,
      :selected_choice,
      :detail
    )
  end
end
