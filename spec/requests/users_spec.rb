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

    it "確認用パスワードが空欄の場合は会員登録できない" do
      expect {
        post users_path, params: {
          user: attributes_for(:user, password_confirmation: "")
        }
      }.not_to change(User, :count)

      expect(response).to have_http_status(422)
    end

    it "パスワードと確認欄が一致しない場合は会員登録できない" do
      expect {
        post users_path, params: {
          user: attributes_for(:user, password_confirmation: "differentpassword")
        }
      }.not_to change(User, :count)

      expect(response).to have_http_status(422)
    end
  end

  describe "会員情報設定" do
    let(:user) { create(:user) }

    before do
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }
    end

    describe "GET /profile/edit" do
      it "会員情報設定画面が表示される" do
        get edit_profile_path

        expect(response).to have_http_status(:ok)
      end
    end

    describe "PATCH /profile" do
      it "名前を更新できる" do
        patch profile_path, params: {
          user: { name: "変更後の名前" }
        }

        expect(user.reload.name).to eq("変更後の名前")
        expect(response).to have_http_status(:see_other)
        expect(response).to redirect_to(mypage_path)
      end

      it "不正な入力では名前を更新できない" do
        original_name = user.name

        patch profile_path, params: {
          user: { name: "" }
        }

        expect(user.reload.name).to eq(original_name)
        expect(response).to have_http_status(422)
      end
    end
  end
end
