'use strict';
/* The prompt index the starter ships as prework/prompt-index.json, for the
 * a101-prompts mod (plugins/a101-prompts): each module's prompts in page order
 * for a runtime, with the handbook's own "Prompt N of M", the #p-<key> link,
 * the prompt text as the handbook copies it and the prompt in short.
 *
 * Nothing is kept by hand. The index is read off the built page with the
 * page's own CSS (which runtime shows which variant) and the page's own
 * scripts' rules: decoratePrompts (site/layouts/curriculum.js) makes the
 * blocks, prompt-places.js reads each block's key, prompt-short.js numbers a
 * module's shown prompts and makes the short view. checkPromptIndex refuses an
 * index that drifts from the shipped prompt files or the page.
 */
const path = require('node:path');
const { JSDOM } = require('jsdom');

const ROOT = path.resolve(__dirname, '..');
const CR = require('../site/layouts/curriculum.js');
const PLACES = require('../curriculum/delivery/agents-101-mvp/shell/prompt-places.js');
const SHORT = require('../curriculum/delivery/agents-101-mvp/shell/prompt-short.js');

// The runtimes a Claude mod can run in. The mod picks one by surface.
const RUNTIMES = ['cowork', 'desktop', 'cli'];
// Elements whose id a learner's saved place may link to.
const ANCHORS = ':is(section, h1, h2, h3, h4, span, a, div)[id]';

function shown(node, stop) {
  const view = node.ownerDocument.defaultView;
  for (let n = node; n && n !== stop && n.nodeType === 1; n = n.parentElement) {
    if (view.getComputedStyle(n).display === 'none') return false;
  }
  return true;
}

function moduleTitle(section) {
  const h1 = section.querySelector('h1');
  return (h1 ? h1.textContent : section.id).replace(/\s+/g, ' ').trim();
}

// html: the built handbook page. workbookUrl: the edition's page address.
function promptIndex(html, workbookUrl, runtimes = RUNTIMES) {
  const dom = new JSDOM(html);
  const doc = dom.window.document;
  const saved = { document: global.document, window: global.window };
  global.document = doc; global.window = dom.window;
  try {
    CR.decoratePrompts(doc.body);
    const index = { version: 1, workbook: workbookUrl, runtimes: {} };
    for (const runtime of runtimes) {
      doc.body.className = doc.body.className.replace(/\bruntime-\S+/g, '').trim() + ' runtime-' + runtime;
      const modules = [];
      for (const section of doc.querySelectorAll('main section.module')) {
        const blocks = [...section.querySelectorAll('.prompt-block')].filter(b => shown(b, section));
        if (!blocks.length) continue;
        modules.push({
          id: section.id,
          title: moduleTitle(section),
          prompts: blocks.map((b, i) => {
            const key = PLACES.keyOf(b);
            // A prompt written inline on the page has no registry key, so no
            // file and no address of its own; the page still counts it.
            const pre = b.querySelector('pre');
            const text = ((pre && (pre.querySelector('code') || pre).textContent) || '').replace(/\s+$/, '');
            const callouts = SHORT.calloutsOf(b);
            const view = SHORT.shortView(text, callouts);
            return {
              key: key || null,
              label: `Prompt ${i + 1} of ${blocks.length}`,
              link: key ? `${workbookUrl}#${PLACES.PREFIX}${key}` : `${workbookUrl}#${section.id}`,
              text,
              callouts,
              short: view.short ? view.rows : null,
              _block: b,
            };
          }),
        });
      }
      // The places a saved note may name instead of a prompt: each heading
      // or anchor on the page goes with the first prompt shown after it, so a
      // note's section link finds the prompt that section starts.
      const entries = new Map();
      modules.forEach(m => m.prompts.forEach(p => entries.set(p._block, p)));
      let pending = [];
      for (const node of doc.querySelectorAll(`main ${ANCHORS}, main .prompt-block`)) {
        if (node.classList.contains('prompt-block')) {
          const entry = entries.get(node);
          if (entry) { entry.anchors = pending; pending = []; }
        } else if (node.id && !node.id.startsWith(PLACES.PREFIX)) pending.push(node.id);
      }
      modules.forEach(m => m.prompts.forEach(p => { delete p._block; if (!p.anchors) p.anchors = []; }));
      index.runtimes[runtime] = modules;
    }
    return index;
  } finally {
    global.document = saved.document; global.window = saved.window;
    if (saved.document === undefined) delete global.document;
    if (saved.window === undefined) delete global.window;
    dom.window.close();
  }
}

// The index agrees with what ships and with the page: every prompt it names
// ships as prompts/<key>.md and has a place on the page, its links use the
// edition's address, its labels count 1..M per module, and no prompt the
// page keys for these runtimes is left out of the index.
function checkPromptIndex(index, promptFiles, html) {
  const shipped = new Set(promptFiles.filter(f => f.endsWith('.md')).map(f => f.slice(0, -3)));
  const onPage = new Set([...html.matchAll(/<!--prompt-key ([a-z0-9-]+)-->/g)].map(m => m[1]));
  const problems = [];
  const inIndex = new Set();
  for (const [runtime, modules] of Object.entries(index.runtimes || {})) {
    for (const m of modules) {
      m.prompts.forEach((p, i) => {
        if (p.label !== `Prompt ${i + 1} of ${m.prompts.length}`) problems.push(`${runtime}/${m.id}: ${p.key} is labelled "${p.label}"`);
        if (!p.text) problems.push(`${runtime}/${m.id}: prompt ${i + 1} has no text`);
        if (p.key === null) return;
        inIndex.add(p.key);
        if (!shipped.has(p.key)) problems.push(`${runtime}/${m.id}: ${p.key} has no shipped file`);
        if (!onPage.has(p.key)) problems.push(`${runtime}/${m.id}: ${p.key} has no place on the page`);
        if (p.link !== `${index.workbook}#p-${p.key}`) problems.push(`${runtime}/${m.id}: ${p.key} links to ${p.link}`);
      });
    }
  }
  const missing = [...onPage].filter(k => shipped.has(k) && !inIndex.has(k) && keyedForRuntimes(html, k, Object.keys(index.runtimes || {})));
  for (const k of missing.sort()) problems.push(`${k} is on the page for these runtimes but not in the index`);
  if (problems.length) throw new Error(`Prompt index out of step with the page: ${problems.join('; ')}.`);
  return inIndex.size;
}

// Whether a keyed prompt sits outside every runtime profile, or inside one of
// the given runtimes' profiles: such a prompt shows for that runtime.
function keyedForRuntimes(html, key, runtimes) {
  const marker = `<!--prompt-key ${key}-->`;
  let at = -1;
  while ((at = html.indexOf(marker, at + 1)) >= 0) {
    const before = html.slice(Math.max(0, at - 400), at);
    const open = before.lastIndexOf('<div class="rt-profile ');
    const close = before.lastIndexOf('</div>');
    if (open < 0 || close > open) return true;
    const cls = before.slice(open).match(/rt-profile-([a-z-]+)/);
    if (cls && runtimes.includes(cls[1])) return true;
  }
  return false;
}

module.exports = { promptIndex, checkPromptIndex, RUNTIMES };
