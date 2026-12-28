import { expect, mock, test } from 'claude-code/testing'
import type { On } from 'claude-code'

// A course folder as the starter unpacks it: prompts/, the navigation guide
// and the prompt index the build writes (prework/prompt-index.json).
const LONG = [
  'Read every file in sources/ and tell me what you find.',
  'Then list the three things that matter most.',
  'Say why each one matters.',
  'Keep it short.',
  'Use plain words.',
  'Name the file each one came from.',
  'Ask me before you write anything.',
  'Wait for my answer.',
  'Then write it to module-1/notes.md.',
  'Tell me when it is saved.',
].join('\n')
const INDEX = {
  version: 1,
  workbook: 'https://example.test/agents-101/',
  runtimes: {
    desktop: [
      {
        id: 'prework',
        title: 'First steps',
        prompts: [
          { key: 'snake', label: 'Prompt 1 of 2', link: 'https://example.test/agents-101/#p-snake', text: 'Build me a snake game.', callouts: [], short: null },
          { key: 'unpack', label: 'Prompt 2 of 2', link: 'https://example.test/agents-101/#p-unpack', text: 'Unpack the course files.', callouts: [], short: null },
        ],
      },
      {
        id: 'getting-going',
        title: 'Getting Going',
        prompts: [
          {
            key: 'site-1',
            label: 'Prompt 1 of 1',
            link: 'https://example.test/agents-101/#p-site-1',
            text: LONG,
            callouts: [{ at: 'Ask me before', say: 'You stay in charge of the writing.' }],
            short: [
              { type: 'line', text: 'Read every file in sources/ and tell me what you find.', more: false },
              { type: 'callout', say: 'You stay in charge of the writing.' },
              { type: 'line', text: 'Ask me before you write anything.', more: true },
            ],
          },
        ],
      },
    ],
  },
}

const PANE = {
  plugin: 'a101-prompts',
  component: 'Pane',
  requestId: 'a101-prompts',
  props: { title: 'Agents 101', isFocused: false, bodyColumns: 60, placement: 'dock', scroll: { offset: 0, bodyRows: 30 }, view: {} },
} as const

type Folder = Record<string, string>

// Answers the engine would give: files from `folder`, panes and fills recorded.
function engine(on: On, folder: Folder) {
  const filled: string[] = []
  const titles: string[] = []
  const looks: unknown[] = []
  // The engine hands paths over absolute, from the session's folder.
  const rel = (path: string) => path.replace(/^.*?\/(?=(prompts|prework|README\.md)(\/|$))/, '')
  const isDir = (path: string) => Object.keys(folder).some(name => name.startsWith(path + '/'))
  on('fs.stat', (_, raw) => {
    const e = { path: rel(raw.path) }
    if (e.path in folder) return { value: { kind: 'file', size: folder[e.path]!.length, mtimeMs: (folder[e.path]!.length + 1) * 1000, isLink: false } }
    if (isDir(e.path)) return { value: { kind: 'dir', size: 0, mtimeMs: 0, isLink: false } }
    throw new Error(`ENOENT: ${e.path}`)
  })
  on('fs.read', (_, raw) => {
    const e = { path: rel(raw.path) }
    if (e.path in folder) return { value: folder[e.path]! }
    throw new Error(`ENOENT: ${e.path}`)
  })
  on('command.register', () => ({ value: { command: 'prompt' } }))
  on('ui.open', (_, e) => {
    titles.push(e.title ?? '')
    return { value: { isPlaced: true } }
  })
  on('ui.panes', () => ({ value: titles.length ? [{ id: 'a101-prompts', title: titles[titles.length - 1]!, isShown: true, isFocused: false, isPlaced: true }] : [] }))
  on('theme.set', (_, e) => {
    looks.push(e)
    return { value: { isDrawn: true, requestId: 'look' } }
  })
  on('prompt.fill', (_, e) => {
    filled.push(e.text)
    return { isFilled: true, text: e.text, cursor: e.text.length }
  })
  on('session.start', (_, e) => ({ cwd: e.cwd }))
  return { filled, titles, looks }
}

const COURSE: Folder = {
  'prompts/snake.md': '---\nkey: snake\n---\nBuild me a snake game.\n',
  'prework/course-navigation.md': '# Agents 101 workbook navigation\n',
  'prework/prompt-index.json': JSON.stringify(INDEX),
}

test('with no saved place the pane shows the first prework prompt, and the button fills the box', async ($, on) => {
  mock.clock(on)
  const world = engine(on, { ...COURSE })
  await $.session.start({ cwd: '/course', surface: 'desktop', isInteractive: true })

  expect(world.titles[0]).toBe('First steps')
  expect(world.looks.length).toBe(1)
  for (const surface of ['desktop', 'terminal'] as const) {
    const ui = await $.ui.mount({ ...PANE, surface })
    expect((await ui.find({ type: 'Text', text: /^Prompt/ }))?.text).toBe('Prompt 1 of 2')
    expect((await ui.find({ type: 'Text', text: /snake/ }))?.text).toBe('Build me a snake game.')
    expect(await ui.find({ type: 'Button', key: 'previous' })).toBeUndefined()
    await ui.unmount()
  }
  const ui = await $.ui.mount({ ...PANE, surface: 'desktop' })
  await ui.press({ key: 'fill' })
  expect(world.filled).toEqual(['Build me a snake game.'])
  expect((await ui.find({ type: 'Link' }))?.props.href).toBe('https://example.test/agents-101/#p-snake')
  await ui.unmount()
})

test('a saved place moves the pane to the next prompt, in the next module', async ($, on) => {
  const clock = mock.clock(on)
  const folder: Folder = { ...COURSE }
  const world = engine(on, folder)
  await $.session.start({ cwd: '/course', surface: 'desktop', isInteractive: true })

  // The agent saves the place after the unpack prompt, with a next link that
  // is a section, not a prompt.
  folder['prework/learning-position.md'] =
    '# Learning position\n\nLast prompt: prompts/unpack.md (https://example.test/agents-101/#p-unpack)\nNext: https://example.test/agents-101/#make-your-calendar\n'
  await clock.advance(2500)

  expect(world.titles[world.titles.length - 1]).toBe('Getting Going')
  const ui = await $.ui.mount({ ...PANE, surface: 'desktop' })
  expect((await ui.find({ type: 'Text', text: /^Prompt/ }))?.text).toBe('Prompt 1 of 1')
  expect((await ui.find({ type: 'Text', text: /charge/ }))?.text).toBe('↓ You stay in charge of the writing.')
  expect((await ui.find({ type: 'Text', text: /^Ask me/ }))?.text).toBe('Ask me before you write anything. …')
  await ui.press({ key: 'fill' })
  expect(world.filled).toEqual([LONG])

  // Previous steps back; Back returns to the next prompt.
  await ui.press({ key: 'previous' })
  expect((await ui.find({ type: 'Text', text: /^Prompt/ }))?.text).toBe('Prompt 2 of 2')
  await ui.press({ key: 'back' })
  expect((await ui.find({ type: 'Text', text: /^Prompt/ }))?.text).toBe('Prompt 1 of 1')
  await ui.unmount()
})

test('/prompt fills the next prompt, /prompt <name> another', async ($, on) => {
  const run = (args: string) => $.command.run({ command: 'prompt', args, origin: { kind: 'composer' }, presentation: { isFullscreen: false, columns: 80 } })
  mock.clock(on)
  const world = engine(on, { ...COURSE })
  await $.session.start({ cwd: '/course', surface: 'desktop', isInteractive: true })

  const next = await run('')
  expect(next.text).toBe('First steps, Prompt 1 of 2: in the prompt box. Read it, then send.')
  const named = await run('site-1')
  expect(named.text).toBe('Getting Going, Prompt 1 of 1: in the prompt box. Read it, then send.')
  const unknown = await run('nope')
  expect(unknown.text).toBe('No course prompt is called nope.')
  expect(world.filled).toEqual(['Build me a snake game.', LONG])
})

test('outside a course folder the pane says one line and no look is set', async ($, on) => {
  mock.clock(on)
  const world = engine(on, { 'README.md': 'hello' })
  await $.session.start({ cwd: '/elsewhere', surface: 'desktop', isInteractive: true })

  expect(world.titles).toEqual([])
  expect(world.looks).toEqual([])
  const ui = await $.ui.mount({ ...PANE, surface: 'desktop' })
  expect((await ui.find({ type: 'Text' }))?.text).toBe('Open your agents-101 course folder to see your next prompt.')
  expect(await ui.find({ type: 'Button' })).toBeUndefined()
  await ui.unmount()
})
