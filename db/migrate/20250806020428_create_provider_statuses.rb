class CreateProviderStatuses < ActiveRecord::Migration[8.0]
  def change
    create_table :provider_statuses do |t|
      t.string :provider, null: false
      t.string :status, null: false
      t.float :response_time
      t.text :error_message
      t.datetime :checked_at, null: false

      t.timestamps
    end

    add_index :provider_statuses, [ :provider, :checked_at ]
    add_index :provider_statuses, :checked_at
    add_index :provider_statuses, :status
  end
end
