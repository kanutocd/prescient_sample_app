class CreateDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :documents do |t|
      t.string :title, null: false
      t.text :content, null: false
      t.string :document_type, null: false
      t.text :embedding
      t.json :metadata
      t.datetime :uploaded_at, null: false

      t.timestamps
    end

    add_index :documents, :document_type
    add_index :documents, :uploaded_at
    add_index :documents, :created_at
    add_index :documents, :title
  end
end
