class ComponentsController < ApplicationController
  def show
    head :not_found unless visible_brands.any? { |brand| policy(brand).manage_staff? }
  end
end
