require "rails_helper"

RSpec.describe "Staff sessions", type: :feature do
  let(:password) { SecureRandom.hex(16) }
  let!(:user) { User.create!(name: "Mara", email: "mara@example.test", password: password) }

  def submit_credentials(value = password)
    fill_in "Email", with: user.email
    fill_in "Password", with: value
    click_button "Sign in"
  end

  it "requires authentication and signs staff out through the form" do
    visit root_path
    expect(page).to have_current_path(new_user_session_path)

    submit_credentials
    expect(page).to have_current_path(root_path)
    expect(page).to have_text(user.name)

    click_button "Sign out"
    visit root_path
    expect(page).to have_current_path(new_user_session_path)
  end

  it "rejects a wrong password and a deactivated account" do
    visit new_user_session_path
    submit_credentials("invalid password")
    expect(page).to have_css("[role=alert]")
    expect(page).to have_button("Sign in")

    user.update!(active: false)
    submit_credentials
    expect(page).to have_css("[role=alert]")
    visit root_path
    expect(page).to have_current_path(new_user_session_path)
  end

  it "revokes an existing session on deactivation" do
    visit root_path
    submit_credentials
    expect(page).to have_current_path(root_path)

    user.update!(active: false)
    visit root_path
    expect(page).to have_current_path(new_user_session_path)
  end

  it "does not restore an old session if an account is reactivated" do
    visit root_path
    submit_credentials
    expect(page).to have_current_path(root_path)

    user.update!(active: false)
    user.update!(active: true)
    visit root_path
    expect(page).to have_current_path(new_user_session_path)
  end
end
