require "rails_helper"

RSpec.describe "StaticPages", type: :request do
  let(:user) { create(:user) }

  describe "GET /privacy_policy" do
    it "未ログイン状態でもプライバシーポリシーが表示される" do
      get privacy_policy_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("プライバシーポリシー")
    end
  end

  describe "GET /terms_of_service" do
    it "未ログイン状態でも利用規約が表示される" do
      get terms_of_service_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("利用規約")
    end

    it "利用規約内にプライバシーポリシーへのリンクが表示される" do
      get terms_of_service_path

      expect(response).to have_http_status(:ok)

      document = Nokogiri::HTML(response.body)
      expect(document.at_css("section a[href='#{privacy_policy_path}']")).to be_present
    end
  end

  describe "ログイン状態での閲覧" do
    before do
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }
    end

    it "プライバシーポリシーが表示される" do
      get privacy_policy_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("プライバシーポリシー")
    end

    it "利用規約が表示される" do
      get terms_of_service_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("利用規約")
    end
  end

  describe "共通フッター" do
    it "プライバシーポリシーと利用規約へのリンクが表示される" do
      get root_path

      expect(response).to have_http_status(:ok)

      document = Nokogiri::HTML(response.body)
      expect(document.at_css("footer a[href='#{privacy_policy_path}']")).to be_present
      expect(document.at_css("footer a[href='#{terms_of_service_path}']")).to be_present
    end
  end
end
