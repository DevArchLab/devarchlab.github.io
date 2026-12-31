// Each topic appears once in the menu. Its links follow the current implementation.
export const topics = [
  { id: 'collection', group: 'Lists & grids', text: 'Collection & table views', description: 'Switch between a grid and a table. Follow a selected book as the order changes.' },
  { id: 'composition', group: 'Lists & grids', text: 'Compositional layouts', description: 'Combine a horizontal shelf, a waterfall grid and full-width rows. Expand a tile to see what moves.' },
  { id: 'video', group: 'Media', text: 'Video player', description: 'Pause a balloon flight, jump to six seconds and follow the playback events.' }
]

const standard = { video: 'video-player', collection: 'collection-table-views', composition: 'compositional-layouts' }
const mixed = { video: 'video-player', collection: 'grids-and-lists', composition: 'mixed-layouts' }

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
    link: '/',
    items: [...new Set(topics.map(topic => topic.group))].map(group => ({
      text: group,
      collapsed: false,
      items: topics.filter(topic => topic.group === group)
        .map(({ id, text }) => ({ text, link: topicLink(implementation, id) }))
    }))
  }]
}

export const sidebar = { '/': menu(implementations[0]) }
for (const implementation of implementations) {
  sidebar[implementation.base] = menu(implementation)
}
