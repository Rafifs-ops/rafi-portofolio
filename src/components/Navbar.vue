<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'

const route = useRoute()
const router = useRouter()

const isMenuOpen = ref(false)
const isScrolled = ref(false)
const activeSection = ref('profile')

const navLinks = [
  { name: 'Home', target: 'profile' },
  { name: 'Skills', target: 'skills' },
  { name: 'Projects', target: 'projects' },
  { name: 'Certificates', target: 'certificates' },
  { name: 'Contact', target: 'contact' }
]

const toggleMenu = () => {
  isMenuOpen.value = !isMenuOpen.value
}

const navigateToSection = async (targetId) => {
  isMenuOpen.value = false

  if (route.path !== '/') {
    await router.push('/')
    setTimeout(() => {
      const el = document.getElementById(targetId)
      if (el) el.scrollIntoView({ behavior: 'smooth' })
    }, 120)
    return
  }

  if (targetId === 'profile') {
    window.scrollTo({ top: 0, behavior: 'smooth' })
    return
  }

  const element = document.getElementById(targetId)
  if (element) {
    element.scrollIntoView({ behavior: 'smooth' })
  }
}

const handleScroll = () => {
  isScrolled.value = window.scrollY > 24
  // Navbar is hidden at the very top, so close the mobile drawer with it.
  if (!isScrolled.value) isMenuOpen.value = false

  if (route.path !== '/') return

  const scrollPos = window.scrollY + 180
  for (let i = navLinks.length - 1; i >= 0; i--) {
    const id = navLinks[i].target
    const el = document.getElementById(id)
    if (el && el.offsetTop <= scrollPos) {
      activeSection.value = id
      break
    }
  }
}

onMounted(() => {
  window.addEventListener('scroll', handleScroll, { passive: true })
  handleScroll()
})

onUnmounted(() => {
  window.removeEventListener('scroll', handleScroll)
})
</script>

<template>
  <header class="nav-wrap" :class="{ 'is-scrolled': isScrolled }" :inert="!isScrolled">
    <div class="container">
      <nav class="nav-bar">
        <div class="nav-side d-none d-lg-block" aria-hidden="true"></div>

        <div class="nav-links d-none d-lg-flex">
          <a
            v-for="link in navLinks"
            :key="link.name"
            :href="`#${link.target}`"
            class="nav-link-item"
            :class="{ active: route.path === '/' && activeSection === link.target }"
            @click.prevent="navigateToSection(link.target)"
          >
            {{ link.name }}
          </a>
        </div>

        <div class="nav-side d-none d-lg-flex align-items-center justify-content-end">
          <button type="button" class="btn-neon nav-cta" @click="navigateToSection('contact')">
            <span>Hire Me</span>
            <i class="bi bi-arrow-up-right"></i>
          </button>
        </div>

        <button
          type="button"
          class="burger d-lg-none"
          :class="{ active: isMenuOpen }"
          :aria-expanded="isMenuOpen"
          aria-label="Toggle menu"
          @click="toggleMenu"
        >
          <span></span>
          <span></span>
        </button>
      </nav>
    </div>

    <Transition name="drawer">
      <div v-if="isMenuOpen" class="drawer d-lg-none">
        <div class="container">
          <div class="drawer-card">
            <a
              v-for="(link, i) in navLinks"
              :key="link.name"
              :href="`#${link.target}`"
              class="drawer-link"
              :class="{ active: activeSection === link.target }"
              @click.prevent="navigateToSection(link.target)"
            >
              <span class="font-mono-tech drawer-idx">0{{ i + 1 }}</span>
              <span>{{ link.name }}</span>
              <i class="bi bi-arrow-up-right ms-auto"></i>
            </a>
            <button type="button" class="btn-neon w-100 mt-3" @click="navigateToSection('contact')">
              <span>Hire Me</span>
              <i class="bi bi-arrow-up-right"></i>
            </button>
          </div>
        </div>
      </div>
    </Transition>
  </header>
</template>

<style scoped>
.nav-wrap {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  z-index: 1030;
  padding: 10px 0;
  /* Hidden while the page is at the very top; slides in once scrolled */
  opacity: 0;
  transform: translateY(-110%);
  pointer-events: none;
  transition: transform 0.45s var(--ease), opacity 0.35s ease;
}

.nav-wrap.is-scrolled {
  opacity: 1;
  transform: translateY(0);
  pointer-events: auto;
}

.nav-bar {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 16px;
  padding: 10px 12px;
  border-radius: 999px;
  border: 1px solid transparent;
  transition: all 0.35s var(--ease);
}

.nav-wrap.is-scrolled .nav-bar {
  background: rgba(12, 10, 23, 0.72);
  border-color: var(--line);
  backdrop-filter: blur(18px) saturate(140%);
  -webkit-backdrop-filter: blur(18px) saturate(140%);
  box-shadow: 0 18px 40px -20px rgba(0, 0, 0, 0.8);
}

.nav-side {
  flex: 1;
}

/* Below desktop the bar only holds the menu button: drop the empty glass
   pill and let the button float on its own. */
@media (max-width: 991.98px) {
  .nav-wrap.is-scrolled .nav-bar {
    background: transparent;
    border-color: transparent;
    backdrop-filter: none;
    -webkit-backdrop-filter: none;
    box-shadow: none;
  }

  .nav-wrap.is-scrolled .burger {
    background: rgba(12, 10, 23, 0.78);
    backdrop-filter: blur(18px) saturate(140%);
    -webkit-backdrop-filter: blur(18px) saturate(140%);
    box-shadow: 0 12px 30px -12px rgba(0, 0, 0, 0.85), 0 0 24px -10px rgba(139, 92, 246, 0.6);
  }
}

.nav-links {
  align-items: center;
  gap: 4px;
  padding: 5px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid var(--line);
}

.nav-link-item {
  position: relative;
  padding: 8px 16px;
  border-radius: 999px;
  font-size: 0.88rem;
  font-weight: 500;
  color: var(--text-2);
  text-decoration: none;
  transition: color 0.25s ease, background 0.25s ease;
}

.nav-link-item:hover {
  color: var(--text);
}

.nav-link-item.active {
  color: #fff;
  background: rgba(139, 92, 246, 0.22);
  box-shadow: inset 0 0 0 1px rgba(167, 139, 250, 0.35);
}

.nav-cta {
  padding: 10px 20px;
  font-size: 0.86rem;
}

.burger {
  width: 44px;
  height: 44px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid var(--line-2);
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 6px;
  cursor: pointer;
}

.burger span {
  display: block;
  width: 18px;
  height: 1.5px;
  background: var(--text);
  border-radius: 99px;
  transition: transform 0.3s var(--ease);
}

.burger.active span:nth-child(1) { transform: translateY(3.75px) rotate(45deg); }
.burger.active span:nth-child(2) { transform: translateY(-3.75px) rotate(-45deg); }

.drawer {
  position: fixed;
  top: 80px;
  left: 0;
  right: 0;
  z-index: 1035;
}

.drawer-card {
  padding: 14px;
  border-radius: 24px;
  background: rgba(14, 11, 27, 0.94);
  border: 1px solid var(--line-2);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  box-shadow: 0 30px 60px -20px rgba(0, 0, 0, 0.9);
}

.drawer-link {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 14px 16px;
  border-radius: 14px;
  color: var(--text);
  font-family: var(--font-head);
  font-size: 1.05rem;
  font-weight: 500;
  text-decoration: none;
  transition: background 0.2s ease;
}

.drawer-link:hover,
.drawer-link.active {
  background: rgba(139, 92, 246, 0.14);
  color: #fff;
}

.drawer-idx {
  font-size: 0.72rem;
  color: var(--violet-2);
}

.drawer-enter-active,
.drawer-leave-active {
  transition: all 0.3s var(--ease);
}

.drawer-enter-from,
.drawer-leave-to {
  opacity: 0;
  transform: translateY(-10px);
}
</style>
