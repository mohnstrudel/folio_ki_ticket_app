require "rails_helper"

RSpec.describe "Dashboard preview", type: :feature do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(name: "Mara Klein", email: "mara@example.test", password: SecureRandom.hex(16)) }

  before do
    Rails.application.load_seed
    sign_in user
  end

  it "updates the four sample metrics and both panels for the selected brand" do
    Brand.where(slug: %w[handsomecake-goodies spacy-noodles]).each do |brand|
      user.brand_memberships.create!(brand: brand)
    end
    visit root_path
    expect(page).to have_css("h1", text: "Hello, Mara!")
    expect(page).to have_text("Fictional sample data")
    expect(page).to have_text("AI mode · Shadow")
    expect(page).to have_text("Spacy Noodles · StoreMate unavailable in this sample")
    expect(page).to have_css(".dashboard-kpis .kpi", count: 4)
    expect(page).to have_css(".dashboard-panels > section", count: 2)
    expect(page.all(".kpi strong").map(&:text)).to eq([ "3", "2", "€25.61", "1" ])
    expect(page).to have_css(".kpi-overdue .mascot")
    expect(page).to have_text("35 customers asked about this. 26 ready for review.")

    select "Spacy Noodles", from: "Brand"
    click_button "Switch brand"
    expect(page.all(".kpi strong").map(&:text)).to eq([ "1", "1", "€7.19", "0" ])
    expect(page).not_to have_css(".kpi-overdue")
    expect(page).to have_text("Alex Finn")
    expect(page).not_to have_text("Lina Winter")
    expect(page).not_to have_text("Preorder shipment updates")

    select "HandsomeCake Goodies", from: "Brand"
    click_button "Switch brand"
    expect(page.all(".kpi strong").map(&:text)).to eq([ "2", "1", "€18.42", "1" ])
    expect(page).not_to have_text("StoreMate unavailable")
    expect(page).not_to have_text("Warehouse availability")
    expect(page).to have_text("Lina Winter")
  end

  it "keeps fictional records and counts out of the empty scope" do
    visit root_path
    expect(page).to have_text("No brands are available")
    expect(page).not_to have_css(".dashboard-kpis")
    expect(page).not_to have_text("Alex Finn")
    expect(page).not_to have_text("Lina Winter")
  end
end
