require "rails_helper"

RSpec.describe "Folio preview journey", type: :feature do
  it "keeps the active brand and appearance across ticket, knowledge and team views" do
    Rails.application.load_seed
    password = SecureRandom.hex(16)
    user = User.create!(name: "Robin", email: "robin@example.test", password: password)
    Brand.where(slug: %w[handsomecake-goodies spacy-noodles]).each do |brand|
      user.brand_memberships.create!(brand: brand, role: :admin)
    end

    visit root_path
    fill_in "Email", with: user.email
    fill_in "Password", with: password
    click_button "Sign in"
    expect(page).to have_css('body[data-theme="light"] .dashboard-kpis .kpi', count: 4)

    select "HandsomeCake Goodies", from: "Brand"
    click_button "Switch brand"
    click_link "Needs you"
    click_link "Beschädigte Sammelfigur"
    click_button "Use dark mode"
    expect(page).to have_current_path(preview_ticket_path("HC-1042"))
    expect(page).to have_button("Send reply", disabled: true)

    click_link "Knowledge"
    expect(page).not_to have_link("Warehouse availability")
    click_link "Preorder shipment updates"
    expect(page).to have_field("Internal handling instructions")
    expect(page).to have_field("Customer-facing reference answer")

    click_link "Team"
    click_link "Last month"
    expect(page).to have_css("tbody tr", count: 2)
    select "Spacy Noodles", from: "Brand"
    click_button "Switch brand"
    expect(page).to have_css('body[data-theme="dark"] tbody tr', count: 1, text: "Ada Pike")
    expect(page).to have_css('a[aria-current="page"]', text: "Last month")
    click_link "This month"
    expect(page).to have_text("Month to date")
    click_link "Dashboard"
    expect(page).to have_link("Warehouse availability")
    expect(page).not_to have_link("Preorder shipment updates")
  end
end
