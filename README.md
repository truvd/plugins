# Truvd plugins

One plugin for **Codex, Claude Code, Cursor and Google Antigravity**. It uses
the local Truvd CLI to turn application behavior into reusable YAML tests.

> Create Truvd tests for my checkout changes. Cover duplicate payments and validate without running.

The three [shared skills](plugins/truvd/skills) handle test creation, selected
runs and failure diagnosis. They use the local MCP server over standard input
and output. The plugin has no background service or extra runtime dependency.

## Before installing

Use a Truvd build that exposes the **validate_plan** MCP tool. The older 0.5.0
archive tested during development lacks this tool. If developing beside the
Truvd source repository, build the current CLI from this repository root.

```sh
mkdir -p "$HOME/.local/bin"
(cd ../truvd && go build -o "$HOME/.local/bin/truvd" ./cmd/truvd)
export PATH="$HOME/.local/bin:$PATH"
truvd validate --help
```

Ensure your editor also has that PATH. Restart it after changing the CLI.
Open your application project at its root. Run `truvd init` there once if it
has no Truvd project. Avoid registering the same server manually and through
the plugin in the same client.

## Install from this checkout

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
tests on pull requests, main, version tags and manual runs. Set the repository
variable `TRUVD_VERSIONS` to a JSON array of compatible public release versions
to test more than one. It defaults to `["latest"]`. The integration job will
fail until the selected release supplies `validate_plan`.

## Maintaining the plugin

Edit the skills once in [plugins/truvd](plugins/truvd). Keep all four manifest
versions aligned and update [the changelog](CHANGELOG.md) before distribution.
The local CLI owns the plan grammar and execution behavior.
