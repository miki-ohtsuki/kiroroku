require "rails_helper"

RSpec.describe "Users", type: :request do
  describe "GET /users/new" do
    it "会員新規登録画面が表示される" do
      get new_user_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /users" do
    it "正常な入力で会員登録できる" do
      expect {
        post users_path, params: { user: attributes_for(:user) }
      }.to change(User, :count).by(1)
        .and change(Kiroroku, :count).by(1)

      expect(response).to redirect_to(login_path)
    end

    it "不正な入力では会員登録できない" do
      expect {
        post users_path, params: { user: attributes_for(:user, name: "") }
      }.not_to change(User, :count)

      expect(response).to have_http_status(422)
    end
  end
end
