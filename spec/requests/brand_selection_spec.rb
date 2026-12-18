require "rails_helper"

RSpec.describe "Brand selection", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }
  let(:brand) { Brand.create!(name: "Peach Shop", slug: "peach") }
  let(:other) { Brand.create!(name: "Plum Shop", slug: "plum") }

  before do
    user.brand_memberships.create!(brand: brand, role: :admin)
    sign_in user
  end

  it "denies forged IDs and ignores query and header overrides" do
    patch brand_selection_path, params: { brand_id: brand.id }
    expect(response).to redirect_to(root_path)
    patch brand_selection_path, params: { brand_id: other.id }
    expect(response).to have_http_status(:not_found)
    patch brand_selection_path, params: { brand_id: "#{brand.id}xyz" }
    expect(response).to have_http_status(:not_found)

    user.brand_memberships.create!(brand: other, role: :admin)
    get root_path, params: { brand_id: "all" }, headers: { "X-Brand-Id" => other.id.to_s }
    expect(response.body).to include(brand_memberships_path(brand))
    expect(response.body).not_to include(brand_memberships_path(other))
  end

  it "requires a concrete authorized route for writes while browsing All brands" do
    patch brand_selection_path, params: { brand_id: "all" }
    expect(response).to redirect_to(root_path)
    expect {
      post brand_memberships_path("all"), params: { user_id: user.id, role: "admin" }
      expect(response).to have_http_status(:not_found)
      post brand_memberships_path(other), params: { user_id: user.id, role: "admin" }
      expect(response).to have_http_status(:not_found)
    }.not_to change(BrandMembership, :count)
  end
end
