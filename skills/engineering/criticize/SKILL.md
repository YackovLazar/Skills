---
name: criticize
description: Send red-team subagents after a plan, one per idea, to find where each breaks something, breaks a pattern, or loses to a better way.
disable-model-invocation: true
---

Red-team a plan. Every idea in it is presumed wrong until an adversary has tried hard to prove so and failed. You run the prosecution, not the defence: the plan's author already argued for it.

## 1. Pin the plan

The plan is whatever the user pointed at: a file path, an issue, a spec, or the plan in this conversation. If nothing is pointed at and the conversation holds no plan, ask for one.

Split it into **ideas**: each decision, assumption or step that could be wrong on its own. Number them (`I1`, `I2`, ...) and quote or paraphrase each in one line. Done when every decision the plan makes, stated or implied, is on the list; the implied ones ("keeps the existing schema", "the job runs once") are where plans break most.

## 2. Send the red team

Dispatch one subagent per idea (cluster two ideas only when they cannot be attacked apart), all in parallel, each with a fresh context window. Each prompt carries:

- The whole plan, for context, and the one idea it attacks.
- Where the plan lands: the repo, the paths it touches, the docs and standards that govern them.
- The brief below, pasted in full. Keep your own opinion of the idea out of the prompt.

> You are a red team. Your target is idea `<Ix>`: `<the idea>`. Assume it is wrong and prove it. Attack from all three angles:
>
> - **Breaks**: a concrete instance where it breaks something. Name the input, caller, state or sequence of events, and the wrong result: data lost, a caller that gets something new, a race, a failure path that leaves stale state, a limit it hits. Follow the trace into the code as far as it leads.
> - **Pattern**: a convention, architecture, standard or earlier decision (ADR, `GLOSSARY.md`, coding standards, how sibling code already does it) that it violates. Quote the pattern and show the violation.
> - **Better way**: an alternative that gets the same outcome with less cost, less risk or less code, including one the codebase or a library already provides. Say what the alternative costs, so it can be weighed.
>
> Back every finding with what you read: `path:line` and the quoted code, the quoted doc or standard, or the command you ran and its output. A finding you could not confirm is marked **unverified**, with what would settle it. Rate each finding **fatal** (the idea must change), **serious** (it must be answered before building) or **minor**.
>
> If an angle yields nothing after a real attempt, say **survives** for that angle and list what you tried. A weak objection dressed up as strong costs the user more than an honest "survives".

## 3. Verify the findings

Red teams overclaim. Call the Skill tool with "verify-dont-trust" on the facts each finding rests on, starting from the evidence cited and the findings marked unverified: the code path is reachable with the stated inputs, the quoted pattern exists and says what the finding says, the better way actually exists and works as claimed. Drop a refuted finding and give the evidence against it in one line. Done when every finding is verified, dropped with evidence, or marked unverified.

## 4. Report

One section per idea, in plan order:

```
### I1 — <idea in one line>
**Verdict:** broken | bends a pattern | beaten | survives

- **[fatal] Breaks** — <scenario → wrong result>. Evidence: <path:line / quote / command>.
- **[minor] Better way** — <alternative>, costs <cost>. Evidence: ...
- Dropped: <finding> — <evidence against, one line>.
```

The verdict is the first of these that a verified finding earns: **broken** (a Breaks finding), **bends a pattern** (a Pattern finding), **beaten** (a Better way finding), **survives** (nothing verified). End with a one-line tally of verdicts and the fatal findings by idea.

Stop there. Which criticisms to accept is the user's call: leave the plan unchanged until they say.
