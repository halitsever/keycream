import type { Theme } from 'vitepress'
import '@fontsource-variable/bricolage-grotesque/opsz.css'
import './styles/base.css'
import './styles/prose.css'
import Layout from './Layout.vue'
import DownloadButton from './components/DownloadButton.vue'
import DoubleClickTest from './components/DoubleClickTest.vue'
import Faq from './components/Faq.vue'
import KlavyeCalisma from './components/KlavyeCalisma.vue'
import KlavyeTesti from './components/KlavyeTesti.vue'
import MouseDpiTest from './components/MouseDpiTest.vue'
import PackSample from './components/PackSample.vue'
import SocdTest from './components/SocdTest.vue'
import SoundBoard from './components/SoundBoard.vue'
import SwitchPress from './components/SwitchPress.vue'

export default {
  Layout,
  enhanceApp({ app }) {
    app.component('DownloadButton', DownloadButton)
    app.component('DoubleClickTest', DoubleClickTest)
    app.component('Faq', Faq)
    app.component('KlavyeCalisma', KlavyeCalisma)
    app.component('KlavyeTesti', KlavyeTesti)
    app.component('MouseDpiTest', MouseDpiTest)
    app.component('PackSample', PackSample)
    app.component('SocdTest', SocdTest)
    app.component('SoundBoard', SoundBoard)
    app.component('SwitchPress', SwitchPress)
  },
} satisfies Theme
