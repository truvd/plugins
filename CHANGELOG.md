# Changelog

## 0.3.4

- Say in the descriptions how Truvd helps developers build faster with proof.

## 0.3.3

- Each plugin version names the Truvd version it is made for, now 0.7.11 or newer. With an older one the agent carries on, uses its command names and suggests the update at the end.

## 0.3.2

- Describe local verification in the marketplace listings and suggest a first prompt for reviewing changes.
- Add GitHub installation commands, a worked signup example and links to documentation and support.

## 0.3.1

- End every setup and run with `truvd open`, which shows what each step sent and got.
- Test things the app must refuse, and not only what should work.
- Use an empty temporary database when the app allows it, and write tests that can run again.
- Stop with the install command when Truvd is missing, and write no plan that was not validated.

## 0.3.0

- Added setup-github-actions to configure Truvd checks on pull requests.

## 0.2.0

- Result history now uses `list_results` and its `results` field. Update the CLI and plugin together.
- Added get-started for local project discovery, configuration and first app tests.

## 0.1.0

- Added shared skills for creating, running and diagnosing Truvd test plans.
- Added Codex, Claude Code, Cursor and Antigravity plugin manifests.
- Added package checks and integration tests against the local Truvd MCP server.
