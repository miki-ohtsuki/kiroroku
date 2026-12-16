require "rails_helper"

RSpec.describe "Kirorokus", type: :request do
  let(:user) { create(:user) }
  let(:kiroroku) { user.kiroroku }

  before do
    post login_path, params: {
      email: user.email,
      password: "testpassword12345"
    }
  end

  describe "GET /kiroroku/edit" do
    it "岐路録全体設定画面が表示される" do
      get edit_kiroroku_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /kiroroku" do
    it "タイトルと説明文を更新できる" do
      patch kiroroku_path, params: {
        kiroroku: {
          title: "私の人生の岐路録",
          description: "人生の選択を記録しています"
        }
      }

      expect(kiroroku.reload.title).to eq("私の人生の岐路録")
      expect(kiroroku.description).to eq("人生の選択を記録しています")
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
    end

    it "タイトルが30文字を超える場合は更新できない" do
      original_title = kiroroku.title

      patch kiroroku_path, params: {
        kiroroku: { title: "あ" * 31 }
      }

      expect(kiroroku.reload.title).to eq(original_title)
      expect(response).to have_http_status(422)
    end

    it "説明文が100文字を超える場合は更新できない" do
      original_description = kiroroku.description

      patch kiroroku_path, params: {
        kiroroku: { description: "あ" * 101 }
      }

      expect(kiroroku.reload.description).to eq(original_description)
      expect(response).to have_http_status(422)
    end

    it "非公開から公開に変更できる" do
      kiroroku.update!(publication_status: :unpublished)

      patch kiroroku_path, params: {
        kiroroku: { publication_status: "published" }
      }

      expect(kiroroku.reload).to be_published
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
    end

    it "公開から非公開に変更できる" do
      kiroroku.update!(publication_status: :published)

      patch kiroroku_path, params: {
        kiroroku: { publication_status: "unpublished" }
      }

      expect(kiroroku.reload).to be_unpublished
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(mypage_path)
    end
  end
end
