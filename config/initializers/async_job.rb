require "async/job"
require "async/job/processor/aggregate"
require "async/job/processor/redis"
require "async/job/processor/inline"
require "async/redis/endpoint"

Rails.application.configure do
  # Resolve Redis endpoint from REDIS_URL when present; fallback to localhost for dev/test.
  redis_endpoint = if ENV["REDIS_URL"].present?
    Async::Redis::Endpoint.parse(ENV["REDIS_URL"]) # e.g. redis://async_example-redis:6379/1
  else
    Async::Redis.local_endpoint
  end

  config.async_job.define_queue "default" do
    enqueue Async::Job::Processor::Aggregate
    # Important: pass endpoint so the job runner connects to the accessory container, not localhost.
    dequeue Async::Job::Processor::Redis, endpoint: redis_endpoint
  end

  config.async_job.define_queue "local" do
    dequeue Async::Job::Processor::Inline
  end
end
