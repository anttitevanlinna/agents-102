import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register, ThemeSetArgs, Timer } from 'claude-code'

import type { Where } from '../types'
import {
  INDEX_FILE,
  NAVIGATION_FILE,
  POSITION_FILE,
  nextPlace,
  parseIndex,
  placeOfKey,
  places,
  runtimeFor,
} from './course'
import type { Place, PromptIndex, Runtime, ShortRow } from './course'
import { makeColors } from './make-colors.js'

const PANE = 'a101-prompts'
const COMMAND = 'prompt'

// The learner's saved place as last read, and the prompt they stepped to
// with Previous and Next (null: follow the saved place). Change the tag when
// the fields change: it declines what an earlier version stored.
const where = atom({ plugin: 'a101-prompts', key: 'where' } as const, { note: null, stamp: 0, pick: null }, { shape: 'where-1' })

// The handbook's own palette (curriculum/delivery/agents-101-mvp/shell:
// deskpad.css and reading-views.css): paper and ink, the warm accent.
const { theme } = makeColors({
  label: 'Agents 101 course',
  roles: { accent: '#9a370e', danger: '#b3392f', success: '#4e7d3a', warning: '#a86f14', pro: '#6d4f94' },
  light: {
    gray: {
      anchors: {
        'surface-0': '#efefea',
        'surface-1': '#f5f4f0',
        'surface-2': '#ffffff',
        'text-primary': '#171716',
        'text-secondary': '#474743',
        'text-muted': '#5c5c56',
      },
    },
  },
  dark: {
    roles: { accent: '#ff6b35' },
    gray: {
      anchors: {
        'surface-0': '#161615',
        'surface-1': '#1d1d1b',
        'surface-2': '#242422',
        'surface-3': '#2a2a28',
        'text-primary': '#ffffff',
        'text-secondary': '#e1e1da',
        'text-muted': '#b4b4ac',
      },
    },
  },
})

// A quiet ground: the page's paper, a shade lighter at the top.
const LOOK: ThemeSetArgs = {
  colors: theme,
  backdrop: { gradient: { stops: ['surface-1', 'surface-0'], angle: 180 } },
}

type Course =
  | { kind: 'none' }
  | { kind: 'old' }
  | { kind: 'ok'; index: PromptIndex }

type $ = EngineInterface

// What this module holds while loaded; a reload starts it over and reads the
// folder again. The saved place itself lives in `where`, which outlasts it.
const mine: { course: Course | null; isOn: boolean; seen: number; runtime: Runtime; stopPolling: Timer | null } = {
  course: null,
  isOn: false,
  seen: -1,
  runtime: 'desktop',
  stopPolling: null,
}

const runtimeOf = (surface: string | null | undefined): Runtime => (surface === 'terminal' ? 'cli' : 'desktop')

async function kindOf($: $, path: string): Promise<string | null> {
  const stat = await $.fs.stat(path).catch(() => null)
  return stat ? stat.kind : null
}

// What this folder is: a course folder with its index, an older course
// folder without one, or no course folder at all.
async function load($: $): Promise<Course> {
  if (mine.course) return mine.course
  if ((await kindOf($, 'prompts')) !== 'dir' || (await kindOf($, NAVIGATION_FILE)) !== 'file') return { kind: 'none' }
  const index = parseIndex(await $.fs.read(INDEX_FILE).catch(() => ''))
  // Only a found index is kept: a folder can become a course folder while
  // the session runs (the prework prompt that unpacks the course files).
  return index ? (mine.course = { kind: 'ok', index }) : { kind: 'old' }
}

// In a course folder: the course look and the pane, once. Then read the
// saved place again whenever its file changes.
async function poll($: $): Promise<void> {
  if (!mine.isOn) {
    if ((await load($)).kind === 'none') return
    mine.isOn = true
    void $.theme.set(LOOK).catch(() => undefined)
    void $.ui.open({ id: PANE, title: await titleOf($) })
  }
  const stat = await $.fs.stat(POSITION_FILE).catch(() => null)
  const stamp = stat && stat.kind === 'file' ? stat.mtimeMs : 0
  if (stamp === mine.seen) return
  mine.seen = stamp
  const note = stamp ? await $.fs.read(POSITION_FILE).catch(() => null) : null
  await update($, where, () => ({ note, stamp, pick: null }))
  await retitle($)
}

function shownPlace(list: Place[], w: Where): { at: number; next: number } {
  const next = nextPlace(list, w.note)
  const at = w.pick ?? next
  return { at: Math.min(at, list.length - 1), next }
}

// The pane is titled with the module of the prompt it shows.
async function titleOf($: $): Promise<string> {
  const c = await load($)
  if (c.kind !== 'ok') return 'Agents 101'
  const w = await read($, where)
  const list = places(c.index, runtimeFor(c.index, mine.runtime, w.note))
  const { at } = shownPlace(list, w)
  const place = at < 0 ? undefined : list[at]
  return place ? place.module.title : 'Agents 101'
}

async function retitle($: $): Promise<void> {
  const title = await titleOf($)
  const pane = (await $.ui.panes()).find(p => p.id === PANE)
  if (pane && pane.title !== title) await $.ui.open({ id: PANE, title })
}

async function fill($: $, place: Place): Promise<boolean> {
  const filled = await $.prompt.fill({ text: place.prompt.text, mode: 'replace' })
  if (filled.isFilled) $.ui.toast(`${place.prompt.label} is in the prompt box. Read it, then send.`)
  return filled.isFilled
}

async function step($: $, list: Place[], to: number): Promise<void> {
  const note = (await read($, where)).note
  const pick = to === nextPlace(list, note) ? null : to
  await update($, where, old => ({ ...old, pick }))
  await retitle($)
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const ran = await next(e)
    if (e.surface) mine.runtime = runtimeOf(e.surface)
    await $.command.register({
      name: COMMAND,
      description: 'Put your next Agents 101 prompt in the prompt box (/prompt <name> for another)',
    })
    await poll($)
    if (mine.stopPolling) mine.stopPolling.cancel()
    mine.stopPolling = $.clock.every(2000, () => void poll($).catch(() => undefined))
    return ran
  })

  on('command.run', { command: COMMAND }, async ($, e) => {
    const c = await load($)
    if (c.kind === 'none') {
      await $.ui.open({ id: PANE, title: 'Agents 101' })
      return { text: 'Open your agents-101 course folder to get the course prompts.', isTextDisplayOnly: true }
    }
    if (c.kind === 'old') {
      await $.ui.open({ id: PANE, title: 'Agents 101' })
      return { text: 'Your course files are from an older download. Get them again from the handbook.', isTextDisplayOnly: true }
    }
    await poll($)
    const list = places(c.index, runtimeFor(c.index, mine.runtime, (await read($, where)).note))
    const name = e.args.trim()
    const at = name ? placeOfKey(list, name) : nextPlace(list, (await read($, where)).note)
    if (name && at < 0) return { text: `No course prompt is called ${name}.`, isTextDisplayOnly: true }
    if (at < 0) return { text: 'You have done every prompt in the course.', isTextDisplayOnly: true }
    await step($, list, at)
    await $.ui.open({ id: PANE, title: await titleOf($) })
    const place = list[at]
    if (!place) return { text: 'You have done every prompt in the course.', isTextDisplayOnly: true }
    const isFilled = await fill($, place)
    return {
      text: isFilled ? `${place.module.title}, ${place.prompt.label}: in the prompt box. Read it, then send.` : place.prompt.text,
      isTextDisplayOnly: true,
    }
  }).catch(() => ({ text: 'The course prompt could not be loaded. Open it in the handbook.', isTextDisplayOnly: true as const }))

  on('ui.render', { component: 'Pane', requestId: PANE }, async ($, e) => {
    const { Box, Button, Link, Text } = $.ui.resolve(e)
    mine.runtime = runtimeOf(e.surface)
    const c = await load($)
    if (c.kind === 'none') return <Text dimColor>Open your agents-101 course folder to see your next prompt.</Text>
    if (c.kind === 'old') return <Text dimColor>Your course files are from an older download. Get them again from the handbook.</Text>

    const w = await read($, where)
    const list = places(c.index, runtimeFor(c.index, mine.runtime, w.note))
    const { at, next } = shownPlace(list, w)
    if (at < 0 || (next < 0 && w.pick === null)) {
      return (
        <Box flexDirection="column" gap="sm">
          <Text>You have done every prompt in the course.</Text>
          <Link href={c.index.workbook} label="Open the handbook" />
        </Box>
      )
    }
    const place = list[at]
    if (!place) return <Text dimColor>No course prompt here.</Text>
    const isNext = at === next

    return (
      <Box flexDirection="column" gap="sm">
        <Box gap="sm">
          <Text bold>{place.prompt.label}</Text>
          <Text dimColor>{isNext ? 'Your next prompt' : place.module.title}</Text>
        </Box>
        <Box flexDirection="column">{rows(place, Text, Box)}</Box>
        <Box>
          <Button key="fill" variant="primary" onPress={() => void fill($, place)}>
            Put in prompt box
          </Button>
        </Box>
        <Box gap="sm">
          {at > 0 && <Button key="previous" dimColor onPress={() => step($, list, at - 1)}>Previous</Button>}
          {at < list.length - 1 && <Button key="next" dimColor onPress={() => step($, list, at + 1)}>Next</Button>}
          {!isNext && next >= 0 && <Button key="back" dimColor onPress={() => step($, list, next)}>Back to my next prompt</Button>}
        </Box>
        <Link href={place.prompt.link} label="Open in handbook" />
      </Box>
    )
  })
}

// The prompt as the handbook shows it at a glance: the short view the build
// made, its callouts as small notes; a short prompt whole.
function rows(place: Place, Text: any, Box: any) {
  const short: ShortRow[] | null = place.prompt.short
  if (!short) {
    return place.prompt.text.split('\n').map(line => <Text>{line || ' '}</Text>)
  }
  return short.map(row => {
    if (row.type === 'callout') {
      return (
        <Box paddingLeft={1}>
          <Text dimColor italic>{`↓ ${row.say}`}</Text>
        </Box>
      )
    }
    if (row.type === 'gap') return <Text> </Text>
    if (row.type === 'fold') return <Text dimColor>{`… ${row.count} more lines`}</Text>
    return <Text>{row.more ? `${row.text} …` : row.text}</Text>
  })
}
