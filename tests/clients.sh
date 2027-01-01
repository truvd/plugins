#!/bin/sh
# Exercise local marketplace installs without modifying either personal profile.
set -eu
cd "$(dirname "$0")/.."
root=$PWD
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export HOME="$work"
export CODEX_HOME="$work/codex" CLAUDE_CONFIG_DIR="$work/claude"
mkdir "$CODEX_HOME" "$CLAUDE_CONFIG_DIR"
cd "$work"

codex plugin marketplace add "$root"
codex plugin add truvd@truvd
codex mcp list --json > servers.json
ruby -rjson -e '
  entries = JSON.parse(File.read("servers.json"))
  abort "Truvd MCP server missing" unless entries.any? { |s|
    s["name"] == "truvd" && s["enabled"] &&
      s.dig("transport", "command") == "truvd" && s.dig("transport", "args") == ["mcp"]
  }
'

claude plugin validate "$root"
claude plugin validate "$root/plugins/truvd"
claude plugin marketplace add "$root"
claude plugin install truvd@truvd
claude plugin details truvd@truvd > inventory.txt
for item in get-started create-tests run-tests debug-tests setup-github-actions 'MCP servers (1)  truvd'; do
  grep -Fq "$item" inventory.txt || { cat inventory.txt; exit 1; }
done
echo "Codex and Claude Code loaded Truvd."

if command -v agy >/dev/null; then
  agy plugin validate "$root/plugins/truvd" --json > validation.json
  ruby -rjson -e '
    report = JSON.parse(File.read("validation.json"))
    components = report.fetch("components")
    abort "Unexpected inventory" unless components["skills"] == 5 && components["mcpServers"] == 1
    report.fetch("findings", []).to_a.each do |issue|
      next if issue["severity"] == "warning" && issue["file"] == ".mcp.json"
      abort issue.inspect
    end
  '
  echo "Antigravity validated Truvd."
else
  echo "Antigravity CLI unavailable. Skipping native validation."
fi
