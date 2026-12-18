# Dotfiles

A copy-based, tmux-first development environment for macOS, Linux and WSL.
Neovim 0.13 is the installation target. The Lua configuration also avoids
unnecessary 0.13-only APIs so an existing 0.12 installation can be used to test
the migration. No application configuration symlinks, no universal root
install, no automatic login, no automatic package upgrades.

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
./run --only neovim                 # installs 0.13.0 if not available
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

System packages use the OS package manager; Node and Neovim use compatible
existing binaries or versioned user-local releases. Official release archive
checksums/digests are verified; if they are unavailable installation stops.
Node/npm and other optional runtimes are not installed merely for editing Lua.
The optional `web-tools` group contains the old global Node tools; prefer
project-local dependencies. Deno, OpenCode, fonts, Rust, Go, and Java are
selectable separately. The existing Comic Code files remain untouched.

## Editor bootstrap and updating

After deploying, open a new shell and check `nvim --version` (0.13.0).
Run `nvim`, then:

- `:Lazy restore` — restore tracked plugin revisions, especially important
  if migrating from an older installed checkout.
- `:Lazy install` — install missing optional plugins.
- Restart Neovim (`:restart` is native).
- `:DotfilesParsers` — install recommended syntax parsers.
- `:DotfilesTools` — install the selected formatters/debug adapters and the
  Codex ACP bridge if selected.
- `:Mason`, `:LspInstall`, `:DapInstall` remain available on demand.
- `:checkhealth` and `:checkhealth mason` check dependencies.

If older plugin code reports an error during the first startup, run
`nvim --headless "+Lazy! restore" +qa` and restart. The repo lockfile contains
known revisions from the previous installation plus explicit upgraded
Telescope (v0.2.2), CodeCompanion (v20.3.0), stable Blink (v1.10.2), and
Neo-tree v3 revisions. New integrations not in the local cache (Octo,
blink-copilot, 99 and new optional test adapters) require one network-enabled
install to produce their lock entries. Which-key is pinned to v3.17.0.
Never run an indiscriminate update on a corporate machine. After testing the
newly resolved versions, deliberately copy **only** the generated
`lazy-lock.json` back into the repo and commit it; the repo otherwise remains
the one-way source of truth. No credentials are in the lockfile.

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
| Alt-h/t/n/s | Dvorak Harpoon slots |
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

### AI

Inside tmux, Alt+h (Esc then h) opens or returns to the current project's
OpenCode window. On a fresh personal machine, install OpenCode with
`./run --profile personal --only opencode` and deploy the shortcut with
`./dev-env --only zsh,sessionizer`.
Alt+t, Alt+n, and Alt+s echo placeholders for slots 1, 2, and 3. To replace
a placeholder on one machine, set `TS_SESSION_COMMANDS[1]='your-command'` in
`$XDG_CONFIG_HOME/dotfiles/sessionizer.local` (default
`~/.config/dotfiles/sessionizer.local`). The Esc-then-letter sequences work too.


- **Personal**: Codex ACP for chat and inline editing; sign in using the
  ChatGPT account. Space ac opens the Codex CLI inside Neovim; Space aC sends
  a task while retaining the current editor buffer. The CLI session lives
  inside Neovim; use a separate tmux window when it should survive editor exit.
- **Work**: Copilot chat and inline editing. Authenticate with `:Copilot auth`
  (or the currently documented Copilot sign-in command). Copilot is a
  lower-priority Blink source. Use Ctrl-n/Ctrl-p to navigate and Tab/Ctrl-y
  to accept a selected completion; standard completions take priority.
- **Minimal**: AI plugins disabled.
- **Experimental 99**: select `opencode` in the personal profile. Authenticate
  OpenCode using an approved ChatGPT/OpenAI provider and select a model before
  invoking 99. Space 9v applies to a selection, 9s searches in the background,
  9m selects a model using Telescope, and 9x cancels requests. The upstream
  plugin is beta; its API and backend may change.

Space at toggles chat; Space ai prompts for an inline edit; Space an opens
actions; Space aa adds a visual selection. No API keys in the repo. Use
`AGENTS.md` for shared instructions. Never add credentials to AI context.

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
The only non-secret state written by the installer is the selected profile
and module names. Deployment backs up only affected files under a
user-private local state directory and never transmits them.

Git's global name/email are not set by this repo. Select the correct
work or personal identity manually, preferably per repo or with Git
includeIf. Existing global identities are not overwritten. **Old Git
history may contain previous personal details; do not clone that history
onto a managed PC if it must remain private.** Use a reviewed current
snapshot (`git archive HEAD`) on work systems instead, or create a separate
sanitized repo. No history rewriting or publishing is performed.

## Validation

`tests/smoke.sh` exercises Bash syntax, Zsh syntax, copy deployment, no-op
rerun, rollback, secret migration, unmanaged files, package mapping, all
three Neovim profile configurations, and native config/plugin spec parsing.
It uses a temporary HOME. `tests/sessionizer.sh` checks project selection with duplicate names and spaces using a fake tmux server. `tests/cached-plugins.lua` optionally checks Oil, Telescope, Conform, Kanagawa and DAP UI configuration against an existing plugin cache. Full new-plugin install and actual DAP/AI
authentication require network and a real supported system.
