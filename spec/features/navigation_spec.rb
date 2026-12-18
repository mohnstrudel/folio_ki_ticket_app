require "rails_helper"

RSpec.describe "Staff navigation", type: :feature do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }
  let(:brand) { Brand.create!(name: "Peach Shop", slug: "peach") }

  it "marks the current page and keeps future destinations unavailable to agents" do
    user.brand_memberships.create!(brand: brand)
    sign_in user
    visit root_path

    within("header") do
      expect(page).to have_css('button[aria-controls="staff-navigation"][aria-expanded="false"]', text: "Menu")
      expect(page).to have_css('#staff-navigation nav a[aria-current="page"]', text: "Dashboard")
      expect(page).to have_css('nav [aria-disabled="true"]', text: "My tickets")
      expect(page).not_to have_text("Administration")
      expect(page).to have_button("Sign out")
    end
  end

  it "limits administration to the brands the user can manage" do
    other = Brand.create!(name: "Plum Shop", slug: "plum")
    user.brand_memberships.create!(brand: brand, role: :admin)
    user.brand_memberships.create!(brand: other)
    sign_in user
    visit root_path

    within("header") do
      find("summary", text: "Administration").click
      expect(page).not_to have_link(href: brand_memberships_path(other))
      click_link href: brand_memberships_path(brand)
    end
    expect(page).to have_current_path(brand_memberships_path(brand))
    expect(page).not_to have_css('nav a[aria-current="page"]', text: "Dashboard")
    expect(page).to have_css('details a[aria-current="page"]', visible: :all)
  end
end
