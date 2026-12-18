require "rails_helper"

RSpec.describe BrandMembership, type: :model do
  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }
  let(:brand) { Brand.create!(name: "Example", slug: "example") }

  it "defaults to agent and rejects unrecognized roles in Rails and PostgreSQL" do
    membership = described_class.create!(brand: brand, user: user)
    expect(membership.reload).to be_agent
    membership.role = "owner"
    expect(membership).not_to be_valid
    expect { membership.update_column(:role, "owner") }.to raise_error(ActiveRecord::StatementInvalid, /brand_memberships_role/)
  end

  it "links the same user to multiple brands while rejecting duplicate membership" do
    other = Brand.create!(name: "Other", slug: "other")
    BrandMembership.create!(brand: brand, user: user)
    BrandMembership.create!(brand: other, user: user)

    expect(user.brands).to contain_exactly(brand, other)
    expect(brand.users).to contain_exactly(user)
    expect(BrandMembership.new(brand: brand, user: user)).not_to be_valid
    expect {
      BrandMembership.insert!({ user_id: user.id, brand_id: brand.id })
    }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it "rejects a missing brand in PostgreSQL" do
    expect {
      BrandMembership.insert!({ user_id: user.id, brand_id: -1 })
    }.to raise_error(ActiveRecord::InvalidForeignKey)
  end

  it "rejects a missing user in PostgreSQL" do
    expect {
      BrandMembership.insert!({ user_id: -1, brand_id: brand.id })
    }.to raise_error(ActiveRecord::InvalidForeignKey)
  end
end
