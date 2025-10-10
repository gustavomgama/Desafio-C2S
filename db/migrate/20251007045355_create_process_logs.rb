class CreateProcessLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :process_logs do |t|
      t.jsonb :data
      t.boolean :error
      t.string :status

      t.timestamps
    end
  end
end
