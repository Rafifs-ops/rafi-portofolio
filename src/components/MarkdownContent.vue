<script setup>
// Renders HTML that already went through formatRichText() (parsed + sanitized).
defineProps({
  html: { type: String, default: '' }
})
</script>

<template>
  <div class="prose" v-html="html"></div>
</template>

<style scoped>
/* ==========================================================================
   PROSE — styling for rendered Markdown (v-html, hence :deep)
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

/* Nested lists */
.prose :deep(li > ul),
.prose :deep(li > ol) {
  margin: 0.6em 0 0.2em;
}

/* Callouts: > [!NOTE], [!TIP], [!IMPORTANT], [!WARNING], [!CAUTION] */
.prose :deep(.callout) {
  --callout: var(--violet-2);
  margin: 1.8em 0;
  padding: 16px 20px;
  border-radius: 14px;
  border: 1px solid color-mix(in srgb, var(--callout) 32%, transparent);
  border-left-width: 3px;
  background: color-mix(in srgb, var(--callout) 9%, transparent);
  font-size: 0.95rem;
  line-height: 1.75;
}

.prose :deep(.callout-title) {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 0 0 6px;
  font-family: var(--font-head);
  font-size: 0.92rem;
  font-weight: 700;
  color: var(--callout);
}

.prose :deep(.callout > :last-child) { margin-bottom: 0; }
.prose :deep(.callout-tip) { --callout: var(--mint); }
.prose :deep(.callout-important) { --callout: #f0abfc; }
.prose :deep(.callout-warning) { --callout: #fbbf24; }
.prose :deep(.callout-caution) { --callout: #fb7185; }

@media (max-width: 767px) {
  .prose {
    font-size: 0.98rem;
  }

  .prose :deep(ul.feature-grid) {
    grid-template-columns: 1fr;
  }

  .prose :deep(h2) {
    font-size: 1.3rem;
  }

  .prose :deep(th),
  .prose :deep(td) {
    padding: 10px 12px;
  }
}
</style>
