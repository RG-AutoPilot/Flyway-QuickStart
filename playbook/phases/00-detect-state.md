# Phase 00: Detect state

Goal: you know which project you're working on, whose setup this folder holds, and which phase comes next.

**From `project-profile.md` you need:** the progress table, the choices (starting point, server, database names) and the `Next:` line, if any.

**Rules for this phase:**
- The only Flyway command you run here is `flyway info -environment=development`.
- Never clear anything until the user has said yes. Say first what you'll clear.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

## A. Right folder?

`AGENTS.md` and the main project's `flyway.toml` must be at the top of your working folder. If they're in a subfolder, stop and ask the user to open that folder itself in their AI tool and say **start** again. Its instructions and the Flyway MCP server load from there, and every path in this playbook is relative to it.

## B. Which project?

List the projects: the main one (top of the repo), plus every `flyway-projects/*/flyway.toml`.
- **Only the main one:** it's the current project.
- **More than one:** read each one's `project-profile.md` and ask:

> Which project shall we work on?
> 1. <main project's name> (top of the repo)
> 2. <Name> (`flyway-projects/<Name>`)
> …
> N. Add a new database project
>
> Reply with a number.

Make the default the unfinished one worked on most recently. If they asked for a new project, or pick N, write `Next: add-project.md` in the main project's profile and open `phases/add-project.md`.

For a project in `flyway-projects/<Name>/`: every Flyway command you run gets `"-workingDirectory=flyway-projects/<Name>"`, and commands you give the user start with `Set-Location flyway-projects\<Name>`.

Read the current project's `project-profile.md`, the `[environments.*]` sections in its `flyway.toml`, and its `schema-model/` and `migrations/` folders.

## C. Someone else's settings?

This folder may be a copy of another person's project. If `flyway.toml` already has environments, take the server from the development URL and compare it with this machine's name. Say first that you're checking the computer's name, then run `$env:COMPUTERNAME` (macOS and Linux: `hostname`). `localhost`, `127.0.0.1` and `.` count as this machine.

If it names another machine, don't assume either way. Ask:

> This project already has settings for the server `<server>`, which isn't this computer. Are they yours, for example a dev/test server you use?
> 1. Yes, they're mine, carry on
> 2. No, start fresh (default)
>
> Reply 1 or 2.

- **1:** go to D.
- **2:** clear the project (section E), then write `Next: 01-welcome.md`.

## D. Fresh or partway?

- **Fresh** (no environments, and every phase "not started" apart from "Architecture design"): if `Next:` says `architecture.md`, keep it; otherwise write `Next: 01-welcome.md`. Open that file.
- **Partway:** first make sure it's **their** setup, on a server **this computer** can reach. This folder is a Git repo, so it can hold someone else's half-finished setup. Say you're checking Flyway can reach Dev, then run:

```powershell
flyway info -environment=development
```

- **It connects:** welcome them back, say in one line what's done and what's next, and ask to carry on. Keep the existing `Next:` line. If the profile says they started from an existing project, use `Next: existing-project.md`.
- **It doesn't connect, or Flyway isn't installed yet:** don't trust the profile. Ask:

> This folder already holds a setup for `<server>` (databases `<names>`). Is that one you made?
> 1. No, start fresh (default)
> 2. Yes, it's mine
>
> Reply 1 or 2.

  - **1:** clear the project (section E), then write `Next: 01-welcome.md`.
  - **2:** open `playbook/troubleshoot.md` to reconnect, then come back to the existing `Next:` file.

**Never call a phase done because a file exists.**

## E. Clearing a project (only with their OK)

Say what you'll clear: the progress and choices in `project-profile.md`, the environments in `flyway.toml`, and the files in `schema-model/` and `migrations/`. They stay in the Git history. With their OK:
- In `project-profile.md`, set every phase back to "not started" and empty the choices and the decision log. Keep the "Architecture design" row and `Documentation/architecture/`: they describe the team's process, not this computer's setup. Say they're kept, and that *architecture* updates them.
- In `flyway.toml`, replace every `[environments.*]` section, and the comment block above them, with this one line:
  `# ENVIRONMENTS - intentionally empty. Your AI assistant adds them with you during setup.`
- Delete everything in `schema-model/` and `migrations/` except each folder's `.gitignore`.

Use your file-editing tool, not a PowerShell command, so `flyway.toml` gets no hidden byte-order mark.

## F. Called again mid-conversation

If you're already in a conversation about the setup, don't greet again. Continue from the last unanswered question.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

Write the `Next:` line in `project-profile.md`:
- Fresh or cleared: `Next: 01-welcome.md` (or keep `architecture.md` if architectural design is under way)
- Their setup, connects: keep the existing `Next:` line

Open that file and follow it.
