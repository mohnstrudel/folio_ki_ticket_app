require "rails_helper"

RSpec.describe "Switching brand scope", type: :feature do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }
  let(:peach) { Brand.create!(name: "Peach Shop", slug: "peach") }
  let(:plum) { Brand.create!(name: "Plum Shop", slug: "plum") }

  before do
    user.brand_memberships.create!(brand: peach, role: :admin)
    sign_in user
  end

  it "offers only authorized brands and All brands to a single-brand user" do
    plum
    visit root_path
    expect(page).to have_select("Brand", options: [ "All brands", peach.name ], selected: "All brands")
    expect(page).not_to have_text(plum.name)
  end

  it "filters the dashboard, remembers the selected brand and allows returning to All brands" do
    user.brand_memberships.create!(brand: plum, role: :admin)
    visit root_path
    expect(page).to have_link(href: brand_memberships_path(peach))
    expect(page).to have_link(href: brand_memberships_path(plum))

    select plum.name, from: "Brand"
    click_button "Switch brand"
    expect(page).not_to have_link(href: brand_memberships_path(peach))
    expect(page).to have_link(href: brand_memberships_path(plum))
    visit root_path
    expect(page).to have_select("Brand", selected: plum.name)

    select "All brands", from: "Brand"
    click_button "Switch brand"
    expect(page).to have_link(href: brand_memberships_path(peach))
    expect(page).to have_link(href: brand_memberships_path(plum))
  end

  it "keeps a revoked selection empty until the user chooses another scope" do
    access = user.brand_memberships.create!(brand: plum)
    visit root_path
    select plum.name, from: "Brand"
    click_button "Switch brand"
    access.destroy!
    visit root_path

    expect(page).to have_css("[role=alert]", text: "Your previous brand is unavailable")
    expect(page).not_to have_text(plum.name)
    expect(page).not_to have_link(href: brand_memberships_path(peach))
    select peach.name, from: "Brand"
    click_button "Switch brand"
    expect(page).to have_link(href: brand_memberships_path(peach))
  end
end
