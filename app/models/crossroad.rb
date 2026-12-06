class Crossroad < ApplicationRecord
  # 1つの岐路カードは1つの岐路録に所属する
  belongs_to :kiroroku

  # 実際に選んだ道を管理する
  enum :selected_choice, { a: 0, b: 1 }, prefix: true, validate: true

  # 岐路カードの公開状態を管理する
  enum :publication_status, { unpublished: 0, published: 1 }, validate: true

  # 西暦・年齢の入力値を検証する
  validates :year, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :age, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # 選択肢A・Bの必須入力
  validates :choice_a, presence: true
  validates :choice_b, presence: true
end
