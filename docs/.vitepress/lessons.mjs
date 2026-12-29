// Each topic appears once in the menu. Its links follow the current implementation.
export const topics = [
  { id: 'collection', text: 'Collection & table views', description: 'Switch between a grid and a table. Follow a selected book as the order changes.' },
  { id: 'composition', text: 'Compositional layouts', description: 'Combine a horizontal shelf, a waterfall grid and full-width rows. Expand a tile to see what moves.' }
]

const standard = { collection: 'collection-table-views', composition: 'compositional-layouts' }
const mixed = { collection: 'grids-and-lists', composition: 'mixed-layouts' }

export const implementations = [
  { base: '/ios/', platform: 'iOS', name: 'UIKit', language: 'Swift', pages: standard },
  { base: '/ios/swiftui/', platform: 'iOS', name: 'SwiftUI', language: 'Swift', pages: mixed },
  { base: '/android/views/', platform: 'Android', name: 'Android Views', language: 'Java + XML', pages: standard },
  { base: '/android/', platform: 'Android', name: 'Jetpack Compose', language: 'Kotlin', pages: mixed },
  { base: '/web/', platform: 'Web', name: 'H5', language: 'JavaScript', pages: standard },
  { base: '/web/vue/', platform: 'Web', name: 'Vue 3', language: 'TypeScript', pages: standard }
]

export function topicLink(implementation, id) {
  return implementation.base + implementation.pages[id]
}

function menu(implementation) {
  return [{
    text: 'UI components',
    items: [{
      text: 'Lists & grids',
      link: '/',
      collapsed: false,
      items: topics.map(({ id, text }) => ({ text, link: topicLink(implementation, id) }))
    }]
  }]
}

export const sidebar = { '/': menu(implementations[0]) }
for (const implementation of implementations) {
  sidebar[implementation.base] = menu(implementation)
}
