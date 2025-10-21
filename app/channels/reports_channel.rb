# frozen_string_literal: true

class ReportsChannel < ApplicationCable::Channel
  def subscribed
    Rails.logger.info "✅ Client subscribed to ReportsChannel (all reports)"
    stream_from "reports_channel"
  end

  def unsubscribed
    Rails.logger.info "❌ Client unsubscribed from ReportsChannel"
  end
end
