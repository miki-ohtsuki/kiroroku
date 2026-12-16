require "rails_helper"

RSpec.describe "ユーザー操作フロー", type: :system do
  let(:user) { create(:user) }

  it "ログインしてマイページに遷移できる" do
    visit login_path

    fill_in "メールアドレス", with: user.email
    fill_in "パスワード", with: "testpassword12345"
    click_button "ログイン"

    expect(page).to have_current_path(mypage_path)
    expect(page).to have_content(user.name)
  end

  it "岐路カードを登録してマイページに表示できる" do
    visit login_path

    fill_in "メールアドレス", with: user.email
    fill_in "パスワード", with: "testpassword12345"
    click_button "ログイン"

    visit new_crossroad_path

    fill_in "年（西暦）", with: 2020
    fill_in "年齢", with: 30
    fill_in "crossroad_choice_a", with: "今の仕事を続ける"
    fill_in "crossroad_choice_b", with: "新しい仕事に挑戦する"
    choose "crossroad_selected_choice_b"
    fill_in "選んだ理由・当時の状況・思い", with: "新しいことに挑戦したいため"

    click_button "保存する"

    expect(page).to have_current_path(mypage_path)
    expect(page).to have_content("岐路カードを登録しました。")
    expect(page).to have_content("今の仕事を続ける")
    expect(page).to have_content("新しい仕事に挑戦する")
  end

  it "岐路カードを編集して更新内容を表示できる" do
    crossroad = create(:crossroad, kiroroku: user.kiroroku)

    visit login_path

    fill_in "メールアドレス", with: user.email
    fill_in "パスワード", with: "testpassword12345"
    click_button "ログイン"

    visit edit_crossroad_path(crossroad)

    fill_in "crossroad_choice_a", with: "今の仕事で経験を積む"
    choose "crossroad_selected_choice_b"

    click_button "保存する"

    expect(page).to have_current_path(mypage_path)
    expect(page).to have_content("岐路カードを更新しました。")
    expect(page).to have_content("今の仕事で経験を積む")
    expect(page).not_to have_content("今の仕事を続ける")
  end
end
