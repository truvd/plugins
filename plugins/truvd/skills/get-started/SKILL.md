---
name: get-started
description: Always use this first when someone asks to set up Truvd or to test an app that has no Truvd plans yet. Installs the CLI, connects the local app, writes and runs the first tests, and shows the proof. Also for a missing CLI or local setup problems. For routine runs use run-tests.
---

# Set up Truvd

Work in the application root. Respect the requested scope. For setup alone, stop after local configuration. For “set up and test”, continue to a real application check. Never count a sample plan as app coverage.

## Connect

**Plugin 0.3.4 is made for Truvd 0.7.11 or newer.** Run `truvd --version` in the terminal, also when the Truvd tools are connected, because the two can be different copies. An older version is no reason to stop or to wait for an answer. Carry on with what is installed, and take command names from its `truvd --help`, since older versions use other names. In the final report, add one line: the installed version, the version this plugin is made for, and the install command below, which also updates. Update only if the user says yes.

Then start with `detect_project` if it is available, otherwise with `truvd project detect --help`. Check the user install directory before reinstalling. If the CLI is missing and installation is authorized, use the official installer in a normal user shell:

- macOS/Linux: `curl -fsSL https://truvd.com/install.sh | sh` (default executable `$HOME/.local/bin/truvd`).
- Windows PowerShell: `irm https://truvd.com/install.ps1 | iex` (default executable `$env:LOCALAPPDATA\Programs\truvd\truvd.exe`).

Ask for that permission plainly, and run one command at a time so that it is easy to approve. If Truvd can't be installed or run, stop here: give the one install command, and say that nothing was tested. Never write a plan that Truvd has not validated.

Use the installed absolute path if PATH has not refreshed. Verify the version. Never change global permissions. If the host cannot reconnect MCP, continue via CLI in this session. If connected tools lack `validate_plan` or setup, update the CLI with permission and reconnect. If the installed CLI lacks `truvd project detect` after that, explain the version requirement and stop.

## Find the app

1. Check the reported root against the user's workspace. For a monorepo, identify the intended package from the request and workspace scripts. If several are plausible, ask which to test. Never set up an unrelated parent project.
2. Inspect manifests, development scripts, routes, existing tests, OpenAPI files and example environment variable **names**. Identify the stack, documented start command, authentication, and local services. Do not print .env contents, copy secrets, or import environments wholesale.
3. Match ports to the actual project using server output, configuration and a known read-only route. A listening port is only a hint. Check for proxies and external dependencies. Start a reviewed local development command if in scope and safe. If the app takes another database from a variable or option, such as `DB_FILE`, start it with an empty temporary one, so that tests don't fill the developer's own data. Avoid migrations, seed scripts and production services. Ask when the target or consequences are unclear. Stop only services you started for the run.

## Configure local testing

Call `init_project` if needed, then `configure_app` with the verified browser origin in app_url and/or API origin in api_url. Use only the origins you need. CLI equivalents:

```sh
truvd project detect --json
truvd app configure --app-url http://localhost:5173 --api-url http://localhost:8080
```

Substitute the actual ports. Never assume the examples are running. If a variable is protected, remote or conflicting, leave it alone. Ask the user to configure credentials locally only when required. Prefer a public read-only flow first. Install browser support only with permission if needed.

## Test the first real workflow

- Read `get_guide`, `list_plans` and relevant plans. Follow create-tests for syntax. Reuse existing coverage.
- Write 3–5 meaningful tests, and **at least two of things the app must refuse**. Bugs hide there, and a list of passing good cases proves little. Read the handlers and try what they don't check: the same record twice, a negative or zero number, a missing field, no sign-in, someone else's record. Expect what a correct app does, also when the code shows that this one does not. Check a visible business outcome or a saved value beyond the HTTP status.
- Tests through the app's own local routes may create records. Give them new values, such as ${fake_email}, and make them repeatable: compare a count with the one before, and don't use up stock or other limited data. Avoid shell steps, external requests, direct database changes and deleting data that the test did not create, unless authorized.
- Use `create_plan` with create_only set to true. In CLI-only sessions, create new files exclusively in `truvd-plans`, for example with Python open(path, "x"). Never replace existing files. Use readable feature paths such as catalog/product-details. Use ${API_URL} or ${APP_URL}, never inline secrets. For CLI-only sessions run `truvd guide get` and see [local examples](examples.md).
- Call `validate_plan` on each path, then `run_plan` with explicit paths and local environment. CLI equivalents are `truvd plan validate <path>` and `truvd plan run <path>`. Inspect dependencies first. Never run all plans as a shortcut. If blocked, report the exact missing prerequisite and any validation completed.
- Never weaken an assertion to pass, publish results, or change application code as part of setup.

## Show the proof

Your words are not the proof, the saved run is. Keep the report short, and end it in this order:

1. What was tested, with counts. For each failure: what was expected, what came back and the file to look at.
2. Data that the tests left behind, if any, and whether the app is still running.
3. **See it yourself:** `truvd open`, run in the app's folder. It opens every step in the browser, with what was sent and what came back. Give this command each time, also when everything passed.
4. The command to run the tests again, and an offer: fix what failed, or put this result in the pull request.
