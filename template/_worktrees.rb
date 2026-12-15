# Git worktrees support (bin/diptree)

worktrees = false
# How to run the worktree setup on checkout: "lefthook" (create or update lefthook.yml) or "none" (manual instructions)
worktrees_hook = nil
# Install lefthook on the host via `gem install lefthook`
worktrees_lefthook_gem = false

LEFTHOOK_CONFIGS = %w[lefthook.yml .lefthook.yml lefthook.yaml .lefthook.yaml].freeze

begin
  if File.exist?(".git")
    say "\n"
    say "We can add git worktrees support via bin/diptree (\"dip worktree\"):"
    say "  - Each worktree gets its own Docker env: a Compose project, host ports, databases, and node_modules."
    say "  - All checkouts share gems and any configured agent volumes."
    say "  - `bin/diptree new <branch>` creates and provisions a worktree. `bin/diptree drop <name>` removes it."
    say "  - bin/diptree runs on the host and requires Ruby there."
    say "See the example: https://github.com/evilmartians/ruby-on-whales/tree/main/examples/worktrees", :blue

    worktrees = ask("Would you like to enable git worktrees support?", limited_to: %w[no yes], default: "no") == "yes"
  end

  if worktrees
    lefthook_installed = system("command -v lefthook > /dev/null 2>&1")

    if lefthook_installed || LEFTHOOK_CONFIGS.any? { File.file?(_1) }
      worktrees_hook = "lefthook"
    else
      say "\n"
      say "We use lefthook to set up the Docker env for worktrees that other tools create (git, editors, AI agents)."
      say "It adds a post-checkout git hook. Options:"
      say "  - gem: install lefthook now (`gem install lefthook`)"
      say "  - manual: install lefthook yourself (see https://lefthook.dev/installation/)"
      say "  - none: don't use lefthook (e.g., you use another git hooks manager); we show what to add to your post-checkout hook"

      choice = ask("How would you like to install lefthook?", limited_to: %w[gem manual none], default: "gem")

      worktrees_hook = (choice == "none") ? "none" : "lefthook"
      worktrees_lefthook_gem = choice == "gem"
    end

    say_status :info, "Git worktrees: enabled (hook: #{worktrees_hook})"
  end
end
