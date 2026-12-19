import { marked } from 'marked'
import DOMPurify from 'dompurify'

/**
 * Turns a project description into clean, semantic markup for the dark
 * project-detail page (and the live preview in the admin editor).
 *
 * Descriptions are written in Markdown (GFM). Rows saved by the old Quill
 * editor still contain HTML; those are detected and cleaned up too, so nothing
 * breaks before they are migrated.
 *
 * On top of plain Markdown it adds:
 *  - Section numbering, heading ids and a table of contents. The page title is
 *    the only <h1>, so the highest content heading always becomes an <h2>.
 *  - "- **Label:** description" lists -> grid of feature cards.
 *  - Fenced code blocks -> a terminal-style window with the language name.
 *  - "> [!NOTE]" style callouts and "- [x]" checklists.
 */

const LEGACY_HTML = /^\s*<(p|h[1-6]|ol|ul|div|blockquote|pre|iframe)[\s>]/i

const EMBED_HOSTS = /^https:\/\/(www\.)?(youtube\.com|youtube-nocookie\.com|player\.vimeo\.com)\//

const CALLOUTS = {
  note: ['Catatan', 'bi-info-circle'],
  tip: ['Tips', 'bi-lightbulb'],
  important: ['Penting', 'bi-exclamation-circle'],
  warning: ['Perhatian', 'bi-exclamation-triangle'],
  caution: ['Awas', 'bi-exclamation-octagon']
}

const STRIPPED_STYLES = [
  'color',
  'background',
  'background-color',
  'font-family',
  'font-size',
  'line-height'
]

const BLOCK_SELECTOR = 'p, h1, h2, h3, h4, h5, h6'

const isBlank = (el) =>
  !(el.textContent || '').replace(/ /g, '').trim() &&
  !el.querySelector('img, iframe, video')

const slugify = (text, used) => {
  const base =
    text
      .toLowerCase()
      .normalize('NFKD')
      .replace(/[^\p{Letter}\p{Number}\s-]/gu, '')
      .trim()
      .replace(/\s+/g, '-')
      .slice(0, 60) || 'section'
  let slug = base
  let n = 2
  while (used.has(slug)) slug = `${base}-${n++}`
  used.add(slug)
  return slug
}

const renameElement = (doc, el, tagName) => {
  const next = doc.createElement(tagName)
  for (const attr of Array.from(el.attributes)) next.setAttribute(attr.name, attr.value)
  while (el.firstChild) next.appendChild(el.firstChild)
  el.replaceWith(next)
  return next
}

const unwrap = (el) => {
  const parent = el.parentNode
  while (el.firstChild) parent.insertBefore(el.firstChild, el)
  el.remove()
}

/** First meaningful child node, skipping whitespace-only text. */
const firstMeaningfulChild = (el) => {
  for (const node of Array.from(el.childNodes)) {
    if (node.nodeType === Node.TEXT_NODE && !node.nodeValue.trim()) continue
    return node
  }
  return null
}

function cleanStyles(root) {
  root.querySelectorAll('[style]').forEach((el) => {
    STRIPPED_STYLES.forEach((prop) => el.style.removeProperty(prop))
    if (!el.getAttribute('style')?.trim()) el.removeAttribute('style')
  })
  // Spans left with no attributes carry no meaning any more.
  root.querySelectorAll('span:not([class]):not([style])').forEach(unwrap)
}

function normalizeText(root) {
  const walker = root.ownerDocument.createTreeWalker(root, NodeFilter.SHOW_TEXT)
  let node
  while ((node = walker.nextNode())) {
    node.nodeValue = node.nodeValue.replace(/ /g, ' ')
  }
}

function convertQuillLists(doc, root) {
  root.querySelectorAll('ol, ul').forEach((list) => {
    const items = Array.from(list.children).filter((c) => c.tagName === 'LI')
    if (!items.some((li) => li.hasAttribute('data-list'))) return

    const fragment = doc.createDocumentFragment()
    let current = null
    let currentType = null

    items.forEach((li) => {
      const type = li.getAttribute('data-list') || 'bullet'
      if (type !== currentType) {
        const isOrdered = type === 'ordered'
        current = doc.createElement(isOrdered ? 'ol' : 'ul')
        if (type === 'checked' || type === 'unchecked') current.className = 'checklist'
        fragment.appendChild(current)
        currentType = type
      }
      if (type === 'checked') li.classList.add('is-checked')
      li.removeAttribute('data-list')
      current.appendChild(li)
    })

    list.replaceWith(fragment)
  })
}

/** GFM task lists: <li><input type="checkbox"> -> styled checklist. */
function convertTaskLists(root) {
  root.querySelectorAll('li input[type="checkbox"]').forEach((input) => {
    const li = input.closest('li')
    li.parentElement.classList.add('checklist')
    if (input.hasAttribute('checked')) li.classList.add('is-checked')
    input.remove()
  })
}

/** GitHub-style callouts: a blockquote starting with [!NOTE], [!TIP], ... */
function convertCallouts(doc, root) {
  root.querySelectorAll('blockquote').forEach((quote) => {
    const first = quote.querySelector('p')
    const match = first?.innerHTML.match(/^\s*\[!(\w+)\]\s*(?:<br\s*\/?>)?\s*/)
    const type = match?.[1].toLowerCase()
    if (!type || !Object.hasOwn(CALLOUTS, type)) return

    first.innerHTML = first.innerHTML.slice(match[0].length)
    if (isBlank(first)) first.remove()

    const [label, iconName] = CALLOUTS[type]
    const title = doc.createElement('div')
    title.className = 'callout-title'
    const icon = doc.createElement('i')
    icon.className = `bi ${iconName}`
    title.append(icon, label)

    const box = renameElement(doc, quote, 'div')
    box.className = `callout callout-${type}`
    box.prepend(title)
  })
}

function buildFeatureGrids(doc, root) {
  root.querySelectorAll('ul:not(.checklist)').forEach((ul) => {
    const items = Array.from(ul.children)
    if (items.length < 2) return

    const labelled = items.filter((li) => {
      const first = firstMeaningfulChild(li)
      if (!first || first.nodeType !== Node.ELEMENT_NODE) return false
      if (!['STRONG', 'B'].includes(first.tagName)) return false
      const label = first.textContent.trim()
      const after = (first.nextSibling?.textContent || '').trim()
      return label.endsWith(':') || after.startsWith(':') || after.startsWith('-')
    })
    if (labelled.length / items.length < 0.6) return

    ul.classList.add('feature-grid')
    items.forEach((li) => {
      const first = firstMeaningfulChild(li)
      if (!first || first.nodeType !== Node.ELEMENT_NODE || !['STRONG', 'B'].includes(first.tagName)) {
        return
      }
      const title = doc.createElement('span')
      title.className = 'feat-title'
      title.textContent = first.textContent.trim().replace(/[:\-–]\s*$/, '')
      first.remove()

      const desc = doc.createElement('span')
      desc.className = 'feat-desc'
      while (li.firstChild) desc.appendChild(li.firstChild)
      // Drop the leading ":" / "-" separator left after the label.
      const lead = firstMeaningfulChild(desc)
      if (lead && lead.nodeType === Node.TEXT_NODE) {
        lead.nodeValue = lead.nodeValue.replace(/^\s*[:\-–]\s*/, '')
      }

      li.appendChild(title)
      if (desc.textContent.trim()) li.appendChild(desc)
    })
  })
}

function convertCodeBlocks(doc, root) {
  const makeWindow = (code, language) => {
    const figure = doc.createElement('figure')
    figure.className = 'code-window'
    const bar = doc.createElement('div')
    bar.className = 'code-bar'
    bar.innerHTML = '<span class="code-dots"><i></i><i></i><i></i></span>'
    const lang = doc.createElement('span')
    lang.className = 'code-lang'
    lang.textContent = language && language !== 'plain' ? language : 'code'
    bar.appendChild(lang)
    const pre = doc.createElement('pre')
    const codeEl = doc.createElement('code')
    codeEl.textContent = code
    pre.appendChild(codeEl)
    figure.append(bar, pre)
    return figure
  }

  root.querySelectorAll('.ql-code-block-container').forEach((container) => {
    const lines = Array.from(container.querySelectorAll('.ql-code-block'))
    const language = lines[0]?.getAttribute('data-language')
    const code = lines.map((l) => l.textContent).join('\n')
    container.replaceWith(makeWindow(code, language))
  })

  root.querySelectorAll('pre').forEach((pre) => {
    if (pre.closest('.code-window')) return
    const language = pre.querySelector('code')?.className.match(/language-(\S+)/)?.[1]
    pre.replaceWith(makeWindow(pre.textContent.replace(/\n$/, ''), language))
  })
}

function processHeadings(doc, root) {
  const toc = []
  const used = new Set()
  let sectionIndex = 0

  // Shift levels so the highest heading used becomes h2 (the page title is the h1).
  const headings = Array.from(root.querySelectorAll('h1, h2, h3, h4, h5, h6'))
  const shift = 2 - Math.min(...headings.map((h) => Number(h.tagName[1])))
  if (headings.length && shift) {
    headings.forEach((h) => {
      renameElement(doc, h, `h${Math.min(6, Number(h.tagName[1]) + shift)}`)
    })
  }

  root.querySelectorAll('h2, h3, h4').forEach((h) => {
    // Headings that are entirely bold don't need the extra <strong>.
    const only = h.children.length === 1 && h.firstElementChild
    if (only && ['STRONG', 'B'].includes(only.tagName) && only.textContent.trim() === h.textContent.trim()) {
      unwrap(only)
    }

    const text = h.textContent.trim()
    h.id = slugify(text, used)
    const level = Number(h.tagName[1])

    if (level === 2) {
      sectionIndex += 1
      const index = doc.createElement('span')
      index.className = 'h-index'
      index.textContent = String(sectionIndex).padStart(2, '0')
      h.prepend(index)
    }

    if (level <= 3) toc.push({ id: h.id, text, level })
  })

  return toc
}

function decorateParagraphs(root) {
  root.querySelectorAll('p').forEach((p) => {
    const text = p.textContent.trim()
    const next = p.nextElementSibling

    // "Fitur-fitur:" right before a list -> small label.
    if (text.length <= 60 && text.endsWith(':') && next && ['UL', 'OL'].includes(next.tagName)) {
      p.classList.add('p-label')
      return
    }

    // Paragraph that is fully bold -> emphasized intro line.
    const only = p.children.length === 1 && p.firstElementChild
    if (only && ['STRONG', 'B'].includes(only.tagName) && only.textContent.trim() === text) {
      p.classList.add('p-emph')
      unwrap(only)
    }

    // Paragraph that only holds an image -> media block.
    if (!text && p.querySelector('img')) p.classList.add('p-media')
  })
}

function wrapEmbeds(doc, root) {
  root.querySelectorAll('iframe').forEach((frame) => {
    const wrap = doc.createElement('div')
    wrap.className = 'video-embed'
    frame.replaceWith(wrap)
    wrap.appendChild(frame)
    frame.setAttribute('allowfullscreen', '')
    frame.setAttribute('loading', 'lazy')
  })

  root.querySelectorAll('table').forEach((table) => {
    const wrap = doc.createElement('div')
    wrap.className = 'table-wrap'
    table.replaceWith(wrap)
    wrap.appendChild(table)
  })

  root.querySelectorAll('img').forEach((img) => {
    img.setAttribute('loading', 'lazy')
    img.setAttribute('decoding', 'async')
    if (!img.getAttribute('alt')) img.setAttribute('alt', '')
  })

  root.querySelectorAll('a[href]').forEach((a) => {
    a.setAttribute('target', '_blank')
    a.setAttribute('rel', 'noopener noreferrer')
  })
}

/** Markdown (or legacy Quill HTML) -> sanitized HTML string. */
function toSafeHtml(raw) {
  const html = LEGACY_HTML.test(raw) ? raw : marked.parse(raw, { gfm: true, breaks: false })
  return DOMPurify.sanitize(html, {
    ADD_TAGS: ['iframe'],
    ADD_ATTR: ['allowfullscreen', 'frameborder'],
    FORBID_TAGS: ['style', 'form']
  })
}

/**
 * @param {string} raw Markdown source (or HTML saved by the old editor)
 * @returns {{ html: string, toc: {id: string, text: string, level: number}[], words: number }}
 */
export function formatRichText(raw) {
  if (!raw || typeof raw !== 'string') return { html: '', toc: [], words: 0 }

  const doc = new DOMParser().parseFromString(toSafeHtml(raw), 'text/html')
  const root = doc.body

  root.querySelectorAll('.ql-ui').forEach((el) => el.remove())
  root.querySelectorAll('iframe').forEach((frame) => {
    if (!EMBED_HOSTS.test(frame.getAttribute('src') || '')) frame.remove()
  })
  cleanStyles(root)
  normalizeText(root)
  convertCodeBlocks(doc, root)
  root.querySelectorAll(BLOCK_SELECTOR).forEach((el) => {
    if (isBlank(el)) el.remove()
  })
  convertQuillLists(doc, root)
  convertTaskLists(root)
  convertCallouts(doc, root)
  buildFeatureGrids(doc, root)
  const toc = processHeadings(doc, root)
  decorateParagraphs(root)
  wrapEmbeds(doc, root)

  const words = (root.textContent || '').trim().split(/\s+/).filter(Boolean).length

  return { html: root.innerHTML, toc, words }
}
