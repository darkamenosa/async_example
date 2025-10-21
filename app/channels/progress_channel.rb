# frozen_string_literal: true

class ProgressChannel < ApplicationCable::Channel
  def subscribed
    job_id = params[:job_id]
    Rails.logger.info "✅ Client subscribed to ProgressChannel for job_id: #{job_id}"
    stream_from "progress_#{job_id}"
  end

  def unsubscribed
    Rails.logger.info "❌ Client unsubscribed from ProgressChannel"
  end
end
