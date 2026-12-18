require "rails_helper"

RSpec.describe BrandPolicy do
  let(:user) { User.create!(name: "Mara", email: "mara@example.test", password: SecureRandom.hex(16)) }
  let(:brand) { Brand.create!(name: "Peach", slug: "peach") }
  let(:other) { Brand.create!(name: "Plum", slug: "plum") }

  it "checks the role of the specific brand for record and collection access" do
    admin = user.brand_memberships.create!(brand: brand, role: :admin)
    expect(described_class.new(user, other).show?).to be_falsey
    user.brand_memberships.create!(brand: other)

    expect(described_class.new(user, other).show?).to be_truthy
    expect(described_class.new(user, other).manage_staff?).to be_falsey
    expect(described_class.new(user, brand).manage_staff?).to be_truthy
    expect(Pundit.policy_scope!(user, Brand)).to contain_exactly(brand, other)
    expect(Pundit.policy_scope!(user, BrandMembership)).to contain_exactly(admin)
  end

  it "denies inactive and anonymous identities" do
    user.brand_memberships.create!(brand: brand, role: :admin)
    user.update!(active: false)
    [ user, nil ].each do |actor|
      expect(described_class.new(actor, brand).show?).to be_falsey
      expect(described_class.new(actor, brand).manage_staff?).to be_falsey
      expect(Pundit.policy_scope!(actor, Brand)).to be_empty
      expect(Pundit.policy_scope!(actor, BrandMembership)).to be_empty
    end
  end
end
