require "rails_helper"

RSpec.describe "UserSessions", type: :request do
  let(:user) { create(:user) }

  describe "GET /login" do
    it "ログイン画面が表示される" do
      get login_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /login" do
    it "正しいメールアドレスとパスワードでログインできる" do
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }

      expect(response).to redirect_to(mypage_path)

      get mypage_path

      expect(response).to have_http_status(:ok)
    end

    it "誤ったパスワードではログインできない" do
      post login_path, params: {
        email: user.email,
        password: "wrongpassword"
      }

      expect(response).to have_http_status(422)

      get mypage_path

      expect(response).to redirect_to(login_path)
    end

    it "未登録のメールアドレスではログインできない" do
      post login_path, params: {
        email: "unknown@example.com",
        password: "testpassword12345"
      }

      expect(response).to have_http_status(422)
    end
  end

  describe "DELETE /logout" do
    it "ログアウトできる" do
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }

      expect(response).to redirect_to(mypage_path)

      delete logout_path

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(root_path)

      get mypage_path

      expect(response).to redirect_to(login_path)
    end
  end
end
