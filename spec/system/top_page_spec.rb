require "rails_helper"

RSpec.describe "トップページ", type: :system do
  it "トップページが表示される" do
    visit root_path

    expect(page).to have_content("岐路録")
  end
end
