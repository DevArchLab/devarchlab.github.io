import { defineConfig } from 'vitepress'
import { sidebar } from './lessons.mjs'

export default defineConfig({
  title: 'DevArchLab',
  description: 'Compare collection views, tables, waterfall layouts and video playback across iOS, Android and the web.',
  head: [['link', { rel: 'icon', href: '/mark.svg' }]],
  themeConfig: {
    logo: '/mark.svg',
    search: { provider: 'local', options: { translations: {
      button: { buttonText: 'Search handbook', buttonAriaLabel: 'Search handbook' }
    } } },
    socialLinks: [{ icon: 'github', link: 'https://github.com/DevArchLab/devarchlab.github.io' }],
    sidebar,
    outline: { label: 'On this page', level: 2 },
    docFooter: { prev: 'Previous', next: 'Next' }
  }
})
