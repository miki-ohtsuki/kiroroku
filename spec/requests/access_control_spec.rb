require "rails_helper"

RSpec.describe "Access control", type: :request do
  describe "未ログインユーザーのアクセス制御" do
    let(:crossroad) { create(:crossroad) }

    it "マイページにアクセスできない" do
      get mypage_path

      expect(response).to redirect_to(login_path)
    end

    it "会員情報設定画面にアクセスできない" do
      get edit_profile_path

      expect(response).to redirect_to(login_path)
    end

    it "会員情報を更新できない" do
      patch profile_path, params: {
        user: { name: "不正な変更" }
      }

      expect(response).to redirect_to(login_path)
    end

    it "岐路録全体設定画面にアクセスできない" do
      get edit_kiroroku_path

      expect(response).to redirect_to(login_path)
    end

    it "岐路録全体設定を更新できない" do
      patch kiroroku_path, params: {
        kiroroku: { title: "不正な変更" }
      }

      expect(response).to redirect_to(login_path)
    end

    it "岐路録共有画面にアクセスできない" do
      get kiroroku_share_path

      expect(response).to redirect_to(login_path)
    end

    it "岐路カードの新規登録画面にアクセスできない" do
      get new_crossroad_path

      expect(response).to redirect_to(login_path)
    end

    it "岐路カードを登録できない" do
      expect {
        post crossroads_path, params: {
          crossroad: attributes_for(:crossroad)
        }
      }.not_to change(Crossroad, :count)

      expect(response).to redirect_to(login_path)
    end

    it "岐路カードの詳細画面にアクセスできない" do
      get crossroad_path(crossroad)

      expect(response).to redirect_to(login_path)
    end

    it "岐路カードの編集画面にアクセスできない" do
      get edit_crossroad_path(crossroad)

      expect(response).to redirect_to(login_path)
    end

    it "岐路カードを更新できない" do
      original_choice = crossroad.choice_a

      patch crossroad_path(crossroad), params: {
        crossroad: { choice_a: "不正な変更" }
      }

      expect(crossroad.reload.choice_a).to eq(original_choice)
      expect(response).to redirect_to(login_path)
    end

    it "岐路カードを削除できない" do
      crossroad

      expect {
        delete crossroad_path(crossroad)
      }.not_to change(Crossroad, :count)

      expect(Crossroad.exists?(crossroad.id)).to be(true)
      expect(response).to redirect_to(login_path)
    end
  end

  describe "ログイン済みユーザーの認証画面へのアクセス制御" do
    let(:user) { create(:user, name: "ログイン中のユーザー") }
    let(:other_user) { create(:user, name: "別のユーザー") }

    before do
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }
    end

    it "ログイン画面にアクセスするとマイページへ遷移する" do
      get login_path

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
      expect(flash[:notice]).to eq("すでにログインしています。")
    end

    it "別のユーザーとして再ログインできない" do
      post login_path, params: {
        email: other_user.email,
        password: "testpassword12345"
      }

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
      expect(flash[:notice]).to eq("すでにログインしています。")

      # ログイン中のユーザーが切り替わっていないことを確認
      get mypage_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(user.name)
      expect(response.body).not_to include(other_user.name)
    end

    it "新規登録画面にアクセスするとマイページへ遷移する" do
      get new_user_path

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
      expect(flash[:notice]).to eq("すでにログインしています。")
    end

    it "ログイン済みの状態では新規登録できない" do
      # 新規登録前の岐路録の件数を取得
      original_kiroroku_count = Kiroroku.count

      expect {
        post users_path, params: { user: attributes_for(:user) }
      }.not_to change(User, :count)

      # 岐路録も新規作成されていないことを確認
      expect(Kiroroku.count).to eq(original_kiroroku_count)

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
      expect(flash[:notice]).to eq("すでにログインしています。")
    end
  end

  describe "他のユーザーの岐路カードへのアクセス制御" do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }
    let(:other_crossroad) do
      create(:crossroad, kiroroku: other_user.kiroroku)
    end

    before do
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }
    end

    it "他のユーザーの公開の岐路カードの詳細画面にアクセスできない" do
      other_user.kiroroku.update!(publication_status: :published)
      other_crossroad.update!(publication_status: :published)

      get crossroad_path(other_crossroad)

      expect(response).to have_http_status(:not_found)
    end

    it "他のユーザーの非公開の岐路カードの詳細画面にアクセスできない" do
      other_crossroad.update!(publication_status: :unpublished)

      get crossroad_path(other_crossroad)

      expect(response).to have_http_status(:not_found)
    end

    it "他のユーザーの岐路カードの編集画面にアクセスできない" do
      get edit_crossroad_path(other_crossroad)

      expect(response).to have_http_status(:not_found)
    end

    it "他のユーザーの岐路カードを更新できない" do
      original_choice = other_crossroad.choice_a

      patch crossroad_path(other_crossroad), params: {
        crossroad: { choice_a: "不正な変更" }
      }

      expect(other_crossroad.reload.choice_a).to eq(original_choice)
      expect(response).to have_http_status(:not_found)
    end

    it "他のユーザーの岐路カードを削除できない" do
      other_crossroad

      expect {
        delete crossroad_path(other_crossroad)
      }.not_to change(Crossroad, :count)

      expect(Crossroad.exists?(other_crossroad.id)).to be(true)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "存在しない岐路カードへのアクセス制御" do
    let(:user) { create(:user) }

    before do
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }
    end

    it "存在しない岐路カードの詳細画面にアクセスできない" do
      get crossroad_path(id: Crossroad.maximum(:id).to_i + 1)

      expect(response).to have_http_status(:not_found)
    end
  end
end
