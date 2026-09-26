---
name: explain-changes
description: Explain every change on a branch to someone who is still learning, in plain language, and flag any change that costs more than it should. Covers the problem, a complete ledger of behavior, flow, side effect, addition and removal changes, how each flow runs and what each step needs, the infrastructure assumed or introduced, and a cost and complexity check. Use when asked to explain a commit, PR, diff, or branch, "walk me through what I built", "what did this change do", or "explain these changes like I'm new".
---

# Explain changes

Two jobs. Both are required every time.

**Teach**
A colleague who is smart but new should finish reading and understand what this branch does.

**Check**
Nothing should ship that quietly costs more money, more requests, or more reading than it needs to. A branch that doubles an API call, adds a round trip a simpler shape avoids, or leaves code harder to read than it found it must be called out. Missing one of those is a worse failure than explaining something clumsily.

## The skill stays in force for the next question

Invoking this skill is not always the same turn as asking the question. When it is invoked with nothing named, or with only a target and no question, ask what to explain and then apply every rule here to the answer you give next.

Everything below governs that answer: the five parts, the ledger, the labelled points, the voice. It keeps governing follow-up questions about the same branch until the subject changes or the user says to stop.

## Read the real change first

Never explain from memory or from a commit subject.

- A branch: `git diff main...HEAD --stat`, then `git diff main...HEAD`, then `git log main..HEAD --oneline`
- A commit: `git show <sha>`
- One file's history: `git log -p -- <path>`

Read every changed file, not a sample. The stat list is your checklist. A file you never opened cannot appear in the ledger, and an unopened file is how a doubled request slips through. Read the callers of anything the branch changed, because a behavior change shows up where the code is called from.

If you are guessing, say you are guessing.

## Write these parts, in this order

Each part gets its own heading. Never blend them.

### 1. The problem it solved

The old world only. What was wrong, missing, or annoying before this branch existed, and what that cost the people who hit it.

No solution here. No new file names, no new function names, no "so we added". A reader who stops after this part should understand the pain and not yet know the fix.

### 2. What changed

The ledger. Go through all five categories below and leave none out. If a category has nothing in it, write the category and "Nothing", so the reader knows it was checked rather than forgotten.

1. Behavior changes, meaning what the software now does differently from the seat of whoever uses it.
2. Flow changes, interface and logic alike: what happens in what order, which screen shows what, which branch runs when, what is now hidden or disabled.
3. Side effects: writes, outbound requests, emails and pushes, logs, cache entries, files, money spent.
4. Additions: new files, endpoints, columns, environment variables, dependencies, settings, permissions.
5. Removals: deleted files, dropped behavior, removed guards, deleted tests, retired endpoints.

Each category is its own subheading, and every entry under it is one labelled point in the shape described further down. Anything a reader could be surprised by later belongs here, the small ones included.

### 3. How each flow runs now

For every flow the branch adds or changes, walk the steps in the order they happen.

Every step names what it needs to continue: the helper function and the file it lives in, the constant and its value, the endpoint or third-party API, the table or column, the environment variable, the queue, the lock, the permission.

"It validates the payload" is not a step. "`readPosLajuWebhookBody` in `pos-laju.ts` parses the body with `posLajuWebhookBodySchema`, then compares `account_no` against the `POSLAJU_ACCOUNT_NO` environment variable" is a step.

Count the outbound calls one run makes and write the number. Same for database round trips when there is more than one.

### 4. What it assumed and what it introduced

The systems the change leans on: a database, a queue, a cron schedule, an HTTP endpoint, a lock, a cache. Say what each one is in half a sentence before saying how the change uses it, because the reader does not already know it.

Keep "assumed", meaning it was already there, apart from "introduced", meaning this branch added it.

Facts only in this part. Why the design is good belongs in part 5.

### 5. What it costs, and whether it earns it

For each thing worth weighing, give the cost, then whether a simpler shape would do the same job.

Say these out loud when you find them:

- A call that now runs twice where once would do, such as a mutation that refetches what its own answer already carried.
- An extra API, endpoint, or round trip that a different shape would not need.
- Polling or a retry added with no stop condition.
- An abstraction with one caller, such as a hook, wrapper, or interface that only one file uses.
- A new indirection that makes the call site harder to read than the code it replaced.
- A guard or test that was removed, leaving a rule nothing checks.

Each flagged item ends with a verdict. Either leave it and say why the cost is fair, or name the cheaper shape in one sentence.

If nothing is wasteful, say so plainly and name the two or three places you checked hardest.

## How to format a point

A bold label on its own line, then the description on the lines below it. No colon after the label. Never put the label and its description on the same line.

**Order tracking stops asking after delivery**
The panel used to ask PosLaju every time Staff opened it. Now it asks only while the parcel is still moving. A delivered parcel is read from the shop's own database instead.

One idea per sentence. Keep a description to about four sentences. If it needs more than that, it is two points.

## Voice

- Talk like a friendly colleague at a whiteboard, not a lecturer and not a spec.
- Short sentences. Let the reader breathe between points.
- Define every non-everyday word the moment you use it, in a few words, inline. If a fancy word is not pulling its weight, use the plain one.
- Analogies are rationed. At most one per concept, and only when it lands the idea faster than the plain mechanism would. Never stack them.
- Simple ideas, respectful tone. No baby talk, no talking down, no caveman clipping of articles and verbs.

## Pacing

The ledger in part 2 and the cost check in part 5 are complete every time. They are the point of the exercise.

Depth is what you offer rather than dump. Give the shortest honest version of each flow, then list the branches worth chasing at the end and follow the reader's lead. Show the diff when a look lands it faster than words.

## Avoid

- Solution talk in part 1, or design arguments in part 4.
- A ledger category silently missing.
- A flow step that says what happens but not what it needs to happen.
- A label and its description sharing a line, or a wall of paragraphs with no labels.
- Framing filler: "at its core", "essentially", "it's important to note", "TL;DR", "the key insight is".
- Jargon that is never taught.
- Claiming behavior you did not read in the diff.
- Softening a cost finding until it reads as praise. Give the number.
