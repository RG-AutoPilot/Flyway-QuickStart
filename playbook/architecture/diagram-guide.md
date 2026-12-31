# Writing the architecture diagrams

For your AI assistant, during `phases/architecture.md`. `diagram-template.html` draws the pages, so you only write data. The look stays the same whichever AI tool writes it, and the file works offline in any browser.

## The file

- The first time, copy `playbook/architecture/diagram-template.html` to `Documentation/architecture/architecture.html` with your file-editing tool. Never change the template itself.
- In the copy, replace everything between `DIAGRAM DATA START` and `DIAGRAM DATA END` with your own data: the example there is only an example. Never edit the renderer below it.
- One file holds every page. A table of pains and open questions follows the pages automatically.
- If the data is wrong, a red **Checks** box lists the problems at the top of the page. The user can paste its lines to you.

## The pages

| Page | What it shows | Suggested lanes, top to bottom |
|---|---|---|
| 1. Current state (always) | How a change reaches production today, step by step, with each pain where it happens | Request and approval, Deployment, What goes wrong; Maintenance only if they raised it |
| 2. Suggested state (always) | The same path with Flyway: Flyway's steps, their tools, and the pains each step fixes | Development, Automated pipeline (boxed), Environments, Operations |
| Overviews (if they ask) | One slide per state: teams, tools and databases at a glance, with pain or value notes | Teams, Tools, Databases |

Titles: `<Org>: how database changes reach production today` and `<Org>: suggested flow with Flyway`. Subtitles are one short line. The note line says where the figures came from, for example "Figures as stated by the DBA team."

## Data format

```js
const ARCHITECTURE = {
  title: "<Org>: database delivery today and with Flyway",  // browser tab and toolbar
  organisation: "<Org>",                                     // the legend's "green outline = <Org>"
  pains: [ { n: 1, text: "<their words>", source: "As stated by the DBA lead" } ],
  questions: [ { id: "A", text: "<the question>", who: "<role that can answer>" } ],
  pages: [ { title, subtitle, note, lanes: [...], nodes: [...], edges: [...], notes: [...] } ]
};
```

**Lanes:** `{ id, label, boxed }`, drawn top to bottom in order. `boxed: true` puts a dashed frame round the lane, for example round the automated pipeline.

**Nodes:**

| Field | Values | Meaning |
|---|---|---|
| `id` | short, unique on the page | Used by edges |
| `lane`, `col`, `row` | a lane's id; `col` 0 is the leftmost; `row` within the lane, default 0 | Where it sits. Columns are spread evenly across the page |
| `span` | default 1 | Columns it covers |
| `text` | at most 5 words | The step's title |
| `sub` | at most 8 words | One line of detail |
| `shape` | `manual`, `step`, `system`, `database`, `decision` | Slanted: people do it. Rounded: automated or a system. Bold rounded: a server or VM. Cylinder: a database or environment. Diamond: a decision |
| `owner` | `flyway`, `yours` | Red outline: a Flyway step. Green outline: theirs (their tools, databases and approvals) |
| `state` | `problem`, `broken` | Pink with a red outline: where it hurts most. Dashed red: a broken path, such as a missed promotion or a hotfix in production |
| `pain` | a number or a list | Red numbered dots at the top right |
| `question` | a letter or a list | Amber lettered dots at the top left |
| `fixes` | a list of pain numbers | "Fixes 3, 5" above the box |
| `tag` | usually `"Suggested"` | Grey text above the box, for anything not yet confirmed |

**Edges:** `{ from, to, label, style, route, offset }`.
- `style`: `normal` (the main flow), `dashed` (grey: a loop back or an optional path), `broken` (dashed red: a failure or drift path) or `problem` (solid red).
- `route` is worked out for you. Set it only to fix a crossing: `over` or `under` (round the row), `side` (across first, then up or down), `elbow` or `straight`.
- `offset` moves the line sideways by that many pixels. It's useful when two arrows leave the same side of a box; two arrows between the same pair are already kept apart.

**Notes** (the yellow boxes on the right): `{ kind, title, text, refs, lane }`.
- `kind`: `pain`, `value`, `principle`, `question` or `info`. It sets the default title.
- `text`: at most 40 words.
- `refs`: pain numbers (or, for a question note, letters), shown as dots.
- `lane`: lines the note up with that lane.
- Use two to four notes a page.

## Layout that reads well

- Four to six columns a page, one row a lane, and at most about 14 boxes. If it's bigger, split it into an overview and a process page.
- Let the first lane flow left to right. The next lane can flow right to left under it, so the arrow turns down at the end, as in the example.
- Put a box straight under the one it comes from (same `col`), so the arrow drops straight down.
- Never put two boxes in the same lane, row and column.
- Align each pain note with the lane its pains are in.

## Content rules

1. **Pains:** list each pain once in `pains`, in the user's words and with their numbers. On the current-state page, put its number on the box where it happens. `source` says who said it.
2. **Open questions:** anything assumed or still unknown gets a letter, and the role that could answer it. Put the letter on the box it affects.
3. **Suggested state:** every Flyway step gets `owner: "flyway"`, and their tools, databases and approvals get `owner: "yours"`. Every box that addresses a pain lists it in `fixes`. Address every pain, or say in a note why not. Approval culture, staffing and maintenance jobs, for example, aren't Flyway's to fix: say so.
4. Anything not yet confirmed gets `tag: "Suggested"`, and anything uncertain a question letter as well.
5. **Flyway facts** come only from the building blocks below. Before putting anything else on a Flyway box, check library file 24, "what Flyway does not do". If it's not covered, make it an open question.
6. **Value notes** name the DORA metric, give their starting point as they stated it, and say to measure it in a proof of value. Never promise an outcome. Quote DORA survey figures only from a source the user gave you, and cite it.
7. **Never on a diagram:** passwords, tokens, server or instance names, connection strings, IP addresses, people's names (use roles) or data.

## Flyway building blocks

Use these labels, or close to them. The library file is where the fact is documented.

| Block | Box `text` / `sub` | What's true | Library |
|---|---|---|---|
| Source control | "Commit and open a pull request" / "Schema model and migrations in Git" | A Flyway project keeps a schema model and versioned migrations in Git | 02 |
| Generate | "Generate migration and undo" / "Flyway Desktop, or the MCP server (preview)" | Flyway compares the dev database with the schema model and writes the versioned and undo scripts. The MCP server is preview | 08, 20 |
| Code review | "Code review" / "flyway check -code" | Enterprise. Rules report findings; they stop the build only with `check.code.failOnError` | 13 |
| Change report | "Change report" / "What will change, and the SQL" | `check -changes -dryrun`, built on a scratch database Flyway can rebuild | 13 |
| Drift check | "Drift check" / "Before each deployment" | Enterprise. Compares the target with its last deployment's snapshot or a rebuilt build database. It stops the pipeline only with `check.failOnDrift` | 11, 14 |
| Deploy | "Deploy to <environment>" / "Same scripts, same order" | `migrate` runs pending migrations in order and records them in each target's schema history table | 02, 11 |
| Snapshot | "Snapshot after deploying" / "A record of what was deployed" | `migrate.saveSnapshot` saves the deployed structure in the target | 14 |
| Undo | "Undo" / "Undo script written with the change" | Enterprise. Suits test environments; in production the usual fix is a new migration | 11, 14 |
| Baseline | "Baseline from a backup" / "Backup as Baseline (preview provisioner)" | On SQL Server, a dataless backup is the starting point; a baseline script elsewhere | 07 |
| Approval | "Approval" / "Reads the check report first", `owner: "yours"` | The CI/CD tool does this, not Flyway. On GitHub, required reviewers in a private repo need GitHub Enterprise | 11, 28 |
| Ticket link | "Ticket key in the commit" | Flyway has no Jira or ServiceNow connector; the ticket key in commits and pull requests makes the link | 30 |
| Hand-off | "Hand-off to operations" / "Commit, report, ticket, rollback plan" | The package operations get for every production change | 28 |
| Insights | "Flyway Insights (preview)" / "Deployment history and DORA metrics" | Redgate-hosted, public preview; it sends deployment results to Redgate | 18 |
| Secrets | "Secrets" / "CI/CD secrets or a vault", `owner: "yours"` | Never in files; the pipeline passes them in | 10 |
| Replicas | "Replicas" / "Follow the primary", `owner: "yours"` | Flyway deploys to the database each environment names. How changes reach replicas depends on their replication, so add an open question | — |
| Maintenance jobs | `owner: "yours"`, `tag: "Suggested"` | Not a Flyway feature. Leave them in their own scheduler, or make any Flyway role an open question | 24 |

## Before you show it

- Every `id` is unique, every `lane` exists, and no two boxes share a lane, row and column.
- Every pain is on the current-state page, and every pain is fixed on the suggested page or explained in a note.
- Every question letter is both listed and placed.
- There are no invented numbers, and preview features are labelled (the MCP server, the backup provisioner and Insights).
- There are no names, servers or secrets.
- Open it for them, and ask whether a red Checks box appears.
