<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { supabase } from '../supabase'

const isLoading = ref(false)
const certificates = ref([])
const selectedCertificate = ref(null)

// On phones, show a short preview first so the section doesn't become endless.
const MOBILE_LIMIT = 6
const mobileQuery = window.matchMedia('(max-width: 767.98px)')
const isMobile = ref(mobileQuery.matches)
const showAll = ref(false)
const onMediaChange = (e) => { isMobile.value = e.matches }

const visibleCertificates = computed(() =>
  isMobile.value && !showAll.value
    ? certificates.value.slice(0, MOBILE_LIMIT)
    : certificates.value
)
const hasMore = computed(() => isMobile.value && certificates.value.length > MOBILE_LIMIT)

const toggleShowAll = () => {
  const collapsing = showAll.value
  showAll.value = !showAll.value
  if (collapsing) {
    document.getElementById('certificates')?.scrollIntoView({ behavior: 'smooth' })
  }
}

const openModal = (cert) => {
  selectedCertificate.value = cert
  document.body.style.overflow = 'hidden'
}

const closeModal = () => {
  selectedCertificate.value = null
  document.body.style.overflow = ''
}

const handleKeydown = (e) => {
  if (e.key === 'Escape' && selectedCertificate.value) {
    closeModal()
  }
}

onMounted(async () => {
  window.addEventListener('keydown', handleKeydown)
  mobileQuery.addEventListener('change', onMediaChange)
  try {
    isLoading.value = true
    const { data, error } = await supabase.from('certifications')
      .select('*')
      .order('created_at', { ascending: false })
    if (error) throw error
    certificates.value = data || []
  } catch (error) {
    console.error('Gagal mengambil data sertifikat:', error.message)
  } finally {
    isLoading.value = false
  }
})

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeydown)
  mobileQuery.removeEventListener('change', onMediaChange)
  document.body.style.overflow = ''
})
</script>

<template>
  <section id="certificates" class="section-pad">
    <div class="container">
      <div class="row align-items-end justify-content-between gy-3 mb-5" data-aos="fade-up">
        <div class="col-lg-7">
          <span class="eyebrow mb-3">Credentials</span>
          <h2 class="section-title">
            Licenses &amp; <span class="outline">Certifications</span>
          </h2>
        </div>
      </div>

      <div v-if="isLoading" class="row g-3 g-md-4">
        <div v-for="n in 3" :key="'sk-c-' + n" class="col-6 col-lg-4">
          <div class="glass-card cert-card">
            <div class="skeleton cert-media"></div>
            <div class="skeleton mt-3" style="height: 14px; width: 70%"></div>
          </div>
        </div>
      </div>

      <div v-else class="row g-3 g-md-4">
        <div
          v-for="(cert, index) in visibleCertificates"
          :key="cert.id"
          class="col-6 col-lg-4"
          data-aos="fade-up"
          :data-aos-delay="(index % 3) * 80"
        >
          <button type="button" class="glass-card glow-border is-interactive cert-card" @click="openModal(cert)">
            <div class="cert-media">
              <img :src="cert.img" :alt="cert.title" loading="lazy" />
              <span class="cert-zoom"><i class="bi bi-arrows-angle-expand"></i></span>
            </div>
            <div class="cert-foot">
              <span class="cert-badge"><i class="bi bi-patch-check-fill"></i></span>
              <span class="cert-name">{{ cert.title }}</span>
            </div>
          </button>
        </div>
      </div>

      <div v-if="!isLoading && hasMore" class="cert-more">
        <button type="button" class="btn-ghost" @click="toggleShowAll">
          <template v-if="showAll">Show less <i class="bi bi-chevron-up"></i></template>
          <template v-else>
            Show all {{ certificates.length }} certificates <i class="bi bi-chevron-down"></i>
          </template>
        </button>
      </div>

      <Teleport to="body">
        <Transition name="lightbox">
          <div
            v-if="selectedCertificate"
            class="lb-backdrop"
            role="dialog"
            aria-modal="true"
            @click.self="closeModal"
          >
            <div class="lb-card">
              <div class="lb-head">
                <span class="lb-title">{{ selectedCertificate.title }}</span>
                <button type="button" class="lb-close" aria-label="Close preview" @click="closeModal">
                  <i class="bi bi-x-lg"></i>
                </button>
              </div>
              <div class="lb-body">
                <img :src="selectedCertificate.img" :alt="selectedCertificate.title" />
              </div>
            </div>
          </div>
        </Transition>
      </Teleport>
    </div>
  </section>
</template>

<style scoped>
.cert-card {
  display: flex;
  flex-direction: column;
  width: 100%;
  height: 100%;
  padding: 12px;
  text-align: left;
  color: inherit;
  cursor: zoom-in;
}

.cert-media {
  position: relative;
  aspect-ratio: 4 / 3;
  border-radius: 14px;
  overflow: hidden;
  background: rgba(255, 255, 255, 0.04);
}

.cert-media img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.6s var(--ease);
}

.cert-card:hover .cert-media img {
  transform: scale(1.05);
}

.cert-zoom {
  position: absolute;
  top: 12px;
  right: 12px;
  width: 36px;
  height: 36px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-size: 0.85rem;
  color: #fff;
  background: rgba(7, 6, 13, 0.65);
  border: 1px solid var(--line-2);
  backdrop-filter: blur(8px);
  opacity: 0;
  transform: scale(0.8);
  transition: all 0.35s var(--ease);
}

.cert-card:hover .cert-zoom {
  opacity: 1;
  transform: scale(1);
}

.cert-foot {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  padding: 16px 6px 6px;
}

.cert-badge {
  flex-shrink: 0;
  color: var(--violet-2);
  font-size: 1.05rem;
  line-height: 1.4;
}

.cert-name {
  font-family: var(--font-head);
  font-size: 0.95rem;
  font-weight: 600;
  line-height: 1.45;
  color: var(--text);
}

.cert-more {
  display: flex;
  justify-content: center;
  margin-top: 28px;
}

@media (max-width: 767.98px) {
  .cert-card {
    padding: 8px;
  }

  .cert-media {
    border-radius: 10px;
  }

  .cert-foot {
    gap: 6px;
    padding: 10px 2px 2px;
  }

  .cert-badge {
    font-size: 0.85rem;
  }

  .cert-name {
    font-size: 0.78rem;
    line-height: 1.35;
  }

  /* No hover on touch screens: keep the zoom hint visible */
  .cert-zoom {
    top: 6px;
    right: 6px;
    width: 26px;
    height: 26px;
    font-size: 0.65rem;
    opacity: 1;
    transform: scale(1);
  }
}

/* Lightbox */
.lb-backdrop {
  position: fixed;
  inset: 0;
  z-index: 9999;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 20px;
  background: rgba(4, 3, 10, 0.82);
  backdrop-filter: blur(14px);
  -webkit-backdrop-filter: blur(14px);
}

.lb-card {
  width: 100%;
  max-width: 920px;
  border-radius: 24px;
  overflow: hidden;
  background: #0f0c1d;
  border: 1px solid var(--line-2);
  box-shadow: 0 40px 80px -20px rgba(0, 0, 0, 0.9), 0 0 60px -20px rgba(139, 92, 246, 0.5);
}

.lb-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 16px 22px;
  border-bottom: 1px solid var(--line);
}

.lb-title {
  font-family: var(--font-head);
  font-weight: 600;
  color: var(--text);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.lb-close {
  flex-shrink: 0;
  width: 36px;
  height: 36px;
  border-radius: 50%;
  border: 1px solid var(--line-2);
  background: rgba(255, 255, 255, 0.05);
  color: var(--text);
  cursor: pointer;
  transition: background 0.2s ease;
}

.lb-close:hover {
  background: rgba(139, 92, 246, 0.25);
}

.lb-body {
  padding: 18px;
  display: flex;
  justify-content: center;
}

.lb-body img {
  max-width: 100%;
  max-height: 74vh;
  border-radius: 12px;
  object-fit: contain;
}

.lightbox-enter-active,
.lightbox-leave-active {
  transition: opacity 0.25s ease;
}

.lightbox-enter-active .lb-card,
.lightbox-leave-active .lb-card {
  transition: transform 0.35s var(--ease);
}

.lightbox-enter-from,
.lightbox-leave-to {
  opacity: 0;
}

.lightbox-enter-from .lb-card {
  transform: scale(0.96) translateY(10px);
}
</style>
