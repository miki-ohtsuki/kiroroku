require "rails_helper"

RSpec.describe "KirorokuShares", type: :request do
  let(:user) { create(:user) }

  before do
    post login_path, params: {
      email: user.email,
      password: "testpassword12345"
    }
  end

  describe "GET /mypage/share" do
    it "岐路録共有画面が表示される" do
      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("岐路録共有")
    end

    it "ログイン中のユーザー名とサイドメニューが表示される" do
      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(user.name)
      expect(response.body).to include("岐路カード一覧")
      expect(response.body).to include("岐路録全体設定")
      expect(response.body).to include("会員情報設定")
    end
  end
end
