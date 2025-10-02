class CreateScoreEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :score_events do |t|
      t.references :user, null: false, foreign_key: true
      t.references :neighborhood, null: false, foreign_key: true
      t.integer :points
      t.string :source
      t.datetime :occurred_at

      t.timestamps
    end
  end
end
