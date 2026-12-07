# GitHub Actions

`flyway.yml` is a two-job workflow based on [Flyway AutoPilot](https://github.com/red-gate/Flyway-AutoPilot-BackUp): **Check** (a report built on the Check database) then **Deploy to Test**. GitHub only runs workflows from `.github/workflows/`, so it's copied to `.github/workflows/flyway.yml`. The code must be in a GitHub repo.

## Set it up on this machine

GitHub hosts the repo; the runner (the program that runs the jobs) runs on this machine as you.

1. **A repo:** on github.com, create a new **private** repository with nothing in it (no README). Your assistant commits this project, points it at the new repo, and gives you the push command. If you made your copy of this sandbox with GitHub's **Use this template**, that repo is already its home: skip this, but make sure it's private, because it will hold your server and database names.
2. **Secrets:** in the repo, **Settings > Secrets and variables > Actions**, on the **Secrets** tab, click **New repository secret**. Use **Repository secrets**, not **Environment secrets**: both jobs need them, and only the deploy job runs in an environment. Add `FLYWAY_EMAIL`, the email you sign in to Redgate with (your Redgate ID), and `FLYWAY_TOKEN`. For the token, sign in on [Redgate's personal access token page](https://identityprovider.red-gate.com/personaltokens?returnUrl=https%3A%2F%2Fportal.red-gate.com%2Fproducts) with the account that holds your Enterprise licence, create one and copy it straight away: it's shown only once ([Redgate's guide](https://documentation.red-gate.com/flyway/flyway-cli-and-api/tutorials/tutorial-personal-access-tokens)). For a SQL login, also add `TARGET_DATABASE_USERNAME` and `TARGET_DATABASE_PASSWORD`.
3. **A runner:** **Settings > Actions > Runners > New self-hosted runner > Windows**. Run the commands GitHub shows in a PowerShell window, in a folder outside this project (GitHub suggests `C:\actions-runner`). When `config.cmd` asks questions, accept the defaults. When it asks whether to run as a service, answer **N**: a service runs as another Windows account (`NT AUTHORITY\NETWORK SERVICE` by default), which can't sign in to your databases. Then start it with `.\run.cmd` and leave that window open. It shows "Listening for Jobs" when it's ready.
4. **Run it:** **Actions > Flyway > Run workflow**. Open the run to watch it. The report is under **Artifacts**. If a step fails with "running scripts is disabled on this system", Windows is blocking PowerShell scripts: run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once in PowerShell, then **Run workflow** again.

**When it runs:** a push to `main` starts it only when it changes `migrations/` or `flyway.toml`. After any other fix, start a fresh run with **Run workflow**. **Re-run jobs** repeats the commit the failed run used, without your fix.

GitHub's guide: [Adding self-hosted runners](https://docs.github.com/en/actions/hosting-your-own-runners/managing-self-hosted-runners/adding-self-hosted-runners).

## Use your team's GitHub Actions

- **Runner:** a self-hosted Windows runner that can reach the database server, with the Flyway CLI (or set `FLYWAY_CLI_INSTALL_CHECK` to `'true'`). It must be runner version 2.327.1 or later, which `actions/checkout@v6` and `actions/upload-artifact@v6` need. If your runners use labels, change `runs-on: self-hosted` to match. With Windows sign-in, the runner's account needs access to the databases.
- **Secrets:** as above, in the repo or your organisation.
- **Pipeline file in a separate repo:** a workflow runs in the repo that holds it. Keep `flyway.yml` in the code's repo if you can. If it must live elsewhere, give each `actions/checkout` step `repository: <owner>/<code repo>` and a `token` secret that can read it. It then runs from **Run workflow**, not on pushes to the code.

## Another project in this repo

For a project in `flyway-projects/<Name>/`, copy `flyway.yml` to `.github/workflows/flyway-<Name>.yml` and change three lines: `name: Flyway <Name>`, the push `paths` to `'flyway-projects/<Name>/migrations/**', 'flyway-projects/<Name>/flyway.toml'`, and `PROJECT_PATH: 'flyway-projects/<Name>'`. It appears under **Actions** as its own workflow and uses the same secrets and runner.
