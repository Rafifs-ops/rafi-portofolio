<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'

const route = useRoute()
const router = useRouter()
const currentYear = new Date().getFullYear()
const showScrollBtn = ref(false)

const scrollToTop = () => {
  window.scrollTo({
    top: 0,
    behavior: 'smooth'
  })
}

const goSection = async (id) => {
  if (route.path !== '/') {
    await router.push('/')
    setTimeout(() => {
      const el = document.getElementById(id)
      if (el) el.scrollIntoView({ behavior: 'smooth' })
    }, 120)
    return
  }
  const el = document.getElementById(id)
  if (el) el.scrollIntoView({ behavior: 'smooth' })
}

const navItems = [
  { label: 'Home', id: 'profile' },
  { label: 'Skills', id: 'skills' },
  { label: 'Projects', id: 'projects' },
  { label: 'Certificates', id: 'certificates' },
  { label: 'Contact', id: 'contact' }
]

const socials = [
  { label: 'Instagram', icon: 'bi-instagram', url: 'https://instagram.com/rafi.febrian.suprapto' },
  { label: 'LinkedIn', icon: 'bi-linkedin', url: 'https://www.linkedin.com/in/rafi-febrian-suprapto-8a9a42312' },
  { label: 'WhatsApp', icon: 'bi-whatsapp', url: 'https://wa.me/62895383151668' }
]

const marqueeWords = ['Fullstack Web', 'Android Apps', 'AI Engineering', 'UI / UX', 'Digital Business', 'Clean Code']

const handleScroll = () => {
  showScrollBtn.value = window.scrollY > 400
}

onMounted(() => {
  window.addEventListener('scroll', handleScroll, { passive: true })
})

onUnmounted(() => {
  window.removeEventListener('scroll', handleScroll)
})
</script>

<template>
  <footer class="site-footer">
    <!-- Scrolling marquee -->
    <div class="marquee" aria-hidden="true">
      <div class="marquee-track">
        <template v-for="n in 2" :key="'m' + n">
          <span v-for="word in marqueeWords" :key="word + n" class="marquee-item font-display">
            {{ word }} <span class="sparkle"></span>
          </span>
        </template>
      </div>
    </div>

    <div class="container position-relative">
      <div class="footer-panel">
        <!-- CTA -->
        <div class="fp-cta">
          <span class="fp-label font-mono-tech">Got an idea?</span>
          <h2 class="fp-title font-display">
            Let's make it<br /><span class="text-neon">real.</span>
          </h2>
          <a href="mailto:rafifebrians150206@gmail.com" class="fp-mail">
            <span class="text-break">rafifebrians150206@gmail.com</span>
            <span class="fp-mail-arrow"><i class="bi bi-arrow-up-right"></i></span>
          </a>
        </div>

        <!-- Navigation -->
        <nav class="fp-col" aria-label="Footer">
          <span class="fp-label font-mono-tech">Navigate</span>
          <ul>
            <li v-for="(item, i) in navItems" :key="item.id">
              <a :href="`#${item.id}`" class="fp-link" @click.prevent="goSection(item.id)">
                <span class="fp-idx font-mono-tech">0{{ i + 1 }}</span>
                <span>{{ item.label }}</span>
              </a>
            </li>
          </ul>
        </nav>

        <!-- Socials -->
        <div class="fp-col">
          <span class="fp-label font-mono-tech">Connect</span>
          <ul>
            <li v-for="s in socials" :key="s.label">
              <a :href="s.url" target="_blank" rel="noopener noreferrer" class="fp-social">
                <span class="fp-social-ico"><i class="bi" :class="s.icon"></i></span>
                <span>{{ s.label }}</span>
                <i class="bi bi-arrow-up-right fp-social-arrow"></i>
              </a>
            </li>
          </ul>
        </div>
      </div>

      <div class="footer-bottom">
        <span>&copy; {{ currentYear }} Rafi Febrian Suprapto. All rights reserved.</span>
        <button type="button" class="fp-top font-mono-tech" @click="scrollToTop">
          Back to top <i class="bi bi-arrow-up"></i>
        </button>
      </div>
    </div>

    <!-- Giant name + horizon glow -->
    <div class="footer-mega-wrap" aria-hidden="true">
      <div class="footer-horizon"></div>
      <div class="footer-mega font-display">Rafi Febrian</div>
    </div>

    <Transition name="pop">
      <button
        v-if="showScrollBtn"
        type="button"
        class="to-top"
        aria-label="Back to top"
        @click="scrollToTop"
      >
        <i class="bi bi-arrow-up"></i>
      </button>
    </Transition>
  </footer>
</template>

<style scoped>
.site-footer {
  position: relative;
  margin-top: 40px;
  overflow: hidden;
}

/* Marquee ------------------------------------------------------------ */
.marquee {
  overflow: hidden;
  padding: 22px 0;
  border-top: 1px solid var(--line);
  border-bottom: 1px solid var(--line);
  background: linear-gradient(90deg, rgba(139, 92, 246, 0.08), rgba(217, 70, 239, 0.05), rgba(139, 92, 246, 0.08));
  -webkit-mask-image: linear-gradient(90deg, transparent, #000 10%, #000 90%, transparent);
  mask-image: linear-gradient(90deg, transparent, #000 10%, #000 90%, transparent);
}

.marquee-track {
  display: flex;
  width: max-content;
  animation: marquee 32s linear infinite;
}

.marquee:hover .marquee-track {
  animation-play-state: paused;
}

.marquee-item {
  display: inline-flex;
  align-items: center;
  gap: 32px;
  padding-right: 32px;
  font-size: clamp(1.6rem, 3vw, 2.4rem);
  line-height: 1;
  text-transform: uppercase;
  white-space: nowrap;
  color: var(--text);
}

.marquee-item:nth-child(even) {
  color: transparent;
  -webkit-text-stroke: 1px rgba(196, 181, 253, 0.7);
}

.marquee-item .sparkle {
  font-size: 1.1rem;
  -webkit-text-stroke: 0;
}

@keyframes marquee {
  to { transform: translateX(-50%); }
}

/* Panel ---------------------------------------------------------------- */
.footer-panel {
  display: grid;
  grid-template-columns: 1.6fr 1fr 1fr;
  gap: 48px;
  margin-top: 72px;
  padding: 48px;
  border-radius: 28px;
  background:
    radial-gradient(circle at 0% 0%, rgba(139, 92, 246, 0.22), transparent 45%),
    linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.015));
  border: 1px solid var(--line);
  backdrop-filter: blur(14px);
  -webkit-backdrop-filter: blur(14px);
}

.fp-label {
  display: block;
  margin-bottom: 18px;
  font-size: 0.7rem;
  letter-spacing: 0.2em;
  text-transform: uppercase;
  color: var(--lilac);
}

.fp-title {
  font-size: clamp(2.6rem, 5vw, 4rem);
  font-weight: 400;
  line-height: 0.95;
  text-transform: uppercase;
  color: var(--text);
  margin: 0 0 28px;
}

.fp-mail {
  display: inline-flex;
  align-items: center;
  gap: 16px;
  max-width: 100%;
  padding: 10px 10px 10px 22px;
  border-radius: 999px;
  font-family: var(--font-head);
  font-size: 1rem;
  font-weight: 500;
  color: var(--text);
  text-decoration: none;
  background: rgba(255, 255, 255, 0.04);
  border: 1px solid var(--line-2);
  transition: all 0.35s var(--ease);
}

.fp-mail-arrow {
  flex-shrink: 0;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  color: #fff;
  background: var(--grad-violet);
  box-shadow: 0 0 20px -4px rgba(139, 92, 246, 0.9);
  transition: transform 0.35s var(--ease);
}

.fp-mail:hover {
  color: #fff;
  border-color: var(--line-glow);
  background: rgba(139, 92, 246, 0.12);
}

.fp-mail:hover .fp-mail-arrow {
  transform: rotate(45deg);
}

.fp-col ul {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.fp-link {
  display: inline-flex;
  align-items: baseline;
  gap: 14px;
  padding: 6px 0;
  font-family: var(--font-head);
  font-size: 1.05rem;
  font-weight: 500;
  color: var(--text-2);
  text-decoration: none;
  transition: color 0.25s ease, transform 0.3s var(--ease);
}

.fp-idx {
  font-size: 0.68rem;
  color: var(--text-3);
  transition: color 0.25s ease;
}

.fp-link:hover {
  color: #fff;
  transform: translateX(6px);
}

.fp-link:hover .fp-idx {
  color: var(--violet-2);
}

.fp-social {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 8px 0;
  font-family: var(--font-head);
  font-size: 1rem;
  font-weight: 500;
  color: var(--text-2);
  text-decoration: none;
  border-bottom: 1px dashed var(--line);
  transition: color 0.25s ease;
}

.fp-social-ico {
  width: 36px;
  height: 36px;
  border-radius: 11px;
  display: grid;
  place-items: center;
  color: var(--lilac);
  background: rgba(139, 92, 246, 0.12);
  border: 1px solid rgba(167, 139, 250, 0.25);
  transition: all 0.3s var(--ease);
}

.fp-social-arrow {
  margin-left: auto;
  font-size: 0.85rem;
  opacity: 0;
  transform: translate(-6px, 6px);
  transition: all 0.3s var(--ease);
}

.fp-social:hover {
  color: #fff;
}

.fp-social:hover .fp-social-ico {
  color: #fff;
  background: var(--grad-violet);
  border-color: transparent;
}

.fp-social:hover .fp-social-arrow {
  opacity: 1;
  transform: translate(0, 0);
}

/* Bottom bar ------------------------------------------------------------ */
.footer-bottom {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 26px 4px 0;
  font-size: 0.82rem;
  color: var(--text-3);
}

.fp-top {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 0;
  border: none;
  background: none;
  font-size: 0.72rem;
  letter-spacing: 0.16em;
  text-transform: uppercase;
  color: var(--text-2);
  cursor: pointer;
  transition: color 0.2s ease;
}

.fp-top:hover {
  color: var(--lilac);
}

/* Giant name ------------------------------------------------------------- */
.footer-mega-wrap {
  position: relative;
  margin-top: 40px;
  height: clamp(90px, 15vw, 230px);
  overflow: hidden;
  pointer-events: none;
  user-select: none;
}

.footer-horizon {
  position: absolute;
  left: 50%;
  bottom: -60%;
  width: 120%;
  height: 120%;
  transform: translateX(-50%);
  border-radius: 50%;
  background: radial-gradient(ellipse at 50% 0%, rgba(139, 92, 246, 0.55), rgba(91, 33, 182, 0.15) 45%, transparent 70%);
  border-top: 1px solid rgba(196, 181, 253, 0.45);
  filter: blur(0.5px);
}

.footer-mega {
  position: absolute;
  left: 0;
  right: 0;
  top: 0;
  font-size: clamp(5rem, 19vw, 19rem);
  line-height: 0.8;
  text-align: center;
  text-transform: uppercase;
  white-space: nowrap;
  background: linear-gradient(180deg, rgba(221, 214, 254, 0.9) 0%, rgba(139, 92, 246, 0.45) 55%, transparent 100%);
  -webkit-background-clip: text;
  background-clip: text;
  -webkit-text-fill-color: transparent;
}

/* Floating back-to-top ------------------------------------------------------ */
.to-top {
  position: fixed;
  right: 24px;
  bottom: 24px;
  z-index: 999;
  width: 48px;
  height: 48px;
  border-radius: 50%;
  border: 1px solid rgba(255, 255, 255, 0.18);
  color: #fff;
  font-size: 1.05rem;
  background: var(--grad-violet);
  box-shadow: 0 12px 30px -8px rgba(139, 92, 246, 0.85);
  cursor: pointer;
  transition: transform 0.3s var(--ease);
}

.to-top:hover {
  transform: translateY(-4px);
}

.pop-enter-active,
.pop-leave-active {
  transition: all 0.3s var(--ease);
}

.pop-enter-from,
.pop-leave-to {
  opacity: 0;
  transform: translateY(14px) scale(0.9);
}

@media (max-width: 991px) {
  .footer-panel {
    grid-template-columns: 1fr 1fr;
    gap: 40px;
  }

  .fp-cta {
    grid-column: 1 / -1;
  }
}

@media (max-width: 575px) {
  .footer-panel {
    grid-template-columns: 1fr;
    padding: 30px 22px;
    margin-top: 48px;
  }

  .fp-mail {
    font-size: 0.86rem;
  }
}

@media (prefers-reduced-motion: reduce) {
  .marquee-track {
    animation: none;
  }
}
</style>
