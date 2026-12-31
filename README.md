# Flyway Sandbox

Set up Flyway Enterprise guided by the AI assistant you already use (GitHub Copilot, Claude Code, Cursor, Gemini CLI, Codex, or others). You don't need any Flyway or CI/CD pipeline experience.

In about an hour, you'll have a working Flyway project and a migration script that Flyway wrote for you. Then you can try deploying changes, rolling back changes, checking for drift, or adding a CI/CD pipeline if you like.

If you already have a Flyway Enterprise project, skip the sandbox and go straight to creating a CI/CD pipeline for it. If you used the [Sample Flyway Autopilot Project guided tour in Flyway Desktop](https://documentation.red-gate.com/flyway/flyway-blog/flyway-autopilot-let-us-be-your-guide), then you can use this to create a CI/CD pipeline for it.

> **Sandbox only.** Use a server where you can create and delete databases, such as your own machine or a dev/test server, never production. The setup copies your database's structure, no data, into new databases that are used for nothing else.

## Start

1. Make sure you are signed into GitHub with your own credentials
2. On GitHub, click **Use this template** to make your own copy of the repository.  Make it private, because it will hold your server and database names. 
3. Clone your new repository to your computer. 
4. Using your AI assistant, navigate to the the folder you just cloned, the one with the `AGENTS.md` and `flyway.toml` files, not a folder above it. Otherwise the assistant can't find its instructions.
5. Type **start** in the assistant's chat, not in a terminal. (In PowerShell, `start` is a different command. If you see a `FilePath:` prompt, press Ctrl+C.) For a command-line assistant, launch it first (for example `claude`, `gemini` or `codex`), then type **start** at its prompt.
6. Answer its first question: set up a new sandbox, or go straight to a pipeline for a project you already have.

Your assistant asks one question at a time and writes the configuration. It gives you anything you need to run yourself (a SQL script and a few Flyway commands) and explains each one first. When you've run something, just reply **done**. Paste the output only if something goes wrong. Reports open in your browser by themselves. If the assistant doesn't pick up the instructions on its own, say **"Read AGENTS.md and start."**

Handy replies at any point: **done**, **where am I**, **desktop** (download Flyway Desktop, or open the project in it), **pipeline**, **new project** (add another database as its own project), **architecture** (diagrams of your delivery process today and with Flyway), **problem** and **end**.

**If your assistant asks about an MCP server called `flyway`:** it's optional. This folder registers Redgate's Flyway MCP server (preview) in `.mcp.json`, so assistants that support it, such as Claude Code and VS Code with Copilot, can call Flyway's development tools directly via the Flyway MCP. The setup doesn't need it. It only works once Flyway is installed and your databases are connected, so ignore any error from it until then.

## You'll need

- Flyway Enterprise and a Redgate ID. Your assistant can help install the Flyway command line. It can also download [Flyway Desktop](https://documentation.red-gate.com/fd/installers-172490864.html) for you and open your project in it.
- Your database, on SQL Server, Oracle, PostgreSQL or MySQL. All four are fully guided, so you don't need SQL Server if yours is on one of the others. It can be on the sandbox server already, or a backup file (`.bak`, a Data Pump dump, or a schema-only dump). No database to hand? The assistant can download a sample for you: Chinook on SQL Server and MySQL, Oracle's HR schema on Oracle, and Pagila on PostgreSQL. On SQL Server, AdventureWorks is there if you want something bigger. On any other platform, the assistant tells you what Flyway supports there.
- A sandbox server for your platform where you're an administrator. A free local install is ideal: SQL Server Developer Edition, PostgreSQL, MySQL, or Oracle Database Free.
- An AI assistant that can read this folder. If it can't run commands, it gives them to you to run.
- For the optional pipeline: nothing yet. The assistant can help you install GitHub Actions, Azure DevOps, Jenkins or GitLab on your machine, or use the tool your team already has.

## What happens

**Optional first: architectural design.** The assistant asks how database changes reach production in your organisation today, then draws it alongside a suggested flow with Flyway. You get swimlane diagrams with each pain numbered, the open questions lettered, and each Flyway step marked with the pains it fixes. You can print them to PDF or save them as images for slides. A decisions file is written alongside, for the project and pipeline to build on. Nothing connects to your databases for this.

1. **You answer a few questions:** which server, how to bring in your database (by name or from a backup file), and whether it's large or complex.
2. **You bring in your database.** On SQL Server it's one script; on Oracle, PostgreSQL and MySQL, a dump command or two as well. It makes a dataless backup of your database (structure only, no data) as the baseline, and restores it as Dev, Test and Prod. It also creates scratch databases for Flyway. On SQL Server, this follows Redgate's [Backup as Baseline guide](https://documentation.red-gate.com/flyway/learn-more-about-flyway/how-to-articles/use-a-sql-server-backup-to-baseline-a-database).
3. **The assistant connects Flyway**, captures your schema and proves Flyway can restore your baseline. This is Backup as Baseline on SQL Server, or a Data Pump dump on Oracle. Both restore through Flyway's backup provisioner, currently in preview. On PostgreSQL, MySQL and Azure SQL, Flyway writes the baseline as a script instead. You mark Test and Prod as starting from the baseline.
4. **You change Dev, and Flyway generates** the migration and its undo script. The assistant checks they rebuild Dev exactly.
5. **You try the workflows,** one at a time with the assistant guiding: a check report before deploying, a deployment to Test, catching drift and undoing a change. You run each command; the assistant explains what happened. Afterwards, it starts Flyway Desktop, downloading it for you first if needed, and shows you how to open your project in it. Or skip ahead to a pipeline and come back to the workflows later.
6. **Optional: a pipeline.** A basic one builds a report on a scratch Check database (changes, drift, code review and the SQL to run), then deploys each new migration to Test. Prod stays manual. You choose:
   - **Set it up on your machine:** the assistant sets the whole thing up for you, out of the box. It writes the pipeline, prepares the repo and walks you through installing GitHub Actions, Azure DevOps, Jenkins or GitLab.
   - **Use your team's tool:** it fits the pipeline to the tool you already have, including when the pipeline lives in a different repo from the code.

### More than one database

Each database is its own Flyway project. The first lives at the top of the repo. Say **new project** to add another: the assistant asks for a name and the platform, runs `flyway init` to create it in `flyway-projects/<Name>/`, and guides you through the same setup for it. Each project has its own settings, schema model, migrations and progress file, and its own pipeline pointed at its folder. They share the code-review rules, scripts and pipeline templates. See `flyway-projects/README.md`.

### If you already have a Flyway project

The assistant reads your project's `flyway.toml` (never your passwords) and asks which test environment the pipeline should deploy to. This works for the Sample Flyway Autopilot Project in Flyway Desktop too; give the assistant the path to its folder, which Flyway Desktop's home screen should show under **Recent projects**. If your project already has a pipeline, the assistant can add this simpler one alongside it or help with yours. If the report has no scratch database to rebuild, it helps you add one. Then it writes the pipeline into your project, with your environment names. It won't set up deployments to production.

## What the assistant does and doesn't do

- It writes the configuration (.toml) and pipeline files (.yml), and runs Flyway commands that only read Dev or rebuild the scratch Shadow database.
- It never runs deploys to Prod for you.
- It never asks for passwords or tokens. You enter those in Flyway Desktop or as pipeline secrets.
- It commits only when you agree. You run the installers, register any runner, and push your code.

Progress is saved in `Documentation/project-profile.md` (and `flyway-projects/<Name>/project-profile.md` for each further project), so you can stop and pick up later.

## What's in here

| Path | What it is |
|---|---|
| `AGENTS.md` | Instructions your AI assistant reads. `CLAUDE.md`, `GEMINI.md` and `.github/copilot-instructions.md` point to it |
| `playbook/` | The guided setup: `ROUTER.md` picks one short phase file in `phases/` at a time, so small AI models can follow it. Troubleshooting is `troubleshoot.md`, and `architecture/` holds the diagram template and guide |
| `.claude/skills/` | Thin wrappers that point AI tools with a skills feature at `playbook/` |
| `flyway.toml` | The main Flyway project's settings. Your environments are added during setup |
| `schema-model/`, `migrations/` | The main project's. Empty until the setup fills them |
| `flyway-projects/` | One folder per further database project, each made with `flyway init` |
| `Scripts/` | The create-databases scripts (SQL Server, Oracle, PostgreSQL, MySQL) and the Flyway CLI installer |
| `Rules/`, `sqlfluff.cfg`, `Filter.scpf` | Code-review rules and the comparison filter |
| `pipelines/` | Optional pipelines, one folder per tool, each with a setup guide: GitHub Actions and Azure DevOps (based on Flyway AutoPilot), Jenkins, GitLab, and a script for any other tool |
| `Documentation/` | The progress file and a Flyway reference library for your assistant. If you start with architectural design, `Documentation/architecture/` holds your diagrams (`architecture.html`, open it in a browser) and `decisions.md` |
| `reports/`, `backups/`, `drift-resolution/` | Created as you go (Flyway reports, schema-only dumps, scripts a drift check writes). Git ignores them |

## After the sandbox

For real use, build the project with your DBAs and your Redgate contact. Redgate's guides:
- [POC checklist](https://documentation.red-gate.com/fd/poc-checklist-317493040.html)
- [POC workflow](https://documentation.red-gate.com/fd/flyway-poc-worfkflow-325421946.html)
- [Flyway AutoPilot](https://documentation.red-gate.com/flyway/getting-started-with-flyway/first-steps-flyway-autopilot-a-beginners-guide)
- [Sample pipelines](https://github.com/red-gate/Flyway-Sample-Pipelines)
