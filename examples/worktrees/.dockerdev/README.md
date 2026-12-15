# Docker for Development

Source: [Ruby on Whales: Dockerizing Ruby and Rails development](https://evilmartians.com/chronicles/ruby-on-whales-docker-for-ruby-rails-development).

## Installation

- Docker installed.

For MacOS just use the [official app](https://docs.docker.com/engine/installation/mac/).

- [`dip`](https://github.com/bibendi/dip) installed.

You can install `dip` as Ruby gem:

```sh
gem install dip
```

## Provisioning

When using Dip it could be done with a single command:

```sh
dip provision
```

## Running

```sh
dip rails s
```

## Developing with Dip

### Running coding agents

After `dip provision`, install the agents you want. Run the same install command again to update a CLI.

| Agent | Install | Run |
| --- | --- | --- |
| Claude Code | `dip install:claude` | `dip claude` |
| OpenAI Codex | `dip install:codex` | `dip codex` |
| GitHub Copilot | `dip install:copilot` | `dip copilot` |
| Google Antigravity | `dip install:antigravity` | `dip antigravity` |

Use `dip install:agents` to install all four. Claude Code also supports `dip claude:update`.

The `agent_cli`, `xdg_data`, and `agent_cache` volumes persist across container runs and image rebuilds. Claude, Codex, and Copilot each have a separate state volume shared across worktrees. Claude also uses the main checkout’s `.dockerdev/.claude.json`.

Only use trusted worktrees. Containers can access shared agent credentials, and `dip claude` skips Claude’s permission prompts.

### Git worktrees

Each git worktree gets its own Docker env: a Compose project, host ports, databases, and `node_modules`.

```sh
# Create a worktree at ../<project>-wt/<branch-slug> and provision it
bin/diptree new feat/my-feature

# Remove the worktree, its containers and volumes (the branch stays)
bin/diptree drop feat/my-feature
```

Then `cd` into the worktree and use `dip` as usual. `bin/diptree new` prints the URLs.

Worktrees created by other tools (`git worktree add`, editors, AI agents) are set up by the [lefthook](https://github.com/evilmartians/lefthook) `post-checkout` hook. `dip provision` installs the hooks if lefthook is present. Without the hook, run `bin/diptree init` in the new worktree. Then run `dip provision` there.

See [`bin/diptree`](../bin/diptree) on how it works.

### Useful commands

```sh
# run rails console
dip rails c

# run rails server with debugging capabilities (i.e., `debugger` would work)
dip rails s

# or run the while web app (with all the dependencies)
dip up web

# run migrations
dip rails db:migrate

# pass env variables into application
dip VERSION=20100905201547 rails db:migrate:down

# simply launch bash within app directory (with dependencies up)
dip runner

# execute an arbitrary command via Bash
dip bash -c 'ls -al tmp/cache'

# Additional commands

# update gems or packages
dip bundle install

# run psql console
dip psql

# run tests
# TIP: `dip rspec` is already auto prefixed with `RAILS_ENV=test`
dip rspec spec/path/to/single/test.rb:23

# shutdown all containers
dip down
```
