'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { createNavigationOverlay, renderCourseNavigation, COURSE_READING_CUE } = require('./a101-mvp-navigation');

const currentUrl = 'https://training.example/course/index.html#first';
const nextUrl = 'https://training.example/course/index.html#second';
const navigation = { currentUrl, nextUrl, nextLabel: 'Continue building' };

test('the reading cue names the navigation guide', () => {
  assert.equal(COURSE_READING_CUE, 'Read prework/course-navigation.md before helping with Agents 101 work.');
});

function fixture(t) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'a101-navigation-'));
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }));
  const root = path.join(dir, 'source');
  const prompts = path.join(root, 'curriculum', 'prompts');
  const overlayDir = path.join(dir, 'overlay');
  fs.mkdirSync(prompts, { recursive: true });
  const src = '---\nkey: first\nruntime: any\n---\nBuild a page.\n\nProfile:\n';
  fs.writeFileSync(path.join(prompts, 'first.md'), src);
  const options = { root, overlayDir, workbookUrl: 'https://training.example/course/index.html', checkpoints: [{ key: 'first', currentAnchor: '#first', nextAnchor: 'second', nextLabel: 'Continue building' }] };
  return { root, prompts, overlayDir, src, options };
}

test('creates only overlay prompt files, leaves canonical source unchanged and is repeatable', t => {
  const { prompts, overlayDir, src, options } = fixture(t);
  const files = createNavigationOverlay(options);
  assert.deepEqual(files, [path.join(overlayDir, 'prompts', 'first.md')]);
  const generated = fs.readFileSync(files[0], 'utf8');
  assert.equal(fs.readFileSync(path.join(prompts, 'first.md'), 'utf8'), src);
  assert.equal(generated, src, 'the overlay prompt is byte-identical to its source');
  assert.deepEqual(fs.readdirSync(overlayDir), ['prompts']);
  assert.deepEqual(fs.readdirSync(path.join(overlayDir, 'prompts')), ['first.md']);
  createNavigationOverlay(options);
  assert.equal(fs.readFileSync(files[0], 'utf8'), generated);
});

test('validates every checkpoint before writing output', t => {
  const { prompts, overlayDir, options } = fixture(t);
  const invalid = [
    { ...options.checkpoints[0], key: 'unknown' },
    { ...options.checkpoints[0], key: '../first' },
    { ...options.checkpoints[0], nextAnchor: '#invalid/path' },
    { ...options.checkpoints[0], nextLabel: 'Go\nelsewhere' }
  ];
  for (const checkpoint of invalid) {
    assert.throws(() => createNavigationOverlay({ ...options, checkpoints: [checkpoint] }));
    assert.equal(fs.existsSync(overlayDir), false);
  }
  assert.throws(() => createNavigationOverlay({ ...options, checkpoints: [...options.checkpoints, { ...options.checkpoints[0], key: 'unknown' }] }), /Unknown prompt/);
  assert.throws(() => createNavigationOverlay({ ...options, checkpoints: [...options.checkpoints, ...options.checkpoints] }), /duplicate/);
  assert.equal(fs.existsSync(overlayDir), false);
  for (const workbookUrl of [currentUrl, '/relative', 'javascript:alert(1)', 'https://a:b@example.com/', 'https://example.com/a b']) {
    assert.throws(() => createNavigationOverlay({ ...options, workbookUrl }));
  }
  fs.writeFileSync(path.join(prompts, 'first.md'), ' \n');
  assert.throws(() => createNavigationOverlay(options), /Empty prompt source/);
  assert.equal(fs.existsSync(overlayDir), false);
});

test('refuses output into canonical prompt directory or a linked alias', t => {
  const { root, prompts, options } = fixture(t);
  assert.throws(() => createNavigationOverlay({ ...options, overlayDir: path.join(root, 'curriculum') }));
  const alias = path.join(path.dirname(root), 'alias');
  fs.mkdirSync(alias);
  fs.symlinkSync(prompts, path.join(alias, 'prompts'));
  assert.throws(() => createNavigationOverlay({ ...options, overlayDir: alias }));
});

test('preserves the real canonical open-hook prompt without modifying it', t => {
  const root = path.resolve(__dirname, '..');
  const source = path.join(root, 'curriculum/prompts/personal-site-with-guardrails-4.md');
  const src = fs.readFileSync(source, 'utf8');
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'a101-real-navigation-'));
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }));
  const [output] = createNavigationOverlay({ root, overlayDir: dir, workbookUrl: 'https://training.example/course/index.html', checkpoints: [{ key: 'personal-site-with-guardrails-4', currentAnchor: 'first', nextAnchor: 'second', nextLabel: navigation.nextLabel }] });
  assert.equal(fs.readFileSync(source, 'utf8'), src);
  assert.equal(fs.readFileSync(output, 'utf8'), src);
  assert.ok(fs.readFileSync(output, 'utf8').trimEnd().endsWith('My strengths:'));
});

test('navigation guide appends validated return metadata and deduplicates runtime variants', () => {
  const options = {
    workbookUrl: 'https://training.example/course/index.html',
    checkpoints: [
      { key: 'first', task: 'Build the page', currentAnchor: '#first', nextAnchor: 'second', nextLabel: 'Continue building' },
      { key: 'first-cowork', task: 'Build the page', currentAnchor: 'first', nextAnchor: '#second', nextLabel: 'Continue building' },
      { key: 'next', task: 'Review | revise', currentAnchor: 'second', nextAnchor: 'third', nextLabel: 'Read | compare' },
    ],
  };
  const expected = '# Local guide\n\nKeep working here.\n\n## Workbook returns\n\n| Completed request | Current section | Return after request |\n| --- | --- | --- |\n'
    + `| Build the page | [Current section](${currentUrl}) | [Continue building](${nextUrl}) |\n`
    + '| Review \\| revise | [Current section](https://training.example/course/index.html#second) | [Read \\| compare](https://training.example/course/index.html#third) |\n';
  const template = '# Local guide\n\nKeep working here.\n';
  assert.equal(renderCourseNavigation(template, options), expected);
  assert.equal(renderCourseNavigation(template, options), expected);
  assert.throws(() => renderCourseNavigation(template, { ...options, workbookUrl: currentUrl }));
  assert.throws(() => renderCourseNavigation(template, { ...options, checkpoints: [{ ...options.checkpoints[0], task: 'two\nrows' }] }));
  assert.throws(() => renderCourseNavigation(template, { ...options, checkpoints: [{ ...options.checkpoints[0], currentAnchor: '../host' }] }));
  assert.throws(() => renderCourseNavigation(expected, options), /already contains/);
});
