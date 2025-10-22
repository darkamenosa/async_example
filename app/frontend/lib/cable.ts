import { createConsumer, Consumer } from '@rails/actioncable'

// Lazy consumer instance - only created when accessed in browser
let consumerInstance: Consumer | null = null

/**
 * Get or create the ActionCable consumer
 * SSR-safe: Returns null during server-side rendering
 * Browser: Lazily creates and caches the consumer on first call
 */
function getConsumer(): Consumer | null {
  // SSR check: Only create consumer in browser environment
  if (typeof window === 'undefined') {
    return null
  }

  // Lazy initialization: Create consumer only on first access
  if (!consumerInstance) {
    consumerInstance = createConsumer()
    console.log('🔌 Action Cable consumer created')
  }

  return consumerInstance
}

/**
 * Safe wrapper for consumer.subscriptions
 * Returns a proxy that safely handles SSR by preventing subscription creation
 */
const safeConsumer = {
  get subscriptions() {
    const consumer = getConsumer()
    if (!consumer) {
      // Return mock subscriptions object for SSR
      return {
        create: () => ({
          unsubscribe: () => {},
          perform: () => {},
        }),
      }
    }
    return consumer.subscriptions
  },
}

export default safeConsumer
