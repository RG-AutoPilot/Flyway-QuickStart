<#
  Flyway sandbox pipeline for any CI/CD tool. The simplest version:
    1. Check:  a report built on the Check database: changes, drift on Test, code review, SQL to run.
    2. Deploy: applies pending migrations to Test and saves a snapshot for the next drift check.
  Set up: pipelines/other/README.md. Test and Check are environment names in the project's flyway.toml.

  Run it from the top of the repo as one step:
    powershell -ExecutionPolicy Bypass -File pipelines/other/flyway-pipeline.ps1
  For a project in projects/<Name>/, add the project's folder (one pipeline per project):
    powershell -ExecutionPolicy Bypass -File pipelines/other/flyway-pipeline.ps1 -ProjectPath projects/<Name>
  Environment variables, from your tool's secrets:
    FLYWAY_EMAIL, FLYWAY_TOKEN    your Redgate account email and a personal access token
    TARGET_DATABASE_USERNAME, TARGET_DATABASE_PASSWORD    only for a SQL or database login
  Publish the project's reports folder (<ProjectPath>/reports) as an artifact. Stops at the first failure.
#>

param(
  # The folder holding the project's flyway.toml, from the top of the repo
  [string]$ProjectPath = '.'
)

flyway auth -IAgreeToTheEula "-email=$env:FLYWAY_EMAIL" "-token=$env:FLYWAY_TOKEN"
if ($LASTEXITCODE) { exit $LASTEXITCODE }

# -workingDirectory makes Flyway read the project, and write the report into its reports/ folder.
Write-Host "--- Check: report built on the Check database ($ProjectPath) ---"
flyway check "-workingDirectory=$ProjectPath" -dryrun -changes -drift -code -environment=Test "-user=$env:TARGET_DATABASE_USERNAME" "-password=$env:TARGET_DATABASE_PASSWORD" "-check.buildEnvironment=Check" "-environments.Check.user=$env:TARGET_DATABASE_USERNAME" "-environments.Check.password=$env:TARGET_DATABASE_PASSWORD" "-reportFilename=reports/Test-check.html"
if ($LASTEXITCODE) { exit $LASTEXITCODE }

Write-Host "--- Deploy to Test ($ProjectPath) ---"
flyway info migrate info "-workingDirectory=$ProjectPath" -environment=Test "-user=$env:TARGET_DATABASE_USERNAME" "-password=$env:TARGET_DATABASE_PASSWORD" "-migrate.saveSnapshot=true"
exit $LASTEXITCODE
