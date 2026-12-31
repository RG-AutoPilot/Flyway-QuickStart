# Architecture decisions: <Org>

Written with your AI assistant during architectural design. The diagrams are in `architecture.html` in this folder: open it in a browser. Pain numbers and question letters match the diagrams. Never put passwords, tokens, server names or data here: this file is committed to Git.

## Summary

- **Today:** <one or two lines: how a change reaches production now>
- **Suggested:** <one or two lines, naming the reference design from library file 28>
- **What the sandbox tries first:** one <platform> database, with Dev, Test and Prod and a basic pipeline in <tool>. The rest comes once that first end-to-end run works.

## Decisions

| Area | Decision | Why (pains it addresses) | Status |
|---|---|---|---|
| Databases in scope | | | |
| Environments, in order | | | |
| Flyway projects | One project per database | | |
| Baseline | | | |
| Where scripts get made | | | |
| Development databases | Dedicated or shared | | |
| Branching | | | |
| Source control | | | |
| Pipeline tool and runners | | | |
| Code review | Report only, or stop on errors | | |
| Drift | Checked before each deployment; report or stop | | |
| Approvals | | | |
| Rollback | Undo in test; a new migration in production | | |
| Ticket link | | | |
| Secrets | | | |
| Hand-off to operations | | | |

Status is `decided`, or `to confirm (A)` with the open question's letter.

## Open questions

| Letter | Question | Who can answer | Answer |
|---|---|---|---|

## Decision log

Format: `YYYY-MM-DD - decision - why`

- (none yet)
