class DashboardController < ApplicationController
  def show
    @brands = visible_brands
    @preview = FolioPreview.new(@brands) if Rails.env.development? || Rails.env.test?
  end
end
