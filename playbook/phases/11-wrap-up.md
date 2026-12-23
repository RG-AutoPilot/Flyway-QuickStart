# Phase 11: Wrap-up

Goal: the user knows what they have, that it was a sandbox, and what they could do next.

**From `project-profile.md` you need:** every row of Progress, and the Pipeline row.

**Rules for this phase:**
- Plain, warm and short: a few lines, no headings.
- Never call the sandbox finished before this phase.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Congratulate and summarise

Congratulate them. Summarise what they have in a few lines, only what the profile shows is done:
- a Flyway project on their own database's structure
- a baseline (backup, dump or script)
- the migrations Flyway wrote
- the workflows they tested
- the pipeline, if they set one up

If they set up a runner or agent on this machine, remind them it runs only while its window is open, and they start it again with the same command.

## B. It was a sandbox

Remind them kindly: this was a sandbox. For real use, they build the project with their DBAs and their Redgate SE, taking the baseline from their real production structure. Redgate's guides: the POC checklist (https://documentation.red-gate.com/fd/poc-checklist-317493040.html) and Flyway AutoPilot (https://documentation.red-gate.com/flyway/getting-started-with-flyway/first-steps-flyway-autopilot-a-beginners-guide).

## C. Follow-ups

Ask:

> Anything else you'd like to try?
> 1. That's all for now (default)
> 2. Another change in Dev, and its migration
> 3. A filter, to leave objects out
> 4. Reference data tables
> 5. A QA stage
> 6. The pipeline (if they skipped it)
> 7. Another database, as its own project in this repo
>
> Reply a number, or say **new project**.

- **2:** set `Next: 08-first-migration.md`.
- **6:** set `Next: 10-pipeline.md`.
- **7:** set `Next: add-project.md`.
- **3, 4, 5:** use the library in `Documentation/FlywayAIDump/` (file 00's routing table) and Redgate's docs; never invent a key or command.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Set "Wrap-up" to **done**.
- Add a decision-log line: `YYYY-MM-DD - sandbox finished - <one line on what they have>`.
- For 1, leave `Next: 11-wrap-up.md`, so *where am I* brings them back here.
