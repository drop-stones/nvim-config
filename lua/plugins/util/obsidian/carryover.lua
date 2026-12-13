-- Carry unfinished tasks over to a new daily note.
--
-- Used as the `{{carryover}}` template substitution. It finds the most recent
-- daily note dated before the note being created (not necessarily yesterday)
-- and returns its unfinished tasks (`[ ]` and `[/]`) from the `## Plan` and
-- `## TODO` sections, so they land in the new note's `## TODO` section.
-- Kept out of `plugins/util/*.lua` so lazy.nvim does not import it as a spec.

local M = {}

local CARRIED_SECTIONS = { Plan = true, TODO = true }
local DAILY_FILE = "^%d%d%d%d%-%d%d%-%d%d%.md$"

--- Return the newest daily note file name in `dir` that sorts before `current`.
---@param dir string
---@param current string file name of the note being created, e.g. "2026-12-14.md"
---@return string|nil
function M.previous_daily(dir, current)
  if not vim.uv.fs_stat(dir) then
    return nil
  end
  local latest
  for name, kind in vim.fs.dir(dir) do
    if kind == "file" and name:match(DAILY_FILE) and name < current and (latest == nil or name > latest) then
      latest = name
    end
  end
  return latest
end

--- Collect unfinished task lines from the carried sections of `lines`.
---@param lines string[]
---@return string[]
function M.unfinished_tasks(lines)
  local tasks = {}
  local section
  for _, line in ipairs(lines) do
    local heading = line:match("^##%s+(.-)%s*$")
    if heading then
      section = heading
    elseif section and CARRIED_SECTIONS[section] then
      local state, text = line:match("^%s*[-*+]%s+%[([ /])%]%s+(%S.*)$")
      if state then
        table.insert(tasks, string.format("- [%s] %s", state, text))
      end
    end
  end
  return tasks
end

--- Template substitution: unfinished tasks from the previous daily note.
--- The `{{carryover}}` line becomes a single blank line when there is nothing
--- to carry, or the tasks surrounded by blank lines otherwise.
---@param ctx obsidian.TemplateContext
---@return string
function M.substitute(ctx)
  local dir = tostring(Obsidian.workspace.root / Obsidian.opts.daily_notes.folder)
  local current = ctx.destination_path and vim.fs.basename(tostring(ctx.destination_path)) or (os.date("%Y-%m-%d") .. ".md")
  local previous = M.previous_daily(dir, current)
  local tasks = previous and M.unfinished_tasks(vim.fn.readfile(dir .. "/" .. previous)) or {}
  if #tasks == 0 then
    return ""
  end
  return "\n" .. table.concat(tasks, "\n") .. "\n"
end

return M
