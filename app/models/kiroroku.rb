class Kiroroku < ApplicationRecord
  # 1つの岐路録は1人のユーザーに所属する
  belongs_to :user

  # 1つの岐路録は複数の岐路カードを持つ
  has_many :crossroads, dependent: :destroy

  # 共有URL用のトークンを自動生成する
  has_secure_token :share_token

  # 岐路録の公開状態を管理する
  enum :publication_status, { unpublished: 0, published: 1 }, validate: true

  # 同じユーザーによる岐路録の重複作成を防ぐ
  validates :user_id, uniqueness: true

  # 共有トークンの必須入力・重複防止
  validates :share_token, presence: true, uniqueness: true

  # タイトル・説明文の文字数制限
  validates :title, length: { maximum: 30 }, allow_nil: true
  validates :description, length: { maximum: 100 }, allow_nil: true
end
