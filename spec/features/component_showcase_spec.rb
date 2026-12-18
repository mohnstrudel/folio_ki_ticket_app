require "rails_helper"

RSpec.describe "Component showcase", type: :feature do
  include Devise::Test::IntegrationHelpers

  let(:admin) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }
  let(:brand) { Brand.create!(name: "Peach Shop", slug: "peach") }

  it "offers a safe preview in both themes and labels the native dialog" do
    admin.brand_memberships.create!(brand: brand, role: :admin)
    sign_in admin
    visit root_path
    find("summary", text: "Administration").click
    click_link "Component showcase"

    expect(page).to have_current_path(components_path)
    expect(page).to have_css('body[data-theme="light"]')
    expect(page).to have_button("Send reply", disabled: true)
    expect(page).to have_button("Preview dialog")
    expect(page).to have_css('dialog[aria-labelledby="sample-dialog-title"] form[method="dialog"] button[autofocus]', visible: :all)
    expect(page).to have_css(".example-state", count: 5)
    expect(page).to have_text("Internal note")
    expect(page).to have_text("Reply draft")
    click_button "Use dark mode"
    expect(page).to have_current_path(components_path)
    expect(page).to have_css('body[data-theme="dark"]')
  end

  it "requires sign-in and current administrative rights" do
    visit components_path
    expect(page).to have_current_path(new_user_session_path)
    admin.brand_memberships.create!(brand: brand)
    sign_in admin
    visit components_path
    expect(page.status_code).to eq(404)
  end
end
