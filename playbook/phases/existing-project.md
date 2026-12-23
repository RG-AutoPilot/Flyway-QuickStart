# Existing project: go straight to a pipeline

Goal: someone who already has a Flyway Enterprise project gets a pipeline for it. You read their settings, agree a test target and a report database, then hand over to the pipeline phase.

**From `project-profile.md` you need:** nothing yet. You fill in the starting point here.

**Rules for this file:**
- Read their `flyway.toml` only, never `flyway.user.toml`. Change nothing until they agree.
- The pipeline deploys to a test environment only. If they pick production, or one with real customer data, stop kindly.
- Never repeat a password. If their file holds one, suggest moving it to a secret.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

Say in one line: "Great, we'll set up a pipeline for your project. I'll only read its settings, and change nothing until you agree."

## A. Where it is

> What's the full path of the folder that contains your project's `flyway.toml`? If it's only in a remote repo, clone it first.
>
> Reply with the path.

For Flyway Desktop's **Sample project** (Flyway AutoPilot, which Desktop sets up for you), add: "Flyway Desktop's home screen shows it under **Recent projects**." From here on, you may also work in that folder.

## B. Read it

Read its `flyway.toml`. Note:
- the database platform
- the environment names, and which ones have a `provisioner`
- whether the URLs use Windows sign-in (`integratedSecurity=true`) or need a login
- any pipeline files it already has, such as `.github/workflows/` or an `AzureDevOps/` folder. Flyway AutoPilot projects, such as the Sample project, usually come with their own.

Summarise in two or three plain lines. The check report and drift need Flyway Enterprise.

**Not a working project yet?** If its `flyway.toml` has no environments (this sandbox's own folder before setup, for example), there's nothing to build a pipeline for yet. Say so in one line and offer the sandbox setup instead: set `Next: 03-platform.md`. Otherwise, check it connects:

```powershell
flyway info "-workingDirectory=<folder>" -environment=<its development environment>
```

If it doesn't connect, open `playbook/troubleshoot.md` and sort that out first.

**It has a pipeline for their tool already?** Once you know the tool (in `10-pipeline.md`), ask:

> Your project already has a `<tool>` pipeline, `<file>`.
> 1. Add this sandbox's simpler one alongside it: a report, then a deployment to one test environment (default)
> 2. Help me with mine instead
>
> Reply 1 or 2.

For 2, use its own comments and Redgate's guides, and this repo's `pipelines/<tool>/README.md` for the runner and secrets; don't rewrite it. On GitHub, every file in `.github/workflows/` is a workflow, so check whether theirs also starts on pushes; if it does, say both will run.

## C. Where to deploy

> Which environment should the pipeline deploy to?
> 1. <a test environment> (default)
> 2. <another of their environments>
> …
>
> Reply with a number.

List their environments, numbered, with a test one as the default. It must be a test environment.

## D. The report's scratch database

The change report needs an environment Flyway can rebuild (one with a `provisioner`), other than development and shadow, which belong to the developers. If they have one, offer it as the default. Otherwise ask:

> The report needs an empty scratch database Flyway can rebuild.
> 1. I'll add a Check environment: you create an empty database, and I add it to `flyway.toml`, set up like your shadow (default)
> 2. Leave out the change report; you still get drift, code review and the SQL to run
>
> Reply 1 or 2.

- **1:** they create the empty database on the target's server; give them the one-line `CREATE DATABASE`. When they say *done*, and once they agree to the change, add `[environments.Check]` with its URL and the same `provisioner` and resolver block as their shadow.
- **2:** note it in the profile: the pipeline file will leave out `-changes`, `"-check.buildEnvironment=Check"` and the Check login arguments.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`:
- Record the starting point: "existing project" with its folder, the target environment and the report environment (or "none").
- Set `Next: 10-pipeline.md`. They've already said yes, so it starts at the tool question without *Not now*.
