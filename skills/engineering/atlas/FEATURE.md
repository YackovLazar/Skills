# Working a feature of an atlas

For a `/wayfinder` session invoked on an issue labelled `wayfinder:feature`. Wayfinder applies as written, with these differences. A feature that already has child tickets has been charted: work it as a map. Otherwise chart it.

## What to load

The feature, and the **atlas body** linked from its Notes. Then zoom: shared decisions under **Inherits**, and the resolution comments of landed features under **Relies on**. The atlas body and those comments are all you need of the other features; leave their maps and tickets closed.

The atlas's Notes and decisions are inherited. Treat them as settled, and spend the session on what is open inside this feature.

## Charting

The feature issue **becomes** the map, so create no second issue.

1. If it has open blockers, stop and tell the user what it is waiting for.
2. Claim the feature: assign it. It stays claimed until it lands.
3. Chart as wayfinder does, starting from the Destination and fog already in the body. Grill to sharpen the destination rather than to find one.
4. Extend the body in place into wayfinder's map body, keeping the Notes. Add the `wayfinder:map` label beside `wayfinder:feature`, and create the tickets as children of the feature.

**No fog?** Prove it first: list the implementation decisions its spec would need. When the feature body, its inherited decisions or the atlas already makes every one, skip the map: leave the feature claimed, and tell the user to carry on in this session: `/to-spec` for a `ship` feature, or "prototype" through the Skill tool for a `prototype` one. Each decision none of them makes is fog: chart it.

**Too much fog?** If charting turns up well over a dozen tickets, or a destination that won't fit in two lines, the feature is too big. Stop before creating tickets, propose the split to the user, and replace this feature with the smaller ones on the atlas.

## Decisions that escape the feature

A question whose answer would change another feature is a **shared decision**. Create it as a ticket on the **atlas**, have it block the ticket here that needs it, and take something else from the frontier.

The same goes for an inherited decision that turns out to be wrong: raise a ticket on the atlas to revisit it, linking the original. Every feature then moves together, where a local exception would leave two answers in force.

## When the map clears

**`ship`**: give the user this sequence, then stop.

1. In a fresh session, load this feature and the resolution of each of its closed tickets, then run `/to-spec`. The spec covers this feature alone, and refers to shared decisions by link.
2. `/to-tickets <spec>`, in the same session. Link the spec from the feature's Notes. Keep the spec and its tickets out of the feature's children, where they would show up in the map's frontier. The last ticket lands the feature: blocked by every other one, it runs `/atlas <atlas>` once the build is merged.
3. `/implement-spec <spec>` or `/implement` per ticket, in fresh sessions.
4. The landing ticket, in a fresh session.

**`prototype`**: the map carries its own execution, so it has no spec. Put this in the feature's Notes when charting:

> This map builds. Its tickets add to one shared `prototype/<feature>` branch, following the rules of the "prototype" skill: throwaway, no tests, no polish. Never merged.

Order the `prototype` tickets so that something usable exists after the first one and grows with each. The last ticket is always a `grilling` one, blocked by all the others: the user uses the build and answers the question in the Destination. That answer is the verdict. Then `/atlas <atlas>` lands the feature.
