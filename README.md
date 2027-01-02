# Truvd for coding agents

Build faster, on your own or with AI. Verify your code in minutes, not by hand, and see the proof.

Ask **Claude Code, Cursor, Codex or Google Antigravity** to try your change in your real app, then open the run to see what passed, what failed and what never ran.

> Test my latest change locally with Truvd. Show what passed, failed or went untested.

For example, signup may work once and fail when someone submits the same email twice. Inspect both responses and check whether the database saved a duplicate. [Walk through the example](https://truvd.com/guides/verify-ai-code/).

## Install from GitHub

Use the [latest Truvd CLI](https://truvd.com/docs/install/). Choose one client. The plugin includes the local MCP connection.

**Claude Code**

```sh
claude plugin install truvd --marketplace truvd/plugins
```

**Codex**

```sh
codex plugin marketplace add truvd/plugins
codex plugin add truvd@truvd
```

**Cursor**

[Download the plugin ZIP](https://github.com/truvd/plugins/releases/latest/download/truvd-plugin.zip), extract it and move the `truvd` folder into `~/.cursor/plugins/local/`. Enable local plugin imports and restart Cursor. The manifest should be at `~/.cursor/plugins/local/truvd/.cursor-plugin/plugin.json`. For an existing install, move the old folder aside first.

**Antigravity**

[Download the plugin ZIP](https://github.com/truvd/plugins/releases/latest/download/truvd-plugin.zip) and extract it. From the directory containing the extracted `truvd` folder, run:

```sh
agy plugin install ./truvd
```

Start a new session in the app folder. Ask your agent to set up Truvd if needed. After the run, use `truvd open` to review the evidence. Read the plan too. A passing test only covers the checks it contains.

The five [shared skills](plugins/truvd/skills) handle setup, test creation, selected
runs, failure diagnosis and [GitHub Actions](https://github.com/truvd/action) setup. They use the local MCP server over standard input
and output. The plugin has no background service or extra runtime dependency.

## Setup details

Open your app’s root folder.
The agent can install the CLI with permission, check local services and create
tests for real routes. To configure without running tests, ask “Set up Truvd only.”
If your editor needs the CLI before loading plugins, [install Truvd](https://truvd.com/docs/install/)
and restart the editor. Use the latest CLI for automated setup. The plugin requires the setup tools and `validate_plan`.
Avoid registering the same MCP server twice.

## Install from a local checkout

Run the commands for your client from this repository root. Start a new
session in the application project after installation.

### Codex

```sh
codex plugin marketplace add "$PWD"
codex plugin add truvd@truvd
codex mcp list
```

### Claude Code

```sh
claude plugin marketplace add "$PWD"
claude plugin install truvd@truvd
claude plugin details truvd@truvd
```

### Cursor

For a first local install, copy the entire plugin, including its hidden
manifest. Restart Cursor and check the plugin and MCP settings.

```sh
dest="$HOME/.cursor/plugins/local/truvd"
mkdir -p "$(dirname "$dest")"
mkdir "$dest" && cp -R plugins/truvd/. "$dest/"
```

If the folder already exists, review the existing installation before updating.
Local imports must be enabled. For older clients that only support MCP, merge
the `truvd` entry from [the MCP configuration](plugins/truvd/.mcp.json) into
`mcpServers` in the application's `.cursor/mcp.json`. This fallback provides
MCP tools only. See the [Cursor plugin guide](https://cursor.com/docs/plugins).

### Antigravity

```sh
agy plugin validate ./plugins/truvd
agy plugin install "$PWD/plugins/truvd"
agy plugin list --json
```

Antigravity uses `mcp_config.json`. Its validator may warn that it ignores
`.mcp.json`, which the other clients use. The two files must describe the same
server. See the [multi-client plugin guide](https://antigravity.google/docs/build-plugins/).

## Verify a change

Development checks use Ruby with Minitest. Run them from the repository root.

```sh
ruby tests/package_test.rb
ruby tests/integration/mcp_test.rb
sh tests/clients.sh
```

The package checks cover all four manifests, three marketplace entries, skill
metadata, references and both MCP configurations. Integration tests start
`truvd mcp` in disposable projects, validate all examples without contacting
external services and exercise a failed and successful review. The client
checks use temporary profiles for Codex and Claude Code and validate with
Antigravity when `agy` is installed. Verify Cursor in the editor. For model
behavior, follow the [manual scenarios](tests/scenarios/README.md).

GitHub Actions runs the package and client checks plus Linux MCP integration
tests on pull requests, `master`, `release`, version tags and manual runs. Set the repository
variable `TRUVD_VERSIONS` to a JSON array of compatible public release versions
to test more than one. It defaults to `["latest"]`. They must
support `detect_project`, `init_project`, `configure_app` and `validate_plan`.

## Maintaining the plugin

Edit the skills once in [plugins/truvd](plugins/truvd). Keep all four manifest
versions aligned and update [the changelog](CHANGELOG.md) before distribution.
The local CLI owns the plan grammar and execution behavior.
