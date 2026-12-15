# Ruby on Whales: Git worktrees

This example extends the [basic setup](../basic) to support [git worktrees][git-worktree]. Each worktree gets its own Docker env:

- A Compose project (containers and volumes).
- Host ports: worktree N uses `3000 + 100N` (Rails) and `3036 + 100N` (Vite).
- Databases (Postgres and Redis data).
- A copy of `node_modules`.

All checkouts share gems, agent CLIs, and their persistent settings and caches. See [Running coding agents](./.dockerdev/README.md#running-coding-agents) for details.

Use it to run several branches at the same time, for example, with parallel AI agents.

## Usage

```sh
# From the main checkout of your Rails app, provision and install the agents once
dip provision
dip install:agents

# Create a worktree at ../<project>-wt/<branch-slug> and provision it
bin/diptree new feat/my-feature
```

Change into the directory printed by `diptree` and run an agent, for example `dip codex`. When you’re done, return to the main checkout.

```sh
# Remove the worktree, its containers and volumes (the branch stays)
bin/diptree drop feat/my-feature
```

Use `dip` as usual in each worktree. `bin/diptree new` prints the Rails URL.

Other tools can create worktrees too (`git worktree add`, editors, AI agents). The [lefthook][] `post-checkout` hook sets up the Docker env for them. `dip provision` installs the hook if lefthook is present. Without the hook, run `bin/diptree init` and then `dip provision` in the new worktree.

Set `WORKTREES_DIR` to create worktrees in a different directory.

## How it works

The [`bin/diptree`](./bin/diptree) script (think "dip worktree") does the work. It runs on the host, from the project root.

1. `init` writes a gitignored `dip.override.yml` with the Compose project name, the ports, and the worktree paths.
2. `init` copies the credential keys, `.bundle/config`, and `lefthook-local.yml` from the main checkout (an allowlist in the script).
3. `init` clones the volumes listed in `x-worktree.clone` (`compose.yml`) from the main checkout. For SQLite apps, the script uses SQLite’s online backup API for `*.sqlite3` files in cloned volumes. Keep Postgres and Redis data out of the clone list. Other project volumes start empty. `dip provision` creates the databases.
4. `compose.worktree.yml` mounts the main repo's `.git` directory into the containers, so git works inside them.

## Changes from the basic setup

| File | Change |
|------|--------|
| [`dip.yml`](./dip.yml) | `RAILS_PORT` and `VITE_PORT` variables. Agent commands. Provision steps for the shared volumes and the lefthook hook. |
| [`.dockerdev/compose.yml`](./.dockerdev/compose.yml) | Configurable ports. `external` shared volumes. The `x-worktree` section. The `GIT_WORKTREE_ID` variable. The main checkout's `.claude.json` mount. |
| [`.dockerdev/compose.worktree.yml`](./.dockerdev/compose.worktree.yml) | New. Mounts the main repo's `.git` directory. Loaded in worktrees only. |
| [`bin/diptree`](./bin/diptree) | New. The worktree management script. |
| [`lefthook.yml`](./lefthook.yml) | New. The `post-checkout` hook. |
| [`.gitignore`](./.gitignore) | Ignores `dip.override.yml`. |

> [!NOTE]
> `RESET_DOCKER=true dip provision` re-creates the shared volumes from the main checkout only. This removes installed CLIs and any agent settings and credentials stored in those volumes.

## Developing with Docker

See [the docs](./.dockerdev).

[git-worktree]: https://git-scm.com/docs/git-worktree
[lefthook]: https://github.com/evilmartians/lefthook
