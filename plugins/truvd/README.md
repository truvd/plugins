# Truvd

Open your app’s root folder. The setup skill checks for the local CLI and can install it with permission. If the editor cannot load the plugin, install Truvd first and restart it. The latest CLI supports automated setup.

Claude Code: `/plugin install truvd --marketplace truvd/plugins`

| Skill | Try asking |
| --- | --- |
| get-started | Set up Truvd and test my app locally. |
| create-tests | Create a Truvd test for repeated payments. Validate it without running it. |
| run-tests | Run the Truvd checkout plans on local and summarize the failures. |
| setup-github-actions | Set up Truvd to run my tests on every pull request. |
| debug-tests | Explain the last failed Truvd checkout run using the saved evidence. |

Review untrusted plans before execution. Plans can run shell commands, change
database records and call external services. Keep credentials in the project's
environment configuration. The plugin has no automatic execution hooks.
