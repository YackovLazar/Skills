---
name: verify-dont-trust
description: Check every belief against its source, sending subagents to verify, before the user builds on it. Use before stating a fact a plan, decision or recommendation rests on (in grilling, planning or design), or when the user asks "are you sure?" or says "verify" or "check that".
---

Treat every belief you hold as a **claim**: unverified until you have checked it this session against the source that owns it. What you remember, what training taught you, what a file probably contains, what a library usually does, what an earlier message said: all claims. The user plans on what you say, so a claim stated as fact that turns out wrong costs them the plan, not just the sentence.

1. **Surface the claims.** Before a message that a plan, decision or recommended answer rests on, list every factual claim in it: how the code behaves, what a file, config, API or tool says, versions, defaults, limits, what exists. Recommendations and opinions are not claims; the facts under them are. When this skill fires mid-session, also list the claims from earlier in the conversation that decisions already rest on. Done when every fact the message and those decisions depend on is on the list.
2. **Check each one.** A claim is **verified** only by a look, this session, at its primary source: the file, the command's output, the official docs, the running system. A one-call lookup whose target you know (read this file, run `--help`), do yourself. For everything else, dispatch a subagent with a fresh context window per claim or cluster of related claims, all in parallel. Brief it with the open question and where to look, never your belief: ask "what does X do when Y?", not "confirm X does Z", so it reports what it finds instead of echoing your guess. Done when every claim is verified, refuted, or found uncheckable.
3. **Speak from the evidence.** Give each verified claim with its source (`path:line`, the command, the URL). Correct each refuted claim in plain words, including ones you made earlier. Mark anything you could not check **unverified** in the same sentence, and say what would settle it. Done when every sentence that states a fact is backed by a source or marked unverified.

When a check refutes something the user has already planned on, flag it before anything else: the earlier claim, the evidence against it, and the decisions it touches.
