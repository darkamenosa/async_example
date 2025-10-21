class CreateReports < ActiveRecord::Migration[8.0]
  def change
    create_table :reports do |t|
      t.string :job_id
      t.string :status
      t.integer :percentage
      t.text :message
      t.datetime :started_at
      t.datetime :completed_at

      t.timestamps
    end
    add_index :reports, :job_id, unique: true
  end
end
