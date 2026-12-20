require "rails_helper"

RSpec.describe "Mypages", type: :request do
  let(:user) { create(:user) }

  before do
    post login_path, params: {
      email: user.email,
      password: "testpassword12345"
    }
  end

  describe "GET /mypage" do
    it "自分の岐路カードが表示される" do
      crossroad = create(:crossroad, kiroroku: user.kiroroku)

      get mypage_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(crossroad.choice_a)
      expect(response.body).to include(crossroad.choice_b)
    end

    it "岐路カードの詳細画面へのリンクが表示される" do
      crossroad = create(:crossroad, kiroroku: user.kiroroku)

      get mypage_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("href=\"#{crossroad_path(crossroad)}\"")
    end

    it "岐路録共有画面へのリンクが表示される" do
      get mypage_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("href=\"#{kiroroku_share_path}\"")
    end

    it "岐路カードが西暦の昇順で表示される" do
      create(:crossroad, kiroroku: user.kiroroku,
             year: 2020, choice_a: "新しい年の選択肢")
      create(:crossroad, kiroroku: user.kiroroku,
             year: 2010, choice_a: "古い年の選択肢")

      get mypage_path

      expect(response.body).to match(/古い年の選択肢.*新しい年の選択肢/m)
    end

    it "同じ西暦の岐路カードはIDの昇順で表示される" do
      create(:crossroad, kiroroku: user.kiroroku,
             year: 2020, choice_a: "最初に登録した選択肢")
      create(:crossroad, kiroroku: user.kiroroku,
             year: 2020, choice_a: "後から登録した選択肢")

      get mypage_path

      expect(response.body).to match(/最初に登録した選択肢.*後から登録した選択肢/m)
    end

    it "他のユーザーの岐路カードは表示されない" do
      other_user = create(:user)
      other_crossroad = create(:crossroad,
                               kiroroku: other_user.kiroroku,
                               choice_a: "他のユーザー専用の選択肢")

      get mypage_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(other_crossroad.choice_a)
    end
  end
end
