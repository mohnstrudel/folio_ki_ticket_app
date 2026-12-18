class BrandPolicy
  def initialize(user, brand)
    @user = user
    @brand = brand
  end

  def show?
    @user&.active? && @user.brand_memberships.exists?(brand_id: @brand.id)
  end

  def manage_staff?
    @user&.active? && @user.brand_memberships.admin.exists?(brand_id: @brand.id)
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      return @scope.none unless @user&.active?

      @scope.where(id: @user.brand_memberships.select(:brand_id))
    end
  end
end
