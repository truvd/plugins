require "json"
require "yaml"
require "minitest/autorun"

class PackageTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  PLUGIN = File.join(ROOT, "plugins/truvd")
  SKILLS = %w[create-tests debug-tests get-started run-tests setup-github-actions].freeze

  def read_json(path)
    JSON.parse(File.read(path))
  end

  def test_marketplaces_and_manifests
    codex = read_json("#{ROOT}/.agents/plugins/marketplace.json")
    claude = read_json("#{ROOT}/.claude-plugin/marketplace.json")
    cursor = read_json("#{ROOT}/.cursor-plugin/marketplace.json")
    [codex, claude, cursor].each do |market|
      assert_equal "truvd", market.fetch("name")
      entry = market.fetch("plugins").find { |plugin| plugin["name"] == "truvd" }
      source = entry.fetch("source")
      source = source.fetch("path") if source.is_a?(Hash)
      assert_equal PLUGIN, File.realpath(source, ROOT)
    end
    hosts = %w[codex claude cursor antigravity]
    manifests = hosts.to_h do |host|
      manifest = read_json("#{PLUGIN}/.#{host}-plugin/plugin.json")
      assert_equal "truvd", manifest.fetch("name")
      assert_match(/\A\d+\.\d+\.\d+\z/, manifest.fetch("version"))
      assert File.file?("#{PLUGIN}/#{manifest['logo']}") if manifest.key?("logo")
      [host, manifest]
    end
    assert_equal 1, manifests.values.map { |item| item["version"] }.uniq.size
    guide = File.read("#{PLUGIN}/skills/get-started/SKILL.md")
    assert_match(/Plugin #{Regexp.escape(manifests['claude']['version'])} is made for Truvd \d+\.\d+\.\d+ or newer/, guide)
    %w[codex cursor].each do |host|
      assert_equal "./skills/", manifests[host].fetch("skills")
      assert_equal "./.mcp.json", manifests[host].fetch("mcpServers")
    end
    config = read_json("#{PLUGIN}/.mcp.json")
    assert_equal({"truvd" => {"command" => "truvd", "args" => ["mcp"]}}, config.fetch("mcpServers"))
    assert_equal config, read_json("#{PLUGIN}/mcp_config.json")
  end

  def test_skills
    files = Dir["#{PLUGIN}/skills/*/SKILL.md"].sort
    assert_equal SKILLS, files.map { |file| File.basename(File.dirname(file)) }
    files.each do |file|
      dir = File.dirname(file)
      _, header, body = File.read(file).split(/^---\s*$/, 3)
      metadata = YAML.safe_load(header)
      assert_equal File.basename(dir), metadata.fetch("name")
      refute_empty metadata.fetch("description").strip
      assert_includes body, "`validate_plan`"
      ui = YAML.safe_load(File.read("#{dir}/agents/openai.yaml")).fetch("interface")
      assert_includes ui.fetch("default_prompt"), "$#{metadata['name']}"
      body.scan(/\]\(([^)]+)\)/).flatten.each do |path|
        assert File.realpath(path, dir).start_with?(dir + "/"), path
      end
    end
  end
end
