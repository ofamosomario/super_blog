# frozen_string_literal: true

class CreateRates < ActiveRecord::Migration[8.0]
  def change
    create_table :rates do |t|
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.integer :value, null: false

      t.timestamps
    end
    add_index :rates, [ :post_id, :user_id ], unique: true
    add_check_constraint :rates, "value BETWEEN 1 AND 5", name: "rates_value_range"
  end
end
