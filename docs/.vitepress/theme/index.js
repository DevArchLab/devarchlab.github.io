import DefaultTheme from 'vitepress/theme'
import TechnologyNav from './TechnologyNav.vue'
import './style.css'

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component('TechnologyNav', TechnologyNav)
  }
}
