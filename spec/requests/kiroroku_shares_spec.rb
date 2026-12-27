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

    it "岐路録が公開の場合は共有URLとプレビューの表示領域が表示される" do
      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("共有URL")
      expect(response.body).to include("プレビュー")
    end

    it "岐路録の初期状態は非公開でプレビューが表示されない" do
      expect(user.kiroroku).to be_unpublished

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("共有URL")
      expect(response.body).not_to include("プレビュー")
    end

    it "岐路録が公開の場合は共有URLが表示される" do
      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(
        public_kiroroku_url(share_token: user.kiroroku.share_token)
      )
    end

    it "本人の公開状態の岐路カードのみプレビューに表示される" do
      user.kiroroku.update!(publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        choice_a: "本人の公開カード",
        publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        choice_a: "本人の非公開カード",
        publication_status: :unpublished)

      other_user = create(:user)
      other_user.kiroroku.update!(publication_status: :published)

      create(:crossroad,
        kiroroku: other_user.kiroroku,
        choice_a: "他人の公開カード",
        publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("本人の公開カード")
      expect(response.body).not_to include("本人の非公開カード")
      expect(response.body).not_to include("他人の公開カード")
    end

    it "公開状態の岐路カードが西暦の昇順で表示される" do
      user.kiroroku.update!(publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        year: 2026,
        age: 36,
        publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        year: 2005,
        age: 15,
        publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        year: 2015,
        age: 25,
        publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      years = html.css("h2").map { |heading| heading.text.strip }

      expect(years.grep(/\A\d+年/)).to eq([
        "2005年（15歳）",
        "2015年（25歳）",
        "2026年（36歳）"
      ])
    end

    it "同じ西暦の公開岐路カードはIDの昇順で表示される" do
      user.kiroroku.update!(publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        year: 2020,
        choice_a: "最初に登録したカード",
        publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        year: 2020,
        choice_a: "次に登録したカード",
        publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      first_position = response.body.index("最初に登録したカード")
      second_position = response.body.index("次に登録したカード")

      expect(first_position).not_to be_nil
      expect(second_position).not_to be_nil
      expect(first_position).to be < second_position
    end

    it "プレビューに本人のプロフィール・タイトル・説明文が表示される" do
      user.kiroroku.update!(
        publication_status: :published,
        title: "私の人生の岐路録",
        description: "人生の選択を記録しています。"
      )

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      preview = html.css("section").find do |section|
        section.at_css("h2")&.text&.strip == "プレビュー"
      end

      expect(preview).to be_present
      expect(preview.text).to include(user.name)
      expect(preview.text.gsub(/\s+/, "")).to include("プロフィール画像（準備中）")
      expect(preview.text).to include("私の人生の岐路録")
      expect(preview.text).to include("人生の選択を記録しています。")
    end

    it "プレビューに選択肢A・Bと選んだ道の赤い楕円が表示される" do
      user.kiroroku.update!(publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        choice_a: "今の仕事を続ける",
        choice_b: "エンジニアを目指す",
        selected_choice: :b,
        publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      ellipse = html.at_css('svg path[stroke="#ff321c"]')

      expect(response.body).to include("今の仕事を続ける")
      expect(response.body).to include("エンジニアを目指す")
      expect(ellipse).to be_present
      expect(ellipse.parent.parent.text.strip).to eq("エンジニアを目指す")
      expect(html.css('svg path[stroke="#ff321c"]').size).to eq(1)
    end

    it "公開カードが0枚の場合はプレビューに案内が表示される" do
      user.kiroroku.update!(publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        choice_a: "非公開の岐路カード",
        publication_status: :unpublished)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("プレビュー")
      expect(response.body).to include("公開されている岐路カードはありません。")
      expect(response.body).not_to include("非公開の岐路カード")
      expect(response.body).not_to include("詳細を見る")
    end

    it "プレビュー内の詳細ボタンが無効で詳細画面へのリンクが存在しない" do
      user.kiroroku.update!(publication_status: :published)

      crossroad = create(:crossroad,
        kiroroku: user.kiroroku,
        publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      button = html.css("button").find do |element|
        element.text.strip == "詳細を見る ＞"
      end

      expect(button).to be_present
      expect(button.key?("disabled")).to be true

      detail_path = public_crossroad_path(
        share_token: user.kiroroku.share_token,
        id: crossroad.id
      )

      expect(html.at_css("a[href='#{detail_path}']")).to be_nil
    end

    it "公開カードが存在しても岐路録全体が非公開の場合はプレビューが表示されない" do
      user.kiroroku.update!(
        publication_status: :unpublished,
        title: "非公開の岐路録タイトル",
        description: "非公開の岐路録説明文"
      )

      create(:crossroad,
        kiroroku: user.kiroroku,
        choice_a: "海外留学に挑戦する",
        publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("共有URL")
      expect(response.body).not_to include("プレビュー")
      expect(response.body).not_to include("非公開の岐路録タイトル")
      expect(response.body).not_to include("非公開の岐路録説明文")
      expect(response.body).not_to include("海外留学に挑戦する")
    end

    it "岐路録全体の公開状態の切り替えに応じてプレビューの表示が変わる" do
      user.kiroroku.update!(publication_status: :published)

      create(:crossroad,
        kiroroku: user.kiroroku,
        choice_a: "人生の新しい選択",
        publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("プレビュー")
      expect(response.body).to include("人生の新しい選択")

      user.kiroroku.update!(publication_status: :unpublished)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("プレビュー")
      expect(response.body).not_to include("人生の新しい選択")

      user.kiroroku.update!(publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("プレビュー")
      expect(response.body).to include("人生の新しい選択")
    end

    it "公開一覧ページとプレビューの表示内容が一致する" do
      user.kiroroku.update!(
        publication_status: :published,
        title: "私の人生の岐路録",
        description: "人生の選択を記録しています。"
      )

      create(:crossroad,
        kiroroku: user.kiroroku,
        year: 2020,
        age: 30,
        choice_a: "今の仕事を続ける",
        choice_b: "新しい仕事に挑戦する",
        selected_choice: :b,
        publication_status: :published)

      get kiroroku_share_path

      expect(response).to have_http_status(:ok)

      preview_html = Nokogiri::HTML(response.body)
      preview = preview_html.css("section").find do |section|
        section.at_css("h2")&.text&.strip == "プレビュー"
      end

      expect(preview).to be_present

      get public_kiroroku_path(
        share_token: user.kiroroku.share_token
      )

      expect(response).to have_http_status(:ok)

      public_html = Nokogiri::HTML(response.body)

      expected_texts = [
        user.name,
        "プロフィール画像（準備中）",
        "私の人生の岐路録",
        "人生の選択を記録しています。",
        "2020年（30歳）",
        "今の仕事を続ける",
        "新しい仕事に挑戦する"
      ]

      expected_texts.each do |text|
        expect(preview.text.gsub(/\s+/, "")).to include(text.gsub(/\s+/, ""))
        expect(public_html.text.gsub(/\s+/, "")).to include(text.gsub(/\s+/, ""))
      end

      expect(preview.at_css('svg path[stroke="#ff321c"]')).to be_present
      expect(public_html.at_css('svg path[stroke="#ff321c"]')).to be_present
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
