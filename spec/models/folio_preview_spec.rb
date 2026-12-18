require "rails_helper"

RSpec.describe FolioPreview do
  let(:user) { User.create!(name: "Robin", email: "robin@example.test", password: SecureRandom.hex(16)) }
  let(:cake) { Brand.find_by!(slug: "handsomecake-goodies") }
  let(:noodles) { Brand.find_by!(slug: "spacy-noodles") }
  let(:visible) { BrandPolicy::Scope.new(user, Brand).resolve }

  before do
    Rails.application.load_seed
    user.brand_memberships.create!(brand: cake)
  end

  it "isolates each fictional collection and totals to the visible brands" do
    preview = described_class.new(visible)
    [ preview.tickets, preview.topics, preview.mailboxes, preview.activity(Date.current) ].each do |rows|
      expect(rows.pluck(:brand).uniq).to eq([ cake ])
    end
    expect(preview.spend_cents).to eq(1842)
    expect(preview.budget_cents).to eq(6000)
    expect(described_class.new(visible.where(id: noodles)).tickets).to be_empty
    expect(described_class.new(visible.none).spend_cents).to be_zero
  end

  it "offers distinct fictional cases, conversations and mailbox budgets for both brands" do
    user.brand_memberships.create!(brand: noodles)
    preview = described_class.new(visible)
    expect(preview.mailboxes.pluck(:address).uniq.size).to eq(2)
    expect(preview.budget_cents).to eq(9500)
    expect(preview.spend_cents).to eq(2561)
    expect(preview.tickets.pluck(:status).uniq).to contain_exactly("open", "solved", "pending", "on_hold")
    expect(preview.inbox.pluck(:id)).to contain_exactly("HC-1042", "HC-1041", "SN-2087")
    expect(preview.tickets.first[:messages].count { |message| message[:actor] == "agent" }).to eq(2)
    preview.tickets.group_by { |ticket| ticket[:brand] }.each_value do |tickets|
      expect(tickets.pluck(:language).uniq).to contain_exactly("de", "en")
      expect(tickets.pluck(:order).compact).to be_present
      expect(tickets.pluck(:resolved_by)).to include("ai")
    end
  end

  it "uses Berlin calendar months across New Year" do
    Time.use_zone("Europe/Berlin") do
      midnight = Time.utc(2026, 12, 31, 23)
      preview = described_class.new(visible, now: midnight)
      expect(preview.activity(midnight).first[:replies]).to eq(52)
      expect(preview.activity(midnight - 1.second).first[:replies]).to eq(55)
      expect(preview.activity(Date.new(2026, 11, 30))).to be_empty
      expect(preview.activity(Date.new(2027, 2, 1))).to be_empty
    end
  end
end
