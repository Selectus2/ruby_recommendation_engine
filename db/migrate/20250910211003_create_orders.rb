class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status
      t.decimal :total_cents
      t.datetime :placed_at
      t.jsonb :metadata

      t.timestamps
    end
  end
end
