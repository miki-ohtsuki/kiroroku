require "rails_helper"

RSpec.describe "Crossroads", type: :request do
  let(:user) { create(:user) }
  let(:crossroad) { create(:crossroad, kiroroku: user.kiroroku) }

  before do
    post login_path, params: {
      email: user.email,
      password: "testpassword12345"
    }
  end

  describe "GET /crossroads/new" do
    it "岐路カードの新規登録画面が表示される" do
      get new_crossroad_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /crossroads" do
    it "正常な入力で岐路カードを登録できる" do
      expect {
        post crossroads_path, params: {
          crossroad: attributes_for(:crossroad)
        }
      }.to change { user.kiroroku.crossroads.count }.by(1)

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
    end

    it "不正な入力では岐路カードを登録できない" do
      expect {
        post crossroads_path, params: {
          crossroad: attributes_for(:crossroad, choice_a: "")
        }
      }.not_to change(Crossroad, :count)

      expect(response).to have_http_status(422)
    end
  end

  describe "GET /crossroads/:id" do
    it "岐路カードの詳細画面が表示される" do
      get crossroad_path(crossroad)

      expect(response).to have_http_status(:ok)
    end

    it "岐路カードの登録内容が表示される" do
      crossroad.update!(detail: "人生の選択についての詳細文章")

      get crossroad_path(crossroad)

      expect(response.body).to include("岐路カード詳細")
      expect(response.body).to include("#{crossroad.year}年（#{crossroad.age}歳）")
      expect(response.body).to include(crossroad.choice_a)
      expect(response.body).to include(crossroad.choice_b)
      expect(response.body).to include(crossroad.detail)
    end

    it "詳細文章が未入力の場合は案内文が表示される" do
      crossroad.update!(detail: nil)

      get crossroad_path(crossroad)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("詳細はまだ入力されていません。")
    end

    it "本人は非公開の岐路カードの詳細を閲覧できる" do
      crossroad.update!(publication_status: :unpublished)

      get crossroad_path(crossroad)

      expect(response).to have_http_status(:ok)
      expect(response.body).to match(/>\s*非公開\s*<\/span>/)
    end

    it "本人は公開の岐路カードの詳細を閲覧できる" do
      crossroad.update!(publication_status: :published)

      get crossroad_path(crossroad)

      expect(response).to have_http_status(:ok)
      expect(response.body).to match(/>\s*公開\s*<\/span>/)
    end

    it "岐路カードの編集画面へのリンクが表示される" do
      get crossroad_path(crossroad)

      expect(response.body).to include("href=\"#{edit_crossroad_path(crossroad)}\"")
    end
  end

  describe "GET /crossroads/:id/edit" do
    it "岐路カードの編集画面が表示される" do
      get edit_crossroad_path(crossroad)

      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /crossroads/:id" do
    it "岐路カードを更新できる" do
      patch crossroad_path(crossroad), params: {
        crossroad: { choice_a: "更新後の選択肢" }
      }

      expect(crossroad.reload.choice_a).to eq("更新後の選択肢")
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
    end

    it "不正な入力では岐路カードを更新できない" do
      original_choice = crossroad.choice_a

      patch crossroad_path(crossroad), params: {
        crossroad: { choice_a: "" }
      }

      expect(crossroad.reload.choice_a).to eq(original_choice)
      expect(response).to have_http_status(422)
    end
  end

  describe "DELETE /crossroads/:id" do
    it "岐路カードを削除できる" do
      crossroad

      expect {
        delete crossroad_path(crossroad)
      }.to change(Crossroad, :count).by(-1)

      expect(Crossroad.exists?(crossroad.id)).to be(false)
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
    end
  end

  describe "岐路カードの公開設定" do
    it "非公開から公開に変更できる" do
      crossroad.update!(publication_status: :unpublished)

      patch crossroad_path(crossroad), params: {
        crossroad: { publication_status: "published" }
      }

      expect(crossroad.reload).to be_published
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
    end

    it "公開から非公開に変更できる" do
      crossroad.update!(publication_status: :published)

      patch crossroad_path(crossroad), params: {
        crossroad: { publication_status: "unpublished" }
      }

      expect(crossroad.reload).to be_unpublished
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
    end

    it "不正な公開状態では更新できない" do
      crossroad.update!(publication_status: :unpublished)

      patch crossroad_path(crossroad), params: {
        crossroad: { publication_status: "invalid" }
      }

      expect(crossroad.reload).to be_unpublished
      expect(response).to have_http_status(422)
    end

    it "カードの公開状態を変更しても岐路録全体の公開状態は変わらない" do
      user.kiroroku.update!(publication_status: :unpublished)
      crossroad.update!(publication_status: :unpublished)

      patch crossroad_path(crossroad), params: {
        crossroad: { publication_status: "published" }
      }

      expect(crossroad.reload).to be_published
      expect(user.kiroroku.reload).to be_unpublished
      expect(response).to have_http_status(:see_other)
    end
  end
end
