import { request } from '../../../examples/request.js'
import { mvc } from '../../../examples/mvc.js'
import { mvvm } from '../../../examples/mvvm.js'
import { repository } from '../../../examples/repository.js'
import { cache } from '../../../examples/cache.js'
import { events } from '../../../examples/events.js'

const view = ['screen', 'View', 'Bookmark button']
const scenarios = {
  request: {
    choices: ['Found', 'Missing'],
    nodes: [['screen', 'Client', 'Browser'], ['server', 'API', 'Book service'], ['db', 'Database', 'Books table']],
    labels: ['HTTP', 'Query'],
    run: missing => request(missing ? 99 : 42)
  },
  mvc: {
    choices: ['Save', 'Remove'],
    nodes: [view, ['server', 'Controller', 'Input handler'], ['book', 'Model', 'Book']],
    labels: ['Tap', 'Toggle'], run: mvc
  },
  mvvm: {
    choices: ['Save', 'Remove'],
    nodes: [view, ['layers', 'ViewModel', 'Button state'], ['book', 'Model', 'Book']],
    labels: ['Bind', 'Toggle'], run: mvvm
  },
  repository: {
    choices: ['Online', 'Offline'],
    nodes: [['screen', 'Shelf', 'Reading list'], ['layers', 'Repository', 'Book access'], ['server', 'Service', 'Remote API']],
    alternate: ['db', 'Snapshot', 'Local copy'],
    labels: ['List', 'Read'], run: repository
  },
  cache: {
    choices: ['Cold', 'Warm'],
    nodes: [['layers', 'Cache', 'Memory'], ['server', 'API', 'Book service'], ['db', 'Database', 'Books table']],
    labels: ['Lookup', 'On miss'], run: cache
  },
  events: {
    choices: ['All', 'Muted'],
    nodes: [view, ['layers', 'Event bus', 'Book events'], ['server', 'Listeners', 'Shelf + alert']],
    alternate: ['server', 'Listener', 'Shelf only'],
    labels: ['Publish', 'Deliver'], run: events
  }
}
export default scenarios
