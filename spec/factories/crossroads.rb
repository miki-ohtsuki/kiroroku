FactoryBot.define do
  factory :crossroad do
    kiroroku { create(:user).kiroroku }
    year { 2020 }
    age { 30 }
    choice_a { "今の仕事を続ける" }
    choice_b { "新しい仕事に挑戦する" }
    selected_choice { :a }
    detail { "将来について考えたため" }
    publication_status { :unpublished }
  end
end
