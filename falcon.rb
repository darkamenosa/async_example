#!/usr/bin/env -S falcon-host
# frozen_string_literal: true

require "falcon/environment/rack"
# Load supervisor support via Falcon’s environment wrapper (pulls in async-container-supervisor):
require "falcon/environment/supervisor"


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
end


service "supervisor" do
  include Falcon::Environment::Supervisor

  # Place the supervisor control socket under tmp for safe write access.
  def ipc_path
    File.expand_path("tmp/supervisor.ipc", __dir__)
  end
end
