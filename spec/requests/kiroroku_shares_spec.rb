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

    it "岐路録が公開の場合は共有URLが表示される" do
      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(
        public_kiroroku_url(share_token: user.kiroroku.share_token)
      )
    end

    it "岐路録が非公開の場合も共有URLが表示される" do
      user.kiroroku.update!(publication_status: :unpublished)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(
        public_kiroroku_url(share_token: user.kiroroku.share_token)
      )
    end

    it "他のユーザーではなく本人の共有URLが表示される" do
      other_user = create(:user)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(
        public_kiroroku_url(share_token: user.kiroroku.share_token)
      )
      expect(response.body).not_to include(
        public_kiroroku_url(share_token: other_user.kiroroku.share_token)
      )
    end

    it "共有URLの入力欄が読み取り専用で表示される" do
      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      expect(html.at_css("input#share_url[readonly]")).to be_present
    end

    it "公開状態を切り替えても共有URLが変わらない" do
      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      original_url = Nokogiri::HTML(response.body).at_css("input#share_url")["value"]

      user.kiroroku.update!(publication_status: :unpublished)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(Nokogiri::HTML(response.body).at_css("input#share_url")["value"]).to eq(original_url)

      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(Nokogiri::HTML(response.body).at_css("input#share_url")["value"]).to eq(original_url)
    end

    it "共有URLに関する補足説明が表示される" do
      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("共有URLを知っている方は、公開設定された岐路カードを閲覧できます。")
      expect(response.body).to include("岐路録全体を非公開にすると閲覧できなくなります。")
      expect(response.body).to include("再公開しても共有URLは変わりません。")
    end

    it "岐路録が公開の場合はコピーボタンが有効で表示される" do
      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      button = html.at_css('button[data-action="click->clipboard#copy"]')

      expect(button).to be_present
      expect(button.text.strip).to eq("コピー")
      expect(button["disabled"]).to be_nil
    end

    it "岐路録が非公開の場合はコピーボタンが無効で表示される" do
      user.kiroroku.update!(publication_status: :unpublished)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      button = html.at_css('button[data-action="click->clipboard#copy"]')

      expect(button).to be_present
      expect(button.text.strip).to eq("コピー")
      expect(button.key?("disabled")).to be true
    end

    it "公開カードが0枚でも岐路録が公開の場合はコピーボタンが有効で表示される" do
      user.kiroroku.update!(publication_status: :published)

      expect(user.kiroroku.crossroads.published.count).to eq(0)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      button = html.at_css('button[data-action="click->clipboard#copy"]')

      expect(button).to be_present
      expect(button["disabled"]).to be_nil
    end

    it "公開状態の切り替えに応じてコピーボタンの有効・無効が変わる" do
      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      button = Nokogiri::HTML(response.body).at_css('button[data-action="click->clipboard#copy"]')
      expect(button["disabled"]).to be_nil

      user.kiroroku.update!(publication_status: :unpublished)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      button = Nokogiri::HTML(response.body).at_css('button[data-action="click->clipboard#copy"]')
      expect(button.key?("disabled")).to be true

      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      button = Nokogiri::HTML(response.body).at_css('button[data-action="click->clipboard#copy"]')
      expect(button["disabled"]).to be_nil
    end

    it "共有URLのコピー機能に必要なStimulusの属性が設定されている" do
      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      section = html.at_css('section[data-controller="clipboard"]')

      expect(section).to be_present
      expect(section.at_css('input#share_url[data-clipboard-target="source"]')).to be_present
      expect(section.at_css('button[data-action="click->clipboard#copy"]')).to be_present
    end

    it "コピー結果のメッセージ表示領域が初期状態では空で表示される" do
      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      section = html.at_css('section[data-controller="clipboard"]')
      message = section.at_css('p[data-clipboard-target="message"][role="status"]')

      expect(message).to be_present
      expect(message.text.strip).to be_empty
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
