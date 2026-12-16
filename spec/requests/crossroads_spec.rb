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
end
