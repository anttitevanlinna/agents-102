# a101-prompts

A Claude Code mod for Agents 101 learners. In your course folder it shows your
next course prompt in a pane beside the chat: "Prompt N of M" for the module,
the prompt in short with the handbook's notes, and one button that puts the
whole prompt in the prompt box. You read it and press send yourself. Previous
and Next step through the module; "Open in handbook" goes to the same prompt
in the handbook. `/prompt` does the same from the prompt box, `/prompt <name>`
for a named prompt. In the course folder the session also takes the
handbook's colors (desktop and mobile apps; the terminal draws no theme).

It knows where you are from `prework/learning-position.md`, the place the
course agent saves after each course prompt, and reads the module order from
`prework/prompt-index.json`, which comes with the course download
(`scripts/a101-prompt-index.js` builds it from the handbook page).

## Install

At the prompt of a terminal session:

```
/plugin install a101-prompts --marketplace anttitevanlinna/agents-102
```

From a shell:

```
claude plugin install a101-prompts --marketplace anttitevanlinna/agents-102
```

In the desktop app, where `/plugin` does not run: click + next to the prompt
box, then Plugins, Add marketplace with `anttitevanlinna/agents-102`, then add
the a101-prompts plugin.

## Develop

```
claude plugin validate plugins/a101-prompts
claude plugin test plugins/a101-prompts
claude --plugin-dir plugins/a101-prompts   # in a course folder
```
