import { createConsumer } from '@rails/actioncable'

// Create WebSocket consumer
const consumer = createConsumer()

// Log connection events
console.log('🔌 Action Cable consumer created')

export default consumer
