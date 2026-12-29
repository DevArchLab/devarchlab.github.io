import { defineConfig } from 'vitepress'

export default defineConfig({
  title: 'DevArchLab',
  description: 'Learn software architecture by tracing the same reading list through six working examples.',
  head: [['link', { rel: 'icon', href: '/mark.svg' }]],
  themeConfig: {
    logo: '/mark.svg',
    search: { provider: 'local', options: { translations: {
      button: { buttonText: 'Search handbook', buttonAriaLabel: 'Search handbook' }
    } } },
    nav: [
      { text: 'Handbook', link: '/', activeMatch: '^/(?!examples)' },
      { text: 'Code examples', link: '/examples' }
    ],
    socialLinks: [{ icon: 'github', link: 'https://github.com/DevArchLab/devarchlab.github.io' }],
    sidebar: [
      { text: 'Foundations', items: [
        { text: 'Request lifecycle', link: '/' },
        { text: 'Code examples', link: '/examples' }
      ] },
      { text: 'UI architecture', items: [
        { text: 'MVC', link: '/patterns/mvc' },
        { text: 'MVVM', link: '/patterns/mvvm' }
      ] },
      { text: 'Data access', items: [
        { text: 'Repository pattern', link: '/patterns/repository' },
        { text: 'Cache-aside', link: '/patterns/cache' }
      ] },
      { text: 'Messaging', items: [
        { text: 'Publish–subscribe', link: '/patterns/events' }
      ] },
      { text: 'iOS · UIKit', items: [
        { text: 'Collection & table views', link: '/ios/collection-table-views' },
        { text: 'Compositional layouts', link: '/ios/compositional-layouts' }
      ] },
      { text: 'iOS · SwiftUI', items: [
        { text: 'Grids & lists', link: '/ios/swiftui/grids-and-lists' },
        { text: 'Mixed layouts & waterfall', link: '/ios/swiftui/mixed-layouts' }
      ] },
      { text: 'Android · Compose', items: [
        { text: 'Grids & lists', link: '/android/grids-and-lists' },
        { text: 'Mixed layouts & waterfall', link: '/android/mixed-layouts' }
      ] },
      { text: 'Web · H5', items: [
        { text: 'Collection & table views', link: '/web/collection-table-views' },
        { text: 'Compositional layouts & waterfall', link: '/web/compositional-layouts' }
      ] },
      { text: 'Web · Vue 3 + TypeScript', items: [
        { text: 'Collection & table views', link: '/web/vue/collection-table-views' },
        { text: 'Compositional layouts & waterfall', link: '/web/vue/compositional-layouts' }
      ] }
    ],
    outline: { label: 'On this page', level: 2 },
    docFooter: { prev: 'Previous', next: 'Next' }
  }
})
