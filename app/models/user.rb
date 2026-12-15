class User < ApplicationRecord
  # Sorceryによるユーザー認証機能を有効化
  authenticates_with_sorcery!

  # 1人のユーザーは1つの岐路録を持つ
  has_one :kiroroku

  # ユーザーの新規作成時に岐路録を自動生成する
  after_create :create_initial_kiroroku!

  # 名前の必須入力・最大20文字
  validates :name, presence: true, length: { maximum: 20 }

  # メールアドレスの必須入力・重複登録防止
  validates :email, presence: true, uniqueness: true

  # パスワードの必須入力・最低15文字・確認欄との一致
  # 新規登録時またはパスワード変更時のみ検証する
  validates :password, presence: true,
                       length: { minimum: 15 },
                       confirmation: true,
                       if: -> { new_record? || changes[:crypted_password] }

  # パスワード確認欄の必須入力
  # 新規登録時またはパスワード変更時のみ検証する
  validates :password_confirmation, presence: true,
                                    if: -> { new_record? || changes[:crypted_password] }

  private

  # 新規登録時にユーザー専用の岐路録を生成する
  def create_initial_kiroroku!
    create_kiroroku!
  end
end
