require "rails_helper"

RSpec.describe "Staff administration", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:brand) { Brand.create!(name: "Peach", slug: "peach") }
  let(:other) { Brand.create!(name: "Plum", slug: "plum") }
  let(:admin) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }
  let(:account) { User.create!(name: "Casey", email: "casey@example.test", password: SecureRandom.hex(16)) }
  let!(:actor) { admin.brand_memberships.create!(brand: brand, role: :admin) }
  let!(:membership) { account.brand_memberships.create!(brand: brand) }

  before { sign_in admin }

  it "rolls back the new account if a membership cannot be created" do
    details = { name: "Taylor", email: "taylor@example.test", password: SecureRandom.hex(16) }
    expect {
      post brand_memberships_path(brand), params: { user: details, role: "owner" }
    }.not_to change(User, :count)
    expect(response).to redirect_to(brand_memberships_path(brand))
    expect(flash[:alert]).to be_present
    expect(flash[:alert]).not_to include(details[:password])
  end

  it "prevents agents and recently demoted administrators from making changes" do
    actor.update!(role: :agent)
    patch brand_membership_path(brand, membership), params: { role: "admin" }
    expect(response).to have_http_status(:not_found)
    expect(membership.reload).to be_agent
    patch status_brand_membership_path(brand, membership), params: { active: "false" }
    expect(response).to have_http_status(:not_found)
    expect(account.reload).to be_active
    post brand_memberships_path(brand), params: { role: "admin", user_id: admin.id }
    expect(response).to have_http_status(:not_found)
  end

  it "rechecks the actor after a permission change between the initial read and the write" do
    allow(User).to receive(:transaction).and_wrap_original do |transaction, *arguments, &block|
      actor.update!(role: :agent)
      transaction.call(*arguments, &block)
    end
    patch brand_membership_path(brand, membership), params: { role: "admin" }
    expect(response).to have_http_status(:not_found)
    expect(membership.reload).to be_agent
  end

  it "rejects a foreign membership ID and an invisible existing account" do
    remote = User.create!(name: "Luca", email: "luca@example.test", password: SecureRandom.hex(16))
    foreign = remote.brand_memberships.create!(brand: other)

    get brand_memberships_path(brand)
    expect(response.body).not_to include(remote.email)
    post brand_memberships_path(brand), params: { user_id: remote.id, role: "agent" }
    expect(response).to have_http_status(:not_found)
    expect(remote.brands).to contain_exactly(other)
    patch brand_membership_path(brand, foreign), params: { role: "admin" }
    expect(response).to have_http_status(:not_found)
    expect(foreign.reload).to be_agent
  end

  it "protects self-access and keeps the last membership available for reactivation" do
    patch brand_membership_path(brand, actor), params: { role: "agent" }
    expect(response).to have_http_status(:not_found)
    expect(actor.reload).to be_admin
    patch status_brand_membership_path(brand, actor), params: { active: "false" }
    expect(response).to have_http_status(:not_found)
    expect(admin.reload).to be_active
    delete brand_membership_path(brand, actor)
    expect(response).to have_http_status(:not_found)
    delete brand_membership_path(brand, membership)
    expect(response).to have_http_status(:not_found)
    expect(brand.brand_memberships).to contain_exactly(actor, membership)
  end

  it "requires authority over every affected brand for global activation changes" do
    account.brand_memberships.create!(brand: other)
    other_access = admin.brand_memberships.create!(brand: other)
    patch status_brand_membership_path(brand, membership), params: { active: "false" }
    expect(response).to have_http_status(:not_found)
    expect(account.reload).to be_active

    other_access.update!(role: :admin)
    patch status_brand_membership_path(brand, membership), params: { active: "false" }
    expect(response).to redirect_to(brand_memberships_path(brand))
    expect(account.reload).not_to be_active
    expect(account.session_version).to eq(1)

    other_access.destroy!
    patch status_brand_membership_path(brand, membership), params: { active: "true" }
    expect(response).to have_http_status(:not_found)
    expect(account.reload).not_to be_active
  end

  it "limits roles to the selected brand and rejects stale membership actions" do
    admin.brand_memberships.create!(brand: other, role: :admin)
    post brand_memberships_path(other), params: { user_id: account.id, role: "admin" }
    expect(response).to redirect_to(brand_memberships_path(other))
    other_membership = account.brand_memberships.find_by!(brand: other)
    expect(other_membership).to be_admin
    expect(membership.reload).to be_agent

    delete brand_membership_path(other, other_membership)
    expect(response).to redirect_to(brand_memberships_path(other))
    expect(account.brands).to contain_exactly(brand)
    patch brand_membership_path(other, other_membership), params: { role: "agent" }
    expect(response).to have_http_status(:not_found)
  end
end
