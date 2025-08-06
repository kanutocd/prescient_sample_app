class CreateMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :messages do |t|
      t.references :chat_session, null: false, foreign_key: true
      t.text :content, null: false
      t.string :role, null: false
      t.string :provider_used
      t.string :model_used
      t.float :response_time

      t.timestamps
    end

    add_index :messages, [ :chat_session_id, :created_at ]
    add_index :messages, :role
    add_index :messages, :provider_used
    add_index :messages, :created_at
  end
end
