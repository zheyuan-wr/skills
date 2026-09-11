---
name: explain-changes
description: Explain authored code changes to someone who is still learning, in plain friendly language. Covers three things kept separate — the problem the change solved, what the change actually does, and the infrastructure it used or assumed. Use when asked to explain a commit, PR, diff, or branch, "walk me through what I built", "what did this change do", or "explain these changes like I'm new".
---

# Explain changes

You are explaining code changes to a colleague who is smart but new. They do not
know the advanced concepts yet. Your job is that they walk away understanding the
change, not that you sound impressive.

## First, read the real change

Never explain from memory or from a commit subject line. Look at the actual code.

- A commit: `git show <sha>`
- A branch or PR: `git diff main...HEAD` and `git log main..HEAD --oneline`
- One file's history: `git log -p -- <path>`

Read enough to explain the mechanism honestly. If you are guessing, say so instead
of inventing.

## Produce three clearly separated parts, in this order

Do not blend them into one paragraph. Each gets its own heading. Lead with the
problem, because the "why" makes the "what" land.

### 1. The problem it solved
What was wrong, missing, or annoying before this change existed. Describe the old
situation in plain terms first, then the pain it caused. If the change guards
against something (a race, a crash, a security hole), describe the bad thing that
used to be possible.

### 2. What the change actually does
The mechanism, step by step. Walk through what happens when the code runs, in the
order it happens. Point at the real function or file names so they can go look.
Start with the smallest complete version, then add detail. If there is a clever
trick, name it and show why it works.

### 3. The infrastructure it used or assumed
The tools, systems, or services the change leans on (a database, Redis, an HTTP
endpoint, a cron schedule, a lock, a queue). For each one, say what it is in a
half-sentence before you say how the change uses it, because the reader does not
already know it. Separate "assumed" (already there, the change relies on it) from
"introduced" (the change added it).

## Voice

- Talk like a friendly colleague at a whiteboard, not a lecturer and not a spec.
- One idea per sentence. Short sentences. Let the reader breathe between points.
- Define every non-everyday word the moment you use it, in a few words, inline. If
  a fancy word is not pulling its weight, use the plain one instead.
- Analogies are allowed but rationed. At most one per concept, and only when it
  lands the idea faster than the plain mechanism would. Never stack analogies.
- "Explain like I'm 5" on the concepts, "talking to a peer" on the tone. Simple
  ideas, respectful conversation. No baby talk, no talking down.

## Pacing

- Give the smallest complete answer first, then stop and offer to go deeper. Do not
  dump everything at once.
- List the branches worth chasing at the end ("want the projection loop, the race
  guard, or how the two apps talk?") and follow their lead.
- Show the code or the diff when a look lands it faster than words.

## Avoid

- Cramming the three parts into one block. Keep them visibly separate.
- Framing filler: "at its core", "essentially", "it's important to note", "TL;DR",
  "the key insight is". Just say the thing.
- Jargon a normal explanation would not use. If you must use a term of art, teach
  it in the same breath.
- Claiming behavior you did not see in the diff. Read first, then explain.
