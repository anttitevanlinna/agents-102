#!/usr/bin/env node

const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');

const compile = require('./compile-prompts.js');

function promptDir(files) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'a101-prompts-'));
  for (const [name, body] of Object.entries(files)) {
    fs.writeFileSync(path.join(dir, name + '.md'), body);
  }
  return dir;
}

function removeDir(dir) {
  fs.rmSync(dir, { recursive: true, force: true });
}

test('artifact identities resolve in prompt text and nested metadata for every profile', (t) => {
  const dir = promptDir({
    'root-card': `---
key: root-card
runtime: any
produces:
  - id: root-instructions
    location: "./{{artifact:root-instructions}}"
---
Write ./{{artifact:root-instructions}}.
`,
  });
  t.after(() => removeDir(dir));

  const registry = compile.loadRegistry(dir);
  const entry = registry['root-card'];

  assert.equal(entry.text, 'Write ./CLAUDE.md.');
  assert.equal(entry.produces[0].location, './CLAUDE.md');
  assert.deepEqual(Object.keys(entry.runtimeVariants), [
    'cowork', 'desktop', 'cli', 'codex-desktop', 'codex-cli', 'copilot-app', 'copilot-cli'
  ]);
  assert.equal(entry.runtimeVariants.cli.text, 'Write ./CLAUDE.md.');
  assert.equal(entry.runtimeVariants['codex-cli'].text, 'Write ./AGENTS.md.');
  assert.equal(entry.runtimeVariants['copilot-cli'].text, 'Write ./AGENTS.md.');
  assert.equal(
    entry.runtimeVariants['codex-desktop'].produces[0].location,
    './AGENTS.md'
  );
});

test('Agents 101 Module 2 debrief projects the root-instructions identity by runtime', () => {
  const registry = compile.loadRegistry();
  const prompt = registry['a101-m2-debrief-claude-md'];

  assert.equal(prompt.produces[0].id, 'root-instructions');
  assert.equal(prompt.runtimeVariants.cli.produces[0].location, './CLAUDE.md');
  assert.equal(prompt.runtimeVariants['codex-cli'].produces[0].location, './AGENTS.md');
  assert.equal(prompt.runtimeVariants['copilot-cli'].produces[0].location, './AGENTS.md');
  assert.match(
    prompt.runtimeVariants.cli.text,
    /write the first version of CLAUDE\.md at the training-directory root/
  );
  assert.match(
    prompt.runtimeVariants['codex-cli'].text,
    /write the first version of AGENTS\.md at the training-directory root/
  );
  assert.match(
    prompt.runtimeVariants['copilot-cli'].text,
    /write the first version of AGENTS\.md at the training-directory root/
  );
});

test('Agents 101 scheduled-agent styling updates the selected root instructions', () => {
  const registry = compile.loadRegistry();
  const prompt = registry['personal-agent-homework-1'];

  assert.ok(prompt.requires.some(({ id }) => id === 'root-instructions'));
  assert.ok(prompt.produces.some(({ id }) => id === 'root-instructions'));
  assert.match(prompt.runtimeVariants.cli.text, /root CLAUDE\.md/);
  assert.match(prompt.runtimeVariants['codex-cli'].text, /root AGENTS\.md/);
  assert.match(prompt.runtimeVariants['copilot-cli'].text, /root AGENTS\.md/);
});

test('Agents 101 scheduled-agent run reads the selected root instructions', () => {
  const registry = compile.loadRegistry();
  const prompt = registry['personal-agent-homework-3'];

  assert.ok(prompt.requires.some(({ id }) => id === 'root-instructions'));
  assert.match(prompt.runtimeVariants.cli.text, /root CLAUDE\.md/);
  assert.match(prompt.runtimeVariants['codex-cli'].text, /root AGENTS\.md/);
  assert.match(prompt.runtimeVariants['copilot-cli'].text, /root AGENTS\.md/);
});

test('Agents 101 downstream rule prompts resolve the root instructions for Codex', () => {
  const registry = compile.loadRegistry();
  const keys = [
    'a101-m3-debrief-handoff-rules',
    'author-security-skill-1',
    'author-security-skill-2',
    'audit-your-agent-1',
    'a101-m4-debrief-security-rules',
    'a101-m5-debrief-groundedness-rules',
  ];

  for (const key of keys) {
    assert.match(registry[key].runtimeVariants.cli.text, /CLAUDE\.md/, key);
    assert.doesNotMatch(registry[key].runtimeVariants['codex-cli'].text, /CLAUDE\.md/, key);
    assert.match(registry[key].runtimeVariants['codex-cli'].text, /AGENTS\.md/, key);
    assert.doesNotMatch(registry[key].runtimeVariants['copilot-cli'].text, /CLAUDE\.md/, key);
    assert.match(registry[key].runtimeVariants['copilot-cli'].text, /AGENTS\.md/, key);
  }
});

test('Agents 101 portable judge and reflection prompts do not address one provider', () => {
  const registry = compile.loadRegistry();
  const keys = [
    'hallucination-bakeoff-8',
    'eval-loop-3',
    'eval-loop-4',
  ];

  for (const key of keys) {
    for (const profile of ['cli', 'codex-cli', 'copilot-cli']) {
      assert.doesNotMatch(registry[key].runtimeVariants[profile].text, /\bClaude\b/, `${key}/${profile}`);
    }
  }
});

test('Agents 101 reusable eval loop gives every round a durable artifact boundary', () => {
  const registry = compile.loadRegistry();
  const prompt = registry['eval-loop-6'];

  for (const profile of ['cli', 'codex-cli', 'copilot-cli']) {
    const text = prompt.runtimeVariants[profile].text;
    assert.match(text, /rewrites \.\/generation-tactic\.md in place before the next round/);
    assert.match(text, /`round-1\/`, `round-2\/`, `round-3\/`/);
    assert.match(text, /`judgment\.md` inside the current round folder/);
    assert.match(text, /`grounded\.md` beside it/);
    assert.match(text, /`notes\.md` in module-6\/goal-loop\//);
  }
});

test('Agents 101 security skill installs once at the selected project-skills path', () => {
  const registry = compile.loadRegistry();
  const author = registry['author-security-skill-3'];
  const install = registry['author-security-skill-4'];

  assert.match(author.runtimeVariants.cli.text, /\.claude\/skills\/agent-audit\/SKILL\.md/);
  assert.match(author.runtimeVariants['codex-cli'].text, /\.agents\/skills\/agent-audit\/SKILL\.md/);
  assert.match(author.runtimeVariants['copilot-cli'].text, /\.agents\/skills\/agent-audit\/SKILL\.md/);
  assert.doesNotMatch(author.runtimeVariants['codex-cli'].text, /Claude|~\/\.claude/);
  assert.deepEqual(Object.keys(install.runtimeVariants), [
    'desktop', 'cli', 'codex-desktop', 'codex-cli', 'copilot-app', 'copilot-cli'
  ]);
  assert.equal(
    install.runtimeVariants.cli.produces[0].location,
    '.claude/skills/agent-audit/SKILL.md'
  );
  assert.equal(
    install.runtimeVariants['codex-cli'].produces[0].location,
    '.agents/skills/agent-audit/SKILL.md'
  );
  assert.equal(
    install.runtimeVariants['copilot-cli'].produces[0].location,
    '.agents/skills/agent-audit/SKILL.md'
  );
  assert.equal(registry['author-security-skill-5'], undefined);
});

test('Agents 101 invokes the installed security skill with runtime-native syntax', () => {
  const registry = compile.loadRegistry();
  const prompt = registry['audit-your-agent-1'];

  assert.match(prompt.runtimeVariants.cli.text, /^\s*\/agent-audit — load the skill/);
  assert.doesNotMatch(prompt.runtimeVariants.cli.text, /^\$agent-audit/m);
  assert.match(prompt.runtimeVariants['codex-cli'].text, /^\s*\$agent-audit — load the skill/);
  assert.doesNotMatch(prompt.runtimeVariants['codex-cli'].text, /^\/agent-audit/m);
  assert.match(prompt.runtimeVariants['copilot-cli'].text, /^\s*\/agent-audit — load the skill/);
  assert.doesNotMatch(prompt.runtimeVariants['copilot-cli'].text, /^\$agent-audit/m);
});

test('capability blocks keep matching mechanics and remove non-matching mechanics', (t) => {
  const dir = promptDir({
    mechanics: `---
key: mechanics
runtime: any
---
Begin.
{{#capability:claude}}
Use Claude mechanics.
{{/capability:claude}}
{{#capability:codex}}
Use Codex mechanics.
{{/capability:codex}}
{{#capability:copilot}}
Use Copilot mechanics.
{{/capability:copilot}}
End.
`,
  });
  t.after(() => removeDir(dir));

  const registry = compile.loadRegistry(dir);
  const claude = registry.mechanics.runtimeVariants.cli.text;
  const codex = registry.mechanics.runtimeVariants['codex-cli'].text;
  const copilot = registry.mechanics.runtimeVariants['copilot-cli'].text;

  assert.match(claude, /Use Claude mechanics\./);
  assert.doesNotMatch(claude, /Use Codex mechanics\./);
  assert.match(codex, /Use Codex mechanics\./);
  assert.doesNotMatch(codex, /Use Claude mechanics\./);
  assert.match(copilot, /Use Copilot mechanics\./);
  assert.doesNotMatch(copilot, /Use Claude mechanics\.|Use Codex mechanics\./);
  assert.doesNotMatch(claude + codex + copilot, /\{\{[#/]capability:/);
});

test('surface-specific prompts compile only compatible runtime variants', (t) => {
  const dir = promptDir({
    'cli-card': `---
key: cli-card
runtime: cli
---
Write ./{{artifact:root-instructions}}.
`,
    'desktop-card': `---
key: desktop-card
runtime: desktop
---
Write ./{{artifact:root-instructions}}.
`,
  });
  t.after(() => removeDir(dir));

  const registry = compile.loadRegistry(dir);
  assert.deepEqual(Object.keys(registry['cli-card'].runtimeVariants), ['cli', 'codex-cli', 'copilot-cli']);
  assert.deepEqual(
    Object.keys(registry['desktop-card'].runtimeVariants),
    ['desktop', 'codex-desktop', 'copilot-app']
  );
  assert.equal(registry['cli-card'].text, 'Write ./CLAUDE.md.');
  assert.equal(registry['desktop-card'].text, 'Write ./CLAUDE.md.');
});

test('registryForProfile projects compatible entries and omits inactive entries', (t) => {
  const dir = promptDir({
    all: `---
key: all
runtime: any
---
Read {{artifact:root-instructions}}.
`,
    onlycli: `---
key: onlycli
runtime: cli
---
CLI only.
`,
    onlydesktop: `---
key: onlydesktop
runtime: desktop
---
Desktop only.
`,
  });
  t.after(() => removeDir(dir));

  const projected = compile.registryForProfile(compile.loadRegistry(dir), 'codex-cli');
  assert.deepEqual(Object.keys(projected), ['all', 'onlycli']);
  assert.equal(projected.all.text, 'Read AGENTS.md.');
  assert.equal(projected.all.runtimeVariants, undefined);
});

for (const invalid of [
  {
    name: 'unknown artifact',
    body: 'Read {{artifact:missing-identity}}.',
    error: /unknown artifact identity 'missing-identity'/,
  },
  {
    name: 'unknown capability',
    body: '{{#capability:telepathy}}yes{{/capability:telepathy}}',
    error: /unknown capability 'telepathy'/,
  },
  {
    name: 'unclosed capability block',
    body: '{{#capability:codex}}yes',
    error: /unclosed capability block 'codex'/,
  },
  {
    name: 'unmatched capability close',
    body: 'yes{{/capability:codex}}',
    error: /unmatched capability close 'codex'/,
  },
  {
    name: 'nested capability blocks',
    body: '{{#capability:codex}}a{{#capability:cli}}b{{/capability:cli}}{{/capability:codex}}',
    error: /nested capability block 'cli'/,
  },
  {
    name: 'malformed unresolved expression',
    body: 'Read {{artifact:root-instructions.',
    error: /unresolved runtime expression/,
  },
]) {
  test(`${invalid.name} fails closed`, (t) => {
    const dir = promptDir({
      broken: `---
key: broken
runtime: any
---
${invalid.body}
`,
    });
    t.after(() => removeDir(dir));
    assert.throws(() => compile.loadRegistry(dir), invalid.error);
  });
}

test('logical artifact ids cannot contain runtime expressions', (t) => {
  const dir = promptDir({
    broken: `---
key: broken
runtime: any
produces:
  - id: "{{artifact:root-instructions}}"
    location: ./result.md
---
Write the result.
`,
  });
  t.after(() => removeDir(dir));
  assert.throws(
    () => compile.loadRegistry(dir),
    /runtime expressions are not allowed in logical id/
  );
});

test('compiler gates Agents 101 once per profile and AE101 once on its legacy path', () => {
  assert.deepEqual(compile.VALIDATION_TARGETS, [
    { training: 'agentic-engineering-101', profile: '' },
    { training: 'agents-101', profile: 'cowork' },
    { training: 'agents-101', profile: 'desktop' },
    { training: 'agents-101', profile: 'cli' },
    { training: 'agents-101', profile: 'codex-desktop' },
    { training: 'agents-101', profile: 'codex-cli' },
    { training: 'agents-101', profile: 'copilot-app' },
    { training: 'agents-101', profile: 'copilot-cli' },
  ]);
});
