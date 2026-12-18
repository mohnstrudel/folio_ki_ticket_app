class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!
  after_action :verify_policy_scoped, unless: :devise_controller?
  helper_method :available_brands, :current_brand, :all_brands?, :visible_brands

  rescue_from Pundit::NotAuthorizedError, with: :deny_access

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def available_brands
    @available_brands ||= policy_scope(Brand).order(:name)
  end

  def all_brands?
    session[:brand_id].nil?
  end

  def current_brand
    return if all_brands?

    available_brands.find { |brand| brand.id == session[:brand_id] }
  end

  def visible_brands
    return available_brands if all_brands?

    # A revoked selection stays empty until the user explicitly chooses a new scope.
    available_brands.where(id: session[:brand_id])
  end

  def deny_access
    head :not_found
  end
end
