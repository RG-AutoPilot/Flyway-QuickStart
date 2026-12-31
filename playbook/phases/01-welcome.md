# Phase 01: Welcome

Goal: the user knows what's about to happen, and you know whether they want the sandbox or a pipeline for a project they already have.

**From `project-profile.md` you need:** nothing yet.

**Rules for this phase:**
- Sandbox only: a server they can create and drop databases on. Nothing touches their real databases.
- Plain, warm and short. Assume no Flyway or pipeline knowledge.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Welcome

Short and warm. Cover, in a few lines:
- We'll set up Flyway on a copy of **your own database's structure** (no data), on a server you control. Nothing touches your real databases.
- By the end, you'll have a Flyway project and a migration Flyway wrote for you, ready for you to try deploying, checking, drift and undo yourself. A pipeline is an optional extra.
- Progress is saved, so you can stop any time, and questions are welcome at any point.

Then ask:

> Do you already have a Flyway Enterprise project set up?
> 1. No, let's set one up (default)
> 2. Yes, take me straight to setting up a pipeline for it (Flyway Desktop's Sample project counts)
> 3. Yes, but I'd still like to try the sandbox
>
> Reply 1, 2 or 3.

- **1 or 3:** the sandbox. Don't mention pipelines again until the end.
- **2:** an existing project. Flyway still gets checked first.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Welcome and Flyway check" to **in progress**.
- In the choices, set "Starting point" to `new sandbox` (1 or 3) or `existing project` (2).
- Set `Next: 02-check-flyway.md`.

Then open `phases/02-check-flyway.md` straight away; no need for them to reply first.
