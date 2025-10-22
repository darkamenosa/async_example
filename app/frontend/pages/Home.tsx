import { Head } from '@inertiajs/react'
import { useState, useEffect } from 'react'
import { Button } from '@/components/ui/button'
import consumer from '@/lib/cable'

interface HomeProps {
  message: string
  initial_reports?: JobProgress[]
}

interface JobProgress {
  id?: number
  job_id: string
  percentage: number
  message: string
  status: string
  timestamp?: string
  started_at?: string
  completed_at?: string
  created_at?: string
  updated_at?: string
}

export default function Home({ message, initial_reports = [] }: HomeProps) {
  const [jobs, setJobs] = useState<Map<string, JobProgress>>(() => {
    // Initialize with reports from database
    const initialMap = new Map<string, JobProgress>()
    if (initial_reports && Array.isArray(initial_reports)) {
      initial_reports.forEach(report => {
        if (report && report.job_id) {
          initialMap.set(report.job_id, report)
        }
      })
    }
    return initialMap
  })
  const [isProcessing, setIsProcessing] = useState(false)

  // Helper function to safely format dates
  // Using explicit locale and timezone to ensure server/client consistency
  const formatTime = (dateString?: string): string => {
    if (!dateString) return 'N/A'
    try {
      const date = new Date(dateString)
      if (isNaN(date.getTime())) return 'N/A'
      // Use ISO string with explicit formatting to avoid SSR hydration mismatches
      return date.toLocaleTimeString('en-US', {
        hour: '2-digit',
        minute: '2-digit',
        second: '2-digit',
        hour12: true,
        timeZone: 'UTC' // Use UTC for consistency, or specify your server's timezone
      })
    } catch {
      return 'N/A'
    }
  }

  // Subscribe to ReportsChannel on mount to receive updates across all tabs
  useEffect(() => {
    console.log('📡 Subscribing to ReportsChannel for multi-tab sync')

    const subscription = consumer.subscriptions.create('ReportsChannel', {
      connected() {
        console.log('🟢 Connected to ReportsChannel (all reports)')
      },
      disconnected() {
        console.log('🔴 Disconnected from ReportsChannel')
      },
      received(data: { type: string; report: JobProgress }) {
        console.log('📨 ReportsChannel update:', data)

        if (data.type === 'report_update' && data.report) {
          setJobs(prev => {
            const updated = new Map(prev)
            updated.set(data.report.job_id, data.report)
            return updated
          })
        }
      }
    })

    return () => {
      console.log('🔌 Unsubscribing from ReportsChannel')
      subscription.unsubscribe()
    }
  }, [])

  const startJob = async () => {
    try {
      setIsProcessing(true)
      console.log('🚀 Starting job...')

      const response = await fetch('/trigger_job', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') || ''
        }
      })

      const data = await response.json()
      console.log('✅ Job queued:', data)

      // Add the newly created report to the list immediately
      // Updates will come automatically via ReportsChannel
      if (data.report) {
        setJobs(prev => {
          const updated = new Map(prev)
          updated.set(data.report.job_id, data.report)
          return updated
        })
      }

      setIsProcessing(false)
    } catch (error) {
      console.error('❌ Error starting job:', error)
      setIsProcessing(false)
    }
  }

  return (
    <>
      <Head title="Real-time Job Processing Demo" />

      <div className="min-h-screen bg-gradient-to-br from-slate-900 via-purple-900 to-slate-900">
        <div className="container mx-auto px-4 py-16">
          {/* Header */}
          <div className="text-center mb-12">
            <h1 className="text-5xl font-bold text-white mb-4">
              {message}
            </h1>
            <p className="text-xl text-purple-200 mb-8">
              Hello Real-time background job processing with Action Cable + Redis
            </p>

            <Button
              onClick={startJob}
              disabled={isProcessing}
              size="lg"
              className="bg-purple-600 hover:bg-purple-700 text-white px-8 py-6 text-lg"
            >
              {isProcessing ? 'Starting Job...' : 'Generate Report'}
            </Button>
          </div>

          {/* Jobs List */}
          <div className="max-w-4xl mx-auto space-y-6">
            {Array.from(jobs.values()).reverse().map((job) => (
              <div
                key={job.job_id}
                className="bg-white/10 backdrop-blur-lg rounded-lg p-6 border border-white/20 shadow-xl"
              >
                <div className="flex items-center justify-between mb-4">
                  <div className="flex items-center gap-3">
                    <div className={`w-3 h-3 rounded-full ${
                      job.status === 'completed'
                        ? 'bg-green-400'
                        : job.status === 'processing'
                        ? 'bg-blue-400 animate-pulse'
                        : 'bg-yellow-400'
                    }`} />
                    <span className="text-white font-medium">
                      Job ID: {job.job_id.substring(0, 8)}...
                    </span>
                  </div>
                  <span className="text-purple-200 text-sm">
                    {job.percentage}%
                  </span>
                </div>

                {/* Progress Bar */}
                <div className="bg-slate-700 rounded-full h-3 mb-3 overflow-hidden">
                  <div
                    className={`h-full rounded-full transition-all duration-500 ease-out ${
                      job.status === 'completed'
                        ? 'bg-green-500'
                        : 'bg-gradient-to-r from-blue-500 to-purple-500'
                    }`}
                    style={{ width: `${job.percentage}%` }}
                  />
                </div>

                {/* Status Message */}
                <p className="text-purple-100 text-sm">
                  {job.message}
                </p>

                {/* Timestamps */}
                <div className="flex gap-4 mt-2 text-purple-300 text-xs">
                  {job.started_at && (
                    <span>Started: {formatTime(job.started_at)}</span>
                  )}
                  {job.completed_at && (
                    <span>Completed: {formatTime(job.completed_at)}</span>
                  )}
                  {!job.completed_at && (
                    <span>Updated: {formatTime(job.timestamp || job.updated_at)}</span>
                  )}
                </div>
              </div>
            ))}

            {jobs.size === 0 && (
              <div className="text-center py-12">
                <p className="text-purple-200 text-lg">
                  No jobs yet. Click the button above to start processing!
                </p>
              </div>
            )}
          </div>

          {/* Tech Stack Info */}
          <div className="max-w-4xl mx-auto mt-16 bg-white/5 backdrop-blur rounded-lg p-8 border border-white/10">
            <h3 className="text-2xl font-bold text-white mb-4">
              How This Works
            </h3>
            <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-6 text-purple-100">
              <div>
                <h4 className="font-semibold text-white mb-2">1. Database Persistence</h4>
                <p className="text-sm">
                  Job progress is saved to SQLite database in real-time, persisting across page refreshes
                </p>
              </div>
              <div>
                <h4 className="font-semibold text-white mb-2">2. Async Jobs</h4>
                <p className="text-sm">
                  Background jobs are processed asynchronously using async-job with Redis backend
                </p>
              </div>
              <div>
                <h4 className="font-semibold text-white mb-2">3. Action Cable</h4>
                <p className="text-sm">
                  Real-time WebSocket broadcasts via Action Cable with Async::Cable for fiber support
                </p>
              </div>
              <div>
                <h4 className="font-semibold text-white mb-2">4. Multi-Tab Sync</h4>
                <p className="text-sm">
                  Open multiple tabs and watch them all update simultaneously. Changes broadcast to all connected clients!
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </>
  )
}
