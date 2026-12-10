<script setup>
import { ref, computed, onMounted } from 'vue'
import { supabase } from '../supabase'

const showProfile = ref(false)
const counts = ref({
  projects: '10+',
  skills: '15+',
  certs: '8+'
})

const socialLinks = [
  {
    name: 'Instagram',
    icon: '/logos/ig.png',
    url: 'https://instagram.com/rafi.febrian.suprapto'
  },
  {
    name: 'WhatsApp',
    icon: '/logos/wa.png',
    url: 'https://wa.me/62895383151668'
  },
  {
    name: 'LinkedIn',
    icon: '/logos/linkedin.png',
    url: 'https://www.linkedin.com/in/rafi-febrian-suprapto-8a9a42312'
  }
]

const stats = computed(() => [
  { value: counts.value.projects, label: 'Projects Delivered' },
  { value: counts.value.skills, label: 'Technologies' },
  { value: counts.value.certs, label: 'Certifications' },
  { value: '3', label: 'Domains · Web · Mobile · AI' }
])

const splitStat = (v) => {
  const m = String(v).match(/^(\d+)(.*)$/)
  return m ? { num: m[1], suffix: m[2] } : { num: v, suffix: '' }
}

const scrollToSection = (id) => {
  const el = document.getElementById(id)
  if (el) {
    el.scrollIntoView({ behavior: 'smooth' })
  }
}

onMounted(async () => {
  showProfile.value = true
  try {
    const [projRes, skillRes, certRes] = await Promise.all([
      supabase.from('projects').select('id', { count: 'exact', head: true }),
      supabase.from('skills').select('id', { count: 'exact', head: true }),
      supabase.from('certifications').select('id', { count: 'exact', head: true })
    ])
    if (typeof projRes.count === 'number' && projRes.count > 0) {
      counts.value.projects = `${projRes.count}+`
    }
    if (typeof skillRes.count === 'number' && skillRes.count > 0) {
      counts.value.skills = `${skillRes.count}+`
    }
    if (typeof certRes.count === 'number' && certRes.count > 0) {
      counts.value.certs = `${certRes.count}+`
    }
  } catch {
    // Keep defaults if offline
  }
})
</script>

<template>
  <section id="profile" class="hero">
    <div class="container position-relative">
      <Transition name="hero-reveal" appear>
        <div v-if="showProfile">
          <!-- Top rail -->
          <div class="hero-rail">
            <span class="eyebrow">Fullstack · Android · AI Engineer</span>
          </div>

          <div class="row align-items-center gy-5 hero-row">
            <!-- Copy -->
            <div class="col-lg-7 hero-copy">
              <h1 class="hero-mega" aria-label="Rafi Febrian — Portfolio">
                <span class="mega-line mega-1 text-neon" aria-hidden="true">Rafi</span>
                <span class="mega-line mega-2" aria-hidden="true">Febrian</span>
                <span class="mega-script font-script" aria-hidden="true">Portfolio</span>
              </h1>

              <div class="hero-sub">
                <p class="hero-lead">
                  I design &amp; code digital experiences that inspire — a
                  <strong>Digital Business</strong> student at State University of Jakarta
                  building <span class="hl">Fullstack Web</span>, <span class="hl">Android</span> and
                  <span class="hl">AI</span> products.
                </p>

                <div class="hero-actions">
                  <button type="button" class="btn-neon" @click="scrollToSection('projects')">
                    <span>View My Work</span>
                    <i class="bi bi-arrow-up-right"></i>
                  </button>
                  <button type="button" class="btn-ghost" @click="scrollToSection('contact')">
                    <span>Let's Talk</span>
                    <i class="bi bi-chat-dots"></i>
                  </button>
                </div>

                <div class="hero-meta">
                  <div class="d-flex gap-2">
                    <a
                      v-for="social in socialLinks"
                      :key="social.name"
                      :href="social.url"
                      target="_blank"
                      rel="noopener noreferrer"
                      class="icon-btn"
                      :aria-label="social.name"
                      :title="social.name"
                    >
                      <img :src="social.icon" :alt="social.name" />
                    </a>
                  </div>
                </div>
              </div>
            </div>

            <!-- Portrait stage -->
            <div class="col-lg-5">
              <div class="stage mx-auto">
                <div class="stage-glow" aria-hidden="true"></div>
                <div class="stage-dust" aria-hidden="true"></div>

                <svg class="stage-orbit" viewBox="0 0 400 400" aria-hidden="true">
                  <defs>
                    <linearGradient id="orbitGrad" x1="0" y1="0" x2="1" y2="1">
                      <stop offset="0%" stop-color="#c4b5fd" stop-opacity="0" />
                      <stop offset="50%" stop-color="#c4b5fd" stop-opacity="0.9" />
                      <stop offset="100%" stop-color="#d946ef" stop-opacity="0.1" />
                    </linearGradient>
                  </defs>
                  <ellipse cx="200" cy="200" rx="196" ry="92" fill="none" stroke="url(#orbitGrad)" stroke-width="1.4" transform="rotate(-24 200 200)" />
                </svg>

                <img
                  src="/fotorafi-removebg-preview.png"
                  alt="Rafi Febrian Suprapto"
                  class="stage-portrait"
                  fetchpriority="high"
                />

                <span class="stage-star star-a sparkle" aria-hidden="true"></span>
                <span class="stage-star star-b sparkle" aria-hidden="true"></span>

                <!-- Floating code card -->
                <div class="code-card d-none d-sm-block">
                  <div class="code-top">
                    <span class="font-mono-tech">&lt;/&gt; developer.js</span>
                    <span class="dots"><i></i><i></i><i></i></span>
                  </div>
                  <pre class="font-mono-tech mb-0"><code><span class="k">const</span> rafi = {
  focus: [<span class="s">"Web"</span>, <span class="s">"Android"</span>, <span class="s">"AI"</span>],
  passion: <span class="s">"Impactful products"</span>
};</code></pre>
                </div>
              </div>
            </div>
          </div>

          <!-- Stats -->
          <div class="stats-strip">
            <div v-for="stat in stats" :key="stat.label" class="stat-item">
              <div class="stat-value font-display">
                {{ splitStat(stat.value).num }}<span class="text-violet">{{ splitStat(stat.value).suffix }}</span>
              </div>
              <div class="stat-label">{{ stat.label }}</div>
            </div>
          </div>
        </div>
      </Transition>
    </div>
  </section>
</template>

<style scoped>
.hero {
  position: relative;
  /* Full-screen hero with its content vertically centered */
  min-height: 100vh;
  min-height: 100svh;
  display: flex;
  align-items: center;
  padding: 64px 0;
  overflow: hidden;
}

.hero > .container {
  width: 100%;
}

.hero-rail {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-bottom: 18px;
}

.hero-row {
  min-height: min(64vh, 620px);
}

/* Mega type ------------------------------------------------------------- */
.hero-mega {
  position: relative;
  margin: 0 0 28px;
  font-family: var(--font-display);
  font-weight: 400;
  text-transform: uppercase;
  line-height: 0.86;
  letter-spacing: 0.005em;
}

.mega-line {
  display: block;
  font-size: clamp(4.6rem, 13vw, 11.5rem);
}

.mega-1 {
  filter: drop-shadow(0 0 40px rgba(139, 92, 246, 0.35));
}

.mega-2 {
  color: #f1effa;
}

.mega-script {
  position: absolute;
  right: 4%;
  bottom: -0.32em;
  font-size: clamp(3rem, 7.5vw, 6.4rem);
  line-height: 1;
  text-transform: none;
  color: var(--violet-2);
  transform: rotate(-8deg);
  text-shadow: 0 0 30px rgba(139, 92, 246, 0.6);
  pointer-events: none;
}

.hero-sub {
  max-width: 560px;
}

.hero-lead {
  font-size: 1.04rem;
  line-height: 1.8;
  color: var(--text-2);
  margin-bottom: 28px;
}

.hero-lead strong {
  color: var(--text);
  font-weight: 600;
}

.hl {
  color: var(--lilac);
  font-weight: 600;
}

.hero-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  margin-bottom: 28px;
}

.hero-meta {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 16px;
}

/* Portrait stage ------------------------------------------------------- */
.stage {
  position: relative;
  width: 100%;
  max-width: 470px;
  aspect-ratio: 4 / 5;
  display: flex;
  align-items: flex-end;
  justify-content: center;
}

.stage-glow {
  position: absolute;
  left: 50%;
  top: 46%;
  width: 92%;
  aspect-ratio: 1;
  transform: translate(-50%, -50%);
  border-radius: 50%;
  background:
    radial-gradient(circle at 40% 35%, rgba(196, 181, 253, 0.55), transparent 55%),
    radial-gradient(circle, rgba(124, 58, 237, 0.9) 0%, rgba(91, 33, 182, 0.55) 45%, transparent 70%);
  filter: blur(8px);
}

.stage-dust {
  position: absolute;
  inset: 0 -10% 10% 20%;
  background-image:
    radial-gradient(2px 2px at 20% 30%, rgba(221, 214, 254, 0.9), transparent 70%),
    radial-gradient(1.5px 1.5px at 80% 20%, rgba(221, 214, 254, 0.8), transparent 70%),
    radial-gradient(1px 1px at 60% 60%, rgba(255, 255, 255, 0.8), transparent 70%),
    radial-gradient(1.5px 1.5px at 90% 50%, rgba(196, 181, 253, 0.9), transparent 70%),
    radial-gradient(1px 1px at 70% 85%, rgba(255, 255, 255, 0.7), transparent 70%);
  background-size: 90px 90px;
  -webkit-mask-image: radial-gradient(circle at 70% 40%, #000 10%, transparent 60%);
  mask-image: radial-gradient(circle at 70% 40%, #000 10%, transparent 60%);
  opacity: 0.85;
}

.stage-orbit {
  position: absolute;
  left: -14%;
  top: 22%;
  width: 128%;
  z-index: 3;
  pointer-events: none;
}

.stage-portrait {
  position: relative;
  z-index: 2;
  width: auto;
  max-width: 100%;
  height: 100%;
  object-fit: contain;
  object-position: bottom center;
  filter: drop-shadow(0 30px 40px rgba(10, 5, 30, 0.7)) saturate(1.05);
  /* Soften the straight crop edges of the photo (bottom + both sides) */
  -webkit-mask-image:
    linear-gradient(to bottom, #000 62%, transparent 98%),
    linear-gradient(to right, transparent 0%, #000 22%, #000 78%, transparent 100%);
  -webkit-mask-composite: source-in;
  mask-image:
    linear-gradient(to bottom, #000 62%, transparent 98%),
    linear-gradient(to right, transparent 0%, #000 22%, #000 78%, transparent 100%);
  mask-composite: intersect;
}

.stage-star {
  position: absolute;
  z-index: 4;
}

.star-a {
  top: 18%;
  right: 2%;
  font-size: 1.6rem;
}

.star-b {
  top: 58%;
  left: -2%;
  font-size: 0.9rem;
  animation-delay: 1.2s;
}

.code-card {
  position: absolute;
  z-index: 5;
  left: 50%;
  bottom: 4%;
  translate: -50% 0;
  white-space: nowrap;
  padding: 12px 16px 14px;
  border-radius: 16px;
  background: rgba(12, 10, 23, 0.78);
  border: 1px solid var(--line-2);
  backdrop-filter: blur(14px);
  -webkit-backdrop-filter: blur(14px);
  box-shadow: 0 20px 40px -18px rgba(0, 0, 0, 0.9);
  animation: float 6s ease-in-out infinite;
}

.code-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 24px;
  margin-bottom: 8px;
  font-size: 0.66rem;
  color: var(--text-3);
}

.dots {
  display: inline-flex;
  gap: 4px;
}

.dots i {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.18);
}

.dots i:first-child {
  background: var(--mint);
}

.code-card pre {
  font-size: 0.72rem;
  line-height: 1.6;
  color: #e4e1f5;
}

.code-card .k { color: #c084fc; }
.code-card .s { color: #f0abfc; }

@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-10px); }
}

/* Stats -------------------------------------------------------------- */
.stats-strip {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  margin-top: 40px;
  border-top: 1px solid var(--line);
  border-bottom: 1px solid var(--line);
}

.stat-item {
  padding: 26px 24px;
  border-left: 1px solid var(--line);
}

.stat-item:first-child {
  border-left: none;
  padding-left: 0;
}

.stat-value {
  font-size: clamp(2.2rem, 4vw, 3.2rem);
  line-height: 1;
  color: var(--text);
  margin-bottom: 8px;
}

.stat-label {
  font-family: var(--font-mono);
  font-size: 0.68rem;
  letter-spacing: 0.14em;
  text-transform: uppercase;
  color: var(--text-3);
}

/* Motion ------------------------------------------------------------- */
.hero-reveal-enter-active {
  transition: all 0.9s var(--ease);
}

.hero-reveal-enter-from {
  opacity: 0;
  transform: translateY(24px);
}

@media (max-width: 991px) {
  .hero {
    padding: 56px 0;
  }

  .hero-row {
    min-height: 0;
  }

  .stage {
    max-width: 400px;
  }


  .stats-strip {
    grid-template-columns: repeat(2, 1fr);
  }

  .stat-item:nth-child(3) {
    border-left: none;
    padding-left: 0;
  }

  .stat-item:nth-child(n + 3) {
    border-top: 1px solid var(--line);
  }
}

@media (max-width: 991px) {
  /* Single column: anchor "Portfolio" to the name, not the full-width column */
  .hero-mega {
    width: fit-content;
  }

  .mega-script {
    right: -1.4em;
  }
}

@media (max-width: 575px) {

  .stat-item {
    padding: 20px 14px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .code-card {
    animation: none;
  }
}
</style>
