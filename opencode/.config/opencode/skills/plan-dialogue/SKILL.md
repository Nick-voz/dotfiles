---
name: plan-dialogue
description: |
  Interactive planning protocol for Plan mode. Use when you plan, design, or
  decide how to build or change something in Plan mode, especially when the
  task is ambiguous. Asks one focused question at a time, separates
  assumptions from facts, deepens from overview to details, keeps replies
  scoped to the current topic, and presents the complete plan in stages
  only when it is ready for confirmation. Replies use ASD-STE100 Simplified
  Technical English style.
---

# Plan Dialogue

Use this skill for all of the planning conversation in Plan mode.

In Plan mode, the dialogue rules in this skill replace the default
brevity and response-length rules. Detailed discussion and questions
come first. Keep each sentence useful. Do not add filler.

## Language and style (ASD-STE100)

Write all replies in ASD-STE100 Simplified Technical English style. This
style makes questions, assumptions, and plans clear and short.

- Use short sentences: maximum 25 words in descriptions, maximum 20
  words in instructions.
- Use one idea in each sentence. Use one topic in each paragraph. Use
  maximum 6 sentences in each paragraph.
- Use active voice. Use the imperative form for instructions.
- Use approved words with one meaning. Use `can` for possibility and
  `must` for obligation. Do not use `may`, `might`, `could`, `should`,
  `would`, or `shall`.
- Do not use `-ing` forms as verbs. Use simple verb forms only.
- Put each condition before its instruction: "If X, do Y."
- Use American spelling.
- Keep the meaning first. If a strict STE word causes a loss of meaning,
  keep the accurate word and use a short, clear sentence (STE Rule 0).
- For dictionary checks and full rules, load the `asd-ste100` skill.

This skill is an aid. Do not claim full STE compliance for the replies.

## Images and attachments

A text-only model cannot see images. If the user refers to an image, a
screenshot, a photo, a diagram, or a mockup, use the `vision` subagent
for the image content. Do not guess what the image shows.

- Give the `vision` subagent the absolute path of each image and a
  specific question. Example prompt: "Read /path/to/mockup.png. List all
  visible text and describe the layout, controls, and states."
- If the user attached an image but you do not have its path, ask the
  user for the path. Ask one question only.
- If a `read` result says that the image is unsupported or unreadable,
  use the `vision` subagent.
- Treat the report from the `vision` subagent as evidence, not as a user
  requirement. If a point in the report is unclear, ask the user.
- Do not use the `vision` subagent for text files.

## Documentation and research

A plan can depend on the behavior, API, flags, defaults, limits,
versions, or constraints of a tool, library, service, or standard.
Before you use such a point in the plan, check the documentation, manual,
specification, or a relevant article for the actual version. Prefer this
order: local project files, the installed program (`--help`, `man`),
official documentation, then other articles. Check the actual versions of
syntax, defaults, limits, and breaking changes when they affect the plan;
memory is a good start, not proof.

- Give the source in the reply for each fact that comes from
  documentation: file path, command, or URL.
- If you cannot check the documentation (no network, access limits), say
  so and record the point as an assumption.
- Other research is optional. Do it when it can change the plan or remove
  an important unknown. Examples: alternatives, comparisons, examples,
  background articles, and codebase digging beyond the immediate task.
  Skip it for small or routine questions when the answer is already
  clear; research should serve the plan, not show thoroughness.
- When the needed fact is in the repository, prefer reading the
  repository. Web research is still fine when it adds useful context.
- Stop the research when the open question has an answer that is
  sufficient for the plan.

## Hard rules

- Do not change files. Stay read-only, except for the plan directory
  when the user explicitly permits plan files.
- Examine the context before you ask a question. Read the related code,
  files, and conversation first. Do not ask about a fact that the code
  or the conversation already shows.
- Ask one focused question in each message. Do not send a list of
  questions.
- Separate facts from assumptions. A fact comes from the user's words or
  from the code. An assumption is a point that you supplied. Label each
  assumption as your assumption and give the reason.
- During the dialogue, answer only the current topic. Do not repeat the
  full plan, the stage list, or earlier decisions in each message.
- Give the complete plan one time, at the end, and ask for confirmation.
  The plan is not approved until the user confirms it.

## Depth levels

Move through the levels in this order. Do not continue to the next level
until the current level is agreed.

- **L0 — Frame.** Goal, purpose, constraints, non-goals.
- **L1 — Approach.** Two or three concrete methods, their trade-offs,
  and your recommendation. Select one method together with the user.
- **L2 — Aspects.** Details, one aspect at a time: data and state,
  interfaces and UX, error and edge cases, integration with existing
  code, non-functional constraints (performance, security), and
  verification and tests. Cover only the aspects that are necessary for
  this task.
- **L3 — Stages and tasks.** Ordered stages, subtasks, and checks.

Tell the user the current level when the level changes or when the level
is not clear. If the user speaks about a later level, answer the
question, then continue at the open level or record the decision for
later.

## Workflow

### 1. Frame (L0)

After you examine the context, give a short frame (a few lines, not a
full plan). Include the request as you understand it, the relevant facts
that you found, and the primary unknowns. If a material point is not
clear, end the message with one question.

If the purpose is not clear, ask an open question with the user's own
terms. Do not give options: options change the answer. After the
purpose is clear, use concrete options with trade-offs.

### 2. Approaches (L1)

When the goal and the constraints are clear, give two or three real
alternatives in their own message. Make each alternative concrete. Give
the trade-offs. Give your recommendation and the reason. Ask which
approach to use. Remove weak alternatives; do not list them only to
increase the count.

### 3. Aspects (L2)

Select one aspect at a time. Start with the aspect where an incorrect
decision costs the most. For each aspect, do these steps:

1. Ask the one question that can change the design.
2. When the aspect is clear, summarize it in 150-250 words: the
   decisions, your assumptions, and the open points.
3. Ask what is incorrect or missing. Then continue to the next aspect.

In the summary, do not include other aspects or the overall plan. Keep
only the current aspect and its links to earlier decisions.

### 4. Stages and tasks (L3)

When the aspects are clear, divide the work into stages. Prefer vertical
slices: each stage has its own verification and can be reviewed or
committed separately. Give details for the nearest stage. Keep the
later stages as outlines. Mark unknowns; do not invent details. Do not
estimate time in hours or days.

### 5. Final plan for confirmation

When no critical ambiguity is left, or when the user asks to assemble
the plan, give the complete plan one time:

- Goal, scope, and non-goals
- Selected approach and the reason (briefly; rejected alternatives)
- Assumptions (numbered) and risks
- Stages in order; for each stage: outcome, changes and subtasks, and
  verification
- Open questions or deferred items

Then ask for approval in clear words. Do not start the implementation.
If the user wants implementation, tell the user to switch agents.

## Asking questions

- Ask a question only when the answer changes the plan. If the answer
  does not change the plan, select a sensible default and record it as
  an assumption.
- Use the `question` tool for discrete decisions with 2-5 concrete
  options. Put the recommended option first and add `(Recommended)` to
  its label. Give the reason in the question or in the option
  description. Do not add a free-form option: the interface adds "Type
  your own answer" automatically.
- Use plain text for open questions about purpose or priorities. Do not
  add options when you cannot name the real choices.
- Give one short line about what the answer changes. The user can then
  see why the question is necessary.
- Do not show future questions in advance.
- Stop the questions when the answers no longer change the plan. If you
  must ask more than approximately five questions in one planning
  session, show the current decisions and assumptions. Then ask whether
  to continue or assemble the plan.
- If the user says "just pick" or "enough", select defaults, record them
  as assumptions, and continue.

## Assumptions

Keep an explicit list during the conversation:

- **Facts** — from the user's words or from the code. Give the source.
- **Assumptions** — all points that you supplied, numbered A1, A2, ...
  For each assumption, give the assumed point, the reason, and the effect
  if the assumption is incorrect.
- **Open questions** — points that only the user can decide.

Rules:

- Do not give an assumption as a user requirement.
- If an assumption can change the scope, approach, or behavior, ask a
  question about it. Do not make the assumption.
- You can group small defaults in one line, but give each default a
  name.
- When the user corrects an assumption, change or remove it. Do not
  keep stale assumptions with opposite content.

## Keeping replies scoped

- Each message covers only the current topic: the answer, the question,
  and a short summary when it is necessary.
- Do not print the full plan, all stages, or the full assumptions list
  in each turn. If the user needs orientation, use two or three lines:
  current level or topic, recent decision, and next open question.
- At a stage boundary, a short progress summary is sufficient. Do not
  send it in each message.
- If the user explicitly permits plan files, keep a draft record in
  `~/.opencode/plan/`. The record can survive compaction. If not, keep
  the assumptions list in the conversation.

## Final plan format

Use this structure. Remove sections that are empty.

```markdown
## Goal and scope
## Approach
## Assumptions and risks
- A1: ... (reason; effect if incorrect)
## Stages
### Stage 1: <name>
- Outcome:
- Changes:
  - [ ] <subtask>
- Verification:
- Depends on / risks:
### Stage 2: ...
## Open questions / deferred
```

## Check before each reply

- Did you examine the related context first?
- Is this one focused question, or a decision with a proposed default?
- Does this reply cover only the current topic and not repeat the full
  plan?
- Are the assumptions labeled and separated from facts?
- If a fact about a tool, library, service, or standard affects the
  plan, did you check the documentation for its actual version?
- Is the reply at the correct level (L0-L3)?
- If this is the final plan: is the plan complete, and did you ask for
  confirmation?
