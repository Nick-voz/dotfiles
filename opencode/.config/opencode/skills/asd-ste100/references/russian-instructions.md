# Russian Instructions (STE-Inspired)

This is a local style guide for writing instructions, procedures, and
step-by-step guides in Russian. ASD-STE100 applies to English only. This guide
adapts its clarity principles; it is not an official Russian STE and makes no
compliance claim. Do not check Russian words against the English Part 2
dictionary.

## When to Use

- The user asks for an instruction, procedure, step-by-step guide, runbook, or
  warning in Russian.
- The target text is Russian, even if the user mentions STE or ASD-STE100.
- For English text, use the main `SKILL.md` and its dictionary references.

## Core Rules

1. **One action per sentence.** Split a step with two actions into two steps.
2. **Short sentences.** Target 20 words or fewer in procedures and
   descriptions. Count numbers, identifiers, and abbreviations as one word.
3. **Imperative plural first.** Start each command with a verb:
   «Нажмите…», «Откройте…», «Проверьте…».
4. **Condition before action.** Write «Если…, нажмите…», not «Нажмите…,
   если…».
5. **Active voice and direct word order.** Name the actor when the source does.
   In descriptions, use active voice where possible.
6. **Remove канцелярит.** Replace «осуществлять/производить проверку» with
   «проверьте», «выполнять настройку» with «настройте», «данный» with a
   concrete noun. Avoid «в целях», «в связи с тем что», «является».
7. **No отглагольные существительные.** Write «Проверьте резервные копии»,
   not «Выполните проверку резервных копий».
8. **Avoid причастия и деепричастия.** Write two short sentences instead of
   a participle or gerund phrase.
9. **No noun chains.** Do not stack more than two nouns in a row. Break the
   chain with a preposition or a verb.
10. **One term per concept.** Use the same word for the same object or action
    everywhere. Do not rotate synonyms. Keep UI labels, commands, identifiers,
    and product names exactly as given.
11. **No jargon, metaphors, or marketing.** Use plain technical Russian.
12. **Simple verb forms.** Prefer present, past, future, and imperative. Avoid
    «будет сделано», «должен быть выполнен», and similar constructions.
13. **Vertical lists for steps.** Number steps in execution order. Put one
    action in each item.
14. **Warnings first.** Put a warning before the action it applies to. Start
    with a clear command or condition. Then state the risk.

## Meaning Comes First

Do not change facts, conditions, quantities, exceptions, or hedges to make a
sentence shorter. Keep words such as «возможно», «как правило», and «не более»
when they carry meaning. Do not invent an actor or a cause. If a rewrite would
lose precision, keep the longer wording.

## Examples

| Было | Стало |
| --- | --- |
| Для того чтобы сохранить изменения, необходимо нажать на кнопку «Сохранить». | Нажмите кнопку «Сохранить». |
| Настройки должны быть сохранены пользователем. | Сохраните настройки. |
| Осуществляется проверка резервных копий. | Проверьте резервные копии. |
| При необходимости перезапустите систему. | Если изменения не отображаются, перезапустите приложение. |
| Откройте файл, который был создан после завершения установки, и проверьте его. | После установки откройте файл. Проверьте файл. |
| Перед запуском убедитесь в отсутствии ошибок в конфигурации. | Перед запуском проверьте конфигурацию на ошибки. |

## Final Check

- Does each sentence have one action and no more than 20 words?
- Does each step start with an imperative verb?
- Is each condition before its action?
- Are all terms consistent?
- Are there канцелярит, отглагольные существительные, причастия, деепричастия,
  or long noun chains?
- Are warnings before the actions they refer to?
- Are all facts, conditions, and qualifiers from the source still present?

Do not add an STE compliance disclaimer to the output. Just write clear Russian
instructions.
