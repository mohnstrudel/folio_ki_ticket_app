require "rails_helper"

RSpec.describe "Appearance", type: :feature do
  it "keeps the selected appearance across sign-in, navigation and sign-out" do
    password = SecureRandom.hex(16)
    user = User.create!(name: "Mara", email: "mara@example.test", password: password)

    visit new_user_session_path
    expect(page).to have_css('body[data-theme="light"]')
    click_button "Use dark mode"
    expect(page).to have_css('body[data-theme="dark"]')

    fill_in "Email", with: user.email
    fill_in "Password", with: password
    click_button "Sign in"
    expect(page).to have_current_path(root_path)
    expect(page).to have_css('body[data-theme="dark"]')
    visit root_path
    click_button "Use light mode"
    expect(page).to have_css('body[data-theme="light"]')
    click_button "Use dark mode"
    click_button "Sign out"
    expect(page).to have_css('body[data-theme="dark"]')
  end
end
