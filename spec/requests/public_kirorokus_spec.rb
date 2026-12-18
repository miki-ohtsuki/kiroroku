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
end
