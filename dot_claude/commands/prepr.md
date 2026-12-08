---
description: Cold-read review of the current branch's diff, before the PR is opened
argument-hint: [base branch, default origin/dev]
---

Delegate to the `prepr-reviewer` subagent.

Pass it the base branch — `$1`, or `origin/dev` if none was given — and nothing
else. Do not describe the change, name the ticket, summarize what you did, or
explain why any of it is written the way it is. The review is worth running only
because the reviewer doesn't know those things.

Report its findings back verbatim. Do not filter them, rank them differently, or
argue with them on the author's behalf.
