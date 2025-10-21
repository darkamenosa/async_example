class Report < ApplicationRecord
  validates :job_id, presence: true, uniqueness: true
  validates :status, presence: true
  validates :percentage, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  # Scopes for filtering reports
  scope :recent, -> { order(created_at: :desc) }
  scope :in_progress, -> { where(status: [ "queued", "processing" ]) }
  scope :completed, -> { where(status: "completed") }

  # Broadcast changes to all subscribed clients
  after_commit :broadcast_update

  private

  def broadcast_update
    ActionCable.server.broadcast(
      "reports_channel",
      {
        type: "report_update",
        report: {
          id: id,
          job_id: job_id,
          status: status,
          percentage: percentage,
          message: message,
          timestamp: updated_at.iso8601,
          started_at: started_at&.iso8601,
          completed_at: completed_at&.iso8601,
          created_at: created_at.iso8601,
          updated_at: updated_at.iso8601
        }
      }
    )
  end
end
