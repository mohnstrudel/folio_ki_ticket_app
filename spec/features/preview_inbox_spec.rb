require "rails_helper"

RSpec.describe "Preview Inbox", type: :feature do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }

  before do
    Rails.application.load_seed
    sign_in user
  end

  it "shows open work in priority order and retains the Inbox across scope changes" do
    Brand.where(slug: %w[handsomecake-goodies spacy-noodles]).each do |brand|
      user.brand_memberships.create!(brand: brand)
    end
    visit root_path
    click_link "Needs you"
    expect(page).to have_current_path(preview_inbox_path)
    expect(page).to have_css('nav a[aria-current="page"]', text: "Inbox")
    expect(page).to have_text("Fictional sample data")
    expect(page).to have_css(".inbox-list summary time", count: 3)
    first(".inbox-list summary").click
    expect(page).to have_text("Hier ist das Foto")
    expect(page).to have_text("Requested a person")
    expect(page).not_to have_text("Warehouse pickup")

    select "Spacy Noodles", from: "Brand"
    click_button "Switch brand"
    expect(page).to have_current_path(preview_inbox_path)
    expect(page).to have_css(".inbox-list summary", count: 1)
    expect(page).to have_text("StoreMate unavailable")
    expect(page).not_to have_text("Lina Winter")

    select "HandsomeCake Goodies", from: "Brand"
    click_button "Switch brand"
    expect(page).to have_css(".inbox-list summary", count: 2)
    expect(page).not_to have_text("Alex Finn")
    expect(page).to have_text("Payment review")
  end

  it "shows no conversations without membership" do
    visit root_path
    click_link "Inbox"
    expect(page).to have_text("No sample conversations")
    expect(page).not_to have_css(".inbox-list")
  end
end
