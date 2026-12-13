---
key: new-human-role-in-the-loop-1
dest: Claude Code
runtime: any
origin: lectures/new-human-role-in-the-loop
requires:
  - id: m6-remarks
    source: prompt:eval-loop-1
produces:
  - id: goal-nudger
    location: ./goal-nudger-eval.md
callouts:
  - at: If my answer is vague
    say: A quality can be scored once it is something you can observe.
  - at: Once the dimension is clear
    say: Examples at 5, 3 and 1 anchor the scale better than a definition.
---
Help me create a goal-nudger for my project plan. A goal-nudger is an eval that does not look for errors. It scores one quality my team needs from the project plan and pushes the agent toward it.

Groundedness is already checked by `judges/groundedness-judge.md`. This eval is for something else. It should push the agent to be better than it has to be on that one quality.

Start from my answer in ./remarks.md about mailing the project plan to my team: the quality is what my answer says is missing. Ask me at most three questions at a time and wait for my answers. For each round, recommend the answer you infer from my context so I can accept or correct it. Stop after two rounds: if we still cannot say how to score it, propose the narrowest version we can score and say what is left open.

If my answer is vague, use the question rounds to make it observable. For example, "not sharp enough" might become: names the tradeoff, states a point of view, and gives the decision-maker a next move.

Once the dimension is clear, show me:

1. The dimension name.
2. A one-sentence definition.
3. Three examples: a 5/5 project plan excerpt, a 3/5 project plan excerpt, and a 1/5 project plan excerpt.
4. The scoring rubric from 1 to 5.
5. What the eval should ask the agent to improve when the score is 3 or lower.

Then save the eval as `./goal-nudger-eval.md`. Show me what you wrote and ask for one final correction before saving.
