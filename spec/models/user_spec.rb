require "rails_helper"

RSpec.describe User, type: :model do
  describe "バリデーション" do
    it "有効な属性があれば有効であること" do
      user = build(:user)
      expect(user).to be_valid
    end

    it "名前が空欄の場合は無効であること" do
      user = build(:user, name: "")
      expect(user).not_to be_valid
      expect(user.errors).to be_of_kind(:name, :blank)
    end

    it "名前が1文字の場合は有効であること" do
      user = build(:user, name: "あ")
      expect(user).to be_valid
    end

    it "名前が20文字の場合は有効であること" do
      user = build(:user, name: "あ" * 20)
      expect(user).to be_valid
    end

    it "名前が21文字の場合は無効であること" do
      user = build(:user, name: "あ" * 21)
      expect(user).not_to be_valid
      expect(user.errors).to be_of_kind(:name, :too_long)
    end

    it "メールアドレスが空欄の場合は無効であること" do
      user = build(:user, email: "")
      expect(user).not_to be_valid
      expect(user.errors).to be_of_kind(:email, :blank)
    end

    it "メールアドレスが重複している場合は無効であること" do
      existing_user = create(:user)
      user = build(:user, email: existing_user.email)
      expect(user).not_to be_valid
      expect(user.errors).to be_of_kind(:email, :taken)
    end

    it "パスワードが空欄の場合は無効であること" do
      user = build(:user, password: "")
      expect(user).not_to be_valid
      expect(user.errors).to be_of_kind(:password, :blank)
    end

    it "パスワードが14文字の場合は無効であること" do
      user = build(:user, password: "a" * 14)
      expect(user).not_to be_valid
      expect(user.errors).to be_of_kind(:password, :too_short)
    end

    it "パスワードが15文字の場合は有効であること" do
      user = build(:user, password: "a" * 15)
      expect(user).to be_valid
    end

    it "パスワード確認欄が空欄の場合は無効であること" do
      user = build(:user, password_confirmation: "")
      expect(user).not_to be_valid
      expect(user.errors).to be_of_kind(:password_confirmation, :blank)
    end

    it "パスワードと確認欄が一致しない場合は無効であること" do
      user = build(:user, password_confirmation: "differentpassword")
      expect(user).not_to be_valid
      expect(user.errors).to be_of_kind(:password_confirmation, :confirmation)
    end

    it "パスワードを変更せずに名前を更新できること" do
      user = create(:user)
      user = User.find(user.id)
      expect(user.update(name: "変更後の名前")).to be true
      expect(user.reload.name).to eq("変更後の名前")
    end
  end

  describe "岐路録の自動生成" do
    it "ユーザーの新規登録時に岐路録が1件生成されること" do
      expect { create(:user) }.to change(Kiroroku, :count).by(1)
    end

    it "生成された岐路録が登録したユーザーに紐づいていること" do
      user = create(:user)
      expect(user.reload.kiroroku.user_id).to eq(user.id)
    end

    it "ユーザー情報を更新しても岐路録が重複生成されないこと" do
      user = create(:user)
      expect { user.update!(name: "変更後の名前") }.not_to change(Kiroroku, :count)
    end
  end
end
