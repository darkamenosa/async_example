# frozen_string_literal: true

class ProcessReportJob < ApplicationJob
  queue_as :default

  def perform(job_id)
    Rails.logger.info "🚀 ProcessReportJob started for job_id: #{job_id}"

    # Create initial report record
    report = Report.find_or_create_by!(job_id: job_id) do |r|
      r.status = "processing"
      r.percentage = 0
      r.message = "Starting report generation..."
      r.started_at = Time.current
    end

    update_progress(report, 0, "Starting report generation...", "processing")

    # Step 1: Fetch data
    update_progress(report, 20, "Fetching data from database...", "processing")
    sleep(2) # Simulate work

    # Step 2: Process data
    update_progress(report, 40, "Processing and analyzing data...", "processing")
    sleep(2) # Simulate work

    # Step 3: Generate charts
    update_progress(report, 60, "Generating charts and visualizations...", "processing")
    sleep(2) # Simulate work

    # Step 4: Compile report
    update_progress(report, 80, "Compiling final report...", "processing")
    sleep(2) # Simulate work

    # Step 5: Complete
    update_progress(report, 100, "Report generated successfully!", "completed")
    report.update!(completed_at: Time.current)

    Rails.logger.info "✅ ProcessReportJob completed for job_id: #{job_id}"
  end

  private

  def update_progress(report, percentage, message, status)
    report.update!(
      percentage: percentage,
      message: message,
      status: status
    )

    Rails.logger.info "💾 Updated report #{report.job_id}: #{percentage}% - #{message}"

    # The after_commit callback on Report will broadcast to all tabs
    # Also broadcast to individual job channel for backward compatibility
    ActionCable.server.broadcast(
      "progress_#{report.job_id}",
      {
        job_id: report.job_id,
        percentage: percentage,
        message: message,
        status: status,
        timestamp: Time.current.iso8601
      }
    )
  end
end
