# Pipelines

Optional. Your AI assistant offers to set one up with you once the sandbox works. Every pipeline here does the same two things, for one downstream environment, **Test**:

1. **Check:** a report built on the scratch **Check** database. It shows what will change, any drift on Test, code-review findings and the exact SQL that would run.
2. **Deploy:** applies the pending migrations to Test, and saves a snapshot so the next run can spot drift.

Prod stays a manual step in the sandbox.

| Folder | Tool | Based on | Where the pipeline file must be |
|---|---|---|---|
| `github-actions/` | GitHub Actions | [Flyway AutoPilot](https://github.com/red-gate/Flyway-AutoPilot-BackUp) | Copied to `.github/workflows/flyway.yml`, because GitHub only runs workflows from there |
| `azure-devops/` | Azure DevOps | [Flyway AutoPilot](https://github.com/red-gate/Flyway-AutoPilot-BackUp) | Stays here. A new pipeline points at it |
| `jenkins/` | Jenkins | the simplest pipeline | Stays here. The job's **Script Path** points at it |
| `gitlab/` | GitLab CI/CD | the simplest pipeline | Stays here. The project's **CI/CD configuration file** points at it |
| `other/` | Anything else: TeamCity, Octopus Deploy, Bamboo, Bitbucket Pipelines, Harness and so on | the simplest pipeline | A PowerShell script any tool can run as one step |

Each folder's `README.md` covers two routes: setting the tool up on this machine, or using the tool your team already has.

## What every pipeline needs

- **A runner or agent:** a Windows machine with the Flyway CLI that can reach your database server. Cloud-hosted runners can't usually reach a server on your network. Running it as yourself, in a terminal window, means Windows sign-in works as it does for you. Installed as a service, it runs as another Windows account, which can't sign in to your databases until it's given access.
- **Secrets:** `FLYWAY_EMAIL` and `FLYWAY_TOKEN`, the email you sign in to Redgate with (your Redgate ID) and a personal access token from that same account, created on [Redgate's token page](https://identityprovider.red-gate.com/personaltokens?returnUrl=https%3A%2F%2Fportal.red-gate.com%2Fproducts) with the account that holds your Enterprise licence ([guide](https://documentation.red-gate.com/flyway/flyway-cli-and-api/tutorials/tutorial-personal-access-tokens)). For a SQL or database login, also `TARGET_DATABASE_USERNAME` and `TARGET_DATABASE_PASSWORD`. These are used for Test and Check. Never put them in a file.
- **The connections** come from the project's `flyway.toml`, so there's nothing else to fill in. If your project's environments have other names, swap `Test` and `Check` in the pipeline file for yours.

**Code review reports; it doesn't block.** Errors from the code-review rules show in the report, but the deployment to Test still runs, because `check.code.failOnError` defaults to `false`. To make them stop it, add `"-check.code.failOnError=true"` to the `flyway check` command in the pipeline file. A failed check skips the deployment in every pipeline here.

## Several projects in one repo

The main project is at the top of the repo; each further one is in `flyway-projects/<Name>/` (see `flyway-projects/README.md`). Every project gets its own pipeline, pointed at its folder by one setting, `PROJECT_PATH` (`.` for the main project, `flyway-projects/<Name>` for the others). Each pipeline runs Flyway with `-workingDirectory` set to it, so it reads that project's `flyway.toml` and writes its report into that project's `reports/`. Each also runs only when that folder's `migrations/` or `flyway.toml` changes (Jenkins runs on any new commit). After any other fix, start it by hand from the tool's run button, which uses the latest commit. Rerunning a failed run repeats its old commit, without the fix.

| Tool | The main project | A project in `flyway-projects/<Name>/` |
|---|---|---|
| GitHub Actions | `.github/workflows/flyway.yml` | A copy at `.github/workflows/flyway-<Name>.yml`, with `name`, `paths` and `PROJECT_PATH` set |
| Azure DevOps | `pipelines/azure-devops/flyway-pipeline.yml`, in place | A copy at `flyway-projects/<Name>/flyway-pipeline.yml`, with `name`, `trigger` paths and `PROJECT_PATH` set, plus a new pipeline in Azure DevOps pointing at it |
| Jenkins | `pipelines/jenkins/Jenkinsfile`, in place | A copy at `flyway-projects/<Name>/Jenkinsfile` with `PROJECT_PATH` set, plus a new Jenkins job whose **Script Path** points at it |
| GitLab | `pipelines/gitlab/flyway.gitlab-ci.yml` | GitLab runs one configuration file per GitLab project, so the configuration file becomes `pipelines/gitlab/projects.gitlab-ci.yml`, with one job per project that starts `flyway.gitlab-ci.yml` for it |
| Anything else | `pipelines/other/flyway-pipeline.ps1` | The same script, run with `-ProjectPath flyway-projects/<Name>`, in a pipeline of its own |

The secrets are shared, so the pipelines for all the projects use the same `FLYWAY_EMAIL` and `FLYWAY_TOKEN`. If the projects use different database logins, give each pipeline its own login secrets.

Platform notes:
- **Oracle:** remove `-code` from the check command, and add `FLYWAY_CHECK_CONNECT` as a secret (see `.claude/skills/flyway-setup/oracle.md`).
- **PostgreSQL and MySQL:** use the login secrets.
- **Linux or macOS runners:** the same Flyway commands work in bash. AutoPilot has Linux versions.

More examples: [Flyway AutoPilot](https://documentation.red-gate.com/flyway/getting-started-with-flyway/first-steps-flyway-autopilot-a-beginners-guide) and [Redgate's sample pipelines](https://github.com/red-gate/Flyway-Sample-Pipelines).
