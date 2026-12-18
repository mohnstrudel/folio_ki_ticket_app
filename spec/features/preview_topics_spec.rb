require "rails_helper"

RSpec.describe "Preview topics", type: :feature do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }

  before do
    Rails.application.load_seed
    user.brand_memberships.create!(brand: Brand.find_by!(slug: "handsomecake-goodies"))
    sign_in user
  end

  it "separates the internal and customer Markdown examples without a publishing path" do
    visit root_path
    click_link "Preorder shipment updates"
    expect(page).to have_current_path(preview_topic_path("hc-preorder"))
    expect(page).to have_css('main textarea[readonly]', count: 2)
    expect(find_field("Internal handling instructions").value).to include("**Sample case**")
    expect(find_field("Customer-facing reference answer").value).to include("**Dispatch date:**")
    expect(page).not_to have_css("main form, main button")
  end

  it "shows only accessible topics and rejects direct URLs outside the current brand" do
    visit root_path
    click_link "Knowledge"
    expect(page).to have_link("Preorder shipment updates")
    expect(page).not_to have_link("Warehouse availability")
    visit preview_topic_path("sn-warehouse")
    expect(page.status_code).to eq(404)

    user.brand_memberships.create!(brand: Brand.find_by!(slug: "spacy-noodles"))
    visit preview_topics_path
    click_link "Warehouse availability"
    expect(page).to have_current_path(preview_topic_path("sn-warehouse"))
    select "Spacy Noodles", from: "Brand"
    click_button "Switch brand"
    visit preview_topic_path("hc-preorder")
    expect(page.status_code).to eq(404)
    expect(page.body).to be_empty
  end
end
