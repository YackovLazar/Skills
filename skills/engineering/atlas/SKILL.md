---
name: atlas
description: Plan a whole application, or a feature too big for one wayfinder map, as an atlas of features. Each feature gets its own wayfinder map, its own spec and its own build.
disable-model-invocation: true
---

An idea has arrived that is too big for one wayfinder map: a whole application, or a feature the size of one. Forced onto a single map it collapses into a single spec, and that spec is too large for any session to hold. An **atlas** is a map of maps: it splits the whole into **features**, each charted, specced and built on its own, and keeps only what binds them together.

**First, read [wayfinder](../wayfinder/SKILL.md) in full.** The atlas is a wayfinder map one scale up. Destination, fog of war, frontier, claiming, blocking, refer-by-name, out of scope, the four ticket types and one-ticket-per-session all apply here as written there. This file covers only what changes at this scale.

The issue tracker should have been provided to you. Its "Atlas operations" section says how this repo expresses an atlas. If the doc has no such section, tell the user to re-run `/setup-skills`.

## What lives where

Three levels, and no more: **atlas → feature → ticket**. A feature never contains another feature; one that needs to is several features on the atlas.

- **The atlas** holds the destination, the versions, the list of features, and the **shared decisions**: those that bind two or more features (stack, core domain model, the contract between two features, art direction).
- **A feature** holds every decision that binds only itself.

The test for any decision: *would another feature break, or be designed differently, if this went the other way?* Yes: it belongs on the atlas. No: it belongs in the feature, so leave it unasked here.

**There is no atlas spec.** Each feature produces its own. When the pull comes to write down the whole application in one document, the atlas body is that document, at the only resolution that fits.

## The atlas body

A single issue labelled `wayfinder:atlas`. It is loaded by every session in every feature, so it stays an index: gists and links, about two screens long.

```markdown
## Destination

<the whole application or feature as intended, in a short paragraph: who it is for and what it does for them>

## Versions

<!-- in order; each is the whole thing at some fidelity, something a person can use and react to -->

1. **<version name>** (current): <what can be done with it, and what having it tells us>
2. **<version name>**: <same, coarser>

## Notes

<domain; skills every session should consult; standing preferences. Every feature inherits these.>

## Decisions so far

<!-- shared decisions and landed features, one line each -->

- [<closed ticket or feature title>](link): <one-line gist>

## Not yet specified

<!-- fog: later versions' features, and shared decisions not yet sharp -->

## Out of scope
```

## Versions

A **version** is the whole application at some fidelity: a prototype, a first playable, an MVP, 1.0. Versions are how an atlas stays small: **only the current version has tickets**. Later versions stay as a line each, and their features stay in the fog, because using the current version will change them.

The same system may return in several versions. "Combat, prototype" in version 1 and "Combat" in version 2 are two features: the first one's verdict is an input to the second one's map.

For a greenfield application, the first feature that ships real code is a **walking skeleton**: the thinnest path through every layer that runs, tests and deploys. It blocks the other `ship` features of its version, since each of them builds on what it lays down.

## Tickets

The atlas's child issues are the four wayfinder ticket types, used for shared decisions, plus one more:

- **Feature** (`wayfinder:feature`, HITL): a destination rather than a question, reached through its own full wayfinder map. Spans many sessions, and stays claimed throughout.

Each feature has a **kind**:

- **`ship`**: production code. Its map clears into a spec, then tickets, then a merged build.
- **`prototype`**: a throwaway build of a whole system, big enough to need its own map, made to answer a question by being used. It ends in a **verdict**, and its code is never merged. Use the ordinary `prototype` ticket type instead when a single session could build it.

### Sizing a feature

A feature is the right size when all three hold:

1. Its destination fits in two lines and can be demonstrated by itself.
2. Its spec could be built on one integration branch.
3. Its map looks like roughly a dozen decision tickets or fewer.

Too big: split it by what the user can do with each piece, as vertical slices and not as layers ("Inventory" and "Crafting", rather than "Database" and "UI"). No fog at all: still a feature, but one that skips its map (see [FEATURE.md](FEATURE.md)).

### The feature body

Written so that charting can extend it in place into the feature's map:

```markdown
## Destination

<what exists when this feature closes, demonstrable by itself. For a prototype: the question, and what someone must be able to do with the build to answer it.>

## Notes

- Atlas: [<atlas title>](link)
- Version: <version name>
- Kind: <ship | prototype>
- Inherits: <links to the shared decisions that bind this feature>
- Relies on: <what it needs from other features, by name>
- Provides: <what other features need from it, by name>

## Not yet specified

<the open questions you can already see inside this feature, as loose as they are>

## Out of scope

<where the neighbouring features begin, by name>
```

### Blocking between features

A feature closes when it is **landed**: built and merged, or given its verdict. So a blocking edge between features means "cannot be charted until that one is real".

Often the dependent feature needs only an *agreement* with the other one, not its code. Pull that agreement out as a `grilling` ticket on the atlas that blocks both. Once it closes, the two features can run in parallel.

## Invocation

Three modes. With no argument, or a loose idea, chart. With an atlas, work it, or survey it if every feature in the current version is closed.

### Chart the atlas

1. **Name the destination and the versions.** Call the Skill tool twice, for "grilling" and "domain-modeling". Settle what the whole thing is, then the first version worth having and why, then a line for each version after it.
2. **Find the features.** Grill breadth-first across the current version: every thing a user can do in it belongs to exactly one feature. Stay at the atlas's altitude. When the discussion goes inside one feature, write the question into that feature's fog and move on. **If only one feature emerges**, an atlas is the wrong tool: stop and point the user to `/wayfinder`.
3. **Find the shared decisions**, by taking each pair of features that touch and asking what they must agree on.
4. **Agree the breakdown with the user**: a numbered list of features, each with its kind, its destination and what blocks it, followed by the shared decisions. Iterate until they approve it.
5. **Create the atlas**, then its tickets and features as child issues, then the blocking edges in a second pass.
6. Fire the research subagents, as wayfinder does, and stop.

### Work the atlas

1. Load the atlas body, its open children, and which are claimed.
2. **Land what has finished.** For each claimed feature, check whether its destination has been reached, and land it if so (below).
3. **Choose one** from the frontier: the one the user named, or the first in order. Prefer a shared decision to a feature when both are available, since it usually unblocks more.
   - **A wayfinder ticket type**: claim it, resolve it and record it exactly as wayfinder does.
   - **A feature**: bring its body up to date with the decisions made since it was written, then check it against [Sizing a feature](#sizing-a-feature). Leave it unclaimed and end the session by giving the user the command to run in a **fresh session**: `/wayfinder <feature>`. Charting claims it.
4. Report the features in flight and what each one needs next.

### Land a feature

1. **Confirm it is real.** For `ship`, the build is merged and the user has tried it against the Destination. For `prototype`, the user has used it and given the verdict in their own words.
2. **Post the resolution comment**: what landed, what it actually provides to other features, and anything that turned out differently from the atlas. Link the spec and PR, or the prototype branch. A few lines: the next feature reads this *instead of* the feature's map.
3. **Close it** and add its line under the atlas's **Decisions so far**.
4. **Redraw.** Go through every open feature and every patch of fog, and change what this landing has made wrong. Create the features and tickets it has made specifiable, for the current version only.

### Survey

Runs when every child of the current version is closed, and is the reason versions exist.

1. Have the user use the version as a whole, then call the Skill tool with "grilling" on what it taught them: what to keep, what to change, what no longer matters.
2. Record the outcome as one closed `grilling` ticket on the atlas, with its line in **Decisions so far**. Fold the finished version's lines there down to the ones that still bind.
3. Mark the next version current, rewriting it and the ones after it in light of step 1. Then run steps 2 to 6 of [Chart the atlas](#chart-the-atlas) for it.

If no version is left, the destination is reached: close the atlas.
