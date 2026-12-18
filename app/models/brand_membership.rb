class BrandMembership < ApplicationRecord
  enum :role, { agent: "agent", admin: "admin" }, validate: true

  belongs_to :user
  belongs_to :brand

  validates :brand_id, uniqueness: { scope: :user_id }
end
