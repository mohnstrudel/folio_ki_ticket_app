require "rails_helper"

RSpec.describe "Brand access", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }
  let(:brand) { Brand.create!(name: "Peach Shop", slug: "peach") }
  let(:other) { Brand.create!(name: "Plum Shop", slug: "plum") }

  it "requires a staff session for the brand roster" do
    get brand_memberships_path(brand)
    expect(response).to redirect_to(new_user_session_path)
  end

  it "shows no brand data without membership and denies direct access" do
    sign_in user
    get root_path
    expect(response.body).not_to include(brand.name)

    get brand_memberships_path(brand)
    expect(response).to have_http_status(:not_found)
  end

  it "allows members to see a brand and restricts staff access to its administrators" do
    membership = user.brand_memberships.create!(brand: brand, role: :admin)
    user.brand_memberships.create!(brand: other)
    colleague = User.create!(name: "Casey", email: "casey@example.test", password: SecureRandom.hex(16))
    colleague.brand_memberships.create!(brand: other)
    sign_in user

    get root_path
    expect(response.body).to include(brand.name, other.name, brand_memberships_path(brand))
    expect(response.body).not_to include(brand_memberships_path(other))

    get brand_memberships_path(brand)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(user.name, "Administrator")
    expect(response.body).not_to include(colleague.name)

    get brand_memberships_path(other)
    expect(response).to have_http_status(:not_found)

    membership.update!(role: :agent)
    get brand_memberships_path(brand)
    expect(response).to have_http_status(:not_found)
  end

  it "does not grant access to another brand or retain a revoked membership" do
    membership = user.brand_memberships.create!(brand: brand, role: :admin)
    sign_in user
    get root_path
    expect(response.body).not_to include(other.name)
    get brand_memberships_path(other)
    expect(response).to have_http_status(:not_found)

    membership.destroy!
    get root_path
    expect(response.body).not_to include(brand.name)
    get brand_memberships_path(brand)
    expect(response).to have_http_status(:not_found)
  end
end
