import DefaultTheme from 'vitepress/theme'
import Trace from './Trace.vue'
import './style.css'

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) {
    app.component('FlowTrace', Trace)
  }
}
