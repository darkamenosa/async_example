# frozen_string_literal: true

class HomeController < ApplicationController
  def index
    # Load recent reports from database
    reports = Report.recent.limit(50).map do |report|
      {
        job_id: report.job_id,
        percentage: report.percentage,
        message: report.message,
        status: report.status,
        timestamp: report.updated_at.iso8601,
        started_at: report.started_at&.iso8601,
        completed_at: report.completed_at&.iso8601
      }
    end

    render inertia: "Home", props: {
      message: "Welcome to Real-time Job Processing Demo",
      initial_reports: reports
    }
  end

  def trigger_job
    job_id = SecureRandom.uuid
    Rails.logger.info "🎯 Triggering job with ID: #{job_id}"

    # Create initial report record
    report = Report.create!(
      job_id: job_id,
      status: "queued",
      percentage: 0,
      message: "Job queued...",
      started_at: Time.current
    )

    # Queue the background job
    ProcessReportJob.perform_later(job_id)

    render json: {
      job_id: job_id,
      status: "Job queued successfully",
      report: {
        id: report.id,
        job_id: report.job_id,
        status: report.status,
        percentage: report.percentage,
        message: report.message,
        timestamp: report.updated_at.iso8601,
        started_at: report.started_at&.iso8601,
        completed_at: report.completed_at&.iso8601,
        created_at: report.created_at.iso8601,
        updated_at: report.updated_at.iso8601
      }
    }
  end

  # Test endpoint to manually broadcast a message
  def test_broadcast
    job_id = params[:job_id] || SecureRandom.uuid

    ActionCable.server.broadcast(
      "progress_#{job_id}",
      {
        job_id: job_id,
        percentage: 50,
        message: "Test broadcast message",
        status: "testing",
        timestamp: Time.current.iso8601
      }
    )

    render json: { job_id: job_id, message: "Test broadcast sent" }
  end
end
