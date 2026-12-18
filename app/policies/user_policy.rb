class UserPolicy
  def initialize(user, account)
    @user = user
    @account = account
  end

  def change_status?
    return false unless @user&.active? && @user != @account

    managed_brands = @user.brand_memberships.admin.select(:brand_id)
    @account.brand_memberships.exists? && !@account.brand_memberships.where.not(brand_id: managed_brands).exists?
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      memberships = BrandMembershipPolicy::Scope.new(@user, BrandMembership).resolve
      @scope.where(id: memberships.select(:user_id))
    end
  end
end
