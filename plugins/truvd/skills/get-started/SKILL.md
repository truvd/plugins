---
name: get-started
description: Set up Truvd in a new or existing app, connect a local web app or API, and optionally create and run the first tests. Use for initial onboarding, missing CLI or local setup problems. For routine runs use run-tests.
---

# Set up Truvd

Work in the application root. Respect the requested scope. For setup alone, stop after local configuration. For “set up and test”, continue to a real application check. Never count a sample plan as app coverage.

## Connect

If `detect_project` is available, start there. Otherwise check `truvd --version` and `truvd project detect --help`. Check the user install directory before reinstalling. If the CLI is missing and installation is authorized, use the official installer in a normal user shell:

- macOS/Linux: `curl -fsSL https://truvd.com/install.sh | sh` (default executable `$HOME/.local/bin/truvd`).
- Windows PowerShell: `irm https://truvd.com/install.ps1 | iex` (default executable `$env:LOCALAPPDATA\Programs\truvd\truvd.exe`).

Use the installed absolute path if PATH has not refreshed. Verify the version. Never change global permissions. If the host cannot reconnect MCP, continue via CLI in this session. If connected tools lack `validate_plan` or setup, update the CLI with permission and reconnect. If the installed CLI lacks `truvd project detect` after that, explain the version requirement and stop.

## Find the app

1. Check the reported root against the user's workspace. For a monorepo, identify the intended package from the request and workspace scripts. If several are plausible, ask which to test. Never set up an unrelated parent project.
2. Inspect manifests, development scripts, routes, existing tests, OpenAPI files and example environment variable **names**. Identify the stack, documented start command, authentication, and local services. Do not print .env contents, copy secrets, or import environments wholesale.
3. Match ports to the actual project using server output, configuration and a known read-only route. A listening port is only a hint. Check for proxies and external dependencies. Start a reviewed local development command if in scope and safe. Avoid migrations, seed scripts and production services. Ask when the target or consequences are unclear. Stop only services you started for the run.

## Configure local testing

Call `init_project` if needed, then `configure_app` with the verified browser origin in app_url and/or API origin in api_url. Use only the origins you need. CLI equivalents:

```sh
truvd project detect --json
truvd app configure --app-url http://localhost:5173 --api-url http://localhost:8080
```

Substitute the actual ports. Never assume the examples are running. If a variable is protected, remote or conflicting, leave it alone. Ask the user to configure credentials locally only when required. Prefer a public read-only flow first. Install browser support only with permission if needed.

## Test the first real workflow

- Read `get_guide`, `list_plans` and relevant plans. Follow create-tests for syntax. Reuse existing coverage. Target 3–5 meaningful checks if supported by the app, starting with one safe path and a boundary case. Derive expected behavior from the contract. Check a visible business outcome or response field beyond HTTP status.
- Use `create_plan` with create_only set to true. In CLI-only sessions, create new files exclusively, for example with Python open(path, "x"). Never replace existing files. Use readable feature paths such as catalog/product-details. Use ${API_URL} or ${APP_URL}, never inline secrets. For CLI-only sessions run `truvd guide get` and see [local examples](examples.md).
- Call `validate_plan` on each path, then `run_plan` with explicit paths and local environment. CLI equivalents are `truvd plan validate <path>` and `truvd plan run <path>`. Inspect dependencies first. Avoid shell steps, writes, external requests, and database changes unless separately authorized and isolated. Never run all plans as a shortcut. If blocked, report the exact missing prerequisite and any validation completed.
- Report what ran, counts, first failure, evidence location and one rerun command. Never weaken an assertion to pass, publish results, or change application code as part of setup.
