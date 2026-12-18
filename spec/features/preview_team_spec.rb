require "rails_helper"

RSpec.describe "Preview Team activity", type: :feature do
  include Devise::Test::IntegrationHelpers
  include ActiveSupport::Testing::TimeHelpers

  let(:user) { User.create!(name: "Robin", email: "robin@example.test", password: SecureRandom.hex(16)) }
  let(:cake) { Brand.find_by!(slug: "handsomecake-goodies") }
  let(:noodles) { Brand.find_by!(slug: "spacy-noodles") }

  before do
    Rails.application.load_seed
    sign_in user
  end

  it "switches months at Berlin midnight and preserves the period across brand changes" do
    user.brand_memberships.create!(brand: cake, role: :admin)
    user.brand_memberships.create!(brand: noodles, role: :admin)
    Time.use_zone("Europe/Berlin") do
      travel_to Time.utc(2026, 12, 31, 23, 5) do
        visit root_path
        click_link "Team"
        expect(page).to have_text("January 2027 · Europe/Berlin · Month to date")
        expect(page).to have_css("tbody tr", count: 3)
        expect(page.all("tfoot td").map(&:text)).to eq(%w[148 60 113 84])
        click_link "Last month"
        expect(page).to have_text("December 2026")
        expect(page.all("tfoot td").map(&:text)).to eq(%w[164 69 129 93])

        select noodles.name, from: "Brand"
        click_button "Switch brand"
        expect(page).to have_text("December 2026")
        expect(page).to have_css("tbody tr", count: 1, text: "Ada Pike")
        expect(page).not_to have_text("Mara Klein")
        expect(page.all("tfoot td").map(&:text)).to eq(%w[45 20 39 27])
      end
    end
  end

  it "restricts sample staff activity to brands administered by the current user" do
    user.brand_memberships.create!(brand: noodles)
    visit preview_team_path
    expect(page).to have_text("No sample activity")
    expect(page).not_to have_css("table")
    user.brand_memberships.create!(brand: cake, role: :admin)
    visit preview_team_path
    expect(page).to have_css("tbody tr", count: 2)
    expect(page).not_to have_text("Ada Pike")
    expect(page.all("tfoot td").map(&:text)).to eq(%w[110 48 83 61])
  end
end
