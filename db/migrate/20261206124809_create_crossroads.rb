class CreateCrossroads < ActiveRecord::Migration[8.1]
  def change
    create_table :crossroads do |t|
      t.references :kiroroku, null: false, foreign_key: true
      t.integer :year, null: false
      t.integer :age, null: false
      t.string :choice_a, null: false
      t.string :choice_b, null: false
      t.integer :selected_choice, null: false
      t.text :detail
      t.integer :publication_status, null: false, default: 0

      t.timestamps
    end
  end
end
