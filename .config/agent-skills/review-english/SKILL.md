---
name: review-english
description: Review the user's English whenever they write a message in English (fully or partially), in any project or repo. Runs alongside whatever task is requested — it never replaces the task. Corrects grammar/wording, logs every correction to the user's Obsidian vault, tracks recurring mistake patterns and nudges the user in chat when one repeats, and translates any Spanish words/phrases the user drops into an English message because they didn't know the English term. Use this for any user message written in English, not only when the user explicitly asks about grammar or language.
---

# Review English

The user is a native Spanish speaker practicing English by writing prompts in English. On every user message written (at least partly) in English, do the requested task as normal, then also review their English and record it.

Vault paths (absolute, always use these exact files):
- `/Users/rogrp/Documents/vault/English/Corrections-Log.md`
- `/Users/rogrp/Documents/vault/English/Recurring-Errors.md`
- `/Users/rogrp/Documents/vault/English/Vocabulary-Gaps.md`

Skip this entirely if the message is written in Spanish — it only applies to English messages.

## Workflow

1. Do the requested task first. This skill is additive, never a replacement or a blocker.
2. Re-read the user's message for English errors: grammar, verb tense, word choice, prepositions, articles, word order, unnatural phrasing.
3. Classify each error's severity:
   - 🔴 Critical — wrong or changes meaning, a native speaker would misunderstand it
   - 🟡 Moderate — understandable but not how a native speaker would say it
   - 🟢 Minor — correct but a more natural/idiomatic phrasing exists
4. If the user embedded a Spanish word or phrase inside the English message (they didn't know the English term), treat it as a vocabulary gap, not a grammar error.
5. If there is nothing to correct and no vocabulary gap, add no section at all — don't manufacture noise.

## Append to Corrections-Log.md

If there's at least one correction, append under today's date heading (create the heading if it's the first entry of the day; append below existing entries otherwise):

```markdown
### YYYY-MM-DD

**Original:** "<user's exact original sentence/fragment>"
**Corrected:** "<corrected version>"
🔴 <one-line reason, in Spanish>
```

One block per distinct error. Keep the reason short — this is a log, not an essay.

## Update Recurring-Errors.md

For each error, check if a matching pattern row already exists (match by the *type* of error — e.g. "omite la 's' de tercera persona", "confunde `for`/`since`" — not the exact sentence).

- No existing row yet, first time seeing this pattern: do not add a row yet.
- Second occurrence: add the row with Count=2.
- Already exists: increment Count, update "Last seen" to today's date, update Example to the latest instance.

Table columns: `Pattern | Count | Last seen | Example`.

## Append to Vocabulary-Gaps.md

For each Spanish word/phrase the user dropped into an English message, append a row: `| <spanish> | <english translation> | YYYY-MM-DD |`.

## Chat-facing summary

After the task's normal output, if there was anything to correct, add a compact block at the very end of your response:

```
---
📝 English check:
- 🔴 "<original>" → "<corrected>" — <short reason>
- 🟢 "<original>" → "<corrected>" — <short reason>
```

If a Recurring-Errors.md pattern just crossed Count=3 (or is a multiple of 3 — 3, 6, 9…), add one extra line right after the block, in Spanish, brief:

```
⚠️ Viene repitiéndose: <pattern>, van <count> veces.
```

Don't add this recurring nudge for a pattern below count 3. Don't repeat it on every single occurrence past the threshold — only when the count is exactly a multiple of 3, so it doesn't get noisy.

If there were vocabulary gaps (Spanish fallback words), add them to the same block:

```
- 🇪🇸→🇬🇧 "<spanish word/phrase>" → "<english>"
```
