// The course data the pane shows: the prompt index the starter ships
// (prework/prompt-index.json, built by scripts/a101-prompt-index.js) and the
// learner's saved place (prework/learning-position.md, written by the agent
// as prework/course-navigation.md asks). Pure functions, no engine calls.

export type ShortRow =
  | { type: 'line'; text: string; more: boolean }
  | { type: 'callout'; say: string }
  | { type: 'fold'; count: number }
  | { type: 'gap' }

export type IndexPrompt = {
  key: string | null
  label: string
  link: string
  text: string
  callouts: { at: string; say: string }[]
  short: ShortRow[] | null
  // Ids on the page between the prompt before and this one: a section a
  // saved note links to starts with this prompt.
  anchors?: string[]
}

export type IndexModule = { id: string; title: string; prompts: IndexPrompt[] }

export type PromptIndex = {
  version: number
  workbook: string
  runtimes: Record<string, IndexModule[]>
}

export type Runtime = 'cowork' | 'desktop' | 'cli'

// One prompt in course order, with the module it belongs to.
export type Place = { at: number; module: IndexModule; prompt: IndexPrompt }

export const INDEX_FILE = 'prework/prompt-index.json'
export const POSITION_FILE = 'prework/learning-position.md'
export const NAVIGATION_FILE = 'prework/course-navigation.md'

export function parseIndex(text: string): PromptIndex | null {
  try {
    const index = JSON.parse(text) as PromptIndex
    if (index && index.version === 1 && index.runtimes && typeof index.workbook === 'string') return index
  } catch {
    // Not an index: the pane says the course files need a fresh download.
  }
  return null
}

export function places(index: PromptIndex, runtime: Runtime): Place[] {
  const modules = index.runtimes[runtime] ?? index.runtimes.desktop ?? Object.values(index.runtimes)[0] ?? []
  const out: Place[] = []
  for (const module of modules) for (const prompt of module.prompts) out.push({ at: out.length, module, prompt })
  return out
}

function escape(key: string): string {
  return key.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
}

// The saved note in items: a line starting a list item or a label
// ("Next:") opens one, the lines under it belong to it.
function items(note: string): string[] {
  const out: string[] = []
  for (const line of note.split('\n')) {
    if (!line.trim()) continue
    const opens = /^\s*([-*]|\d+\.)\s+/.test(line) || /^\s*[A-Za-z][\w ]{0,30}:/.test(line) || !out.length
    if (opens) out.push(line)
    else out[out.length - 1] += '\n' + line
  }
  return out
}

const isNextItem = (item: string) => /^\s*(?:[-*]|\d+\.)?\s*(?:\*\*)?\s*next\b/i.test(item) || /\bnext (?:link|prompt|activity|step)\b/i.test(item)

// Where the learner is: the place of the next prompt in `list`, or -1 when
// every prompt is done. With no note, or a note naming no place, the first.
//
// The guide asks the agent to save the finished prompt's file name
// (prompts/<key>.md) and its link (#p-<key>); in practice it also saves
// section links (#phase-2-...) for the current and the next activity. A
// prompt named outside a "Next" item is finished; a "Next" item names the
// next one, by its key or by the section it starts; a current section alone
// points at the first prompt of that section.
export function nextPlace(list: Place[], note: string | null): number {
  if (!note || !list.length) return 0
  let done = -1
  let next = -1
  let current = -1
  const bySection = new Map<string, number>()
  for (const place of list) for (const id of place.prompt.anchors ?? []) if (!bySection.has(id)) bySection.set(id, place.at)
  for (const item of items(note)) {
    const isNext = isNextItem(item)
    for (const place of list) {
      const key = place.prompt.key
      if (!key) continue
      const file = new RegExp(`(^|[^a-z0-9-])${escape(key)}\\.md(?![a-z0-9-])`)
      const link = new RegExp(`#p-${escape(key)}(?![a-z0-9-])`)
      if (isNext && !file.test(item) && link.test(item)) next = Math.max(next, place.at)
      else if (file.test(item) || link.test(item)) done = Math.max(done, place.at)
    }
    for (const m of item.matchAll(/#([A-Za-z0-9_-]+)/g)) {
      const id = m[1] ?? ''
      if (id.startsWith('p-')) continue
      const at = bySection.get(id)
      if (at === undefined) continue
      if (isNext) next = Math.max(next, at)
      else current = Math.max(current, at)
    }
  }
  if (next > done) return next
  if (done >= 0) return done + 1 < list.length ? done + 1 : -1
  return current >= 0 ? current : 0
}

// Which runtime's list the note was written in: the one holding the most of
// the prompts it names. Cowork and the Code tab both draw as the desktop app,
// and a few First steps prompts differ between them.
export function runtimeFor(index: PromptIndex, surface: Runtime, note: string | null): Runtime {
  if (!note) return surface
  let best = surface
  let most = -1
  for (const runtime of [surface, 'cowork', 'desktop', 'cli'] as Runtime[]) {
    const list = index.runtimes[runtime]
    if (!list) continue
    let n = 0
    for (const m of list) for (const p of m.prompts) {
      if (p.key && (note.includes(`${p.key}.md`) || note.includes(`#p-${p.key}`))) n += 1
    }
    if (n > most) { most = n; best = runtime }
  }
  return best
}

// What one key names, for /prompt <key>: the place, or -1.
export function placeOfKey(list: Place[], key: string): number {
  let want = key.trim()
  if (want.includes('#p-')) want = want.slice(want.indexOf('#p-') + 3)
  want = want.replace(/^prompts\//, '').replace(/\.md$/, '')
  const found = list.find(p => p.prompt.key === want)
  return found ? found.at : -1
}
