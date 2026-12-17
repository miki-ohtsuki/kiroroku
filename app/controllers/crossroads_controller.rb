class CrossroadsController < ApplicationController
  # マイページ系専用レイアウトの適用
  layout "mypage"

  # 岐路カードの操作にはログイン必須
  before_action :require_login

  # 詳細表示・編集・更新・削除対象の岐路カードを取得
  before_action :set_crossroad, only: [ :show, :edit, :update, :destroy ]

  # 岐路カード新規作成画面の表示
  def new
    @crossroad = current_user.kiroroku.crossroads.build
  end

  # 岐路カードの保存処理
  def create
    @crossroad = current_user.kiroroku.crossroads.build(crossroad_params)

    if @crossroad.save
      redirect_to mypage_path, notice: "岐路カードを登録しました。", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  # 岐路カード詳細画面の表示
  def show
  end

  # 岐路カード編集画面の表示
  def edit
  end

  # 岐路カードの更新処理
  def update
    if @crossroad.update(crossroad_params)
      redirect_to mypage_path, notice: "岐路カードを更新しました。", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # 岐路カードの削除処理
  def destroy
    if @crossroad.destroy
      redirect_to mypage_path, notice: "岐路カードを削除しました。", status: :see_other
    else
      redirect_to edit_crossroad_path(@crossroad), alert: "岐路カードを削除できませんでした。", status: :see_other
    end
  end

  private

  # ログインユーザー自身の岐路カードを取得
  def set_crossroad
    @crossroad = current_user.kiroroku.crossroads.find(params[:id])
  end

  # 岐路カードの登録・更新を許可するパラメータ
  def crossroad_params
    params.require(:crossroad).permit(
      :year,
      :age,
      :choice_a,
      :choice_b,
      :selected_choice,
      :detail,
      :publication_status
    )
  end
end
