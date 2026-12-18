class BrandMembershipsController < ApplicationController
  before_action :load_brand
  after_action :verify_authorized

  def index
    @memberships = memberships.includes(:user, :brand).order(:id)
    @available_users = policy_scope(User).where.not(id: memberships.select(:user_id)).order(:name)
  end

  def create
    existing = policy_scope(User).find(params[:user_id]) if params[:user_id].present?
    change_access(existing) do
      account = if existing
        policy_scope(User).find(existing.id)
      else
        User.create!(params.expect(user: [ :email, :name, :password ]))
      end
      @brand.brand_memberships.create!(user: account, role: params.expect(:role))
    end
  end

  def update
    change_membership do |membership|
      authorize membership
      membership.update!(role: params.expect(:role))
    end
  end

  def destroy
    change_membership do |membership|
      authorize membership
      membership.destroy!
    end
  end

  def status
    change_membership do |membership|
      account = authorize membership.user, :change_status?
      active = params.expect(:active)
      raise ActionController::BadRequest unless %w[true false].include?(active)

      account.update!(active: active)
    end
  end

  private

  def load_brand
    @brand = policy_scope(Brand).find(params[:brand_id])
    authorize @brand, :manage_staff?
  end

  def memberships
    policy_scope(BrandMembership).where(brand: @brand)
  end

  def change_membership
    membership = memberships.find(params[:id])
    change_access(membership.user) { yield memberships.find(membership.id) }
  end

  def change_access(target)
    User.transaction do
      # Serialize grants, removals and status changes, including two admins editing each other.
      User.where(id: [ current_user.id, target&.id ].compact).order(:id).lock.load
      current_user.reload
      authorize @brand, :manage_staff?
      yield
    end
    redirect_to brand_memberships_path(@brand), notice: t("brand_memberships.saved"), status: :see_other
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
    redirect_to brand_memberships_path(@brand), alert: t("brand_memberships.invalid"), status: :see_other
  end
end
