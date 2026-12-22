---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

Implement the work described by the user in the spec or tickets.

If the user passes a ticket reference, fetch it (and its spec, if any) from the issue tracker and state its title before starting. If the reference is ambiguous, ask. Start from the spec sections and code entry points the ticket lists under **Read first**, and read wider only where the work leads.

Call the Skill tool with "tdd" where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Once done, commit your work to the current branch.

Then call the Skill tool with "code-review" to review the work. Commit any fixes on top.

## Spec drift

The spec, and the decisions it links, are the **source of truth** for every later ticket. When the work needs a different answer than one of them gives, put the change to the user. Once they agree, correct it where it is recorded (the spec body, or a comment on the linked decision issue) before committing, so the next ticket reads the new answer.

## Release needs

When the work adds something that shipping needs beyond the merge (configuration, a migration, a deployment, a check before or after release), add it to the spec's **Release** section.
