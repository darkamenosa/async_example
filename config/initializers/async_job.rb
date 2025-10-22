# require "async/job"
# require "async/job/processor/aggregate"
# require "async/job/processor/redis"
# require "async/job/processor/inline"
# require "async/redis/endpoint"

# Rails.application.configure do
#   # Resolve Redis endpoint from REDIS_URL; fallback to localhost for dev/test.
#   redis_endpoint = Async::Redis::Endpoint.parse(
#     ENV.fetch("REDIS_URL") { "redis://localhost:6379/1" }
#   )

#   config.async_job.define_queue "default" do
#     enqueue Async::Job::Processor::Aggregate
#     # Ensure the job runner connects to the accessory container (or localhost in dev).
#     dequeue Async::Job::Processor::Redis, endpoint: redis_endpoint
#   end

#   config.async_job.define_queue "local" do
#     dequeue Async::Job::Processor::Inline
#   end
# end


require "async/job"
require "async/job/processor/aggregate"
require "async/job/processor/redis"
require "async/job/processor/inline"

Rails.application.configure do
  config.async_job.define_queue "default" do
    enqueue Async::Job::Processor::Aggregate
    dequeue Async::Job::Processor::Redis
  end

  config.async_job.define_queue "local" do
    dequeue Async::Job::Processor::Inline
  end
end
