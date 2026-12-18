class AddRoleToBrandMemberships < ActiveRecord::Migration[8.1]
  def change
    add_column :brand_memberships, :role, :string, null: false, default: "agent"
    add_check_constraint :brand_memberships, "role IN ('agent', 'admin')", name: "brand_memberships_role"
  end
end
