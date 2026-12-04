# Ruby on Whales: Git worktrees

This example extends the [basic setup](../basic) to support [git worktrees][git-worktree]. Each worktree gets its own Docker env:

- A Compose project (containers and volumes).
- Host ports: worktree N uses `3000 + 100N` (Rails) and `3036 + 100N` (Vite).
- Databases (Postgres and Redis data).
- A copy of `node_modules`.

All checkouts share the gems (`bundle`) and the Claude Code (`claude`) volumes.

Use it to run several branches at the same time, for example, with parallel AI agents.

## Usage

```sh
# Create a worktree at ../<project>-wt/<branch-slug> and provision it
bin/diptree new feat/my-feature

# Remove the worktree, its containers and volumes (the branch stays)
bin/diptree drop my-feature
```

Then `cd` into the worktree and use `dip` as usual. `bin/diptree new` prints the URLs.

Other tools can create worktrees too (`git worktree add`, editors, AI agents). The [lefthook][] `post-checkout` hook sets up the Docker env for them. `dip provision` installs the hook if lefthook is present. Without the hook, run `bin/diptree init` and then `dip provision` in the new worktree.

Set `WORKTREES_DIR` to create worktrees in a different directory.

## How it works

The [`bin/diptree`](./bin/diptree) script (think "dip worktree") does the work. It runs on the host, from the project root.

1. `init` writes a gitignored `dip.override.yml` with the Compose project name, the ports, and the worktree paths.
2. `init` copies the credential keys and `.bundle/config` from the main checkout (an allowlist in the script).
3. `init` clones the volumes listed in `x-worktree.clone` (`compose.yml`) from the main checkout. Other volumes start empty. `dip provision` creates the databases.
4. `compose.worktree.yml` mounts the main repo's `.git` directory into the containers, so git works inside them.

## Changes from the basic setup

| File | Change |
|------|--------|
| [`dip.yml`](./dip.yml) | `RAILS_PORT` and `VITE_PORT` variables. Provision steps for the shared volumes and the lefthook hook. |
| [`.dockerdev/compose.yml`](./.dockerdev/compose.yml) | Configurable ports. `external` shared volumes. The `x-worktree` section. The `GIT_WORKTREE_ID` variable. The main checkout's `.claude.json` mount. |
| [`.dockerdev/compose.worktree.yml`](./.dockerdev/compose.worktree.yml) | New. Mounts the main repo's `.git` directory. Loaded in worktrees only. |
| [`bin/diptree`](./bin/diptree) | New. The worktree management script. |
| [`lefthook.yml`](./lefthook.yml) | New. The `post-checkout` hook. |
| [`.gitignore`](./.gitignore) | Ignores `dip.override.yml`. |

> [!NOTE]
> `RESET_DOCKER=true dip provision` re-creates the shared volumes from the main checkout only.

## Developing with Docker

See [the docs](./.dockerdev).

[git-worktree]: https://git-scm.com/docs/git-worktree
[lefthook]: https://github.com/evilmartians/lefthook
