<script setup>
import { ref, computed, onMounted } from 'vue'
import { supabase } from '../supabase'

const projects = ref([])
const isLoading = ref(false)
const searchQuery = ref('')

onMounted(async () => {
  try {
    isLoading.value = true
    const { data, error } = await supabase
      .from('projects')
      .select('*')
      .order('created_at', { ascending: false })

    if (error) throw error
    projects.value = data || []
  } catch (error) {
    console.error('Gagal mengambil data proyek:', error.message)
  } finally {
    isLoading.value = false
  }
})

const filteredProjects = computed(() => {
  const q = searchQuery.value.trim().toLowerCase()
  if (!q) return projects.value

  return projects.value.filter((proj) => {
    const inTitle = (proj.title || '').toLowerCase().includes(q)
    const inCaption = (proj.caption || '').toLowerCase().includes(q)
    const inStack =
      Array.isArray(proj.tech_stack) &&
      proj.tech_stack.some((t) => (t || '').toLowerCase().includes(q))

    return inTitle || inCaption || inStack
  })
})

const formatIndex = (idx) => String(idx + 1).padStart(2, '0')
</script>

<template>
  <section id="projects" class="section-pad">
    <div class="container">
      <div class="proj-head" data-aos="fade-up">
        <div>
          <span class="eyebrow mb-3">Selected Work</span>
          <h2 class="section-title">
            Featured <span class="text-neon">Projects</span>
          </h2>
        </div>

        <label class="search-box">
          <i class="bi bi-search"></i>
          <input
            v-model="searchQuery"
            type="text"
            placeholder="Search project or stack..."
            aria-label="Search projects"
          />
          <button
            v-if="searchQuery"
            type="button"
            class="search-clear"
            aria-label="Clear search"
            @click="searchQuery = ''"
          >
            <i class="bi bi-x-lg"></i>
          </button>
          <span v-else class="search-kbd font-mono-tech">{{ projects.length }}</span>
        </label>
      </div>

      <!-- Loading -->
      <div v-if="isLoading" class="row g-4">
        <div v-for="n in 3" :key="'sk-p-' + n" class="col-md-6 col-lg-4">
          <div class="glass-card proj-card">
            <div class="skeleton proj-media"></div>
            <div class="p-4">
              <div class="skeleton mb-3" style="height: 18px; width: 70%"></div>
              <div class="skeleton" style="height: 12px; width: 45%"></div>
            </div>
          </div>
        </div>
      </div>

      <!-- Empty -->
      <div v-else-if="filteredProjects.length === 0" class="glass-card empty-state">
        <i class="bi bi-search empty-ico"></i>
        <h3 class="font-head fw-bold fs-5 mb-2">No matching projects</h3>
        <p class="mb-4">Try another keyword or technology.</p>
        <button type="button" class="btn-ghost" @click="searchQuery = ''">Reset search</button>
      </div>

      <!-- Grid -->
      <div v-else class="row g-4">
        <div
          v-for="(project, index) in filteredProjects"
          :key="project.id"
          class="col-md-6 col-lg-4"
          data-aos="fade-up"
          :data-aos-delay="(index % 3) * 80"
        >
          <router-link
            :to="{ name: 'ProjectDetail', params: { id: project.id } }"
            class="glass-card glow-border is-interactive proj-card"
          >
            <div class="proj-media">
              <img
                :src="project.thumb_img || 'https://via.placeholder.com/640x400?text=Project'"
                :alt="project.title"
                loading="lazy"
              />
              <span class="proj-view font-mono-tech">
                View case study <i class="bi bi-arrow-up-right"></i>
              </span>
            </div>

            <div class="proj-body">
              <div class="proj-text">
                <span class="proj-num font-mono-tech">{{ formatIndex(index) }}</span>
                <h3 class="proj-title">{{ project.title }}</h3>
                <p class="proj-caption">{{ project.caption }}</p>
                <div v-if="project.tech_stack?.length" class="proj-stack">
                  <span v-for="tech in project.tech_stack.slice(0, 3)" :key="tech" class="chip">
                    {{ tech }}
                  </span>
                  <span v-if="project.tech_stack.length > 3" class="chip chip-more">
                    +{{ project.tech_stack.length - 3 }}
                  </span>
                </div>
              </div>
              <span class="proj-arrow" aria-hidden="true">
                <i class="bi bi-arrow-up-right"></i>
              </span>
            </div>
          </router-link>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.proj-head {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
  margin-bottom: 48px;
}

.search-box {
  display: flex;
  align-items: center;
  gap: 12px;
  width: min(100%, 360px);
  padding: 12px 14px 12px 20px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.04);
  border: 1px solid var(--line-2);
  color: var(--text-3);
  cursor: text;
  transition: all 0.25s ease;
}

.search-box:focus-within {
  border-color: var(--line-glow);
  background: rgba(139, 92, 246, 0.08);
  box-shadow: 0 0 0 4px rgba(139, 92, 246, 0.12);
}

.search-box input {
  flex: 1;
  min-width: 0;
  background: transparent;
  border: none;
  outline: none;
  color: var(--text);
  font-size: 0.9rem;
}

.search-box input::placeholder {
  color: var(--text-3);
}

.search-clear {
  border: none;
  background: transparent;
  color: var(--text-2);
  padding: 0 4px;
  cursor: pointer;
}

.search-kbd {
  font-size: 0.7rem;
  padding: 2px 8px;
  border-radius: 6px;
  border: 1px solid var(--line-2);
  color: var(--text-2);
}

.proj-card {
  display: flex;
  flex-direction: column;
  height: 100%;
  overflow: hidden;
  text-decoration: none;
  color: inherit;
}

.proj-media {
  position: relative;
  /* Mengikuti rasio screenshot proyek (sekitar 1900x900) */
  aspect-ratio: 2 / 1;
  overflow: hidden;
  border-bottom: 1px solid var(--line);
}

/* Gambar diberi jarak dari tepi kartu supaya keempat sudutnya tidak terpotong */
.proj-media img {
  position: absolute;
  inset: 12px;
  width: calc(100% - 24px);
  height: calc(100% - 24px);
  object-fit: contain;
}

.proj-media::after {
  content: '';
  position: absolute;
  inset: 0;
  background: linear-gradient(180deg, transparent 45%, rgba(7, 6, 13, 0.85));
  opacity: 0;
  transition: opacity 0.4s ease;
}

.proj-card:hover .proj-media::after {
  opacity: 1;
}

.proj-num {
  display: inline-block;
  margin-bottom: 12px;
  padding: 4px 10px;
  border-radius: 8px;
  font-size: 0.72rem;
  font-weight: 600;
  color: var(--text);
  background: rgba(7, 6, 13, 0.7);
  border: 1px solid var(--line-2);
}

.proj-view {
  position: absolute;
  z-index: 2;
  left: 16px;
  bottom: 14px;
  font-size: 0.7rem;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: #fff;
  opacity: 0;
  transform: translateY(8px);
  transition: all 0.4s var(--ease);
}

.proj-card:hover .proj-view {
  opacity: 1;
  transform: translateY(0);
}

.proj-body {
  display: flex;
  align-items: flex-start;
  gap: 16px;
  padding: 22px 22px 24px;
  flex: 1;
}

.proj-text {
  flex: 1;
  min-width: 0;
}

.proj-title {
  font-family: var(--font-head);
  font-size: 1.05rem;
  font-weight: 700;
  line-height: 1.35;
  color: var(--text);
  margin-bottom: 8px;
  transition: color 0.25s ease;
}

.proj-card:hover .proj-title {
  color: var(--lilac);
}

.proj-caption {
  font-size: 0.85rem;
  line-height: 1.6;
  color: var(--text-2);
  margin-bottom: 16px;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.proj-stack {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}

.chip-more {
  color: var(--text-2);
  background: rgba(255, 255, 255, 0.05);
  border-color: var(--line-2);
}

.proj-arrow {
  flex-shrink: 0;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  color: var(--text);
  border: 1px solid var(--line-2);
  transition: all 0.35s var(--ease);
}

.proj-card:hover .proj-arrow {
  color: #fff;
  background: var(--grad-violet);
  border-color: transparent;
  transform: rotate(45deg);
  box-shadow: 0 0 22px -4px rgba(139, 92, 246, 0.9);
}

.empty-state {
  padding: 56px 24px;
  text-align: center;
  color: var(--text-2);
}

.empty-state h3 {
  color: var(--text);
}

.empty-ico {
  display: inline-block;
  font-size: 1.8rem;
  color: var(--violet-2);
  margin-bottom: 14px;
}
</style>
