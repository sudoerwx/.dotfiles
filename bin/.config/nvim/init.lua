-- ── Dotfiles / Neovim ────────────────────────────────────────────────────
-- Private settings must load before plugins, never from the Git repository.
require("core.profile")
require("core.options")
require("core.keymaps")
require("core.autocommands")
require("core.lazy_init")
require("core.themes")

require("core.review").setup()
