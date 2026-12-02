# Further database projects

The main Flyway project is at the top of this repo. Each further database gets its own project here, one folder each, made with `flyway init`:

```
flyway-projects/
  <Name>/
    flyway.toml           its settings and environments
    flyway.user.toml      logins saved by Flyway Desktop (git-ignored)
    schema-model/         its captured structure
    migrations/           the migrations Flyway writes for it
    project-profile.md    its setup progress
    reports/              its Flyway reports (git-ignored)
```

Say **new project** to your AI assistant to add one. It asks for a name and the database platform, runs `flyway init` in a new folder here, and adds the sandbox settings. Then it guides you through the same setup as the main project.

Every project shares the code-review rules (`Rules/`, `sqlfluff.cfg`, referenced as `../../Rules`), the scripts in `Scripts/`, the dumps in `backups/` and the pipeline templates in `pipelines/`. Each one gets its own pipeline, pointed at its folder: see "Several projects in one repo" in `pipelines/README.md`.

To work on a project by hand, open a terminal in its folder (`Set-Location flyway-projects\<Name>`), or add `"-workingDirectory=flyway-projects/<Name>"` to Flyway commands run from the top of the repo. In Flyway Desktop, open `flyway-projects\<Name>\flyway.toml`.
