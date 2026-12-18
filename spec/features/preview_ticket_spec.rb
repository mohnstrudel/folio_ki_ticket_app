require "rails_helper"

RSpec.describe "Preview ticket", type: :feature do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }

  before do
    Rails.application.load_seed
    user.brand_memberships.create!(brand: Brand.find_by!(slug: "handsomecake-goodies"))
    sign_in user
  end

  it "opens the sample conversation from the Inbox with a read-only composer" do
    visit root_path
    click_link "Needs you"
    click_link "Beschädigte Sammelfigur"
    expect(page).to have_current_path(preview_ticket_path("HC-1042"))
    expect(page).to have_text("Fictional sample data")
    expect(page).to have_css(".ticket-timeline li p[lang=de]", count: 5)
    expect(page).to have_text("Hier ist das Foto")
    expect(page).to have_text("#02847 · Peach Garden")
    expect(page).to have_css("aside details[open] summary", text: "Ticket details")
    expect(page).to have_css("textarea[readonly]")
    expect(page).to have_button("Send reply", disabled: true)
    expect(page).not_to have_css("main form")
  end

  it "rejects other brands, unknown records and tickets outside the selected scope" do
    visit preview_ticket_path("SN-2087")
    expect(page.status_code).to eq(404)
    expect(page.body).to be_empty
    visit preview_ticket_path("HC-0000")
    expect(page.status_code).to eq(404)

    user.brand_memberships.create!(brand: Brand.find_by!(slug: "spacy-noodles"))
    visit root_path
    select "Spacy Noodles", from: "Brand"
    click_button "Switch brand"
    click_link "Release date for the Stardust preorder"
    expect(page).to have_text("Alex Finn")
    visit preview_ticket_path("HC-1042")
    expect(page.status_code).to eq(404)
    expect(page.body).to be_empty
  end
end
