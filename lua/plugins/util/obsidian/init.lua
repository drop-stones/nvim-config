return {
  -- Obsidian 🤝 Neovim
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>o", group = "obsidian", mode = { "n", "v" } },
      },
    },
  },
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*", -- latest release
    ft = "markdown",
    keys = {
      -- Note
      {
        "<leader>on",
        function()
          -- Quick fleeting capture: always routed to the "inbox" folder
          -- via the `fleeting` template customization.
          local title = require("obsidian.api").input("Title (optional): ")
          if title == nil then
            return
          end
          local note = require("obsidian.note").create({
            id = title ~= "" and title or nil,
            template = "fleeting",
          })
          -- `create` only builds the note in memory; `write` applies the
          -- template and persists it before we open the buffer.
          note:write()
          note:open({ sync = true })
        end,
        desc = "New fleeting note (inbox)",
      },
      { "<leader>oN", "<Cmd>Obsidian new_from_template<Cr>", desc = "New from template" },
      -- Daily Notes
      { "<leader>od", "<Cmd>Obsidian dailies<Cr>", desc = "Dailies picker" },
      { "<leader>ot", "<Cmd>Obsidian today<Cr>", desc = "Today note" },
      { "<leader>oT", "<Cmd>Obsidian tomorrow<Cr>", desc = "Tomorrow note" },
      { "<leader>oy", "<Cmd>Obsidian yesterday<Cr>", desc = "Yesterday note" },
      -- Search
      { "<leader>of", "<Cmd>Obsidian quick_switch<Cr>", desc = "Find Note" },
      { "<leader>os", "<Cmd>Obsidian search<Cr>", desc = "Search for notes" },
      { "<leader>og", "<Cmd>Obsidian tags<Cr>", desc = "Find by Tag(s)" },
      { "<leader>ow", "<Cmd>Obsidian workspace<Cr>", desc = "Switch workspace" },
      -- Help
      { "<leader>o?", "<Cmd>Obsidian help<Cr>", desc = "Find in help wiki" },
      { "<leader>o/", "<Cmd>Obsidian helpgrep<Cr>", desc = "Grep in help wiki" },
      -- Commands in Note
      { "<leader>or", "<Cmd>Obsidian rename<Cr>", desc = "Rename note" },
      { "<leader>op", "<Cmd>Obsidian template<Cr>", desc = "Insert template" },
      { "<leader>ob", "<Cmd>Obsidian backlinks<Cr>", desc = "Backlinks picker" },
      { "<leader>ok", "<Cmd>Obsidian links<Cr>", desc = "Links picker" },
      { "<leader>oo", "<Cmd>Obsidian follow_link<Cr>", desc = "Follow link" },
      { "<leader>oC", "<Cmd>Obsidian toc<Cr>", desc = "Table of contents picker" },
      { "<leader>oi", "<Cmd>Obsidian paste_img<Cr>", desc = "Paste image" },
      { "<leader>oc", "<Cmd>Obsidian toggle_checkbox<Cr>", desc = "Toggle checkbox" },
      -- Visual Mode
      { "<leader>ox", "<Cmd>Obsidian extract_note<Cr>", desc = "Extract to new note", mode = { "v" } },
      { "<leader>ol", "<Cmd>Obsidian link<Cr>", desc = "Link to note", mode = { "v" } },
      { "<leader>oL", "<Cmd>Obsidian link_new<Cr>", desc = "Link to new note", mode = { "v" } },
    },

    -- Vaults are git repositories cloned with ghq. Each vault ships its own
    -- folder structure and templates, so nothing is scaffolded here.
    -- Layout (Karpathy's LLM Wiki): `raw/` holds the user's notes,
    -- `wiki/` is maintained by Claude Code.

    ---@module 'obsidian'
    ---@type obsidian.config
    opts = {
      legacy_commands = false,

      -- Markdown rendering (bullets, checkboxes, etc.) is handled by
      -- render-markdown.nvim; disable obsidian's built-in UI so the two don't
      -- render over each other. See lua/plugins/lang/markdown.lua.
      ui = { enable = false },

      -- `:Obsidian toggle_checkbox` cycle: todo -> in progress -> done. Keep this
      -- in sync with render-markdown's checkbox config (see markdown.lua); `[/]`
      -- is the de-facto standard "in progress" marker (Obsidian Tasks / themes).
      checkbox = { order = { " ", "/", "x" } },

      -- Default capture/fallback location for newly generated notes.
      notes_subdir = "raw/inbox",

      -- `link_new` and bare creations land next to the current note; the
      -- template customizations below override this per note type.
      new_notes_location = "current_dir",

      -- Use the title to build the filename (slug) instead of a timestamp id.
      note_id_func = function(title, path)
        return require("obsidian.builtin").title_id(title, path)
      end,

      ---@type obsidian.config.TemplateOpts
      templates = {
        folder = "templates",

        -- `{{carryover}}` in the daily template copies unfinished tasks from the
        -- most recent daily note. See lua/plugins/util/obsidian/carryover.lua.
        substitutions = {
          carryover = function(ctx)
            return require("plugins.util.obsidian.carryover").substitute(ctx)
          end,
        },

        -- Selecting a template routes the new note to the matching folder.
        customizations = {
          fleeting = { notes_subdir = "raw/inbox" },
          permanent = { notes_subdir = "raw/notes" },
        },
      },

      ---@type obsidian.config.NoteOpts
      note = {
        -- Bare `Obsidian new` and `extract_note` create permanent notes.
        template = "permanent",
      },

      ---@type obsidian.config.DailyNotesOpts
      daily_notes = {
        folder = "raw/daily",
        template = "daily.md",
        -- Tag daily notes via the built-in mechanism (matches the single-word
        -- type tags used elsewhere) instead of seeding it in the template,
        -- replacing the default `daily-notes` tag.
        default_tags = { "daily" },
      },

      ---@type obsidian.config.AttachmentsOpts
      attachments = {
        folder = "assets",
      },

      -- Personal vault. The work profile replaces this list from an overlay
      -- (lua/plugins/util/work.lua) so work repository details stay out of here.
      workspaces = {
        {
          name = "notes",
          path = "~/ghq/github.com/drop-stones/notes",
          strict = true, -- use the `path` as the workspace/vault root
        },
      },
    },
  },
}
