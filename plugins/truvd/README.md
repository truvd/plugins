# Truvd

Create, run and debug tests from the project you have open. The plugin starts
`truvd mcp` over standard input and output. Install a CLI build that exposes
`validate_plan` and ensure the editor can find `truvd` on its PATH. Open the
project root containing `truvd-plans/`. For a new project, run `truvd init` there.

| Skill | Try asking |
| --- | --- |
| create-tests | Create a Truvd test for repeated payments. Validate it without running it. |
| run-tests | Run the Truvd checkout plans on local and summarize the failures. |
| debug-tests | Explain the last failed Truvd checkout run using the saved evidence. |

Review untrusted plans before execution. Plans can run shell commands, change
database records and call external services. Keep credentials in the project's
environment configuration. The plugin has no automatic execution hooks.
