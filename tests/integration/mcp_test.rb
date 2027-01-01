require "json"
require "open3"
require "tmpdir"
require "timeout"
require "minitest/autorun"

# Speak newline-delimited JSON-RPC to the server declared by the plugin.
class McpTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  PLUGIN = File.join(ROOT, "plugins/truvd")
  INPUTS = {
    "list_plans" => %w[path find tag], "get_plan" => %w[path],
    "detect_project" => [], "init_project" => [], "get_guide" => [],
    "configure_app" => %w[app_url api_url],
    "create_plan" => %w[path yaml create_only], "validate_plan" => %w[path],
    "list_environments" => [], "run_plan" => %w[path paths tests tag environment],
    "answer_question" => %w[id answer], "list_results" => %w[path],
    "get_result" => %w[run test]
  }.freeze
  NEWER = %w[edit_plan].freeze # the skills use it only if the server has it

  def setup
    @project = Dir.mktmpdir("truvd-test")
    server = JSON.parse(File.read("#{PLUGIN}/.mcp.json")).fetch("mcpServers").fetch("truvd")
    command = server.fetch("command")
    @input, @output, @process = Open3.popen2(command, *server.fetch("args"), chdir: @project)
    @id = 0
    rpc("initialize", protocolVersion: "2025-06-18", capabilities: {},
        clientInfo: {name: "truvd-plugin-tests", version: "1"})
    @input.puts JSON.generate(jsonrpc: "2.0", method: "notifications/initialized")
    @tools = rpc("tools/list").fetch("tools").to_h { |tool| [tool["name"], tool] }
    assert @tools.key?("validate_plan"), "Upgrade Truvd. This plugin requires validate_plan."
    assert call("init_project").fetch("initialized")
  end

  def teardown
    @input&.close
    if @process && !@process.join(3)
      Process.kill("KILL", @process.pid)
      @process.join
    end
    @output&.close
    FileUtils.remove_entry(@project) if @project
  end

  def rpc(method, params = {})
    @id += 1
    @input.puts JSON.generate(jsonrpc: "2.0", id: @id, method: method, params: params)
    Timeout.timeout(15) do
      loop do
        message = JSON.parse(@output.gets || raise("Server exited during #{method}"))
        next unless message["id"] == @id
        raise message["error"].inspect if message["error"]
        return message.fetch("result")
      end
    end
  end

  def call(name, arguments = {})
    result = rpc("tools/call", name: name, arguments: arguments)
    refute result["isError"], "#{name}: #{result['content']}"
    result["structuredContent"] || JSON.parse(result.fetch("content").first.fetch("text"))
  end

  def test_tool_contract
    INPUTS.each do |name, inputs|
      properties = @tools.fetch(name).fetch("inputSchema").fetch("properties", {})
      assert_empty inputs - properties.keys, name
    end
    assert @tools.dig("validate_plan", "annotations", "readOnlyHint")
    assert @tools.dig("detect_project", "annotations", "readOnlyHint")
    used = Dir["#{PLUGIN}/skills/*/SKILL.md"].flat_map do |file|
      File.read(file).scan(/`([a-z]+_[a-z_]+)`/).flatten
    end
    assert_empty used.uniq - INPUTS.keys - NEWER
  end

  def test_repeat_setup_preserves_local_values_and_plans
    assert_empty call("list_plans").fetch("plans")
    url = "http://127.0.0.1:7319"
    assert_equal url, call("configure_app", api_url: url)["api_url"]
    yaml = File.read("#{ROOT}/tests/fixtures/approval.yaml")
    assert call("create_plan", path: "review", yaml: yaml, create_only: true)["saved"]
    assert call("init_project").fetch("initialized")
    assert_equal url, call("configure_app", api_url: url)["api_url"]
    assert_equal url, call("detect_project")["api_url"]
    assert_equal yaml, call("get_plan", path: "review")["yaml"]
  end

  def test_examples_validate_without_external_services
    examples = Dir["#{PLUGIN}/skills/create-tests/references/*.yaml"].sort
    assert_equal %w[api.yaml browser.yaml database.yaml], examples.map { |f| File.basename(f) }
    examples.each do |file|
      path = "examples/#{File.basename(file, '.yaml')}"
      saved = call("create_plan", path: path, yaml: File.read(file))
      assert saved["saved"], saved.inspect
      report = call("validate_plan", path: path)
      assert_equal 1, report["plans"]
      assert_equal [], report["problems"]
    end
  end

  def test_invalid_edit_keeps_the_previous_plan
    yaml = File.read("#{ROOT}/tests/fixtures/approval.yaml")
    assert call("create_plan", path: "review", yaml: yaml)["saved"]
    invalid = call("create_plan", path: "review", yaml: "name: Missing steps\n")
    refute invalid["saved"]
    refute_empty invalid["problems"]
    assert_equal yaml, call("get_plan", path: "review")["yaml"]
  end

  def test_execution_and_diagnosis
    yaml = File.read("#{ROOT}/tests/fixtures/approval.yaml")
    assert call("create_plan", path: "review", yaml: yaml)["saved"]
    assert_empty call("validate_plan", path: "review")["problems"]
    refute_empty call("list_plans", find: "review")["plans"]
    assert_kind_of Array, call("list_environments").fetch("environments")
    ids = {}
    {"declined" => "failed", "approved" => "passed"}.each do |answer, status|
      question = call("run_plan", path: "review").fetch("question")
      result = call("answer_question", id: question.fetch("id"), answer: answer)
      assert_equal status, result.fetch("status")
      ids[status] = result.fetch("run")
    end
    history = call("list_results", path: "review").fetch("results")
    assert_equal ids.values.sort, history.map { |row| row.dig("run", "id") }.sort
    failed = call("get_result", run: ids["failed"])
    assert_equal "failed", failed["status"]
    assert_equal "review", failed.fetch("steps").first.fetch("plan")
  end
end
