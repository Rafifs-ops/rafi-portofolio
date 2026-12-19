<script setup>
import { computed, ref } from 'vue'
import { formatRichText } from '@/utils/richText'
import MarkdownContent from '@/components/MarkdownContent.vue'

const props = defineProps({
  // async (File) => public URL. The image button is hidden when omitted.
  uploadImage: { type: Function, default: null }
})

const model = defineModel({ type: String, default: '' })

const view = ref('split') // write | split | preview
const textareaEl = ref(null)
const imageInputEl = ref(null)
const isUploadingImage = ref(false)

const views = [
  { id: 'write', label: 'Tulis', icon: 'bi-pencil' },
  { id: 'split', label: 'Berdampingan', icon: 'bi-layout-split' },
  { id: 'preview', label: 'Preview', icon: 'bi-eye' }
]

const preview = computed(() =>
  view.value === 'write' ? { html: '', words: 0 } : formatRichText(model.value)
)

/** Replaces the range through execCommand so Ctrl+Z keeps working. */
const replaceRange = (start, end, text, selectStart, selectEnd) => {
  const el = textareaEl.value
  if (!el) return
  el.focus()
  el.setSelectionRange(start, end)
  if (!document.execCommand('insertText', false, text)) {
    el.setRangeText(text, start, end, 'end')
    model.value = el.value
  }
  el.setSelectionRange(selectStart, selectEnd)
}

const wrap = (before, after, placeholder) => {
  const { selectionStart: start, selectionEnd: end, value } = textareaEl.value
  const text = value.slice(start, end) || placeholder
  const from = start + before.length
  replaceRange(start, end, before + text + after, from, from + text.length)
}

const prefixLines = (makePrefix) => {
  const { selectionStart, selectionEnd, value } = textareaEl.value
  const start = value.lastIndexOf('\n', selectionStart - 1) + 1
  const nextBreak = value.indexOf('\n', selectionEnd)
  const end = nextBreak === -1 ? value.length : nextBreak
  const text = value
    .slice(start, end)
    .split('\n')
    .map((line, i) => makePrefix(i) + line)
    .join('\n')
  const caret = start + text.length
  replaceRange(start, end, text, caret, caret)
}

const insertBlock = (block) => {
  const { selectionStart: start, selectionEnd: end, value } = textareaEl.value
  const before = value.slice(0, start)
  const lead = !before || before.endsWith('\n\n') ? '' : before.endsWith('\n') ? '\n' : '\n\n'
  const text = `${lead}${block}\n\n`
  replaceRange(start, end, text, start + text.length, start + text.length)
}

const tools = [
  { icon: 'bi-type-h2', title: 'Judul bagian', run: () => prefixLines(() => '## ') },
  { icon: 'bi-type-h3', title: 'Subjudul', run: () => prefixLines(() => '### ') },
  { icon: 'bi-type-bold', title: 'Tebal (Ctrl+B)', run: () => wrap('**', '**', 'teks tebal') },
  { icon: 'bi-type-italic', title: 'Miring (Ctrl+I)', run: () => wrap('*', '*', 'teks miring') },
  { icon: 'bi-link-45deg', title: 'Tautan (Ctrl+K)', run: () => wrap('[', '](https://)', 'teks tautan') },
  { icon: 'bi-list-ul', title: 'Daftar', run: () => prefixLines(() => '- ') },
  { icon: 'bi-list-ol', title: 'Daftar bernomor', run: () => prefixLines((i) => `${i + 1}. `) },
  {
    icon: 'bi-grid',
    title: 'Kartu fitur',
    run: () => insertBlock('- **Nama fitur:** Penjelasan singkat.\n- **Nama fitur:** Penjelasan singkat.')
  },
  { icon: 'bi-code', title: 'Kode inline', run: () => wrap('`', '`', 'kode') },
  { icon: 'bi-code-square', title: 'Blok kode', run: () => insertBlock('```js\n// kode\n```') },
  {
    icon: 'bi-table',
    title: 'Tabel',
    run: () => insertBlock('| Bagian | Teknologi |\n| --- | --- |\n| Frontend | Vue |\n| Database | Supabase |')
  },
  { icon: 'bi-info-circle', title: 'Catatan', run: () => insertBlock('> [!NOTE]\n> Tulis catatan di sini.') }
]

const shortcuts = {
  b: () => wrap('**', '**', 'teks tebal'),
  i: () => wrap('*', '*', 'teks miring'),
  k: () => wrap('[', '](https://)', 'teks tautan')
}

const handleKeydown = (e) => {
  const run = (e.ctrlKey || e.metaKey) && !e.shiftKey && !e.altKey && shortcuts[e.key.toLowerCase()]
  if (!run) return
  e.preventDefault()
  run()
}

const handleImage = async (e) => {
  const image = e.target.files[0]
  e.target.value = ''
  if (!image) return
  try {
    isUploadingImage.value = true
    const url = await props.uploadImage(image)
    const alt = image.name.replace(/\.[^.]+$/, '').replace(/[[\]]/g, '')
    insertBlock(`![${alt}](${url})`)
  } catch (err) {
    alert('Gagal mengupload gambar: ' + err.message)
  } finally {
    isUploadingImage.value = false
  }
}
</script>

<template>
  <div class="md-editor">
    <div class="md-bar">
      <div class="md-tools" role="toolbar" aria-label="Format Markdown">
        <template v-if="view !== 'preview'">
          <button
            v-for="tool in tools"
            :key="tool.icon"
            type="button"
            class="md-btn"
            :title="tool.title"
            :aria-label="tool.title"
            @click="tool.run"
          >
            <i class="bi" :class="tool.icon"></i>
          </button>
          <button
            v-if="uploadImage"
            type="button"
            class="md-btn"
            title="Upload gambar"
            aria-label="Upload gambar"
            :disabled="isUploadingImage"
            @click="imageInputEl.click()"
          >
            <span v-if="isUploadingImage" class="spinner-border spinner-border-sm"></span>
            <i v-else class="bi bi-image"></i>
          </button>
          <input ref="imageInputEl" type="file" accept="image/*" hidden @change="handleImage" />
        </template>
      </div>

      <div class="btn-group btn-group-sm" role="group" aria-label="Mode tampilan">
        <button
          v-for="item in views"
          :key="item.id"
          type="button"
          class="btn"
          :class="view === item.id ? 'btn-dark' : 'btn-outline-secondary'"
          :aria-pressed="view === item.id"
          :title="item.label"
          @click="view = item.id"
        >
          <i class="bi" :class="item.icon"></i>
          <span class="d-none d-lg-inline ms-1">{{ item.label }}</span>
        </button>
      </div>
    </div>

    <div class="md-panes" :class="`is-${view}`">
      <textarea
        v-show="view !== 'preview'"
        ref="textareaEl"
        v-model="model"
        class="md-input"
        aria-label="Deskripsi dalam format Markdown"
        placeholder="## Tentang Proyek&#10;&#10;Tulis deskripsi dengan Markdown..."
        @keydown="handleKeydown"
      ></textarea>
      <div v-if="view !== 'write'" class="md-preview">
        <MarkdownContent v-if="preview.html" :html="preview.html" />
        <p v-else class="md-empty">Preview akan muncul di sini.</p>
      </div>
    </div>
  </div>
</template>

<style scoped>
.md-editor {
  overflow: hidden;
  background: #fff;
  border: 1px solid #dee2e6;
  border-radius: 10px;
}

.md-bar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: 8px 10px;
  background: #f8f9fa;
  border-bottom: 1px solid #dee2e6;
}

.md-tools {
  display: flex;
  flex-wrap: wrap;
  gap: 2px;
}

.md-btn {
  width: 34px;
  height: 34px;
  display: grid;
  place-items: center;
  border: 0;
  border-radius: 6px;
  color: #343a40;
  background: none;
}

.md-btn:hover {
  background: #e9ecef;
}

.md-btn:focus-visible {
  outline: 2px solid #0d6efd;
}

.md-panes {
  display: grid;
  height: 620px;
  max-height: 80vh;
}

.md-panes.is-split {
  grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
}

.md-input {
  width: 100%;
  height: 100%;
  min-height: 0;
  padding: 18px;
  border: 0;
  outline: none;
  resize: none;
  font-family: var(--font-mono);
  font-size: 0.86rem;
  line-height: 1.7;
  color: #212529;
  background: #fff;
}

.md-input:focus-visible {
  box-shadow: inset 0 0 0 2px rgba(13, 110, 253, 0.35);
}

/* Same dark surface as the public page, so the preview matches the result. */
.md-preview {
  min-height: 0;
  padding: 24px;
  overflow-y: auto;
  font-family: var(--font-sans);
  background: var(--bg-2);
}

.md-panes.is-split :deep(ul.feature-grid) {
  grid-template-columns: 1fr;
}

.md-empty {
  margin: 0;
  color: var(--text-3);
}

@media (max-width: 767px) {
  .md-panes.is-split {
    grid-template-columns: 1fr;
    grid-template-rows: minmax(0, 1fr) minmax(0, 1fr);
    height: 820px;
    max-height: none;
  }
}
</style>
