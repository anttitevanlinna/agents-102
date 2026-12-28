'use strict';
/* The prompt index: scripts/a101-prompt-index.js, which the self-study build
 * writes to the starter as prework/prompt-index.json for the a101-prompts mod.
 * Run: node --test scripts/prompt-index.test.js
 *
 * What must hold for a learner: the mod's pane says the same "Prompt N of M"
 * as the handbook for the runtime they use, and its button puts in the prompt
 * the handbook would copy. No list is kept by hand, so the build fails when
 * the index and the page drift apart.
 */
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');
const CR = require(path.join(ROOT, 'site/layouts/curriculum.js'));
const { promptIndex, checkPromptIndex } = require('./a101-prompt-index.js');

const URL = 'https://example.test/agents-101/';

// A page as the build makes it: two modules, runtime variants of one prompt,
// a prompt only Cowork shows and the page's own runtime CSS.
function pageHtml() {
  const marked = require('marked');
  CR.configureMarked(marked.marked || marked);
  const parse = md => (marked.marked || marked).parse(md);
  const prompt = (key, text, dest = 'Claude Code') => CR.renderPromptBlock({ key, dest, text });
  const profile = (rt, md) => `<div class="rt-profile rt-profile-${rt}">\n\n${md}\n\n</div>`;
  const css = '<style>.rt-profile { display: none; } body.runtime-cowork .rt-profile-cowork, body.runtime-desktop .rt-profile-desktop, body.runtime-cli .rt-profile-cli { display: block; }</style>';
  const one = parse([
    prompt('snake', 'Build me a snake game.'),
    profile('cowork', prompt('shot-cowork', 'Read the screenshot I attached.', 'Cowork')),
    profile('desktop', prompt('shot-code', 'Read the screenshot in this folder.')),
    profile('cli', prompt('shot-code', 'Read the screenshot in this folder.')),
  ].join('\n\n'));
  const two = parse([prompt('site-1', 'Build me a site.'), prompt('site-2', 'Make it better.')].join('\n\n'));
  return `<!doctype html><html><head>${css}</head><body class="runtime-cowork workbook"><main>
<section class="module" id="prework"><h1>First steps</h1>${one}</section>
<section class="module" id="getting-going"><h1>Getting Going</h1>${two}</section>
<section class="module" id="no-prompts"><h1>Reading</h1><p>Nothing to send.</p></section>
</main></body></html>`;
}

test('the index numbers each module per runtime, as the handbook does', () => {
  const index = promptIndex(pageHtml(), URL);
  assert.equal(index.workbook, URL);
  const rows = rt => index.runtimes[rt].map(m => `${m.title}: ${m.prompts.map(p => `${p.key} ${p.label}`).join(', ')}`);
  assert.deepEqual(rows('cowork'), [
    'First steps: snake Prompt 1 of 2, shot-cowork Prompt 2 of 2',
    'Getting Going: site-1 Prompt 1 of 2, site-2 Prompt 2 of 2',
  ]);
  assert.deepEqual(rows('desktop'), rows('cli'));
  assert.equal(index.runtimes.desktop[0].prompts[1].key, 'shot-code');
  assert.equal(index.runtimes.cowork.length, 2, 'a module with no prompt is left out');
});

test('each entry carries the link, the text the handbook copies and the short view', () => {
  const p = promptIndex(pageHtml(), URL).runtimes.cowork[1].prompts[0];
  assert.equal(p.link, `${URL}#p-site-1`);
  assert.equal(p.text, 'Build me a site.');
  assert.equal(p.short, null, 'a short prompt stays whole');
  assert.deepEqual(p.callouts, []);
});

test('each prompt carries the page anchors before it, so a saved section link finds its prompt', () => {
  const html = pageHtml().replace('<h1>Getting Going</h1>', '<h1>Getting Going</h1><h2 id="phase-1">Phase 1</h2>');
  const prompts = promptIndex(html, URL).runtimes.desktop[1].prompts;
  assert.deepEqual(prompts[0].anchors, ['getting-going', 'phase-1']);
  assert.deepEqual(prompts[1].anchors, []);
});

test('the build refuses an index out of step with the shipped files or the page', () => {
  const html = pageHtml();
  const index = promptIndex(html, URL);
  const files = ['snake.md', 'shot-cowork.md', 'shot-code.md', 'site-1.md', 'site-2.md', '.keep'];
  assert.equal(checkPromptIndex(index, files, html), 5);
  assert.throws(() => checkPromptIndex(index, files.filter(f => f !== 'site-2.md'), html), /site-2 has no shipped file/);
  const relabelled = JSON.parse(JSON.stringify(index));
  relabelled.runtimes.cowork[1].prompts[1].label = 'Prompt 3 of 2';
  assert.throws(() => checkPromptIndex(relabelled, files, html), /site-2 is labelled "Prompt 3 of 2"/);
  const dropped = JSON.parse(JSON.stringify(index));
  for (const rt of Object.keys(dropped.runtimes)) dropped.runtimes[rt][1].prompts.pop();
  assert.throws(() => checkPromptIndex(dropped, files, html), /site-2 is on the page for these runtimes but not in the index/);
});

test('the built starter ships the index (skipped until built)', (t) => {
  const site = path.join(ROOT, 'site/agents-101/index.html');
  if (!fs.existsSync(site)) return t.skip('open edition not built');
  const html = fs.readFileSync(site, 'utf8');
  const index = promptIndex(html, 'https://agents102.bosser.consulting/agents-101/');
  assert.ok(index.runtimes.cowork.length > 5, 'the page has modules with prompts');
  assert.equal(index.runtimes.cowork[0].id, 'prework', 'First steps come first');
});
