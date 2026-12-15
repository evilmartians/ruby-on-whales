available_agents = %w[claude codex copilot antigravity]
question = "Which coding agents would you like to run in Docker?"

agents = if defined?(Gum) && ENV["RBYTES_DISABLE_GUM"] != "1"
  say ""
  choices = Gum.choose(["None", *available_agents], no_limit: true, header: "#{question} (Tab to select, Enter to confirm)")
  Kernel.exit(130) if choices.nil?
  available_agents & choices
else
  say "Available agents: #{available_agents.join(", ")}"
  loop do
    answer = ask("#{question} Enter comma-separated names or press Enter for none.")
    choices = answer.to_s.downcase.split(/[,\s]+/).reject(&:empty?)
    break [] if choices == ["none"]

    unknown = choices - available_agents
    break available_agents & choices if unknown.empty?

    say_status :warn, "Unknown agents: #{unknown.join(", ")}. Please try again."
  end
end

if agents.include?("claude")
  apt_deps.concat(["# Claude", "bubblewrap", "socat"])
end
