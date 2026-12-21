# Dotfiles

A copy-based, tmux-first development environment for macOS, Linux and WSL.
Neovim 0.13 is the installation target. The Lua configuration also avoids
unnecessary 0.13-only APIs so an existing 0.12 installation can be used to test
the migration. Configuration is copied with local backups. Installs run under your account where possible.
Tool updates and sign-in are explicit.

## Quick start

Clone or update this repository, then run from its root:

```sh
./run --profile personal --dry-run   # review packages before changes
./run --profile personal            # interactive component selection
./dev-env --dry-run                 # review files that will be copied
./dev-env                           # local backups + copy managed configs
```

For a company laptop use `--profile work`. For a minimal terminal/editor use
`--profile minimal`. No AI is started on minimal. Use `./run --list` to see
all component names. Select DEFAULT in the fzf picker to use the preset,
or Tab to select exact modules. Without fzf the text menu works.

Other useful commands:

```sh
./run --doctor
./run --only neovim --dry-run
./run --only neovim                 # installs the latest stable Neovim when needed
./run --only go,rust,embedded       # expand existing profile
./dev-env --only nvim,tmux,sessionizer
./dev-env --rollback                # restore most recent local backup
./dev-env --rollback BACKUP_ID
./run --profile work --yes          # non-interactive (review dry run first)
```

The script understands Homebrew, APT (including Debian, Ubuntu, Kali and WSL),
DNF/YUM and Pacman, plus Intel and ARM64 release assets. Package names for
non-macOS systems are mapped and validated structurally offline; actual
installation must be tested on those systems. Homebrew, network/proxy policy,
admin privileges, macOS Command Line Tools, and third-party package availability remain prerequisites.
No package installation is attempted in a dry run.

## Tool versions and updates

Fresh installs use the distribution package manager where available. The installer
reuses compatible commands already on PATH. When it needs a private installation,
it resolves current stable Neovim and Tree-sitter releases, the latest Node.js 24
LTS patch, or the latest Temurin 25 fallback on WSL. It verifies official checksums
before extracting binaries. Optional npm tools use the registry's `latest` channel.
Spaceship, Forgit, and the tmux status meter use upstream release tags. Oh My Zsh
uses its upstream default branch.

An ordinary run fills in missing tools. Review and refresh only the modules you
want to update:

```sh
./run --only opencode --update --dry-run
./run --only opencode --update
./run --only neovim,zsh,tmux --update
```

`--update` refreshes the selected user-local tools. On its own it uses your
saved module selections. Use the original package manager
to update an installation managed elsewhere. For a reproducible or company-managed
setup, provision approved versions through its package manager and rerun the
installer without `--update`. Optional global web tools are available through
`web-tools`. Project-local tools can continue to use their project's lockfile.

## Editor bootstrap and updating

After deploying, check `nvim --version` for Neovim 0.13 or later and open Neovim.

- `:Lazy restore` restores the revisions in your local lockfile. A new machine
  seeds that file from the repository.
- `:Lazy install` installs missing optional plugins.
- `:DotfilesParsers` installs recommended syntax parsers.
- `:DotfilesTools` installs the selected formatters, debuggers, and Codex ACP bridge.
- `:checkhealth` and `:checkhealth mason` check dependencies.

Use `:Lazy update` or select individual plugins in Lazy to update them within their
configured release ranges or branches. Lazy stores resulting revisions in
`stdpath("state")/dotfiles-lazy-lock.json`, so they survive `./dev-env` and require
no repository edits. The repository lockfile is a reproducible starting point for
fresh installs.

### Navigation

| Keys | Action |
| --- | --- |
| Ctrl-f | tmux project/session picker |
| - | Oil: edit parent directory |
| Ctrl-n | Neo-tree: project tree |
| Space ff / fg | Telescope find / grep |
| Space fo / fb | Telescope buffers / buffer search |
| Space fk | Search active keymaps in Telescope |
| Space fs / fS | LSP document / workspace symbols |
| Space h / j / k / l | Focus split left / down / up / right |
| Alt+h/t/n/s | Harpoon slots 1–4 (Dvorak home row) |
| Space then Alt+h/t/n/s | Replace Harpoon slots 1–4 |
| Alt+c | Harpoon menu (inside Neovim) |
| Space u | Native undo tree |
| Space q | Diagnostics location list |
| [d / ]d | Previous / next diagnostic |
| Space cd | Diagnostics at the cursor |
| grn / gra / grr | Native LSP rename, code actions, references |
| gri / grt / gO | Native LSP implementations, type definition, document symbols |
| Space == | Conform format |
| Space cn | Generate documentation |
| Space ws | Save without autocmds (previously Ctrl-a) |
| Space tw | Toggle line wrapping |
| Shift-h / Shift-l | Previous / next buffer |
| Alt-q | Close buffer, with a prompt for unsaved changes |
| Space | Which-key discovery |

Native 0.13 experiments: try `nvim --clean .` for the new built-in directory
browser without Oil intercepting it, `Q` / `zq` for multicursors, and
`:connect` for reconnecting to other Neovim sessions. These are native 0.13
features, not additional plugin dependencies. Oil and the tree remain available.

### Git and PR review

Normal Git CLI workflow is unchanged. Space gb opens Fugitive blame; Space gt
opens the Agitator time machine. Use Ctrl-p / Ctrl-n to step between versions
and q to close it. If the file is outside the current Git worktree or has a
path Agitator cannot handle, Space gt opens Diffview file history.
Space gn opens Neogit; Space gd opens Diffview;
Space gD prompts for a revision/range (e.g. `origin/main...HEAD`).
Space gh opens file history and [h / ]h navigate Git hunks. Space gP previews
a hunk, Space gs stages it, Space gB shows the line blame, and Space gg opens
Fugitive status.

With the `review` component and an authenticated approved GitHub CLI:

1. Space gpl lists PRs in Telescope. Space gpo opens a PR by number.
2. From the PR, use Space gpb to browse changed files. Use ]q / [q to move
   between files and Space gpe to close the review view.
3. To leave inline feedback, start a pending review with Space gpr, or use
   `:Octo review resume` for an existing one. In the diff, Space ca adds a
   comment to the current line or visual selection. Space gpc shows comments
   in the pending review. Use `:Octo review submit` to open the submission form.
4. For a unified diff, use `:PRDiff 123` (Space gpf). To ask AI about a hunk,
   open chat (Space at), select the hunk, press Space aa, and write the question
   in chat. Use the AI provider approved for the repository.
5. For local agent changes, use Space ar for the working tree or Space aR
   for your branch diff.

### AI tools and presets

| Preset | Installs by default | tmux Alt+g |
| --- | --- | --- |
| Personal | Codex and OpenCode | Codex |
| Work | GitHub Copilot CLI | Copilot |
| Minimal | No AI tools | Disabled |

All three tools are selectable in any preset. A partial install on the current
preset adds to its saved module selections. For example, on a work machine where
OpenCode is approved:

```sh
./run --profile work --only opencode --ai-default opencode --dry-run
./run --profile work --only opencode --ai-default opencode
./dev-env --only tmux,opencode
```

Use `./run --ai-default codex`, `copilot`, `opencode`, or `none` to change the
shortcut without installing anything. The tool must be among the saved selections.
The installer preserves a valid choice when rerunning the same preset and chooses
the preset's preferred available tool on a profile switch.

The sessionizer app shortcuts use the adjacent Dvorak top-row keys G C R L.
Inside tmux, Alt+g (or Esc then g within 350 ms) opens or returns to the selected
AI tool's window at the session's project directory. Alt+c, Alt+r, and Alt+l
are Zsh prompt shortcuts for sessionizer slots 1–3; they are not global tmux
bindings, so Alt+c can still open Harpoon's menu inside Neovim. Harpoon uses
the home-row H T N S keys in Neovim.

Deploy the new shortcuts with `./dev-env --only nvim,tmux,zsh,sessionizer`,
reload an existing tmux server with `tmux source-file ~/.tmux.conf`, and start a
fresh Zsh shell and Neovim instance. For a private override, set
`TS_SESSION_COMMANDS[1]='your-command'` in
`${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/sessionizer.local`.
Slot indices and existing window names are unchanged.

OpenCode clipboard copying (including WSL) uses terminal passthrough. The shared
tmux config enables `allow-passthrough on` for visible panes, not `all` (which
also permits hidden panes). This allows other terminal escape sequences as well
as clipboard writes. To disable it on a particular machine, add
`set -g allow-passthrough off` to
`${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/local.tmux.conf` and reload tmux.

### AI instructions, skills, and OpenCode agents

Edit the shared instructions in `ai/AGENTS.md` and the skills in `ai/skills/`.
Keep language, test commands, and conventions specific to a project in that
project's own `AGENTS.md`.

`./dev-env` copies files for the saved AI modules. Use
`./dev-env --only codex,copilot,opencode --dry-run` to inspect their destinations.
Codex gets `AGENTS.md` in `CODEX_HOME` (default `~/.codex`) and skills in
`~/.agents/skills`.
Copilot gets a modular instructions file and skills under `COPILOT_HOME`
(default `~/.copilot`). OpenCode gets instructions, skills, agents, commands and
`opencode.json` under `${XDG_CONFIG_HOME:-$HOME/.config}/opencode`.
The installer keeps custom OpenCode settings, including JSONC and symlinked
config files. With Git available it recognizes the original Workflow starter
by its exact content, upgrades it and removes unmodified copies of the retired
`dotfiles-review-change` skill. Keep using `review-code` for review. Other
managed files with matching names are backed up before replacement. Save the
backup ID for `./dev-env --rollback BACKUP_ID`.

The starter config selects **Direct** for focused work and asks before shell
commands and external access. If you keep a custom config, choose your agent
in OpenCode or set `"default_agent": "direct"` yourself. Select an approved
provider and model. Sign in to each CLI with the account for that repository.
See [Choosing an AI workflow](#choosing-an-ai-workflow) for role boundaries.

Neovim uses Codex ACP or Copilot based on the selected modules, with the preset's
preferred adapter first. Space at toggles chat, Space ai opens inline editing,
Space an opens actions, and Space aa adds a visual selection. With Codex selected
as the editor adapter, Space ac opens the CLI and Space aC sends a CLI task.
With Copilot as the adapter, use `:Copilot auth` and Blink's completion picker.
Credentials and provider accounts are configured through each tool.

### 99 in Neovim

Selecting OpenCode enables [99](https://github.com/ThePrimeagen/99).
Deploy both sides with `./dev-env --only nvim,opencode` and restart Neovim.
The current 99 OpenCode provider explicitly requests the Build agent.
Use the terminal for Direct, Workflow and the harness slash commands.

| Shortcut | Action |
| --- | --- |
| Space 9s | Search the project and open results in quickfix |
| Space 9vv or Space 9v | Edit the visual selection |
| Space 9vp | Prompt for an edit to the visual selection |
| Space 9i | Inspect the request count and available skills |
| Space 9l | Pick a request and press Enter to inspect its log |
| Space 9n / Space 9p | Cycle to a newer / older cached log |
| Space 9m / Space 9x | Select a model / stop running requests |

The public plugin opens a prompt for both visual actions. The shorter Space 9v
waits for a possible second key. In a prompt, type `#` to complete a shared
skill or `@` to reference a project file. For example, try
`#fix-bug Trace the retry logic in @src/settings.ts`. Use `:w` to submit
or `q` in normal mode to cancel. The prompt uses 99's native completion with
the skills deployed under `${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills`.
Blink remains active in ordinary editing buffers. Logs can contain prompt
text and file contents, so review them before sharing.

### Debugging and testing

Use Space b to toggle a breakpoint or Space B for a conditional breakpoint.
F8 starts or continues, F10 steps over, F11 steps into, and F12 steps out.
Space vu toggles DAP UI, Space vr toggles the REPL, Space ve evaluates the
expression at the cursor or selection, and Space vt terminates the session.

- **Launch a program.** Start Neovim at the project root, set a breakpoint,
  and choose a launch target with F8. JavaScript can launch the current file,
  Python can use an activated virtualenv, Go can launch a module or debug a
  test, and CodeLLDB prompts for a compiled executable.
- **Attach to Node.** Run a local process with `--inspect` or `--inspect-brk`,
  then choose **Node/Next.js: attach to port 9229**. Project-specific settings,
  including TypeScript launches and source mappings, can go in
  `.vscode/launch.json`. Browser attach expects a local Chrome debugging session
  on port 9222.
- **Install an adapter.** Use `:DapInstall` and tab completion, for example
  `:DapInstall python`, `:DapInstall delve` or `:DapInstall codelldb`. Mason
  loads known installed adapters. Use `:DotfilesTools` for the selected
  components and `:DapShowLog` if a session fails.
- **Run tests.** Space tr runs the nearest test, ts runs the file, ta runs the
  project, td debugs the nearest test, tv opens the summary, and to opens test
  output. Neotest adapters are selected with the web, Python and Go components.

### Large files

Neovim keeps syntax highlighting and LSP in large files. It skips automatic
Tree-sitter highlighting, folding, and indentation for files of at least 1 MiB,
buffers with at least 20,000 lines, or files whose first line has at least
16,000 bytes. Run `:LargeFileFull` in an affected buffer to enable its regular
Tree-sitter behavior.

### Java language server

Run `./run --only java` to install a JDK for JDT LS, which requires Java 25
or newer. On WSL the installer tries `openjdk-25-jdk-headless` via apt, then
falls back to a checksum-verified Temurin JDK under `~/.local/opt` if apt fails.
The fallback requires `curl`, `tar`, `gzip`, and `sha256sum` and links the Java
commands into `~/.local/bin`. On macOS with
Homebrew, use `$(brew --prefix openjdk)/libexec/openjdk.jdk/Contents/Home` as
the JDK path in the Neovim setting below.

For a 404 from Mason's JDT LS download, try `:MasonUpdate` first. If the
registry still points to an unavailable snapshot, use the corresponding
[Eclipse JDT LS milestone](https://download.eclipse.org/justj/?file=jdtls%2Fmilestones).
Verify the archive against its published SHA-256. The failing 1.64.0 snapshot
used the build timestamp from 1.63.0. The 1.64.0 milestone is build `202612071418`.

If the server needs a different Java runtime from your projects, set it in
`$XDG_CONFIG_HOME/dotfiles/secrets.lua` (default XDG_CONFIG_HOME is `~/.config`):

```lua
vim.lsp.config("jdtls", { cmd_env = { JAVA_HOME = "/path/to/jdk" } })
```

## Shell plugins

On a fresh machine, `./run --only zsh,tmux` installs the shell plugins and
the tmux CPU and memory meter. Apply the config with
`./dev-env --only zsh,tmux`. The zsh installer provisions checksum-verified
copies of Spaceship, ForGit, and Oh My Zsh for the Git, npm, pip, Bundler, and
command-not-found plugins. Autosuggestions and syntax highlighting come from the
system package manager. Existing plugin installs take precedence.

## Private files and identity

The files below are deliberately **not copied from the repository**:

- `~/.tmp_local_rc` (existing private environment)
- `$XDG_CONFIG_HOME/dotfiles/secrets.zsh`
- `$XDG_CONFIG_HOME/dotfiles/secrets.lua`
- `~/localnvimvariables.lua` (legacy fallback)
- `$XDG_CONFIG_HOME/dotfiles/sessionizer.local`
- `$XDG_CONFIG_HOME/dotfiles/local.tmux.conf`

Default XDG_CONFIG_HOME is `~/.config`. Use restrictive permissions
(e.g. chmod 600) for secret files. Existing
`~/.config/nvim/lua/core/localnvimvariables.lua` migrates to private
`secrets.lua` if the latter does not exist, and is locally backed up.
The installer records the selected profile, modules, and default AI shortcut. Deployment backs up only affected files under a
user-private local state directory and never transmits them.

Git's global name/email are not set by this repo. Select the correct
work or personal identity manually, preferably per repo or with Git
includeIf. Existing global identities are not overwritten. **Old Git
history may contain previous personal details; do not clone that history
onto a managed PC if it must remain private.** Use a reviewed current
snapshot (`git archive HEAD`) on work systems instead, or create a separate
sanitized repo. No history rewriting or publishing is performed.

## Validation

`./scripts/verify` runs syntax, smoke, sessionizer, worktree and AI deployment
checks using disposable homes. It reports unavailable optional tools. The
[OpenCode replay](tests/ai/README.md) runs separately with a local model.

`tests/smoke.sh` exercises Bash syntax, Zsh syntax, copy deployment, no-op
rerun, rollback, secret migration, unmanaged files, package mapping, all
three Neovim profile configurations, and native config/plugin spec parsing.
It uses a temporary HOME. `tests/sessionizer.sh` checks project selection with duplicate names and spaces using a fake tmux server. `tests/cached-plugins.lua` optionally checks Oil, Telescope, Conform, Kanagawa and DAP UI configuration against an existing plugin cache. Full new-plugin install and actual DAP/AI
authentication require network and a real supported system.

### Choosing an AI workflow

Use **Direct** for a small change. It works in the current tree without
delegating and can track its own todos when the tool is available. Use
**Workflow** for changes that need a design decision or an independent reviewer.
In that mode you can also address `@architect`,
`@developer`, `@qa`, `@reviewer` and `@docs` explicitly.

OpenCode commands include the current skill text when you deploy. They work
without a separate skill lookup. Add your request after the command.

| Command | Role | Example |
| --- | --- | --- |
| `/fix` | Direct | `/fix Restore the keyboard shortcut and test it` |
| `/feature` | Direct | `/feature Add a dry run to the importer` |
| `/review` | Reviewer | `/review Compare this branch with main` |
| `/verify` | Direct | `/verify Check the final diff against the acceptance cases` |
| `/onboard` | Investigation | `/onboard Propose a shared workflow for this repo` |
| `/handoff` | Direct | `/handoff Save the current state in .ai for the next session` |

Investigation denies built-in editing, shell, delegation and web tools. Reviewer
denies editing and delegation and limits shell access to Git inspection.
For a fresh verdict, start a **new session** with the requirements and base.
Switching roles inside an ongoing conversation can retain earlier conclusions.
Check project overrides and any third-party tools separately.

Start with `onboard-project` in an unfamiliar repository. It inventories existing
conventions and proposes a minimal harness, then waits for approval. Use
`harness-author` for approved maintenance. Both the approval gate and workflow
sequencing are instructions to the model. OpenCode enforces tool permissions
for its roles. Tests and CI enforce the checks they actually run.

For a substantial change, Workflow uses Architect as planner, Developer as
implementer, and a fresh Reviewer to examine the diff independently. QA and
Docs are optional. In Codex or Copilot, open a separate review session with
the requirements and comparison base for a similar independent check.

Choose `implement-feature`, `fix-bug`, or `refactor` for the main task.
Use `write-tests`, `frontend-qa`, or `aws-development` when relevant.
Finish with `review-code` and `create-pr`. The latter drafts a description
and requires explicit authority to publish. Redeploy skills with `./dev-env`
and restart the CLI to discover new files.

### Trying worktrees with tmux

Deploy with `./dev-env --only tmux,sessionizer` and reload an existing server with
`tmux source-file ~/.tmux.conf`. From a regular checkout, try the following.

```sh
wt new feat/pagination
wt new --env .env --env apps/web/.env.local --deps fix/auth main
wt new --task "Test checkout retries" --port 3101 feat/retries main
wt list
wt
```

- `wt new` creates a new branch at the current commit or the supplied base.
  Uncommitted edits stay in the source tree. A checkout named `shop` gets a
  sibling named `shop-feat-pagination`. Pick an explicit base when starting a
  second independent task from a feature tree. Use `--no-switch` to create only.
- `wt` or **tmux prefix then Shift+w** opens an fzf picker scoped to the
  current repository. Select a checkout to create or reuse its tmux session.
  Start Neovim there and press Esc then g for that tree's AI window. Use
  prefix then **(** or **)** to cycle sessions. Assign one writer per tree.
- Each `--env` copies a named ignored file from the current checkout once,
  with private permissions. Paths are relative to the repository root.
  Source and destination must both ignore the file. Symlink paths, tracked
  files, and overwrites are refused. Choose development settings suitable
  for the branch and adjust ports or databases before starting services.
- `--deps` runs a lockfile-based installation in the new tree using npm,
  pnpm, Yarn, or Bun. Caches can reuse downloaded packages. pnpm also reuses
  its content store. Separate installs keep generated binaries and workspace
  links local to each branch. Use this option for trusted code because package
  scripts can run. It runs before environment files are copied.
- Opt into local task notes with `wt new --isolate BRANCH` or `wt init` in
  an existing checkout. `--task TEXT` and `--port N` also enable this option.
  Initialization refuses an existing `.ai` path. It creates ignored, private
  `.ai/{task,plan,progress,verification}.md` files. Ask for a saved handoff
  to update them. Keep secrets out of these notes.
- Run `wt run npm run dev` or `wt run npm test` in that checkout to pass
  `PORT`, `PGDATABASE` and `SST_STAGE` only to that command. Defaults derive
  from the checkout path. If a port is busy, change `.ai/port` (1024–65535).
  This reserves no ports and provisions no infrastructure. Check that the app
  honors the variables, especially when it uses a connection URL or an explicit
  SST stage. Confirm the target account and database before any writes.
- If setup fails after creation, use `wt list` to locate the retained checkout.
  Finish the failed step there and use `wt` to switch. For cleanup, stop the
  session, save any local-only files you need, and run
  `git worktree remove ../shop-feat-pagination` from another checkout.
  Git can remove ignored files along with the tree. The branch is retained.

This adapts the create/switch workflow from
[git-worktree.nvim](https://github.com/ThePrimeagen/git-worktree.nvim)
and the directory picker and per-session commands from
[tmux-sessionizer](https://github.com/ThePrimeagen/tmux-sessionizer).
The environment copy and dependency setup are local additions.
