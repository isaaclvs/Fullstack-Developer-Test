class CreateImports < ActiveRecord::Migration[7.1]
  def change
    create_table :imports do |t|
      t.integer :status
      t.integer :processed_rows
      t.integer :total_rows

      t.timestamps
    end
  end
end
