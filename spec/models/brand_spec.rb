require "rails_helper"

RSpec.describe Brand, type: :model do
  it "provisions both brands once without overwriting edits or creating accounts" do
    expect { Rails.application.load_seed }.not_to change(User, :count)
    expect(Brand.pluck(:slug, :name).to_h).to include(
      "handsomecake-goodies" => "HandsomeCake Goodies",
      "spacy-noodles" => "Spacy Noodles"
    )

    brand = Brand.find_by!(slug: "spacy-noodles")
    brand.update!(name: "Edited shop name")
    expect { Rails.application.load_seed }.not_to change(Brand, :count)
    expect(brand.reload.name).to eq("Edited shop name")
  end

  it "normalizes slugs and keeps the identifier stable" do
    brand = Brand.create!(name: "Example", slug: "  EXAMPLE-Shop  ")
    expect(brand.slug).to eq("example-shop")
    expect { brand.update!(slug: "other-shop") }.to raise_error(ActiveRecord::ReadonlyAttributeError)
    expect(Brand.new(name: "Other", slug: "Example-Shop")).not_to be_valid
  end
end
