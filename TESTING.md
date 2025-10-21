# Testing & Debugging Guide

This guide helps you verify that the real-time job processing demo is working correctly.

## Prerequisites

1. **Redis must be running** (required for both jobs and Action Cable)
   ```bash
   redis-server
   ```

2. **Install dependencies**
   ```bash
   bundle install
   npm install
   ```

## Starting the Application

```bash
bin/dev
```

This will start:
- Rails server (Falcon)
- Vite dev server
- Job processor

## Debugging Steps

### Step 1: Check Redis Connection

```bash
# Connect to Redis CLI
redis-cli

# Check if Redis is receiving messages
> SUBSCRIBE progress_*
```

### Step 2: Check Server Logs

When you trigger a job, you should see these logs in your Rails console:

```
🎯 Triggering job with ID: <uuid>
🚀 ProcessReportJob started for job_id: <uuid>
📡 Broadcasting to progress_<uuid>: {...}
✅ ProcessReportJob completed for job_id: <uuid>
```

When a client subscribes to a channel:

```
✅ Client subscribed to ProgressChannel for job_id: <uuid>
```

### Step 3: Check Browser Console

Open browser DevTools console. You should see:

```
🔌 Action Cable consumer created
🚀 Starting job...
✅ Job queued: {job_id: "...", status: "..."}
📡 Subscribing to ProgressChannel for job_id: <uuid>
🟢 WebSocket connected for job: <uuid>
📨 Received progress update: {...}
```

### Step 4: Test Broadcasting Manually

You can test if broadcasts work without running a job:

```bash
# In Rails console
rails console

# Subscribe to a test job
job_id = "test-123"

# Broadcast a test message
ActionCable.server.broadcast(
  "progress_#{job_id}",
  {
    job_id: job_id,
    percentage: 50,
    message: "Test message",
    status: "testing",
    timestamp: Time.current.iso8601
  }
)
```

Or use the test endpoint via HTTP:

```bash
curl -X POST http://localhost:3000/test_broadcast \
  -H "Content-Type: application/json" \
  -d '{"job_id": "test-123"}'
```

Then subscribe in the browser console:

```javascript
// Create a subscription
const subscription = consumer.subscriptions.create(
  { channel: 'ProgressChannel', job_id: 'test-123' },
  {
    connected() { console.log('Connected!') },
    received(data) { console.log('Received:', data) }
  }
)
```

## Common Issues

### 1. No broadcasts received

**Check if Redis is running:**
```bash
redis-cli ping
# Should return: PONG
```

**Check cable.yml configuration:**
- Development should use `adapter: redis`
- URL should point to your Redis instance

### 2. WebSocket connection fails

**Check browser console for errors:**
- CORS issues
- WebSocket upgrade failure
- Authentication issues

**Verify Action Cable is mounted:**
```bash
rails routes | grep cable
# Should show: /cable
```

### 3. Jobs not running

**Check if async-job is configured:**
```ruby
# config/environments/development.rb
config.active_job.queue_adapter = :async_job
```

**Check job queue:**
```bash
rails console
> Async::Job.backend
```

### 4. Broadcasts sent but not received

**Check Redis subscriptions:**
```bash
redis-cli
> PUBSUB CHANNELS
# Should show channels like: async_example_production:progress_<uuid>
```

**Monitor Redis traffic:**
```bash
redis-cli monitor
```

## Verification Checklist

- [ ] Redis is running and accessible
- [ ] Rails server is running (Falcon)
- [ ] Browser console shows WebSocket connection
- [ ] Server logs show job execution
- [ ] Server logs show broadcasts being sent
- [ ] Browser console shows received messages
- [ ] UI updates with progress

## Expected Flow

1. User clicks "Generate Report"
2. `POST /trigger_job` creates Report record in database
3. Job is queued to `default` queue (Redis)
4. All tabs are already subscribed to `ReportsChannel`
5. Job worker picks up the job
6. Job updates Report record at each step
7. ActiveRecord after_commit callback broadcasts update
8. Action Cable pushes updates to ALL subscribed clients
9. React components in all tabs receive updates and re-render

## Multi-Tab Synchronization Testing

This is the coolest feature! Test it like this:

1. **Open multiple browser tabs** to http://localhost:3000
2. **Click "Generate Report" in one tab**
3. **Watch all tabs update simultaneously** in real-time
4. **Refresh one tab** - it reloads with current state from database
5. **Open a new tab** - it loads all existing jobs and continues receiving updates

All tabs stay perfectly synchronized!

## Network Tab

Check the Network tab in DevTools:
- Look for WebSocket connection to `/cable`
- Should show "101 Switching Protocols"
- Messages tab should show incoming frames

## Architecture

```
Browser (React)
    ↓ WebSocket
Action Cable (/cable)
    ↓ Redis PubSub
Background Job (async-job)
    ↓ Redis Queue
Job Worker (ProcessReportJob)
```

All components communicate via Redis!
