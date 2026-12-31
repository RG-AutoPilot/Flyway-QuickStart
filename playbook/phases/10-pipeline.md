# Phase 10: Pipeline (optional): readiness and choices

Goal: confirm the project works, then agree the CI/CD tool, the route, and where the code and the pipeline file live.

**From `project-profile.md` you need:** the platform, the starting point (new sandbox, or an existing project and its folder, target and report environments), and the Pipeline row.

**Rules for this phase:**
- You write and tailor the pipeline files. The user installs CI/CD tools, registers runners or agents, enters secrets and runs `git push`.
- Never ask for, show or store passwords or tokens. If someone pastes one, tell them to rotate it and don't repeat it.
- The pipeline deploys to one test environment only. Prod stays manual. If they ask for production or real customer data, stop kindly.
- One question per message, with numbered answers and the default marked. End every message with exactly what to reply.

**A project in `flyway-projects/<Name>/`:** add `"-workingDirectory=flyway-projects/<Name>"` to every Flyway command you run.

What the pipeline does: it builds a report on the **Check** database (changes, drift, code review and the SQL to run), then deploys to one downstream environment, **Test**. Prod stays manual. Code-review findings are reported but don't stop the deployment; `pipelines/README.md` says how to make them stop it, if they ask.

## A. Only for a project that works

They can say *pipeline* at any time, so check first, quietly. A pipeline built around a project that isn't ready can only fail. All of these must hold:
- `flyway.toml` has its environments, with the real server and database names (no `<…>` placeholders).
- `flyway info -environment=development` connects (for an existing project, its development environment, whatever it's called).
- Sandbox only: `project-profile.md` shows Test and Prod baselined, and `flyway info -environment=shadow` restores the baseline. If the baseline backup was never made, that restore fails with "Cannot open backup device".

If one fails, say in one line what's missing, and that the pipeline runs against it, so it comes first. Set `Next:` back to the first unfinished phase and go there.

## B. Offer

Coming from `09-workflows.md` or `existing-project.md`, they've already said yes: skip this question and go to C.

> Would you like help with a pipeline, so each new migration gets a report and is deployed to Test automatically?
> 1. Yes, on this machine. I can set the whole thing up for you, out of the box: the pipeline, the repo, and step-by-step help installing the tool (default)
> 2. Yes, with the CI/CD tool my team already uses
> 3. Not now
>
> Reply 1, 2 or 3.

**3:** set `Next: 11-wrap-up.md` and go there.

## C. Tool

**Route 1 (this machine):**

> Which shall we set up?
> 1. GitHub Actions: code on GitHub, runner on this machine (default)
> 2. Azure DevOps: a free online organisation, agent on this machine
> 3. Jenkins: everything on this machine, no online account
> 4. GitLab: GitLab.com, runner on this machine
>
> Reply 1 to 4.

**Route 2 (team's tool):**

> Which tool does your team use?
> 1. GitHub Actions
> 2. Azure DevOps
> 3. Jenkins
> 4. GitLab
> 5. Something else (name it)
>
> Reply 1 to 5.

Option 5 uses `pipelines/other/`.

## D. Where things live

The code and the pipeline are sometimes in different places, so ask about each, one per message.

**Code:** "Where will this project's code live?" Offer only the places the tool supports, with its own as the default:
- GitHub Actions: GitHub only, so don't ask.
- GitLab: GitLab only, so don't ask.
- Azure DevOps: Azure Repos or GitHub.
- Jenkins and other tools: any Git server. With Jenkins they can also keep it only on this machine, which is the default on route 1.

**Pipeline file (route 2 only):**

> Will the pipeline file live in this project's repo, or in a separate repo your team keeps pipelines in?
> 1. This project's repo (default)
> 2. A separate repo (name it)
>
> Reply 1, or 2 and its name.

The tool's README in `pipelines/<tool>/` says what changes for a separate repo.

## Finish

Do this as the last step of the phase, only once its check has passed, and before your closing message. Use your file-editing tool, then read the `Next:` line back to confirm it changed.

In `project-profile.md`, record in the Pipeline row: the tool, the route (this machine or the team's tool), and where the code and the pipeline live. Set `Next: 10-pipeline-build.md` and go there straight away.
