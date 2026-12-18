class PreviewTeamController < ApplicationController
  def show
    @period = params[:period] == "previous" ? "previous" : "current"
    now = Time.current
    @month = now.to_date.beginning_of_month
    @month = @month.prev_month if @period == "previous"

    managed = visible_brands.select { |brand| policy(brand).manage_staff? }
    @people = FolioPreview.new(managed, now: now).activity(@month)
  end
end
