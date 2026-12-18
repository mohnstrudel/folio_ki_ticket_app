class BrandMembershipPolicy
  def initialize(user, membership)
    @user = user
    @membership = membership
  end

  def update?
    @membership.user_id != @user&.id && BrandPolicy.new(@user, @membership.brand).manage_staff?
  end

  def destroy?
    update? && @membership.user.brand_memberships.where.not(id: @membership.id).exists?
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      return @scope.none unless @user&.active?

      @scope.where(brand_id: @user.brand_memberships.admin.select(:brand_id))
    end
  end
end
