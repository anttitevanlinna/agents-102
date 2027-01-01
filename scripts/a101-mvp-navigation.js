'use strict';

const fs = require('node:fs');
const path = require('node:path');

const ANCHOR = /^[a-z0-9][a-z0-9_-]*$/i;
const KEY = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
const COURSE_READING_CUE = 'Read prework/course-navigation.md before helping with Agents 101 work.';

function absoluteUrl(value, { fragment = true } = {}) {
  if (typeof value !== 'string' || /[\s\x00-\x1f<>`()[\]]/.test(value)) {
    throw new Error('Expected an absolute HTTP(S) workbook URL');
  }
  let url;
  try { url = new URL(value); } catch { throw new Error('Invalid workbook URL'); }
  if (!['http:', 'https:'].includes(url.protocol) || url.username || url.password) {
    throw new Error('Expected an absolute HTTP(S) workbook URL without credentials');
  }
  if (fragment ? !ANCHOR.test(url.hash.slice(1)) : value.includes('#')) {
    throw new Error(fragment ? 'Invalid workbook URL anchor' : 'Workbook URL must omit its anchor');
  }
  return value;
}

function label(value) {
  if (typeof value !== 'string' || !value.trim() || /[\r\n\[\]<>`]/.test(value)) {
    throw new Error('Invalid next activity label');
  }
  return value;
}

function anchor(value) {
  if (typeof value !== 'string' || !ANCHOR.test(value.replace(/^#/, ''))) {
    throw new Error('Invalid checkpoint anchor');
  }
  return value.replace(/^#/, '');
}

// Learner work requests ship byte-identical to their canonical prompt sources.
// The course context travels in the starter's CLAUDE.md, never in a prompt.
function checkedPrompt(src, { currentUrl, nextUrl, nextLabel }) {
  if (typeof src !== 'string' || !src.trim()) throw new Error('Empty prompt source');
  absoluteUrl(currentUrl);
  absoluteUrl(nextUrl);
  label(nextLabel);
  return src;
}

function prospectiveRealPath(value) {
  let existing = path.resolve(value);
  const missing = [];
  while (!fs.existsSync(existing)) {
    missing.unshift(path.basename(existing));
    const parent = path.dirname(existing);
    if (parent === existing) throw new Error('Cannot resolve output directory');
    existing = parent;
  }
  return path.join(fs.realpathSync(existing), ...missing);
}

function within(parent, child) {
  const rel = path.relative(parent, child);
  return rel === '' || (!rel.startsWith('..' + path.sep) && rel !== '..' && !path.isAbsolute(rel));
}

function createNavigationOverlay({ root, overlayDir, workbookUrl, checkpoints }) {
  if (!root || !overlayDir) throw new Error('root and overlayDir are required');
  absoluteUrl(workbookUrl, { fragment: false });
  if (!Array.isArray(checkpoints)) throw new Error('checkpoints must be an array');
  const sourceDir = fs.realpathSync(path.join(root, 'curriculum', 'prompts'));
  const outputDir = path.resolve(overlayDir, 'prompts');
  const realOutput = prospectiveRealPath(outputDir);
  const realOverlay = prospectiveRealPath(overlayDir);
  if (within(sourceDir, realOutput) || !within(realOverlay, realOutput)) {
    throw new Error('Overlay prompts must be separate from canonical prompt sources');
  }
  const seen = new Set();
  // Validate the whole batch before creating or replacing any overlay files.
  const files = checkpoints.map(checkpoint => {
    const { key, currentAnchor, nextAnchor, nextLabel } = checkpoint;
    if (!KEY.test(key || '') || seen.has(key)) throw new Error('Invalid or duplicate prompt key');
    seen.add(key);
    const source = path.join(sourceDir, key + '.md');
    if (!fs.existsSync(source)) throw new Error(`Unknown prompt: ${key}`);
    const destination = path.join(outputDir, key + '.md');
    if (fs.existsSync(destination) && fs.lstatSync(destination).isSymbolicLink()) {
      throw new Error('Overlay prompt destination must not be a symlink');
    }
    const text = checkedPrompt(fs.readFileSync(source, 'utf8'), {
      currentUrl: workbookUrl + '#' + anchor(currentAnchor),
      nextUrl: workbookUrl + '#' + anchor(nextAnchor),
      nextLabel
    });
    return { destination, text };
  });
  if (files.length) fs.mkdirSync(outputDir, { recursive: true });
  for (const { destination, text } of files) fs.writeFileSync(destination, text);
  return files.map(file => file.destination);
}

function renderCourseNavigation(template, { workbookUrl, checkpoints }) {
  if (typeof template !== 'string' || !template.trim()) throw new Error('Navigation guide template is required');
  if (/^## Workbook returns\s*$/m.test(template)) throw new Error('Navigation guide template already contains a generated return table');
  absoluteUrl(workbookUrl, { fragment: false });
  if (!Array.isArray(checkpoints)) throw new Error('checkpoints must be an array');
  const seenKeys = new Set(), seenReturns = new Set(), rows = [];
  const cell = value => value.replace(/\|/g, '\\|');
  for (const checkpoint of checkpoints) {
    const { key, currentAnchor, nextAnchor, nextLabel, task } = checkpoint;
    if (!KEY.test(key || '') || seenKeys.has(key)) throw new Error('Invalid or duplicate prompt key');
    seenKeys.add(key);
    label(task);
    label(nextLabel);
    const currentUrl = absoluteUrl(`${workbookUrl}#${anchor(currentAnchor)}`);
    const nextUrl = absoluteUrl(`${workbookUrl}#${anchor(nextAnchor)}`);
    const identity = JSON.stringify([task, currentUrl, nextUrl]);
    if (seenReturns.has(identity)) continue;
    seenReturns.add(identity);
    rows.push(`| ${cell(task)} | [Current section](${currentUrl}) | [${cell(nextLabel)}](${nextUrl}) |`);
  }
  return template.trimEnd() + '\n\n## Workbook returns\n\n| Completed request | Current section | Return after request |\n| --- | --- | --- |\n' + rows.join('\n') + '\n';
}

module.exports = { createNavigationOverlay, renderCourseNavigation, COURSE_READING_CUE };
