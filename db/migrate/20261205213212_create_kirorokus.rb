class CreateKirorokus < ActiveRecord::Migration[8.1]
  def change
    create_table :kirorokus do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :title
      t.text :description
      t.integer :publication_status, null: false, default: 0
      t.string :share_token, null: false

      t.timestamps
    end

    add_index :kirorokus, :share_token, unique: true
  end
end
