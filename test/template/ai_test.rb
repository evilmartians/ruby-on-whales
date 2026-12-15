# frozen_string_literal: true

require "test_helper"
require "yaml"

class AgentSelectionTest < GeneratorTestCase
  template <<~'CODE'
    DOCKER_DEV_ROOT = ".dockerdev"
    apt_deps = []
    gemspecs = {}
    ruby_version = "3.4.1"
    app_name = "demo"
    postgres_version = mysql_version = redis_version = database_url = nil
    node_version = yarn_version = worktrees_hook = nil
    worktrees = true

    <%= include "ai" %>

    file "Aptfile", apt_deps.join("\n")
    file "Dockerfile", <%= code("Dockerfile") %>
    file "compose.yml", <%= code("compose.yml") %>
    file "dip.yml", <%= code("dip.yml") %>
    file ".bashrc", <%= code(".bashrc") %>
    file "agents.md", <%= code("README.md") %>
  CODE

  def test_no_agents_by_default
    run_generator(input: [""])

    refute_file_contains "dip.yml", "install:"
    refute_file_contains "compose.yml", "agent_cli"
    refute_file_contains "Dockerfile", "/root/.local/bin"
    refute_file_contains "agents.md", "Coding agents"
    refute_file_contains ".bashrc", "clauder"
  end

  def test_only_selected_agents_are_configured
    run_generator(input: ["unknown", "Codex, copilot, codex"]) do |output|
      assert_line_printed output, "Unknown agents"
    end

    commands = YAML.safe_load_file(File.join(destination, "dip.yml")).fetch("interaction")
    install = commands.fetch("install:agents").fetch("command")
    assert_equal 1, install.scan("chatgpt.com").size
    assert_includes install, "gh.io/copilot-install"
    volumes = YAML.safe_load_file(File.join(destination, "compose.yml"), aliases: true).fetch("volumes")
    %w[codex copilot agent_cli agent_cache xdg_data].each do |volume|
      assert_equal({"external" => true, "name" => "demo_#{volume}"}, volumes.fetch(volume))
    end
    %w[dip.yml compose.yml agents.md .bashrc].each do |file|
      refute_file_contains file, "claude"
      refute_file_contains file, "antigravity"
    end
    refute_file_contains "Aptfile", "bubblewrap"
    refute_file_contains "Dockerfile", "IS_SANDBOX"
  end

  def test_gum_multi_select
    original = ENV.delete("RBYTES_DISABLE_GUM")
    gum = Module.new do
      def self.choose(items, no_limit:, header:)
        raise unless no_limit && items.first == "None" && !header.empty?
        %w[claude antigravity]
      end
    end
    Object.const_set(:Gum, gum)
    run_generator

    assert_file_contains "dip.yml", "command: agy"
    assert_file_contains "dip.yml", "claude:update"
    assert_file_contains "Aptfile", "bubblewrap"
    assert_file_contains "agents.md", "dip install:antigravity"
    refute_file_contains "dip.yml", "codex"
  ensure
    Object.send(:remove_const, :Gum)
    ENV["RBYTES_DISABLE_GUM"] = original
  end
end
