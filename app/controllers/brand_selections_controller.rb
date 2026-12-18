class BrandSelectionsController < ApplicationController
  def update
    selection = params.expect(:brand_id)
    brands = available_brands
    if selection == "all"
      session.delete(:brand_id)
    else
      brand = brands.find { |candidate| candidate.id.to_s == selection }
      raise ActiveRecord::RecordNotFound unless brand

      authorize brand, :show?
      session[:brand_id] = brand.id
    end

    redirect_to destination, status: :see_other
  end

  private

  def destination
    return root_path unless Rails.env.development? || Rails.env.test?

    case params[:return_to]
    when "inbox" then preview_inbox_path
    when "team" then preview_team_path(period: params[:period] == "previous" ? "previous" : "current")
    else root_path
    end
  end
end
