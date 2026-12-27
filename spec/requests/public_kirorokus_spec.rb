require "rails_helper"

RSpec.describe "PublicKirorokus", type: :request do
  let(:user) { create(:user) }
  let(:kiroroku) { user.kiroroku }

  describe "GET /share/:share_token" do
    it "未ログインでも公開状態の岐路録を閲覧できる" do
      kiroroku.update!(
        publication_status: :published,
        title: "公開テスト用の岐路録",
        description: "公開テスト用の説明文"
      )

      get public_kiroroku_path(share_token: kiroroku.share_token)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(kiroroku.title)
      expect(response.body).to include(kiroroku.description)

      # 岐路録の所有者のプロフィール情報が表示される
      expect(response.body).to include(user.name)
      expect(Nokogiri::HTML(response.body).text.gsub(/\s+/, "")).to include("プロフィール画像（準備中）")

      # 未ログイン時のヘッダーが表示される
      expect(response.body).to include("ログイン")
      expect(response.body).to include("新規登録")
      expect(response.body).not_to include("マイページ")
      expect(response.body).not_to include("ログアウト")
    end

    it "タイトルのみ入力されている場合はタイトルだけ表示される" do
      # 準備：タイトルのみ入力した公開岐路録を用意する
      kiroroku.update!(
        publication_status: :published,
        title: "私の人生の岐路録",
        description: nil
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：タイトルが表示され、説明文の要素は生成されない
      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      expect(html.at_css("h1").text.strip).to eq(kiroroku.title)
      expect(html.at_css("p.whitespace-pre-wrap")).to be_nil
    end

    it "説明文のみ入力されている場合は説明文だけ表示される" do
      # 準備：説明文のみ入力した公開岐路録を用意する
      kiroroku.update!(
        publication_status: :published,
        title: nil,
        description: "私の人生の選択を紹介します。"
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：説明文が表示され、タイトルの要素は生成されない
      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      expect(html.at_css("h1")).to be_nil
      expect(html.at_css("p.whitespace-pre-wrap").text.strip).to eq(kiroroku.description)
    end

    it "タイトルと説明文が両方未入力の場合は表示領域が生成されない" do
      # 準備：タイトルと説明文が未入力の公開岐路録を用意する
      kiroroku.update!(
        publication_status: :published,
        title: nil,
        description: nil
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：タイトルと説明文の表示要素が生成されない
      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      expect(html.at_css("h1")).to be_nil
      expect(html.at_css("p.whitespace-pre-wrap")).to be_nil
      expect(html.at_css("div.px-8.py-8 > div.mb-8")).to be_nil
    end

    it "岐路録全体が非公開の場合は公開カードがあっても閲覧できない" do
      kiroroku.update!(
        publication_status: :unpublished,
        title: "非公開の岐路録"
      )

      crossroad = create(:crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        choice_a: "非公開の岐路録に属するカード"
      )

      get public_kiroroku_path(share_token: kiroroku.share_token)

      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include(kiroroku.title)
      expect(response.body).not_to include(crossroad.choice_a)

      # 404レスポンスでもプライバシー対策が維持されることを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "存在しない共有トークンでは閲覧できない" do
      get public_kiroroku_path(share_token: "invalid-test-token")

      expect(response).to have_http_status(:not_found)

      # 404レスポンスでもプライバシー対策が維持されることを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "公開状態の岐路カードのみ表示される" do
      # 準備：岐路録全体を公開にする
      kiroroku.update!(publication_status: :published)

      # 公開カードを作成する
      published_crossroad = create(:crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        choice_a: "公開カードの選択肢"
      )

      # 非公開カードを作成する
      unpublished_crossroad = create(:crossroad,
        kiroroku: kiroroku,
        publication_status: :unpublished,
        choice_a: "非公開カードの選択肢"
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：公開カードのみ表示されることを確認する
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(published_crossroad.choice_a)
      expect(response.body).not_to include(unpublished_crossroad.choice_a)
    end

    it "選択肢Aを選んだ場合はAだけが赤い楕円で囲まれる" do
      # 準備：選択肢Aを選んだ公開カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(:crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        choice_a: "今の仕事を続ける",
        choice_b: "新しい仕事に挑戦する",
        selected_choice: :a
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：両方の選択肢が表示される
      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      choices = html.css("div.relative.flex-1.rounded-full")

      expect(choices.size).to eq(2)
      expect(choices[0].text.strip).to eq(crossroad.choice_a)
      expect(choices[1].text.strip).to eq(crossroad.choice_b)

      # 選択肢Aだけに赤い楕円が表示される
      expect(choices[0].at_css('svg path[stroke="#ff321c"]')).not_to be_nil
      expect(choices[1].at_css("svg")).to be_nil
    end

    it "選択肢Bを選んだ場合はBだけが赤い楕円で囲まれる" do
      # 準備：選択肢Bを選んだ公開カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(:crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        choice_a: "今の仕事を続ける",
        choice_b: "新しい仕事に挑戦する",
        selected_choice: :b
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：両方の選択肢が表示される
      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      choices = html.css("div.relative.flex-1.rounded-full")

      expect(choices.size).to eq(2)
      expect(choices[0].text.strip).to eq(crossroad.choice_a)
      expect(choices[1].text.strip).to eq(crossroad.choice_b)

      # 選択肢Bだけに赤い楕円が表示される
      expect(choices[0].at_css("svg")).to be_nil
      expect(choices[1].at_css('svg path[stroke="#ff321c"]')).not_to be_nil
    end

    it "公開カードごとに正しい詳細リンクが表示される" do
      # 準備：岐路録全体を公開にする
      kiroroku.update!(publication_status: :published)

      # 公開カードを2枚作成する
      crossroads = create_list(:crossroad, 2,
        kiroroku: kiroroku,
        publication_status: :published
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：公開カードの枚数と詳細リンクの数が一致する
      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)
      links = html.css("a").select { |link| link.text.strip == "詳細を見る ＞" }

      expect(links.size).to eq(2)

      # 各カードの詳細リンクが正しいURLを指していることを確認する
      crossroads.each do |crossroad|
        path = public_crossroad_path(
          share_token: kiroroku.share_token,
          id: crossroad.id
        )

        expect(links.count { |link| link["href"] == path }).to eq(1)
      end
    end

    it "所有者本人でも公開ページに管理用ボタンや公開状態バッジは表示されない" do
      # 準備：公開状態の岐路録と岐路カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(:crossroad,
        kiroroku: kiroroku,
        publication_status: :published
      )

      # 岐路録の所有者本人でログインする
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：公開ページが正常に表示される
      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)

      # 本人専用の操作リンクが表示されない
      expect(html.at_css("a[href='#{new_crossroad_path}']")).to be_nil
      expect(html.at_css("a[href='#{edit_crossroad_path(crossroad)}']")).to be_nil
      expect(response.body).not_to include("削除する")

      # 公開・非公開バッジが表示されない
      badges = html.css("span.rounded-full").map { |badge| badge.text.strip }

      expect(badges).not_to include("公開")
      expect(badges).not_to include("非公開")
    end

    it "別のログイン済みユーザーが閲覧しても所有者のプロフィールが表示される" do
      # 準備：岐路録の所有者と閲覧者を用意する
      user.update!(name: "岐路録の所有者")
      kiroroku.update!(publication_status: :published)

      other_user = create(:user, name: "閲覧中のユーザー")

      # 閲覧者としてログインする
      post login_path, params: {
        email: other_user.email,
        password: "testpassword12345"
      }

      # 実行：所有者の共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：所有者のプロフィールが表示される
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(user.name)
      expect(response.body).not_to include(other_user.name)
      expect(Nokogiri::HTML(response.body).text.gsub(/\s+/, "")).to include("プロフィール画像（準備中）")

      # ログイン済みユーザー向けのヘッダーが表示される
      html = Nokogiri::HTML(response.body)

      expect(html.at_css("header a[href='#{mypage_path}']").text.strip).to eq("マイページ")
      expect(html.at_css("header a[href='#{login_path}']")).to be_nil
      expect(html.at_css("header a[href='#{new_user_path}']")).to be_nil
      expect(html.at_css("header form[action='#{logout_path}']")).to be_nil
    end

    it "公開カードが0枚でも公開状態の岐路録を閲覧できる" do
      # 準備：岐路録全体を公開にする
      kiroroku.update!(
        publication_status: :published,
        title: "公開カードが0枚の岐路録"
      )

      # 非公開カードのみ作成する
      crossroad = create(:crossroad,
        kiroroku: kiroroku,
        publication_status: :unpublished,
        choice_a: "閲覧できない選択肢"
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：岐路録は閲覧できるが非公開カードは表示されない
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(kiroroku.title)
      expect(response.body).not_to include(crossroad.choice_a)

      # 公開カードが0枚の場合の案内文が表示される
      expect(response.body).to include("公開されている岐路カードはありません。")
    end

    it "公開カードが西暦の昇順で表示される" do
      # 準備：岐路録全体を公開にする
      kiroroku.update!(publication_status: :published)

      # 新しい年代のカードを先に登録する
      newer_crossroad = create(:crossroad,
        kiroroku: kiroroku,
        year: 2020,
        age: 30,
        publication_status: :published,
        choice_a: "2020年の選択肢"
      )

      # 古い年代のカードを後から登録する
      older_crossroad = create(:crossroad,
        kiroroku: kiroroku,
        year: 2010,
        age: 20,
        publication_status: :published,
        choice_a: "2010年の選択肢"
      )

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：古い年代のカードが先に表示される
      expect(response).to have_http_status(:ok)

      # 西暦と年齢が正しく表示されることを確認する
      expect(response.body).to include("2010年（20歳）")
      expect(response.body).to include("2020年（30歳）")

      expect(response.body).to include(older_crossroad.choice_a)
      expect(response.body).to include(newer_crossroad.choice_a)
      expect(response.body.index(older_crossroad.choice_a)).to be < response.body.index(newer_crossroad.choice_a)
    end

    it "公開ページに検索エンジン登録抑制とキャッシュ対策が設定されている" do
      # 準備：岐路録全体を公開にする
      kiroroku.update!(publication_status: :published)

      # 実行：共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：ステータスコードとレスポンスヘッダーを確認する
      expect(response).to have_http_status(:ok)
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "他のユーザーの公開カードは表示されない" do
      # 準備：対象の岐路録と公開カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(:crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        choice_a: "対象ユーザーの選択肢"
      )

      # 他のユーザーの岐路録と公開カードを用意する
      other_user = create(:user)
      other_kiroroku = other_user.kiroroku
      other_kiroroku.update!(publication_status: :published)

      other_crossroad = create(:crossroad,
        kiroroku: other_kiroroku,
        publication_status: :published,
        choice_a: "他のユーザーの選択肢"
      )

      # 実行：対象の岐路録の共有URLにアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      # 検証：対象の岐路録の公開カードのみ表示される
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(crossroad.choice_a)
      expect(response.body).not_to include(other_crossroad.choice_a)
    end

    it "非公開と存在しない共有トークンで同じ404画面を返す" do
      # 準備：岐路録全体を非公開にする
      kiroroku.update!(publication_status: :unpublished)

      # 非公開の岐路録にアクセスする
      get public_kiroroku_path(share_token: kiroroku.share_token)

      expect(response).to have_http_status(:not_found)
      unpublished_body = response.body

      # 存在しない共有トークンにアクセスする
      get public_kiroroku_path(share_token: "invalid-test-token")

      # 2つのレスポンス本文が一致することを確認する
      expect(response).to have_http_status(:not_found)
      expect(response.body).to eq(unpublished_body)
    end

    it "公開状態を切り替えても同じ共有URLでアクセス制御される" do
      # 準備：岐路録全体を公開にする
      kiroroku.update!(
        publication_status: :published,
        title: "公開切り替えテスト"
      )

      # 共有URLのパスを変数に保存する
      path = public_kiroroku_path(share_token: kiroroku.share_token)

      # 公開時は閲覧できる
      get path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(kiroroku.title)

      # 非公開に変更すると同じURLでも閲覧できない
      kiroroku.update!(publication_status: :unpublished)

      get path

      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include(kiroroku.title)

      # 再公開すると同じURLで再び閲覧できる
      kiroroku.update!(publication_status: :published)

      get path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(kiroroku.title)

      # 共有URLが変更されていないことを確認する
      expect(public_kiroroku_path(share_token: kiroroku.reload.share_token)).to eq(path)
    end
  end

  describe "GET /share/:share_token/crossroads/:id" do
    it "未ログインユーザーでも公開岐路カードの詳細を閲覧できる" do
      # 準備：岐路録全体と岐路カードを公開にする
      kiroroku.update!(publication_status: :published)
      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published
      )

      # 公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 正常に表示されることを確認する
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("岐路カード詳細")
      expect(response.body).to include("#{crossroad.year}年（#{crossroad.age}歳）")

      # プライバシー保護用のレスポンスヘッダーを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "岐路録全体が公開でも非公開の岐路カードの詳細は閲覧できない" do
      # 準備：岐路録全体を公開、岐路カードを非公開にする
      kiroroku.update!(publication_status: :published)
      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :unpublished
      )

      # 非公開の岐路カードの詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 404が返り、非公開カードの情報が表示されないことを確認する
      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include(crossroad.choice_a)
      expect(response.body).not_to include("岐路カード詳細")

      # 404レスポンスにもプライバシー保護が適用されることを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "岐路録全体が非公開の場合は公開岐路カードの詳細も閲覧できない" do
      # 準備：岐路録全体を非公開、岐路カードを公開にする
      kiroroku.update!(publication_status: :unpublished)
      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published
      )

      # 公開岐路カードの詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 404が返り、岐路カードの情報が表示されないことを確認する
      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include(crossroad.choice_a)
      expect(response.body).not_to include("岐路カード詳細")

      # プライバシー保護用のレスポンスヘッダーを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "岐路録全体と岐路カードがともに非公開の場合は閲覧できない" do
      # 準備：岐路録全体と岐路カードを非公開にする
      kiroroku.update!(publication_status: :unpublished)
      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :unpublished
      )

      # 非公開の岐路カードの詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 404が返り、岐路カードの情報が表示されないことを確認する
      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include(crossroad.choice_a)
      expect(response.body).not_to include("岐路カード詳細")

      # プライバシー保護用のレスポンスヘッダーを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "対象の岐路録に所属しない公開岐路カードの詳細は閲覧できない" do
      # 準備：対象の岐路録を公開にする
      kiroroku.update!(publication_status: :published)

      # 別のユーザーの岐路録と岐路カードを公開にする
      other_user = create(:user)
      other_kiroroku = other_user.kiroroku
      other_kiroroku.update!(publication_status: :published)
      other_crossroad = create(
        :crossroad,
        kiroroku: other_kiroroku,
        publication_status: :published
      )

      # 対象の共有トークンと別の岐路録のカードIDを指定する
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: other_crossroad.id
      )

      # 404が返り、所属外のカード情報が表示されないことを確認する
      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include(other_crossroad.choice_a)
      expect(response.body).not_to include("岐路カード詳細")

      # プライバシー保護用のレスポンスヘッダーを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "存在しない岐路カードIDでは詳細を閲覧できない" do
      # 準備：岐路録全体を公開にする
      kiroroku.update!(publication_status: :published)

      # 存在しない岐路カードIDを用意する
      nonexistent_id = Crossroad.maximum(:id).to_i + 1

      # 存在しない岐路カードの詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: nonexistent_id
      )

      # 404が返ることを確認する
      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include("岐路カード詳細")

      # プライバシー保護用のレスポンスヘッダーを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "存在しない共有トークンでは公開岐路カードの詳細を閲覧できない" do
      # 準備：公開状態の岐路録と岐路カードを用意する
      kiroroku.update!(publication_status: :published)
      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published
      )

      # 存在しない共有トークンと実在するカードIDを指定する
      get public_crossroad_path(
        share_token: "invalid-test-token",
        id: crossroad.id
      )

      # 404が返り、岐路カードの情報が表示されないことを確認する
      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include(crossroad.choice_a)
      expect(response.body).not_to include("岐路カード詳細")

      # プライバシー保護用のレスポンスヘッダーを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "所有者本人でも公開詳細ページでは非公開の岐路カードを閲覧できない" do
      # 準備：岐路録全体を公開、岐路カードを非公開にする
      kiroroku.update!(publication_status: :published)
      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :unpublished
      )

      # 岐路録の所有者本人でログインする
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }

      # ログインに成功したことを確認する
      expect(response).to redirect_to(mypage_path)

      # 非公開の岐路カードの公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 所有者本人でも404が返ることを確認する
      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include(crossroad.choice_a)
      expect(response.body).not_to include("岐路カード詳細")

      # プライバシー保護用のレスポンスヘッダーを確認する
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end

    it "公開詳細ページに公開一覧へ戻るリンクが表示される" do
      # 準備：岐路録全体と岐路カードを公開にする
      kiroroku.update!(publication_status: :published)
      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published
      )

      # 公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      expect(response).to have_http_status(:ok)

      # 公開一覧へ戻るリンクを取得する
      html = Nokogiri::HTML(response.body)
      link = html.css("a").find { |a| a.text.strip == "＜ 一覧に戻る" }

      # 正しい公開一覧URLを指していることを確認する
      expect(link).not_to be_nil
      expect(link["href"]).to eq(
        public_kiroroku_path(share_token: kiroroku.share_token)
      )
    end

    it "公開詳細ページに所有者のプロフィールが表示される" do
      # 準備：所有者の名前を設定し、岐路録全体を公開にする
      user.update!(name: "岐路録の所有者")
      kiroroku.update!(publication_status: :published)

      # 公開状態の岐路カードを作成する
      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published
      )

      # 実行：未ログイン状態で公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 検証：所有者の名前とプロフィール画像の案内が表示される
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("岐路録の所有者")
      expect(Nokogiri::HTML(response.body).text.gsub(/\s+/, "")).to include("プロフィール画像（準備中）")
    end

    it "公開詳細ページで選択肢Aを選んだ場合はAだけが赤い楕円で囲まれる" do
      # 準備：選択肢Aを選んだ公開カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        choice_a: "今の仕事を続ける",
        choice_b: "新しい仕事に挑戦する",
        selected_choice: :a
      )

      # 実行：公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      expect(response).to have_http_status(:ok)

      # 検証：選択肢A・Bが正しく表示される
      html = Nokogiri::HTML(response.body)
      choices = html.css("div.relative.flex-1.rounded-full")

      expect(choices.size).to eq(2)
      expect(choices[0].text.strip).to eq("今の仕事を続ける")
      expect(choices[1].text.strip).to eq("新しい仕事に挑戦する")

      # 選択肢Aだけに赤い楕円が表示される
      expect(choices[0].at_css('svg path[stroke="#ff321c"]')).not_to be_nil
      expect(choices[1].at_css("svg")).to be_nil
    end

    it "公開詳細ページで選択肢Bを選んだ場合はBだけが赤い楕円で囲まれる" do
      # 準備：選択肢Bを選んだ公開カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        choice_a: "今の仕事を続ける",
        choice_b: "新しい仕事に挑戦する",
        selected_choice: :b
      )

      # 実行：公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      expect(response).to have_http_status(:ok)

      # 検証：選択肢A・Bが正しく表示される
      html = Nokogiri::HTML(response.body)
      choices = html.css("div.relative.flex-1.rounded-full")

      expect(choices.size).to eq(2)
      expect(choices[0].text.strip).to eq("今の仕事を続ける")
      expect(choices[1].text.strip).to eq("新しい仕事に挑戦する")

      # 選択肢Bだけに赤い楕円が表示される
      expect(choices[0].at_css("svg")).to be_nil
      expect(choices[1].at_css('svg path[stroke="#ff321c"]')).not_to be_nil
    end

    it "公開詳細ページに入力された詳細文章が表示される" do
      # 準備：詳細文章が入力された公開カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        detail: "新しいことに挑戦したいと思ったため。"
      )

      # 実行：公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 検証：登録した詳細文章が正しく表示される
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(crossroad.detail)

      # 未入力時の案内文は表示されない
      expect(response.body).not_to include("詳細はまだ入力されていません。")
    end

    it "公開詳細ページで詳細文章が未入力の場合は案内文が表示される" do
      # 準備：詳細文章が未入力の公開カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published,
        detail: nil
      )

      # 実行：公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 検証：未入力時の案内文が表示される
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("詳細はまだ入力されていません。")

      # 詳細文章の表示要素は生成されない
      html = Nokogiri::HTML(response.body)
      expect(html.at_css("p.whitespace-pre-wrap")).to be_nil
    end

    it "所有者本人でも公開詳細ページに管理用ボタンや公開状態バッジは表示されない" do
      # 準備：公開状態の岐路録と岐路カードを用意する
      kiroroku.update!(publication_status: :published)

      crossroad = create(
        :crossroad,
        kiroroku: kiroroku,
        publication_status: :published
      )

      # 岐路録の所有者本人でログインする
      post login_path, params: {
        email: user.email,
        password: "testpassword12345"
      }

      # ログインに成功したことを確認する
      expect(response).to redirect_to(mypage_path)

      # 実行：公開詳細ページにアクセスする
      get public_crossroad_path(
        share_token: kiroroku.share_token,
        id: crossroad.id
      )

      # 検証：公開詳細ページが正常に表示される
      expect(response).to have_http_status(:ok)

      html = Nokogiri::HTML(response.body)

      # 本人専用の操作リンクが表示されない
      expect(html.at_css("a[href='#{new_crossroad_path}']")).to be_nil
      expect(html.at_css("a[href='#{edit_crossroad_path(crossroad)}']")).to be_nil
      expect(response.body).not_to include("削除する")

      # 公開・非公開バッジが表示されない
      badges = html.css("span.rounded-full").map { |badge| badge.text.strip }

      expect(badges).not_to include("公開")
      expect(badges).not_to include("非公開")
    end
  end
end
