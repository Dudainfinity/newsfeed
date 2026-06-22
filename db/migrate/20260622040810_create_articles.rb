class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.string :external_id
      t.string :title
      t.string :url
      t.string :source
      t.integer :points
      t.datetime :posted_at

      t.timestamps
    end
    add_index :articles, :external_id, unique: true
  end
end
