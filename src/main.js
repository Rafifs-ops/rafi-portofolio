import { createApp } from 'vue'
import App from './App.vue'
import router from './router'
import AOS from 'aos'
import 'aos/dist/aos.css'

// Bootstrap
import 'bootstrap'
import 'bootstrap/dist/css/bootstrap.css'
import 'bootstrap-icons/font/bootstrap-icons.css'

// Futuristic Cosmic Theme
import './assets/futuristic.css'

AOS.init({
  duration: 750,
  once: true,
  offset: 50,
  easing: 'ease-out-cubic'
})

const app = createApp(App)
app.use(router)
app.mount('#app')
