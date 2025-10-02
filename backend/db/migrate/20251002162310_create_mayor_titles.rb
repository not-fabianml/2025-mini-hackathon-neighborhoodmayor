class CreateMayorTitles < ActiveRecord::Migration[8.0]
  def change
    create_table :mayor_titles do |t|
      t.references :neighborhood, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.date :week_start
      t.date :week_end
      t.integer :score

      t.timestamps
    end
  end
end
