<script setup>
import { ref } from 'vue'
import { supabase } from '../supabase'

const isSubmitting = ref(false)
const isSent = ref(false)
const errorBanner = ref('')

const form = ref({
  sender: '',
  email: '',
  whatsapp: '',
  subject: '',
  messages: ''
})

const handleSubmit = async () => {
  errorBanner.value = ''
  try {
    isSubmitting.value = true

    const { error } = await supabase.from('messages').insert([
      {
        sender: form.value.sender,
        email: form.value.email,
        whatsapp: form.value.whatsapp,
        subject: form.value.subject,
        messages: form.value.messages
      }
    ])

    if (error) throw error

    form.value = {
      sender: '',
      email: '',
      whatsapp: '',
      subject: '',
      messages: ''
    }
    isSent.value = true
  } catch (err) {
    console.error(`Gagal mengirim pesan: ${err.message}`)
    errorBanner.value = 'Gagal mengirim pesan. Silakan coba kembali atau hubungi melalui WhatsApp.'
  } finally {
    isSubmitting.value = false
  }
}
</script>

<template>
  <section id="contact" class="section-pad">
    <div class="container">
      <div class="row g-4 align-items-stretch">
        <!-- CTA panel -->
        <div class="col-lg-5" data-aos="fade-up">
          <div class="cta-panel h-100">
            <div class="cta-noise" aria-hidden="true"></div>
            <span class="cta-star sparkle" aria-hidden="true"></span>

            <div class="position-relative">
              <span class="cta-eyebrow font-mono-tech">Let's work together</span>
              <h2 class="cta-title font-display">
                Let's build<br />something<br />amazing<br />together.
              </h2>
              <p class="cta-copy">
                I'm open to new opportunities, freelance projects and exciting collaborations.
              </p>
            </div>

            <div class="position-relative">
              <div class="cta-rows">
                <a href="mailto:rafifebrians150206@gmail.com" class="cta-row">
                  <span class="cta-row-ico"><i class="bi bi-envelope"></i></span>
                  <span class="text-break">rafifebrians150206@gmail.com</span>
                </a>
                <a href="https://wa.me/62895383151668" target="_blank" rel="noopener noreferrer" class="cta-row">
                  <span class="cta-row-ico"><i class="bi bi-whatsapp"></i></span>
                  <span>+62 895 3831 51668</span>
                </a>
                <div class="cta-row">
                  <span class="cta-row-ico"><i class="bi bi-geo-alt"></i></span>
                  <span>Jakarta, Indonesia</span>
                </div>
              </div>

              <div class="cta-social">
                <span class="font-mono-tech">Let's connect</span>
                <div class="d-flex gap-2">
                  <a href="https://instagram.com/rafi.febrian.suprapto" target="_blank" rel="noopener noreferrer" class="cta-social-btn" aria-label="Instagram">
                    <i class="bi bi-instagram"></i>
                  </a>
                  <a href="https://www.linkedin.com/in/rafi-febrian-suprapto-8a9a42312" target="_blank" rel="noopener noreferrer" class="cta-social-btn" aria-label="LinkedIn">
                    <i class="bi bi-linkedin"></i>
                  </a>
                  <a href="https://wa.me/62895383151668" target="_blank" rel="noopener noreferrer" class="cta-social-btn" aria-label="WhatsApp">
                    <i class="bi bi-whatsapp"></i>
                  </a>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Form -->
        <div class="col-lg-7" data-aos="fade-up" data-aos-delay="100">
          <div class="glass-card form-panel h-100">
            <Transition name="swap" mode="out-in">
              <form v-if="!isSent" key="form" @submit.prevent="handleSubmit">
                <span class="eyebrow mb-3">Contact</span>
                <h3 class="form-title font-display">Have a project <span class="text-neon">in mind?</span></h3>
                <p class="form-sub">Fill out the details below and I'll reply promptly.</p>

                <div v-if="errorBanner" class="form-error" role="alert">
                  <i class="bi bi-exclamation-triangle"></i>
                  <span>{{ errorBanner }}</span>
                </div>

                <div class="row g-3">
                  <div class="col-md-6">
                    <label class="f-label" for="c-name">Full name</label>
                    <input id="c-name" v-model="form.sender" type="text" class="f-input" required placeholder="John Doe" />
                  </div>
                  <div class="col-md-6">
                    <label class="f-label" for="c-email">Email address</label>
                    <input id="c-email" v-model="form.email" type="email" class="f-input" required placeholder="name@example.com" />
                  </div>
                  <div class="col-md-6">
                    <label class="f-label" for="c-wa">WhatsApp</label>
                    <input id="c-wa" v-model="form.whatsapp" type="tel" class="f-input" placeholder="+62 8xx xxxx xxxx" />
                  </div>
                  <div class="col-md-6">
                    <label class="f-label" for="c-subject">Subject</label>
                    <select id="c-subject" v-model="form.subject" class="f-input f-select" required>
                      <option value="" disabled>Select a subject</option>
                      <option value="Web Design">Web Design &amp; UI/UX</option>
                      <option value="Fullstack Dev">Fullstack Development</option>
                      <option value="Android App">Android App Development</option>
                      <option value="AI Solution">AI &amp; Automation</option>
                      <option value="Consultation">IT Consulting</option>
                      <option value="Other">Other</option>
                    </select>
                  </div>
                  <div class="col-12">
                    <label class="f-label" for="c-msg">Your message</label>
                    <textarea id="c-msg" v-model="form.messages" class="f-input" rows="5" required placeholder="Tell me briefly about your project..."></textarea>
                  </div>
                  <div class="col-12 pt-2">
                    <button type="submit" class="btn-neon w-100 py-3" :disabled="isSubmitting">
                      <template v-if="isSubmitting">
                        <span class="spinner-border spinner-border-sm" aria-hidden="true"></span>
                        <span>Sending...</span>
                      </template>
                      <template v-else>
                        <span>Get in Touch</span>
                        <i class="bi bi-arrow-up-right"></i>
                      </template>
                    </button>
                  </div>
                </div>
              </form>

              <div v-else key="success" class="success-state">
                <div class="success-ico"><i class="bi bi-check2"></i></div>
                <h3 class="font-display form-title">Message <span class="text-neon">sent!</span></h3>
                <p class="form-sub mb-4">Thank you for reaching out. I will get back to you shortly.</p>
                <button type="button" class="btn-ghost" @click="isSent = false">Send another message</button>
              </div>
            </Transition>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
/* CTA panel ---------------------------------------------------------- */
.cta-panel {
  position: relative;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  gap: 36px;
  padding: 40px 36px;
  border-radius: 28px;
  overflow: hidden;
  color: #fff;
  background:
    radial-gradient(circle at 85% 10%, rgba(255, 255, 255, 0.35), transparent 40%),
    linear-gradient(150deg, #b9a5ff 0%, #8b5cf6 45%, #5b21b6 100%);
  box-shadow: 0 40px 80px -30px rgba(124, 58, 237, 0.75);
}

.cta-noise {
  position: absolute;
  inset: 0;
  background-image: radial-gradient(rgba(255, 255, 255, 0.18) 1px, transparent 1px);
  background-size: 18px 18px;
  -webkit-mask-image: linear-gradient(200deg, #000, transparent 60%);
  mask-image: linear-gradient(200deg, #000, transparent 60%);
}

.cta-star {
  position: absolute;
  top: 34%;
  right: 12%;
  font-size: 2.2rem;
  background: #fff;
}

.cta-eyebrow {
  display: inline-block;
  font-size: 0.72rem;
  letter-spacing: 0.2em;
  text-transform: uppercase;
  color: rgba(255, 255, 255, 0.8);
  margin-bottom: 14px;
}

.cta-title {
  font-size: clamp(2.6rem, 5vw, 3.8rem);
  font-weight: 400;
  line-height: 0.98;
  text-transform: uppercase;
  color: #fff;
  margin-bottom: 18px;
  text-shadow: 0 6px 30px rgba(46, 16, 101, 0.4);
}

.cta-copy {
  max-width: 340px;
  font-size: 0.95rem;
  line-height: 1.65;
  color: rgba(255, 255, 255, 0.86);
  margin: 0;
}

.cta-rows {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-bottom: 26px;
}

.cta-row {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 0.9rem;
  font-weight: 500;
  color: #fff;
  text-decoration: none;
}

a.cta-row:hover span:last-child {
  text-decoration: underline;
  text-underline-offset: 4px;
}

.cta-row-ico {
  width: 38px;
  height: 38px;
  flex-shrink: 0;
  border-radius: 12px;
  display: grid;
  place-items: center;
  background: rgba(23, 12, 54, 0.3);
  border: 1px solid rgba(255, 255, 255, 0.25);
}

.cta-social {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding-top: 22px;
  border-top: 1px solid rgba(255, 255, 255, 0.25);
}

.cta-social > span {
  font-size: 0.72rem;
  letter-spacing: 0.18em;
  text-transform: uppercase;
}

.cta-social-btn {
  width: 42px;
  height: 42px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  color: #fff;
  background: #140c2c;
  text-decoration: none;
  transition: transform 0.3s var(--ease), background 0.3s ease;
}

.cta-social-btn:hover {
  color: #fff;
  background: #0b0618;
  transform: translateY(-3px);
}

/* Form ------------------------------------------------------------- */
.form-panel {
  padding: 40px;
}

.form-title {
  font-size: clamp(1.9rem, 3.4vw, 2.6rem);
  font-weight: 400;
  text-transform: uppercase;
  line-height: 1.02;
  color: var(--text);
  margin: 4px 0 10px;
}

.form-sub {
  font-size: 0.92rem;
  color: var(--text-2);
  margin-bottom: 28px;
}

.f-label {
  display: block;
  font-family: var(--font-mono);
  font-size: 0.7rem;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: var(--text-3);
  margin-bottom: 8px;
}

.f-input {
  width: 100%;
  padding: 13px 16px;
  border-radius: 14px;
  font-size: 0.92rem;
  color: var(--text);
  background: rgba(255, 255, 255, 0.035);
  border: 1px solid var(--line-2);
  outline: none;
  transition: all 0.25s ease;
}

.f-input::placeholder {
  color: #5d5878;
}

.f-input:focus {
  border-color: var(--violet-2);
  background: rgba(139, 92, 246, 0.07);
  box-shadow: 0 0 0 4px rgba(139, 92, 246, 0.15);
}

.f-select {
  appearance: none;
  padding-right: 40px;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='%23b8b3cf' viewBox='0 0 16 16'%3E%3Cpath d='M1.6 5.2a.75.75 0 0 1 1.06 0L8 10.54l5.34-5.34a.75.75 0 1 1 1.06 1.06l-5.87 5.87a.75.75 0 0 1-1.06 0L1.6 6.26a.75.75 0 0 1 0-1.06z'/%3E%3C/svg%3E");
  background-repeat: no-repeat;
  background-position: right 16px center;
}

.f-select option {
  background: #110e1f;
  color: var(--text);
}

textarea.f-input {
  resize: vertical;
  min-height: 130px;
}

.form-error {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px 16px;
  margin-bottom: 18px;
  border-radius: 14px;
  font-size: 0.86rem;
  color: #fecdd3;
  background: rgba(244, 63, 94, 0.1);
  border: 1px solid rgba(244, 63, 94, 0.3);
}

.success-state {
  height: 100%;
  min-height: 380px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
}

.success-ico {
  width: 72px;
  height: 72px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-size: 2rem;
  color: #fff;
  background: var(--grad-violet);
  box-shadow: 0 0 40px -6px rgba(139, 92, 246, 0.9);
  margin-bottom: 22px;
}

.swap-enter-active,
.swap-leave-active {
  transition: all 0.3s var(--ease);
}

.swap-enter-from,
.swap-leave-to {
  opacity: 0;
  transform: translateY(8px);
}

@media (max-width: 575px) {
  .cta-panel,
  .form-panel {
    padding: 28px 22px;
  }
}
</style>
