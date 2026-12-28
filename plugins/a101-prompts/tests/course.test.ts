import { expect, test } from 'claude-code/testing'

import { nextPlace, places, runtimeFor } from '../hooks/course'
import type { IndexPrompt, PromptIndex } from '../hooks/course'

const prompt = (key: string | null, anchors: string[] = []): IndexPrompt => ({
  key,
  label: '',
  link: `https://example.test/agents-101/#p-${key}`,
  text: `${key}`,
  callouts: [],
  short: null,
  anchors,
})

const first = (key: string) => ({ id: 'prework', title: 'First steps', prompts: [prompt('snake'), prompt('unpack', ['add-the-course-files']), prompt(key, ['make-your-calendar-into-a-meeting-list'])] })
const moduleOne = {
  id: 'getting-going',
  title: 'Getting Going',
  prompts: [prompt('site-1', ['getting-going', 'phase-1-the-boring-baseline']), prompt('site-2', ['phase-2-anti-branding-the-mirror']), prompt('site-3')],
}
const INDEX: PromptIndex = {
  version: 1,
  workbook: 'https://example.test/agents-101/',
  runtimes: {
    cowork: [first('meetings-cowork'), moduleOne],
    desktop: [first('meetings-desktop'), moduleOne],
    cli: [first('meetings-cli'), moduleOne],
  },
}
const keyAt = (runtime: 'cowork' | 'desktop' | 'cli', note: string | null) => {
  const list = places(INDEX, runtime)
  const at = nextPlace(list, note)
  return at < 0 ? 'done' : list[at]?.prompt.key
}

test('a note the course agent wrote, with section links only, finds the next prompt', () => {
  // Written by a real session after the first Module 1 prompt.
  const note = [
    '# Learning position',
    '',
    '- Current section: Module 1, Phase 1 — the boring baseline',
    '  https://example.test/agents-101/#phase-1-the-boring-baseline',
    '- Finished: initial personal page generated at module-1/site.html, copy at module-1/first-site.html.',
    '- Unfinished: learner has not yet opened or reviewed the page.',
    '- Next: Anti-branding, the mirror',
    '  https://example.test/agents-101/#phase-2-anti-branding-the-mirror',
  ].join('\n')
  expect(keyAt('desktop', note)).toBe('site-2')
})

test('a finished prompt file name moves to the prompt after it', () => {
  expect(keyAt('desktop', 'Last prompt: prompts/unpack.md\nNext: the calendar, https://example.test/agents-101/#make-your-calendar-into-a-meeting-list')).toBe('meetings-desktop')
  expect(keyAt('desktop', 'Done: https://example.test/agents-101/#p-site-1')).toBe('site-2')
  expect(keyAt('desktop', 'Done: prompts/site-3.md')).toBe('done')
})

test('a current section alone points at its first prompt; no note, the first prompt', () => {
  expect(keyAt('desktop', 'Current section: https://example.test/agents-101/#phase-2-anti-branding-the-mirror')).toBe('site-2')
  expect(keyAt('desktop', null)).toBe('snake')
  expect(keyAt('desktop', 'Paused somewhere.')).toBe('snake')
})

test('a note naming a Cowork-only prompt reads the Cowork list', () => {
  const note = 'Last prompt: prompts/meetings-cowork.md'
  expect(runtimeFor(INDEX, 'desktop', note)).toBe('cowork')
  expect(keyAt(runtimeFor(INDEX, 'desktop', note), note)).toBe('site-1')
  expect(runtimeFor(INDEX, 'desktop', 'Last prompt: prompts/site-1.md')).toBe('desktop')
  expect(runtimeFor(INDEX, 'cli', null)).toBe('cli')
})
