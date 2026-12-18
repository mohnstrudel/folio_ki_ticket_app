class Brand < ApplicationRecord
  has_many :brand_memberships, dependent: :restrict_with_error
  has_many :users, through: :brand_memberships

  attr_readonly :slug
  normalizes :slug, with: ->(slug) { slug.strip.downcase }

  validates :name, presence: true
  validates :slug, format: { with: /\A[a-z0-9]+(-[a-z0-9]+)*\z/ }, uniqueness: true
end
