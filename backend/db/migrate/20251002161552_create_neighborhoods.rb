class CreateNeighborhoods < ActiveRecord::Migration[8.0]
  def change
    create_table :neighborhoods do |t|
      t.string :name
      t.string :emoji
      t.string :color
      t.string :huddle_neighborhood_id
      t.boolean :is_active

      t.timestamps
    end
  end
end
