---
name: setup-skills
description: "Configure this repo for the engineering skills: set up its issue tracker, triage label vocabulary, and domain doc layout. Run once before first use of the other engineering skills."
disable-model-invocation: true
---

# Setup Skills

Scaffold the per-repo configuration that the engineering skills assume:

- **Issue tracker**: where issues live (GitHub by default; local markdown is also supported out of the box)
- **Triage labels**: the strings used for the five canonical triage roles
- **Domain docs**: where `GLOSSARY.md` and ADRs live, and the consumer rules for reading them

The configuration is either **shared** (committed with the repo, the default) or **private** (kept on the user's machine, out of git).

This is a prompt-driven skill, not a deterministic script. Explore, present what you found, confirm with the user, then write.

## Process

### 1. Explore

Look at the current repo to understand its starting state. Read whatever exists; don't assume:

- `git remote -v` and `.git/config`: is this a GitHub repo? Which one?
- `AGENTS.md` and `CLAUDE.md` at the repo root: does either exist? Is there already an `## Agent skills` section in either?
- `GLOSSARY.md` and `GLOSSARY-MAP.md` at the repo root, and the legacy `CONTEXT.md` / `CONTEXT-MAP.md`. If a legacy file exists and is a glossary of domain terms (not, say, the agent context file `CLAUDE.md` links to), offer to `git mv` it to its `GLOSSARY` name and rewrite those names in `docs/agents/domain.md`.
- `docs/adr/` and any `src/*/docs/adr/` directories
- `docs/agents/`: does this skill's prior output already exist?
- `CLAUDE.local.md` at the repo root: an `## Agent skills` section there means this repo was set up as private.
- Is this a linked worktree? Git-excluded files don't carry over to new worktrees, so if there is no configuration here, check the main checkout (the first entry of `git worktree list`). If it holds a private setup, offer to copy `CLAUDE.local.md`'s `## Agent skills` block and the `docs/agents/` files it points to instead of starting again. The exclude entries are shared between worktrees and need no copying.
- `.scratch/`: a sign that a local-markdown issue tracker convention is already in use
- Is the `triage` skill installed? (a `triage` skill folder alongside this one, or `triage` in your available skills.) This decides whether Section B runs at all.
- [Bounded contexts](https://martinfowler.com/bliki/BoundedContext.html), in the DDD sense. Almost every repo has just one.

### 2. Present findings and ask

Summarise what's present and what's missing. Then take the sections in order. One section, one answer, then the next.

Lead each section with the recommended answer so the user can accept it in a word. Give a one-line explainer only when the choice genuinely branches; skip the section entirely when exploration already settled it (Section B when `triage` isn't installed, Section C when there's only one bounded context).

**Shared or private.** Ask this before Section A. Skip it when this isn't a git repo.

> Should this setup be shared with everyone who uses this repo, or kept private to you? (recommended: **shared**)

- **Shared**: the files are ordinary repo files, ready to commit.
- **Private**: the files stay on this machine and git ignores them. Suits a team or client repo where these skills are the user's own choice. It relies on `CLAUDE.local.md`, which Claude Code reads and other agents may not.

Private can't hide files git already tracks. If `git ls-files docs/agents/issue-tracker.md docs/agents/domain.md docs/agents/triage-labels.md CLAUDE.local.md` prints anything, say which files are already committed and ask how to proceed; never untrack them yourself.

**Section A: Issue tracker.**

> Explainer: The "issue tracker" is where issues live for this repo. Skills like `to-tickets`, `triage`, and `to-spec` read from and write to it. They need to know whether to call `gh issue create`, write a markdown file under `.scratch/`, or follow some other workflow you describe. Pick the place you actually track work for this repo.

Default posture: these skills were designed for GitHub. If a `git remote` points at GitHub, propose that. If a `git remote` points at GitLab (`gitlab.com` or a self-hosted host), propose GitLab. Otherwise (or if the user prefers), offer:

- **GitHub**: issues live in the repo's GitHub Issues (uses the `gh` CLI)
- **GitLab**: issues live in the repo's GitLab Issues (uses the [`glab`](https://gitlab.com/gitlab-org/cli) CLI)
- **Local markdown**: issues live as files under `.scratch/<feature>/` in this repo (good for solo projects or repos without a remote)
- **Other** (Jira, Linear, etc.): ask the user to describe the workflow in one paragraph; the skill will record it as freeform prose

Record the choice in `docs/agents/issue-tracker.md`. The GitHub and GitLab templates carry a "PRs as a request surface" flag, defaulted **off**. Leave it off: a user who wants external PRs in the triage queue can flip the flag in the file later.

A GitHub or GitLab tracker needs a reachable repo. When the user picks one and no `git remote` points at that host, get the repo URL from them and wire it up (`git init` if needed, `git remote add origin <url>`) before going further. Done when `gh repo view` / `glab repo view` prints the project from inside this directory; if it can't, stop and tell the user what's missing.

**Section B: Triage label vocabulary.** Skip this section entirely if the `triage` skill isn't installed (exploration told you), since an uninstalled skill needs no labels.

If it is installed, ask exactly one question:

> Do you want to keep the default triage labels? (recommended: **yes**)

The defaults are the five canonical roles, each label string equal to its name: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. On **yes**, write them as-is. Only if the user says no, usually because their tracker already uses other names (e.g. `bug:triage` for `needs-triage`), collect the overrides so `triage` applies existing labels instead of creating duplicates.

**Section C: Domain docs.** Default to **single-context** (one `GLOSSARY.md` + `docs/adr/` at the repo root). This fits almost every repo; write it without asking.

Offer **multi-context** (a root `GLOSSARY-MAP.md` pointing to per-context `GLOSSARY.md` files) only when exploration found several bounded contexts. Then confirm which layout they want.

### 3. Confirm and edit

Show the user a draft of:

- The `## Agent skills` block to add to whichever of `CLAUDE.md` / `AGENTS.md` / `CLAUDE.local.md` is being edited (see step 4 for selection rules)
- If private, the lines to add to git's local exclude file, and any labels to be created on the tracker
- The contents of `docs/agents/issue-tracker.md`, `docs/agents/domain.md`, and `docs/agents/triage-labels.md` (the last only when `triage` is installed)

Let them edit before writing.

### 4. Write

**Pick the file to edit:**

- If the setup is private, use `CLAUDE.local.md`, creating it if needed, and leave `CLAUDE.md` and `AGENTS.md` untouched. The rest of this list is for shared setups.
- If `CLAUDE.md` exists, edit it.
- Else if `AGENTS.md` exists, edit it.
- If neither exists, ask the user which one to create; don't pick for them.

Never create `AGENTS.md` when `CLAUDE.md` already exists (or vice versa); always edit the one that's already there.

If the chosen file is a symlink, edit the file it points to.

If an `## Agent skills` block already exists in the chosen file, update its contents in-place rather than appending a duplicate. Don't overwrite user edits to the surrounding sections.

The block:

```markdown
## Agent skills

### Issue tracker

[one-line summary of where issues are tracked]. See `docs/agents/issue-tracker.md`.

### Triage labels

[one-line summary of the label vocabulary]. See `docs/agents/triage-labels.md`.

### Domain docs

[one-line summary of layout: "single-context" or "multi-context"]. See `docs/agents/domain.md`.
```

On GitLab, end the `### Issue tracker` summary with: "Write merge request (MR) descriptions with the `pr` skill."

Include the `### Triage labels` sub-block, and write `docs/agents/triage-labels.md`, only when `triage` is installed and Section B ran. When it isn't, both are omitted.

When Section B ran on GitHub or GitLab, create each configured label the tracker lacks (`gh label create` / `glab label create`).

When the `wayfinder` skill is installed and the tracker is GitHub or GitLab, also create any of its labels the tracker lacks, whether or not Section B ran: `wayfinder:map`, `wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling`, `wayfinder:task`. If the `atlas` skill is installed too, add `wayfinder:atlas` and `wayfinder:feature`. Creating an issue with a label that does not exist can fail.

Labels are visible to everyone on the tracker, even when the setup is private. In a private setup, list the missing labels and create them only once the user agrees.

Then write the docs files using the seed templates in this skill folder as a starting point:

- [issue-tracker-github.md](./issue-tracker-github.md): GitHub issue tracker
- [issue-tracker-gitlab.md](./issue-tracker-gitlab.md): GitLab issue tracker
- [issue-tracker-local.md](./issue-tracker-local.md): local-markdown issue tracker
- [triage-labels.md](./triage-labels.md): label mapping (only if `triage` is installed)
- [domain.md](./domain.md): domain doc consumer rules + layout

For "other" issue trackers, write `docs/agents/issue-tracker.md` from scratch using the user's description.

**If the setup is private, exclude the files from git** before writing them. Use the repo's local exclude file, never `.gitignore`, which is itself shared. Find it with `git rev-parse --git-path info/exclude` (in a worktree it isn't under `.git/`), and append whichever of these lines apply and aren't already there:

```
/CLAUDE.local.md
/docs/agents/issue-tracker.md
/docs/agents/domain.md
/docs/agents/triage-labels.md
/.scratch/
```

Include `/.scratch/` only when the tracker is local markdown. List the files one by one, as above, rather than excluding `docs/agents/`, which may hold the team's own docs. Skip the `GLOSSARY` rename offered in step 1, since it changes shared files.

Done when `git status --short` shows none of the files you wrote.

**If switching an existing private setup to shared**, move the `## Agent skills` block into `CLAUDE.md` / `AGENTS.md` by the rules above and remove those exclude lines.

### 5. Done

Tell the user the setup is complete. Mention they can edit `docs/agents/*.md` directly later; re-running this skill is only necessary if they want to switch issue trackers, switch between shared and private, pick up a newly installed skill such as `atlas`, or restart from scratch.

If the setup is private, also tell them:

- New worktrees and fresh clones won't have it. Re-run this skill there; in a worktree it can copy the setup from the main checkout.
- Only the setup is private. Issues, labels, `GLOSSARY.md` and ADRs that other skills create are still visible to the team once published or committed.
