class CreateBrandsAndMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :brands do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.timestamps

      t.index :slug, unique: true
      t.check_constraint "slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'", name: "brands_slug_format"
    end

    create_table :brand_memberships do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.references :brand, null: false, foreign_key: true
      t.timestamps

      t.index [ :user_id, :brand_id ], unique: true
    end
  end
end
