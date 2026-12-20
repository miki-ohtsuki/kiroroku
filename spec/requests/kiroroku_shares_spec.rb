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

    it "共有URLとプレビューの表示領域が表示される" do
      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("共有URL")
      expect(response.body).to include("プレビュー")
    end

    it "岐路録が非公開の場合は案内メッセージが表示される" do
      user.kiroroku.update!(publication_status: :unpublished)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("現在、あなたの岐路録は非公開です。")
      expect(response.body).to include("共有するには、サイドメニューの「岐路録全体設定」から公開状態に変更してください。")
    end

    it "岐路録が公開の場合は非公開時の案内メッセージが表示されない" do
      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("現在、あなたの岐路録は非公開です。")
    end

    it "他のユーザーではなく本人の岐路録の公開状態で判定される" do
      other_user = create(:user)
      other_user.kiroroku.update!(publication_status: :published)
      user.kiroroku.update!(publication_status: :unpublished)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("現在、あなたの岐路録は非公開です。")
    end
  end
end
