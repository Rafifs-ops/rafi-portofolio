<script setup>
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { supabase } from '../supabase'
import { formatRichText } from '@/utils/richText'
import Navbar from '@/components/Navbar.vue'
import FooterComp from '@/components/Footer.vue'

const route = useRoute()
const router = useRouter()

const project = ref(null)
const relatedProjects = ref([])
const isLoading = ref(true)
const error = ref(null)
const copiedLink = ref(false)
const lightboxImg = ref(null)
const readProgress = ref(0)
const activeHeading = ref('')
const articleEl = ref(null)

let headingObserver = null

const goBack = () => {
  if (window.history.state?.back) {
    router.back()
  } else {
    router.push('/#projects')
  }
}

const copyShareLink = async () => {
  try {
    if (navigator.share) {
      await navigator.share({ title: project.value?.title, url: window.location.href })
      return
    }
    await navigator.clipboard.writeText(window.location.href)
    copiedLink.value = true
    setTimeout(() => {
      copiedLink.value = false
    }, 2000)
  } catch {
    // User cancelled share or clipboard unavailable
  }
}

/* ---------- Derived data ---------- */
const titleParts = computed(() => {
  const title = project.value?.title || ''
  const [main, ...rest] = title.split(/\s[-–—]\s/)
  return { main: main.trim(), sub: rest.join(' — ').trim() }
})

const youtubeEmbedUrl = computed(() => {
  const raw = project.value?.link_yt
  if (!raw || typeof raw !== 'string') return ''
  const url = raw.trim()
  if (!url) return ''

  try {
    if (url.includes('youtube.com/embed/')) return url
    const parsed = new URL(url)
    let videoId = ''
    if (parsed.hostname.includes('youtu.be')) {
      videoId = parsed.pathname.replace('/', '').split('/')[0]
    } else if (parsed.pathname.startsWith('/shorts/')) {
      videoId = parsed.pathname.replace('/shorts/', '').split('/')[0]
    } else if (parsed.searchParams.get('v')) {
      videoId = parsed.searchParams.get('v')
    }
    if (videoId) return `https://www.youtube.com/embed/${videoId}?rel=0`
  } catch {
    // Not a parseable URL: fall through
  }
  return url
})

const siteHost = computed(() => {
  const link = project.value?.link_web
  if (!link) return 'localhost'
  try {
    return new URL(link).host.replace(/^www\./, '')
  } catch {
    return link
  }
})

const formattedDate = computed(() => {
  if (!project.value?.created_at) return null
  try {
    return new Date(project.value.created_at).toLocaleDateString('id-ID', {
      year: 'numeric',
      month: 'long'
    })
  } catch {
    return null
  }
})

const rich = computed(() => formatRichText(project.value?.description))

const readingTime = computed(() => Math.max(1, Math.round(rich.value.words / 200)))

/* ---------- Lightbox ---------- */
const handleRichContentClick = (e) => {
  const target = e.target
  if (target && target.tagName === 'IMG' && target.src) {
    lightboxImg.value = target.src
    document.body.style.overflow = 'hidden'
  }
}

const openBannerLightbox = () => {
  if (project.value?.thumb_img) {
    lightboxImg.value = project.value.thumb_img
    document.body.style.overflow = 'hidden'
  }
}

const closeLightbox = () => {
  lightboxImg.value = null
  document.body.style.overflow = ''
}

/* ---------- Table of contents ---------- */
const scrollToHeading = (id) => {
  const el = document.getElementById(id)
  if (!el) return
  el.scrollIntoView({ behavior: 'smooth', block: 'start' })
  history.replaceState(history.state, '', `#${id}`)
}

const scrollToVideo = () => {
  document.getElementById('video-demo')?.scrollIntoView({ behavior: 'smooth', block: 'start' })
}

const observeHeadings = () => {
  headingObserver?.disconnect()
  if (!articleEl.value || !('IntersectionObserver' in window)) return

  const headings = articleEl.value.querySelectorAll('h2[id], h3[id]')
  if (!headings.length) return

  headingObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) activeHeading.value = entry.target.id
      })
    },
    { rootMargin: '-110px 0px -65% 0px' }
  )
  headings.forEach((h) => headingObserver.observe(h))
}

/* ---------- Reading progress ---------- */
const updateProgress = () => {
  const el = articleEl.value
  if (!el) {
    readProgress.value = 0
    return
  }
  const rect = el.getBoundingClientRect()
  const total = rect.height - window.innerHeight * 0.6
  const passed = -rect.top + window.innerHeight * 0.2
  readProgress.value = Math.min(100, Math.max(0, (passed / Math.max(total, 1)) * 100))
}

/* ---------- Data ---------- */
async function loadProject(id) {
  if (!id) return
  try {
    isLoading.value = true
    error.value = null
    activeHeading.value = ''

    const [detailRes, relatedRes] = await Promise.all([
      supabase.from('projects').select('*').eq('id', id).single(),
      supabase
        .from('projects')
        .select('id, title, caption, thumb_img, tech_stack')
        .neq('id', id)
        .order('created_at', { ascending: false })
        .limit(3)
    ])

    if (detailRes.error) throw detailRes.error
    project.value = detailRes.data
    relatedProjects.value = relatedRes.data || []

    if (project.value?.title) {
      document.title = `${project.value.title} — Rafi's Portfolio`
    }
  } catch (err) {
    console.error('Gagal mengambil detail proyek:', err.message)
    error.value = 'Terjadi kesalahan saat memuat detail proyek.'
  } finally {
    isLoading.value = false
    await nextTick()
    observeHeadings()
    updateProgress()
  }
}

const handleKeydown = (e) => {
  if (e.key === 'Escape' && lightboxImg.value) closeLightbox()
}

watch(
  () => route.params.id,
  (newId) => {
    if (route.name === 'ProjectDetail') loadProject(newId)
  },
  { immediate: true }
)

const originalTitle = document.title

onMounted(() => {
  window.addEventListener('keydown', handleKeydown)
  window.addEventListener('scroll', updateProgress, { passive: true })
  window.addEventListener('resize', updateProgress, { passive: true })
})

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeydown)
  window.removeEventListener('scroll', updateProgress)
  window.removeEventListener('resize', updateProgress)
  headingObserver?.disconnect()
  document.body.style.overflow = ''
  document.title = originalTitle
})
</script>

<template>
  <div class="futuristic-shell detail-page">
    <div class="cosmic-bg" aria-hidden="true">
      <div class="aurora aurora-1"></div>
      <div class="aurora aurora-2"></div>
    </div>

    <div class="read-progress" :style="{ transform: `scaleX(${readProgress / 100})` }" aria-hidden="true"></div>

    <Navbar />

    <main class="detail-main">
      <div class="container">
        <!-- Top bar -->
        <div class="topbar">
          <button type="button" class="pill-btn" @click="goBack">
            <i class="bi bi-arrow-left"></i>
            <span>Kembali</span>
          </button>

          <nav class="crumbs font-mono-tech d-none d-md-flex" aria-label="Breadcrumb">
            <router-link to="/">Home</router-link>
            <i class="bi bi-chevron-right"></i>
            <router-link to="/#projects">Projects</router-link>
            <i class="bi bi-chevron-right"></i>
            <span class="text-truncate">{{ project?.title || '...' }}</span>
          </nav>

          <button type="button" class="pill-btn" @click="copyShareLink">
            <i class="bi" :class="copiedLink ? 'bi-check2' : 'bi-share'"></i>
            <span>{{ copiedLink ? 'Tersalin' : 'Bagikan' }}</span>
          </button>
        </div>

        <!-- Loading -->
        <div v-if="isLoading" class="loading-state">
          <div class="skeleton mb-3" style="height: 14px; width: 160px"></div>
          <div class="skeleton mb-3" style="height: 56px; width: 75%"></div>
          <div class="skeleton mb-5" style="height: 18px; width: 55%"></div>
          <div class="skeleton mb-5" style="aspect-ratio: 16 / 8; width: 100%; border-radius: 24px"></div>
          <div class="row g-4">
            <div class="col-lg-8">
              <div class="glass-card p-4 p-md-5">
                <div class="skeleton mb-3" style="height: 14px"></div>
                <div class="skeleton mb-3" style="height: 14px"></div>
                <div class="skeleton" style="height: 14px; width: 60%"></div>
              </div>
            </div>
            <div class="col-lg-4">
              <div class="glass-card p-4">
                <div class="skeleton mb-3" style="height: 14px"></div>
                <div class="skeleton" style="height: 14px; width: 70%"></div>
              </div>
            </div>
          </div>
        </div>

        <!-- Error / not found -->
        <div v-else-if="error || !project" class="glass-card state-card">
          <div class="state-ico"><i class="bi" :class="error ? 'bi-wifi-off' : 'bi-question-lg'"></i></div>
          <h1 class="state-title font-display">{{ error ? 'Gagal memuat proyek' : 'Proyek tidak ditemukan' }}</h1>
          <p class="state-copy">{{ error || 'Proyek yang Anda cari tidak tersedia atau telah dihapus.' }}</p>
          <router-link to="/#projects" class="btn-neon">
            <span>Lihat semua proyek</span>
            <i class="bi bi-arrow-up-right"></i>
          </router-link>
        </div>

        <!-- Case study -->
        <Transition v-else name="rise" appear>
          <div>
            <!-- Hero header -->
            <header class="case-hero">
              <span class="eyebrow">
                Case Study<template v-if="formattedDate"> · {{ formattedDate }}</template>
              </span>

              <h1 class="case-title">
                {{ titleParts.main }}
                <span v-if="titleParts.sub" class="case-title-sub text-neon">{{ titleParts.sub }}</span>
              </h1>

              <p v-if="project.caption" class="case-caption">{{ project.caption }}</p>

              <div class="case-meta">
                <div class="meta-cell">
                  <span class="meta-k">Released</span>
                  <span class="meta-v">{{ formattedDate || '—' }}</span>
                </div>
                <div class="meta-cell">
                  <span class="meta-k">Read time</span>
                  <span class="meta-v">{{ readingTime }} min read</span>
                </div>
                <div class="meta-cell">
                  <span class="meta-k">Stack</span>
                  <span class="meta-v">{{ project.tech_stack?.length || 0 }} technologies</span>
                </div>
                <div v-if="project.link_web || youtubeEmbedUrl" class="meta-cell meta-actions">
                  <a
                    v-if="project.link_web"
                    :href="project.link_web"
                    target="_blank"
                    rel="noopener noreferrer"
                    class="btn-neon"
                  >
                    <span>Live Website</span>
                    <i class="bi bi-arrow-up-right"></i>
                  </a>
                  <button v-if="youtubeEmbedUrl" type="button" class="btn-ghost" @click="scrollToVideo">
                    <i class="bi bi-play-circle"></i>
                    <span>Demo</span>
                  </button>
                </div>
              </div>
            </header>

            <!-- Browser-frame banner -->
            <figure class="browser-frame" @click="openBannerLightbox">
              <div class="browser-glow" aria-hidden="true"></div>
              <div class="browser-bar">
                <span class="browser-dots"><i></i><i></i><i></i></span>
                <span class="browser-url font-mono-tech">
                  <i class="bi bi-lock-fill"></i>{{ siteHost }}
                </span>
                <span class="browser-zoom"><i class="bi bi-arrows-angle-expand"></i></span>
              </div>
              <div class="browser-view">
                <img v-if="project.thumb_img" :src="project.thumb_img" :alt="project.title" />
                <div v-else class="browser-empty font-display">{{ titleParts.main }}</div>
              </div>
            </figure>

            <!-- Content + sidebar -->
            <div class="row g-4 g-xl-5 case-body">
              <div class="col-lg-8">
                <section v-if="youtubeEmbedUrl" id="video-demo" class="block">
                  <div class="block-head">
                    <span class="block-ico"><i class="bi bi-play-fill"></i></span>
                    <h2 class="block-title">Video Demo</h2>
                  </div>
                  <div class="video-frame">
                    <iframe
                      :src="youtubeEmbedUrl"
                      :title="`${project.title} video demo`"
                      frameborder="0"
                      allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
                      referrerpolicy="strict-origin-when-cross-origin"
                      allowfullscreen
                    ></iframe>
                  </div>
                </section>

                <section class="block">
                  <div class="block-head">
                    <span class="block-ico"><i class="bi bi-journal-richtext"></i></span>
                    <h2 class="block-title">Project Overview</h2>
                  </div>

                  <article ref="articleEl" class="glass-card article-card">
                    <div
                      v-if="rich.html"
                      class="prose"
                      @click="handleRichContentClick"
                      v-html="rich.html"
                    ></div>
                    <p v-else class="prose-empty">Belum ada deskripsi tambahan untuk proyek ini.</p>
                  </article>
                </section>
              </div>

              <!-- Sidebar -->
              <aside class="col-lg-4 order-first order-lg-last">
                <div class="aside-sticky">
                  <div class="glass-card aside-card">
                    <h2 class="aside-title font-mono-tech">Project Info</h2>

                    <dl class="info-list">
                      <div v-if="formattedDate">
                        <dt>Released</dt>
                        <dd>{{ formattedDate }}</dd>
                      </div>
                      <div v-if="project.link_web">
                        <dt>Website</dt>
                        <dd>
                          <a :href="project.link_web" target="_blank" rel="noopener noreferrer" class="info-link">
                            {{ siteHost }} <i class="bi bi-arrow-up-right"></i>
                          </a>
                        </dd>
                      </div>
                      <div v-if="youtubeEmbedUrl">
                        <dt>Demo</dt>
                        <dd>
                          <button type="button" class="info-link" @click="scrollToVideo">
                            Watch video <i class="bi bi-play-circle"></i>
                          </button>
                        </dd>
                      </div>
                    </dl>

                    <div v-if="project.tech_stack?.length">
                      <h3 class="aside-sub font-mono-tech">Tech Stack</h3>
                      <div class="d-flex flex-wrap gap-2">
                        <span v-for="tech in project.tech_stack" :key="tech" class="chip">{{ tech }}</span>
                      </div>
                    </div>
                  </div>

                  <nav v-if="rich.toc.length > 1" class="glass-card aside-card d-none d-lg-block" aria-label="Daftar isi">
                    <h2 class="aside-title font-mono-tech">On this page</h2>
                    <ul class="toc">
                      <li
                        v-for="item in rich.toc"
                        :key="item.id"
                        :class="['toc-l' + item.level, { active: activeHeading === item.id }]"
                      >
                        <a :href="`#${item.id}`" @click.prevent="scrollToHeading(item.id)">{{ item.text }}</a>
                      </li>
                    </ul>
                  </nav>

                  <div class="glass-card aside-cta d-none d-lg-block">
                    <span class="sparkle"></span>
                    <p>Tertarik membuat proyek serupa?</p>
                    <router-link to="/#contact" class="btn-neon w-100">
                      <span>Let's Talk</span>
                      <i class="bi bi-arrow-up-right"></i>
                    </router-link>
                  </div>
                </div>
              </aside>
            </div>
          </div>
        </Transition>

        <!-- More projects -->
        <section v-if="!isLoading && relatedProjects.length" class="more">
          <div class="more-head">
            <h2 class="section-title more-title">More <span class="text-neon">Projects</span></h2>
            <router-link to="/#projects" class="btn-ghost">
              <span>View all</span>
              <i class="bi bi-arrow-right"></i>
            </router-link>
          </div>

          <div class="row g-4">
            <div v-for="(rel, i) in relatedProjects" :key="rel.id" class="col-md-4">
              <router-link
                :to="{ name: 'ProjectDetail', params: { id: rel.id } }"
                class="glass-card glow-border is-interactive rel-card"
              >
                <div class="rel-media">
                  <img v-if="rel.thumb_img" :src="rel.thumb_img" :alt="rel.title" loading="lazy" />
                  <span class="rel-num font-mono-tech">0{{ i + 1 }}</span>
                </div>
                <div class="rel-body">
                  <div class="min-w-0">
                    <h3 class="rel-title">{{ rel.title }}</h3>
                    <p class="rel-copy">{{ rel.caption }}</p>
                  </div>
                  <span class="rel-arrow"><i class="bi bi-arrow-up-right"></i></span>
                </div>
              </router-link>
            </div>
          </div>
        </section>
      </div>
    </main>

    <!-- Lightbox -->
    <Teleport to="body">
      <Transition name="zoom">
        <div v-if="lightboxImg" class="zoom-backdrop" role="dialog" aria-modal="true" @click.self="closeLightbox">
          <button type="button" class="zoom-close" aria-label="Close preview" @click="closeLightbox">
            <i class="bi bi-x-lg"></i>
          </button>
          <img :src="lightboxImg" alt="Full preview" class="zoom-img" />
        </div>
      </Transition>
    </Teleport>

    <FooterComp />
  </div>
</template>

<style scoped>
.detail-main {
  padding: 112px 0 40px;
}

.read-progress {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 3px;
  z-index: 1040;
  transform-origin: left;
  background: linear-gradient(90deg, #6d28d9, #a78bfa, #f0abfc);
  box-shadow: 0 0 12px rgba(167, 139, 250, 0.9);
  transition: transform 0.1s linear;
}

/* Top bar ------------------------------------------------------------ */
.topbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 48px;
}

.pill-btn {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  flex-shrink: 0;
  padding: 9px 18px;
  border-radius: 999px;
  font-size: 0.85rem;
  font-weight: 500;
  color: var(--text);
  background: rgba(255, 255, 255, 0.04);
  border: 1px solid var(--line-2);
  cursor: pointer;
  transition: all 0.25s var(--ease);
}

.pill-btn:hover {
  border-color: var(--line-glow);
  background: rgba(139, 92, 246, 0.14);
}

.crumbs {
  align-items: center;
  gap: 10px;
  min-width: 0;
  font-size: 0.74rem;
  letter-spacing: 0.06em;
  color: var(--text-3);
}

.crumbs a {
  color: var(--text-2);
  text-decoration: none;
}

.crumbs a:hover {
  color: var(--lilac);
}

.crumbs i {
  font-size: 0.6rem;
}

.crumbs span {
  max-width: 340px;
  color: var(--lilac);
}

/* States ------------------------------------------------------------- */
.state-card {
  max-width: 620px;
  margin: 40px auto;
  padding: 56px 32px;
  text-align: center;
}

.state-ico {
  width: 64px;
  height: 64px;
  margin: 0 auto 20px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-size: 1.6rem;
  color: var(--lilac);
  background: rgba(139, 92, 246, 0.14);
  border: 1px solid rgba(167, 139, 250, 0.3);
}

.state-title {
  font-size: 2.2rem;
  font-weight: 400;
  text-transform: uppercase;
  color: var(--text);
}

.state-copy {
  color: var(--text-2);
  margin-bottom: 28px;
}

/* Hero header ------------------------------------------------------------ */
.case-hero {
  max-width: 1040px;
  margin-bottom: 48px;
}

.case-title {
  margin: 18px 0 20px;
  font-family: var(--font-head);
  font-size: clamp(2.1rem, 5vw, 4rem);
  font-weight: 700;
  line-height: 1.06;
  letter-spacing: -0.035em;
  color: var(--text);
}

.case-title-sub {
  display: block;
  margin-top: 6px;
  font-size: 0.62em;
  letter-spacing: -0.02em;
}

.case-caption {
  max-width: 760px;
  font-size: 1.1rem;
  line-height: 1.75;
  color: var(--text-2);
  margin-bottom: 36px;
}

.case-meta {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr)) auto;
  border-top: 1px solid var(--line);
  border-bottom: 1px solid var(--line);
}

.meta-cell {
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 6px;
  padding: 20px 22px;
  border-left: 1px solid var(--line);
}

.meta-cell:first-child {
  padding-left: 0;
  border-left: none;
}

.meta-k {
  font-family: var(--font-mono);
  font-size: 0.66rem;
  letter-spacing: 0.16em;
  text-transform: uppercase;
  color: var(--text-3);
}

.meta-v {
  font-family: var(--font-head);
  font-size: 1rem;
  font-weight: 600;
  color: var(--text);
}

.meta-actions {
  flex-direction: row;
  align-items: center;
  gap: 10px;
  padding-right: 0;
}

.meta-actions .btn-neon,
.meta-actions .btn-ghost {
  padding: 11px 20px;
  font-size: 0.86rem;
}

/* Browser frame banner -------------------------------------------------- */
.browser-frame {
  position: relative;
  margin: 0 0 72px;
  border-radius: 24px;
  background: #0f0c1d;
  border: 1px solid var(--line-2);
  cursor: zoom-in;
  box-shadow: 0 50px 100px -40px rgba(0, 0, 0, 0.9);
}

.browser-glow {
  position: absolute;
  inset: 8% 6% -6%;
  z-index: -1;
  border-radius: 40px;
  background: radial-gradient(ellipse at center, rgba(139, 92, 246, 0.55), transparent 70%);
  filter: blur(50px);
}

.browser-bar {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 12px 16px;
  border-bottom: 1px solid var(--line);
}

.browser-dots {
  display: inline-flex;
  gap: 6px;
}

.browser-dots i {
  width: 11px;
  height: 11px;
  border-radius: 50%;
  background: #ff5f57;
}

.browser-dots i:nth-child(2) { background: #febc2e; }
.browser-dots i:nth-child(3) { background: #28c840; }

.browser-url {
  flex: 1;
  max-width: 440px;
  margin: 0 auto;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 6px 14px;
  border-radius: 999px;
  font-size: 0.74rem;
  color: var(--text-2);
  background: rgba(255, 255, 255, 0.04);
  border: 1px solid var(--line);
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
}

.browser-url i {
  font-size: 0.66rem;
  color: var(--mint);
}

.browser-zoom {
  color: var(--text-3);
  font-size: 0.85rem;
}

.browser-view {
  max-height: 680px;
  overflow: hidden;
  border-radius: 0 0 23px 23px;
  background: var(--bg-2);
}

.browser-view img {
  display: block;
  width: 100%;
  height: auto;
  transition: transform 0.9s var(--ease);
}

.browser-frame:hover .browser-view img {
  transform: scale(1.025);
}

.browser-empty {
  aspect-ratio: 16 / 8;
  display: grid;
  place-items: center;
  padding: 24px;
  text-align: center;
  font-size: clamp(2rem, 6vw, 4rem);
  text-transform: uppercase;
  color: rgba(196, 181, 253, 0.25);
  background: radial-gradient(circle at 50% 40%, rgba(124, 58, 237, 0.35), transparent 70%);
}

/* Body blocks ------------------------------------------------------------- */
.block + .block {
  margin-top: 48px;
}

.block-head {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 18px;
}

.block-ico {
  width: 36px;
  height: 36px;
  border-radius: 11px;
  display: grid;
  place-items: center;
  color: #fff;
  background: var(--grad-violet);
  box-shadow: 0 0 20px -4px rgba(139, 92, 246, 0.8);
}

.block-title {
  font-family: var(--font-display);
  font-size: 1.7rem;
  font-weight: 400;
  text-transform: uppercase;
  letter-spacing: 0.01em;
  color: var(--text);
  margin: 0;
}

.video-frame {
  position: relative;
  aspect-ratio: 16 / 9;
  border-radius: 22px;
  overflow: hidden;
  background: #000;
  border: 1px solid var(--line-2);
  box-shadow: 0 30px 60px -30px rgba(124, 58, 237, 0.6);
}

.video-frame iframe {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
}

.article-card {
  padding: 44px 48px;
}

.prose-empty {
  color: var(--text-2);
  margin: 0;
}

/* ==========================================================================
   PROSE — styling for the WYSIWYG content (v-html, hence :deep)
   ========================================================================== */
.prose {
  font-size: 1.02rem;
  line-height: 1.85;
  color: #cfcae3;
  overflow-wrap: break-word;
}

.prose > :deep(*:first-child) {
  margin-top: 0 !important;
}

.prose > :deep(*:last-child) {
  margin-bottom: 0 !important;
}

.prose :deep(p) {
  margin: 0 0 1.2em;
}

.prose :deep(strong),
.prose :deep(b) {
  color: #fff;
  font-weight: 700;
}

.prose :deep(em) {
  color: var(--lilac);
}

.prose :deep(u) {
  text-decoration-color: var(--violet-2);
  text-underline-offset: 4px;
}

.prose :deep(s) {
  color: var(--text-3);
}

/* Intro / emphasized paragraph */
.prose :deep(p.p-emph) {
  font-family: var(--font-head);
  font-size: 1.14rem;
  font-weight: 500;
  line-height: 1.65;
  color: var(--text);
  padding-left: 18px;
  border-left: 2px solid var(--violet-2);
}

/* "Fitur-fitur:" label before a list */
.prose :deep(p.p-label) {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  margin: 1.6em 0 0.9em;
  font-family: var(--font-mono);
  font-size: 0.74rem;
  font-weight: 500;
  letter-spacing: 0.16em;
  text-transform: uppercase;
  color: var(--lilac);
}

/* Headings */
.prose :deep(h2),
.prose :deep(h3),
.prose :deep(h4),
.prose :deep(h5),
.prose :deep(h6) {
  scroll-margin-top: 110px;
  font-family: var(--font-head);
  color: #fff;
  letter-spacing: -0.02em;
  line-height: 1.3;
}

.prose :deep(h2) {
  display: flex;
  align-items: center;
  gap: 14px;
  margin: 2.4em 0 1em;
  padding-bottom: 16px;
  font-size: 1.55rem;
  font-weight: 700;
  border-bottom: 1px solid var(--line);
  position: relative;
}

.prose :deep(h2)::after {
  content: '';
  position: absolute;
  left: 0;
  bottom: -1px;
  width: 72px;
  height: 2px;
  background: linear-gradient(90deg, var(--violet-2), transparent);
}

.prose :deep(.h-index) {
  flex-shrink: 0;
  display: inline-grid;
  place-items: center;
  min-width: 40px;
  height: 30px;
  padding: 0 8px;
  border-radius: 9px;
  font-family: var(--font-mono);
  font-size: 0.74rem;
  font-weight: 600;
  letter-spacing: 0.04em;
  color: var(--lilac);
  background: rgba(139, 92, 246, 0.14);
  border: 1px solid rgba(167, 139, 250, 0.3);
}

.prose :deep(h3) {
  margin: 2em 0 0.7em;
  font-size: 1.22rem;
  font-weight: 700;
  color: #ece8ff;
}

.prose :deep(h4) {
  margin: 1.6em 0 0.6em;
  font-size: 1.05rem;
  font-weight: 600;
  color: var(--lilac);
}

/* Links */
.prose :deep(a) {
  color: var(--lilac);
  font-weight: 500;
  text-decoration: none;
  background-image: linear-gradient(90deg, var(--violet-2), var(--magenta));
  background-size: 100% 1px;
  background-position: 0 100%;
  background-repeat: no-repeat;
  transition: background-size 0.3s ease, color 0.2s ease;
}

.prose :deep(a:hover) {
  color: #fff;
  background-size: 100% 2px;
}

/* Lists */
.prose :deep(ul),
.prose :deep(ol) {
  margin: 0 0 1.5em;
  padding: 0;
  list-style: none;
}

.prose :deep(li) {
  position: relative;
  margin-bottom: 0.6em;
}

.prose :deep(ul > li) {
  padding-left: 1.7em;
}

.prose :deep(ul > li)::before {
  content: '';
  position: absolute;
  left: 0.2em;
  top: 0.62em;
  width: 8px;
  height: 8px;
  transform: rotate(45deg);
  border-radius: 2px;
  background: linear-gradient(135deg, var(--lilac), var(--violet));
  box-shadow: 0 0 10px rgba(139, 92, 246, 0.8);
}

.prose :deep(ol) {
  counter-reset: prose-ol;
}

.prose :deep(ol > li) {
  counter-increment: prose-ol;
  padding: 12px 16px 12px 58px;
  margin-bottom: 10px;
  border-radius: 14px;
  background: rgba(255, 255, 255, 0.025);
  border: 1px solid var(--line);
}

.prose :deep(ol > li)::before {
  content: counter(prose-ol, decimal-leading-zero);
  position: absolute;
  left: 14px;
  top: 12px;
  width: 30px;
  height: 30px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-family: var(--font-mono);
  font-size: 0.7rem;
  font-weight: 600;
  color: var(--lilac);
  background: var(--bg-3);
  border: 1px solid rgba(167, 139, 250, 0.4);
}

.prose :deep(li.ql-indent-1) { margin-left: 1.6em; }
.prose :deep(li.ql-indent-2) { margin-left: 3.2em; }
.prose :deep(li.ql-indent-3) { margin-left: 4.8em; }

/* Checklist */
.prose :deep(ul.checklist > li)::before {
  content: '';
  top: 0.38em;
  width: 16px;
  height: 16px;
  transform: none;
  border-radius: 5px;
  background: transparent;
  border: 1.5px solid var(--violet-2);
  box-shadow: none;
}

.prose :deep(ul.checklist > li.is-checked)::before {
  background: var(--violet) url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='white'%3E%3Cpath d='M12.7 4.3a1 1 0 0 1 0 1.4l-5.5 5.5a1 1 0 0 1-1.4 0L3.3 8.7a1 1 0 1 1 1.4-1.4l1.8 1.8 4.8-4.8a1 1 0 0 1 1.4 0z'/%3E%3C/svg%3E") center / 12px no-repeat;
}

.prose :deep(ul.checklist > li.is-checked) {
  color: var(--text-3);
  text-decoration: line-through;
}

/* Feature grid ("**Label:** description" lists) */
.prose :deep(ul.feature-grid) {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
  margin: 1.2em 0 2em;
}

.prose :deep(ul.feature-grid > li) {
  margin: 0;
  padding: 18px 18px 18px 54px;
  border-radius: 16px;
  background: linear-gradient(180deg, rgba(139, 92, 246, 0.08), rgba(255, 255, 255, 0.02));
  border: 1px solid var(--line);
  transition: border-color 0.3s ease, transform 0.3s var(--ease);
}

.prose :deep(ul.feature-grid > li:hover) {
  border-color: rgba(167, 139, 250, 0.4);
  transform: translateY(-2px);
}

.prose :deep(ul.feature-grid > li)::before {
  left: 16px;
  top: 18px;
  width: 24px;
  height: 24px;
  transform: none;
  border-radius: 8px;
  background: rgba(139, 92, 246, 0.18) url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%23c4b5fd'%3E%3Cpath d='M12.7 4.3a1 1 0 0 1 0 1.4l-5.5 5.5a1 1 0 0 1-1.4 0L3.3 8.7a1 1 0 1 1 1.4-1.4l1.8 1.8 4.8-4.8a1 1 0 0 1 1.4 0z'/%3E%3C/svg%3E") center / 14px no-repeat;
  border: 1px solid rgba(167, 139, 250, 0.35);
  box-shadow: none;
}

.prose :deep(.feat-title) {
  display: block;
  margin-bottom: 4px;
  font-family: var(--font-head);
  font-size: 0.98rem;
  font-weight: 700;
  line-height: 1.4;
  color: #fff;
}

.prose :deep(.feat-desc) {
  display: block;
  font-size: 0.9rem;
  line-height: 1.65;
  color: var(--text-2);
}

/* Blockquote */
.prose :deep(blockquote) {
  position: relative;
  margin: 2em 0;
  padding: 24px 26px 24px 64px;
  border-radius: 18px;
  font-family: var(--font-head);
  font-size: 1.1rem;
  line-height: 1.7;
  color: var(--text);
  background: linear-gradient(135deg, rgba(139, 92, 246, 0.16), rgba(217, 70, 239, 0.05));
  border: 1px solid rgba(167, 139, 250, 0.28);
}

.prose :deep(blockquote)::before {
  content: '\201C';
  position: absolute;
  left: 20px;
  top: 8px;
  font-family: Georgia, serif;
  font-size: 3.4rem;
  line-height: 1;
  color: var(--violet-2);
}

/* Inline code */
.prose :deep(code) {
  padding: 0.18em 0.5em;
  border-radius: 7px;
  font-family: var(--font-mono);
  font-size: 0.86em;
  color: #f0abfc;
  background: rgba(217, 70, 239, 0.1);
  border: 1px solid rgba(217, 70, 239, 0.2);
}

/* Code window */
.prose :deep(.code-window) {
  margin: 1.8em 0;
  border-radius: 16px;
  overflow: hidden;
  background: #07060d;
  border: 1px solid var(--line-2);
  box-shadow: 0 20px 40px -24px rgba(0, 0, 0, 0.9);
}

.prose :deep(.code-bar) {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 10px 14px;
  background: rgba(255, 255, 255, 0.03);
  border-bottom: 1px solid var(--line);
}

.prose :deep(.code-dots) {
  display: inline-flex;
  gap: 6px;
}

.prose :deep(.code-dots i) {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  background: #ff5f57;
}

.prose :deep(.code-dots i:nth-child(2)) { background: #febc2e; }
.prose :deep(.code-dots i:nth-child(3)) { background: #28c840; }

.prose :deep(.code-lang) {
  font-family: var(--font-mono);
  font-size: 0.68rem;
  letter-spacing: 0.14em;
  text-transform: uppercase;
  color: var(--text-3);
}

.prose :deep(.code-window pre) {
  margin: 0;
  padding: 18px 20px;
  overflow-x: auto;
  font-family: var(--font-mono);
  font-size: 0.86rem;
  line-height: 1.7;
  color: #e4e1f5;
}

.prose :deep(.code-window code) {
  padding: 0;
  font-size: inherit;
  color: inherit;
  background: none;
  border: none;
}

/* Media */
.prose :deep(img) {
  display: block;
  max-width: 100%;
  height: auto;
  margin: 1.8em auto;
  border-radius: 16px;
  border: 1px solid var(--line-2);
  box-shadow: 0 30px 60px -30px rgba(124, 58, 237, 0.55);
  cursor: zoom-in;
  transition: transform 0.4s var(--ease);
}

.prose :deep(img:hover) {
  transform: scale(1.01);
}

.prose :deep(p.p-media) {
  margin: 0;
}

.prose :deep(.video-embed) {
  position: relative;
  aspect-ratio: 16 / 9;
  margin: 1.8em 0;
  border-radius: 16px;
  overflow: hidden;
  border: 1px solid var(--line-2);
}

.prose :deep(.video-embed iframe) {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
}

.prose :deep(hr) {
  height: 1px;
  margin: 2.4em 0;
  border: 0;
  opacity: 1;
  background: linear-gradient(90deg, transparent, var(--line-glow), transparent);
}

/* Tables */
.prose :deep(.table-wrap) {
  margin: 1.8em 0;
  overflow-x: auto;
  border-radius: 14px;
  border: 1px solid var(--line-2);
}

.prose :deep(table) {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.92rem;
}

.prose :deep(th),
.prose :deep(td) {
  padding: 12px 16px;
  text-align: left;
  border-bottom: 1px solid var(--line);
}

.prose :deep(th) {
  font-family: var(--font-head);
  color: #fff;
  background: rgba(139, 92, 246, 0.12);
}

.prose :deep(tr:last-child td) {
  border-bottom: none;
}

/* Quill alignment / sizes */
.prose :deep(.ql-align-center) { text-align: center; }
.prose :deep(.ql-align-right) { text-align: right; }
.prose :deep(.ql-align-justify) { text-align: justify; }
.prose :deep(.ql-size-small) { font-size: 0.86em; }
.prose :deep(.ql-size-large) { font-size: 1.2em; color: #fff; }
.prose :deep(.ql-size-huge) { font-size: 1.55em; font-weight: 700; color: #fff; }
.prose :deep(.ql-direction-rtl) { direction: rtl; text-align: inherit; }

/* Sidebar ------------------------------------------------------------- */
.aside-sticky {
  position: sticky;
  top: 100px;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.aside-card {
  padding: 24px;
}

.aside-title {
  font-size: 0.7rem;
  font-weight: 500;
  letter-spacing: 0.2em;
  text-transform: uppercase;
  color: var(--lilac);
  margin: 0 0 18px;
}

.aside-sub {
  font-size: 0.66rem;
  letter-spacing: 0.16em;
  text-transform: uppercase;
  color: var(--text-3);
  margin: 0 0 12px;
}

.info-list {
  margin: 0 0 20px;
}

.info-list > div {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 11px 0;
  border-bottom: 1px dashed var(--line-2);
}

.info-list dt {
  font-size: 0.84rem;
  font-weight: 400;
  color: var(--text-3);
}

.info-list dd {
  margin: 0;
  min-width: 0;
  font-size: 0.88rem;
  font-weight: 600;
  color: var(--text);
  text-align: right;
}

.info-link {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  max-width: 100%;
  padding: 0;
  border: none;
  background: none;
  font: inherit;
  color: var(--lilac);
  text-decoration: none;
  cursor: pointer;
  overflow-wrap: anywhere;
}

.info-link:hover {
  color: #fff;
}

.toc {
  list-style: none;
  margin: 0;
  padding: 0;
  max-height: 44vh;
  overflow-y: auto;
  border-left: 1px solid var(--line-2);
}

.toc li a {
  position: relative;
  display: block;
  padding: 7px 0 7px 16px;
  font-size: 0.85rem;
  line-height: 1.45;
  color: var(--text-3);
  text-decoration: none;
  transition: color 0.2s ease;
}

.toc li.toc-l3 a {
  padding-left: 30px;
  font-size: 0.8rem;
}

.toc li a:hover {
  color: var(--text);
}

.toc li.active a {
  color: #fff;
}

.toc li.active a::before {
  content: '';
  position: absolute;
  left: -1px;
  top: 6px;
  bottom: 6px;
  width: 2px;
  border-radius: 2px;
  background: var(--violet-2);
  box-shadow: 0 0 10px var(--violet);
}

.aside-cta {
  padding: 24px;
  text-align: center;
  background:
    radial-gradient(circle at 50% 0%, rgba(139, 92, 246, 0.3), transparent 70%),
    linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.015));
}

.aside-cta .sparkle {
  font-size: 1.3rem;
  margin-bottom: 8px;
}

.aside-cta p {
  font-family: var(--font-head);
  font-weight: 600;
  color: var(--text);
  margin-bottom: 16px;
}

/* More projects --------------------------------------------------------- */
.more {
  margin-top: 110px;
  padding-top: 56px;
  border-top: 1px solid var(--line);
}

.more-head {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 36px;
}

.more-title {
  font-size: clamp(2.2rem, 4.4vw, 3.2rem);
}

.rel-card {
  display: flex;
  flex-direction: column;
  height: 100%;
  overflow: hidden;
  text-decoration: none;
  color: inherit;
}

.rel-media {
  position: relative;
  aspect-ratio: 16 / 10;
  overflow: hidden;
  background: radial-gradient(circle, rgba(124, 58, 237, 0.3), transparent 70%), var(--bg-2);
  border-bottom: 1px solid var(--line);
}

.rel-media img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.7s var(--ease);
}

.rel-card:hover .rel-media img {
  transform: scale(1.06);
}

.rel-num {
  position: absolute;
  top: 12px;
  left: 12px;
  padding: 3px 9px;
  border-radius: 8px;
  font-size: 0.7rem;
  color: var(--text);
  background: rgba(7, 6, 13, 0.7);
  border: 1px solid var(--line-2);
}

.rel-body {
  display: flex;
  align-items: flex-start;
  gap: 14px;
  padding: 18px 20px 20px;
}

.min-w-0 {
  min-width: 0;
  flex: 1;
}

.rel-title {
  font-family: var(--font-head);
  font-size: 0.98rem;
  font-weight: 700;
  line-height: 1.4;
  color: var(--text);
  margin-bottom: 6px;
}

.rel-copy {
  font-size: 0.83rem;
  line-height: 1.55;
  color: var(--text-2);
  margin: 0;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.rel-arrow {
  flex-shrink: 0;
  width: 36px;
  height: 36px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  border: 1px solid var(--line-2);
  transition: all 0.35s var(--ease);
}

.rel-card:hover .rel-arrow {
  color: #fff;
  background: var(--grad-violet);
  border-color: transparent;
  transform: rotate(45deg);
}

/* Lightbox ------------------------------------------------------------ */
.zoom-backdrop {
  position: fixed;
  inset: 0;
  z-index: 9999;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background: rgba(4, 3, 10, 0.9);
  backdrop-filter: blur(14px);
  -webkit-backdrop-filter: blur(14px);
}

.zoom-close {
  position: fixed;
  top: 22px;
  right: 22px;
  width: 44px;
  height: 44px;
  border-radius: 50%;
  border: 1px solid var(--line-2);
  color: #fff;
  background: rgba(255, 255, 255, 0.06);
  cursor: pointer;
}

.zoom-close:hover {
  background: rgba(139, 92, 246, 0.3);
}

.zoom-img {
  max-width: 94vw;
  max-height: 88vh;
  border-radius: 14px;
  object-fit: contain;
  box-shadow: 0 0 80px -20px rgba(139, 92, 246, 0.6);
}

/* Transitions ------------------------------------------------------------ */
.rise-enter-active {
  transition: all 0.7s var(--ease);
}

.rise-enter-from {
  opacity: 0;
  transform: translateY(20px);
}

.zoom-enter-active,
.zoom-leave-active {
  transition: opacity 0.25s ease;
}

.zoom-enter-from,
.zoom-leave-to {
  opacity: 0;
}

/* Responsive ------------------------------------------------------------- */
@media (max-width: 991px) {
  .case-meta {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }

  .meta-actions {
    grid-column: 1 / -1;
    padding: 18px 0;
    border-left: none;
    border-top: 1px solid var(--line);
  }

  .aside-sticky {
    position: static;
  }
}

@media (max-width: 767px) {
  .detail-main {
    padding-top: 96px;
  }

  .topbar {
    margin-bottom: 32px;
  }

  .article-card {
    padding: 28px 22px;
  }

  .prose {
    font-size: 0.98rem;
  }

  .prose :deep(ul.feature-grid) {
    grid-template-columns: 1fr;
  }

  .prose :deep(h2) {
    font-size: 1.3rem;
  }

  .browser-frame {
    margin-bottom: 48px;
    border-radius: 16px;
  }

  .browser-view {
    border-radius: 0 0 15px 15px;
  }

  .browser-dots i {
    width: 9px;
    height: 9px;
  }
}

@media (max-width: 575px) {
  .case-meta {
    grid-template-columns: 1fr 1fr;
  }

  .meta-cell:nth-child(3) {
    padding-left: 0;
    border-left: none;
    border-top: 1px solid var(--line);
  }

  .meta-cell:nth-child(2) {
    border-left: 1px solid var(--line);
  }

  .meta-actions {
    flex-wrap: wrap;
  }

  .meta-actions .btn-neon,
  .meta-actions .btn-ghost {
    flex: 1;
  }
}
</style>
