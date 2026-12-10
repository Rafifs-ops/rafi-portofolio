<script setup>
import { ref, onMounted } from 'vue'
import { supabase } from '../supabase'

const isLoading = ref(false)
const skills = ref([])

// Numbered Service Cards (Inspired by Reference Image 1 "WHAT I DO" 01-04 + Multi-Color Accents)
const specialties = [
  {
    num: '01',
    title: 'Fullstack Web',
    subtitle: 'Clean, scalable web applications built with modern frameworks and responsive UX.',
    icon: 'bi-code-slash',
    theme: 'theme-violet'
  },
  {
    num: '02',
    title: 'Android Development',
    subtitle: 'Intuitive mobile applications engineered for smooth performance and reliability.',
    icon: 'bi-phone',
    theme: 'theme-emerald'
  },
  {
    num: '03',
    title: 'AI Engineering',
    subtitle: 'Smart automation, machine learning models, and intelligent AI integrations.',
    icon: 'bi-cpu',
    theme: 'theme-cyan'
  },
  {
    num: '04',
    title: 'Digital Business',
    subtitle: 'Product-focused execution combining user value, UI clarity, and business impact.',
    icon: 'bi-graph-up-arrow',
    theme: 'theme-coral'
  }
]

const processSteps = [
  { title: 'Discover', copy: 'Understanding goals, audience and requirements.' },
  { title: 'Design', copy: 'Wireframes and visuals that communicate clearly.' },
  { title: 'Develop', copy: 'Clean, responsive and scalable implementation.' },
  { title: 'Deploy', copy: 'Testing, optimizing and launching with care.' }
]

onMounted(async () => {
  try {
    isLoading.value = true
    const { data, error } = await supabase.from('skills').select('*')
    if (error) throw error
    skills.value = data || []
  } catch (error) {
    console.error('Gagal mengambil data skills:', error.message)
  } finally {
    isLoading.value = false
  }
})
</script>

<template>
  <section id="skills" class="section-pad">
    <div class="container">
      <!-- WHAT I DO -->
      <div class="row g-4 g-xl-5 mb-5">
        <div class="col-lg-3" data-aos="fade-up">
          <div class="wid-head">
            <span class="eyebrow mb-3">Services</span>
            <h2 class="section-title">
              What<br /><span class="text-neon">I Do</span> <span class="sparkle"></span>
            </h2>
            <p class="section-lead mt-4 mb-0">
              I design, build and ship modern software that is fast, responsive and user-focused.
            </p>
          </div>
        </div>

        <div class="col-lg-9">
          <div class="row g-3">
            <div
              v-for="(item, idx) in specialties"
              :key="item.title"
              class="col-sm-6 col-xl-3"
              data-aos="fade-up"
              :data-aos-delay="idx * 80"
            >
              <article class="glass-card glow-border is-interactive service-card h-100">
                <div class="service-icon">
                  <i class="bi" :class="item.icon"></i>
                </div>
                <h3 class="service-name">{{ item.title }}</h3>
                <p class="service-copy">{{ item.subtitle }}</p>
                <span class="service-num font-mono-tech">{{ item.num }}</span>
              </article>
            </div>
          </div>
        </div>
      </div>

      <div class="row g-4">
        <!-- TOOLKIT -->
        <div class="col-lg-7" data-aos="fade-up">
          <div class="glass-card panel h-100">
            <div class="panel-head">
              <h3 class="panel-title font-display">My <span class="text-neon">Toolkit</span></h3>
              <span class="panel-count font-mono-tech">{{ skills.length || '—' }} tools</span>
            </div>

            <div v-if="isLoading" class="tool-grid">
              <div v-for="n in 12" :key="'sk-' + n" class="tool-item">
                <div class="skeleton tool-sk-icon"></div>
                <div class="skeleton tool-sk-text"></div>
              </div>
            </div>

            <div v-else class="tool-grid">
              <div
                v-for="skill in skills"
                :key="skill.id || skill.name"
                class="tool-item"
                :title="skill.name"
              >
                <div class="tool-logo">
                  <img :src="skill.logo" :alt="skill.name" loading="lazy" />
                </div>
                <span class="tool-name">{{ skill.name }}</span>
              </div>
            </div>
          </div>
        </div>

        <!-- WORK PROCESS -->
        <div class="col-lg-5" data-aos="fade-up" data-aos-delay="100">
          <div class="glass-card panel h-100">
            <div class="panel-head">
              <h3 class="panel-title font-display">Work <span class="text-neon">Process</span></h3>
              <i class="bi bi-diagram-3 panel-ico"></i>
            </div>

            <ol class="process">
              <li v-for="(step, i) in processSteps" :key="step.title" class="process-step">
                <span class="process-dot font-mono-tech">0{{ i + 1 }}</span>
                <div>
                  <h4 class="process-title">{{ step.title }}</h4>
                  <p class="process-copy">{{ step.copy }}</p>
                </div>
              </li>
            </ol>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.wid-head {
  position: sticky;
  top: 110px;
}

.service-card {
  display: flex;
  flex-direction: column;
  padding: 26px 22px 22px;
  min-height: 270px;
}

.service-icon {
  width: 52px;
  height: 52px;
  border-radius: 16px;
  display: grid;
  place-items: center;
  font-size: 1.35rem;
  color: var(--lilac);
  background: rgba(139, 92, 246, 0.12);
  border: 1px solid rgba(167, 139, 250, 0.25);
  margin-bottom: 26px;
  transition: all 0.35s var(--ease);
}

.service-card:hover .service-icon {
  color: #fff;
  background: var(--grad-violet);
  box-shadow: 0 0 26px -4px rgba(139, 92, 246, 0.9);
}

.service-name {
  font-family: var(--font-head);
  font-size: 1rem;
  font-weight: 700;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  color: var(--text);
  margin-bottom: 10px;
}

.service-copy {
  font-size: 0.86rem;
  line-height: 1.65;
  color: var(--text-2);
  margin-bottom: 20px;
}

.service-num {
  margin-top: auto;
  font-size: 0.78rem;
  color: var(--text-3);
}

/* Panels ------------------------------------------------------------ */
.panel {
  padding: 30px;
}

.panel-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 26px;
}

.panel-title {
  font-size: clamp(1.8rem, 3vw, 2.4rem);
  font-weight: 400;
  text-transform: uppercase;
  line-height: 1;
  margin: 0;
  color: var(--text);
}

.panel-count {
  font-size: 0.72rem;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: var(--text-3);
  padding: 6px 12px;
  border-radius: 999px;
  border: 1px solid var(--line);
}

.panel-ico {
  font-size: 1.3rem;
  color: var(--violet-2);
}

.tool-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(96px, 1fr));
  gap: 10px;
}

.tool-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
  padding: 16px 8px 14px;
  border-radius: 16px;
  background: rgba(255, 255, 255, 0.025);
  border: 1px solid transparent;
  transition: all 0.3s var(--ease);
}

.tool-item:hover {
  background: rgba(139, 92, 246, 0.1);
  border-color: rgba(167, 139, 250, 0.3);
  transform: translateY(-3px);
}

.tool-logo {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  display: grid;
  place-items: center;
  padding: 8px;
  background: rgba(255, 255, 255, 0.92);
}

.tool-logo img {
  max-width: 100%;
  max-height: 100%;
  object-fit: contain;
}

.tool-name {
  max-width: 100%;
  font-size: 0.74rem;
  font-weight: 500;
  color: var(--text-2);
  text-align: center;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.tool-sk-icon {
  width: 44px;
  height: 44px;
  border-radius: 12px;
}

.tool-sk-text {
  width: 70%;
  height: 10px;
}

/* Process timeline ---------------------------------------------------- */
.process {
  list-style: none;
  margin: 0;
  padding: 0;
  position: relative;
}

.process::before {
  content: '';
  position: absolute;
  left: 21px;
  top: 10px;
  bottom: 10px;
  width: 1px;
  background: linear-gradient(180deg, var(--violet-2), rgba(167, 139, 250, 0.05));
}

.process-step {
  position: relative;
  display: flex;
  gap: 20px;
  padding-bottom: 24px;
}

.process-step:last-child {
  padding-bottom: 0;
}

.process-dot {
  position: relative;
  z-index: 1;
  flex-shrink: 0;
  width: 43px;
  height: 43px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-size: 0.74rem;
  font-weight: 600;
  color: var(--lilac);
  background: var(--bg-3);
  border: 1px solid rgba(167, 139, 250, 0.4);
  box-shadow: 0 0 18px -6px rgba(139, 92, 246, 0.9);
}

.process-title {
  font-family: var(--font-head);
  font-size: 0.95rem;
  font-weight: 700;
  letter-spacing: 0.08em;
  text-transform: uppercase;
  color: var(--text);
  margin: 4px 0 4px;
}

.process-copy {
  font-size: 0.86rem;
  line-height: 1.6;
  color: var(--text-2);
  margin: 0;
}

@media (max-width: 991px) {
  .wid-head {
    position: static;
  }

  .service-card {
    min-height: 0;
  }
}

@media (max-width: 575px) {
  .panel {
    padding: 22px;
  }

  .tool-grid {
    grid-template-columns: repeat(auto-fill, minmax(84px, 1fr));
  }
}
</style>
