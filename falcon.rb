#!/usr/bin/env -S falcon-host
# frozen_string_literal: true

require "falcon/environment/rack"
# Load supervisor extensions used below (Environment, Supervised, MemoryMonitor):
require "async/container/supervisor"

hostname = File.basename(__dir__)

puts "hostname: #{hostname}"
service hostname do
  include Falcon::Environment::Rack

  # This file will be loaded in the main process before forking.
  preload "preload.rb"

  # Default to port 3000 unless otherwise specified.
  port { ENV.fetch("PORT", 3000).to_i }

  # Default to HTTP/1.1 for compatibility with proxies:
  endpoint do
    Async::HTTP::Endpoint
      .parse("http://0.0.0.0:#{port}")
      .with(protocol: Async::HTTP::Protocol::HTTP11)
  end

  include Async::Container::Supervisor::Supervised
end


# Define the supervisor service:
service "supervisor" do
  include Async::Container::Supervisor::Environment

  monitors do
    [
      # Restart workers that exceed 500MB of memory:
      Async::Container::Supervisor::MemoryMonitor.new(
        interval: 10,  # Check every 10 seconds
        limit: 1024 * 1024 * 500  # 500MB limit
      )
    ]
  end
end
