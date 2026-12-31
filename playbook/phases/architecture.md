# Phase: Architectural design (optional)

Goal: with the user, map how database changes reach production today and how they could with Flyway, as diagrams they can share. Record the decisions, so the project and pipeline can build on them.

**From `project-profile.md` you need:** the `Next:` line, the choices already made (platform, server kind, pipeline) and the "Architecture design" row. Architecture covers the whole team, so it always uses the main project's profile (`Documentation/project-profile.md`), whichever project is current.

**Rules for this phase:**
- It's a picture, not a deployment. Describing their real production process is fine: nothing here connects to a database. Never ask for server names, connection strings, logins, people's names or data. Generic labels are enough, such as "Production primary" or "about 40 SQL Server instances". Use roles, such as "DBA lead", not names.
- Numbers only as the user states them. Never estimate or invent one. You may name DORA's delivery metrics (lead time for changes, deployment frequency, change failure rate, recovery time) to frame value. Quote DORA survey figures only from a source the user gives you, and cite it.
- Flyway facts only from the building blocks in `playbook/architecture/diagram-guide.md` and the library. Label preview features. Anything you're unsure of goes on the open-questions list, not on a diagram as fact.
- One question per message. A typed answer is fine for most of these. Accept notes pasted in bulk, and skip whatever they already answer.
- The sandbox still starts small: one database, Dev, Test and Prod (rule 8). The suggested state is the destination, not what you build now.
- Two files, in `Documentation/architecture/`: `architecture.html` (the diagrams) and `decisions.md`. Say before you write them, and never edit the templates in `playbook/architecture/`.

## A. Before you start

- **Resuming?** If `Next:` already says `architecture.md`, carry on from the last unanswered question. The phase to return to is in the "Architecture design" row's note.
- **Otherwise,** note the current `Next:` line: that's where you return at the end. Coming from the welcome, it's `01-welcome.md`. Set the "Architecture design" row to **in progress** with the note `return to <that file>`, then set `Next: architecture.md`, so a break picks up here.
- If `Documentation/architecture/` already exists, read both files and ask:

> You've mapped your architecture before. What shall we do?
> 1. Update it (default)
> 2. Start again (the old version stays in Git's history)
>
> Reply 1 or 2.

- Read library file 28 (`Documentation/FlywayAIDump/28 - workflow architect - designing dev to PR to operations to pipeline for each team.txt`), sections 1 to 4 and 13. It gives the design order, the operations hand-off and how to present options.

## B. Where to start

Say in one line what this is: "We'll draw how a database change reaches production today, then how it could with Flyway. You get diagrams you can print or put in slides, and a list of decisions." Then ask:

> Shall we talk it through, or start from notes?
> 1. Talk it through: I'll ask a few short questions (default)
> 2. I'll paste notes, such as meeting notes, a process description or a ticket template
>
> Reply 1 or 2.

For 2: read the notes, say in two or three lines what you understood, then ask only what's still missing from C.

## C. Questions (one per message; skip anything already answered)

1. **Name:** "What name should the diagrams use for your organisation or team? For example your company's name, or *Our team*."
2. **Databases:** "Which databases are in scope, and roughly how many? For example *SQL Server, about 40 instances*. Where do they run: your own servers, a cloud, managed services?"
3. **Environments:** "Which environments does a change pass through on its way to production? For example *Dev, Test, UAT, Production*, plus any replicas." Default: Dev, Test, Production.
4. **People:** "Who writes database changes, in how many teams, and with which tools? Do any use AI assistants?"
5. **Request and approval:** "How is a change requested and approved today? For example a Jira or ServiceNow ticket, who signs it off, and roughly how long that takes."
6. **Deployment:** "Who deploys a change, and how? For example a DBA runs scripts by hand, or a release tool does. And how is a change rolled back?"
7. **Source control and pipelines:** "Is database code in source control today, and which CI/CD tool do your teams use, if any? GitHub Actions, Azure DevOps, Jenkins, GitLab, another, or none."
8. **Pains:** "What hurts most today? For example failed changes, rework, outages, changes made straight in production, slow approvals, missing rollbacks or audit findings. Give any numbers you know; I won't guess any."
9. **Constraints:** "Anything the design must respect? For example a change board, audit rules, separation of duties, a secrets manager, or networks a pipeline can't reach." Default: none known.
10. **Priority:**

> Which matters most to improve first?
> 1. Speed: changes reach production sooner (default)
> 2. Fewer failed or reworked changes
> 3. Faster recovery when a change goes wrong
> 4. Audit and control
>
> Reply with a number.

If they mention other regular database work, such as maintenance jobs, ask one follow-up about it. Otherwise don't.

## D. The current state

1. Number the pains (1, 2, 3 …) in the order they came up, in their words. Give a letter (A, B, C …) to everything you assumed or don't know yet, with who could answer it.
2. Say: "I'll draw how changes reach production today in `Documentation/architecture/architecture.html`. It opens in your browser." Then open `playbook/architecture/diagram-guide.md` and follow it: copy the template, and write page 1, the current state.
3. Open it for them: `Invoke-Item Documentation/architecture/architecture.html` (macOS `open`, Linux `xdg-open`).
4. Ask:

> Does that match how it works today?
> 1. Yes (default)
> 2. Change something (tell me what)
> 3. There's a red Checks box at the top (paste its lines)
>
> Reply 1, 2 or 3.

Fix and reopen until it's a yes.

## E. The suggested state

1. Pick the reference design in library file 28 (sections 5 to 10) that fits their answers. If two fit, present both, never more than three. For each, say what it fits, what it costs and how it fails, then recommend one and say why (file 28, section 13). Ask which they prefer.
2. Add page 2, the suggested state, as the guide says. Each Flyway step lists the pains it fixes. Every pain is addressed, or a note says honestly why not: some aren't Flyway's to fix.
3. Open it again and ask the same question as in D.
4. Then offer one-page overviews for slides:

> Would you like a one-page overview of each state as well, showing teams, tools and databases at a glance?
> 1. No, two pages are enough (default)
> 2. Yes
>
> Reply 1 or 2.

## F. Decisions

Say: "I'll write the decisions to `Documentation/architecture/decisions.md`, so the project and pipeline setup can build on them." Copy `playbook/architecture/decisions-template.md` there and fill it in:
- Mark each decision **decided**, or **to confirm** with its open question's letter.
- Fill in "What the sandbox tries first" with one database, Dev, Test and Prod, and the pipeline tool they named.
- Keep the open questions the same as on the diagrams. When one is answered later, update both files.

Tell them in two or three lines what's in it.

## Finish

Do this as the last step of the phase, only once they've confirmed both pages. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md` (the main project's):
- Set `Next:` back to the file in the "Architecture design" row's note (`return to …`).
- Then set that row to **done**, with the note `Documentation/architecture/`.
- Add a decision-log line: `<date> - architecture: <the suggested design in a few words> - <why>`.

Then tell them:
- **Sharing:** in the page, **Print or save as PDF** makes a PDF. **Save SVG** and **Save PNG** above each page give images for slides.
- **Committing:** the files are in their repo, and get committed with the project when they agree.

Then carry on with the `Next:` file. From the welcome, that's its project question, without greeting them again.
