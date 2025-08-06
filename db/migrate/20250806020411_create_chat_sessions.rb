class CreateChatSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :chat_sessions do |t|
      t.string :name
      t.string :user_identifier, null: false
      t.datetime :started_at, null: false
      t.datetime :ended_at
      t.integer :messages_count, default: 0, null: false

      t.timestamps
    end

    add_index :chat_sessions, :user_identifier
    add_index :chat_sessions, :started_at
    add_index :chat_sessions, :created_at
  end
end
