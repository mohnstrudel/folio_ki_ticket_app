require "rails_helper"

RSpec.describe "Managing brand staff", type: :feature do
  include Devise::Test::IntegrationHelpers

  it "creates a staff account and manages its role and active state" do
    brand = Brand.create!(name: "Peach", slug: "peach")
    admin = User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16))
    admin.brand_memberships.create!(brand: brand, role: :admin)
    sign_in admin
    visit brand_memberships_path(brand)

    fill_in "Name", with: "Taylor"
    fill_in "Email", with: "taylor@example.test"
    fill_in "Initial password", with: SecureRandom.hex(16)
    click_button "Create staff account"
    expect(page).to have_css("[role=status]", text: "Staff access updated.")
    account = User.find_by!(email: "taylor@example.test")
    membership = account.brand_memberships.sole
    expect(membership).to be_agent
    expect(page).to have_text("Keep the last membership")

    within("li", text: account.email) do
      select "Administrator", from: "Role"
      click_button "Save role"
    end
    expect(membership.reload).to be_admin
    click_button "Deactivate account across all brands"
    expect(account.reload).not_to be_active
    click_button "Activate account across all brands"
    expect(account.reload).to be_active
  end
end
