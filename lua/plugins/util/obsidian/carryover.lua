-- Carry unfinished tasks over to a new daily note.
--
-- Used as the `{{carryover}}` template substitution. It finds the most recent
-- daily note dated before the note being created (not necessarily yesterday)
-- and returns its unfinished tasks (`[ ]` and `[/]`) from the `## Plan` and
-- `## TODO` sections, so they land in the new note's `## TODO` section.
-- Tasks keep their sub-headings and nesting.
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

--- Return the child of `node` for the heading `key`, creating it if needed.
local function child(node, key)
  if not node.children[key] then
    node.children[key] = { tasks = {}, children = {}, order = {} }
    table.insert(node.order, key)
  end
  return node.children[key]
end

--- Append the headings and tasks under `node` to `out`, skipping headings
--- that have no unfinished task below them.
---@return boolean whether anything was appended
local function render(node, out)
  local found = #node.tasks > 0
  vim.list_extend(out, node.tasks)
  for _, key in ipairs(node.order) do
    local sub = {}
    if render(node.children[key], sub) then
      if #out > 0 then
        table.insert(out, "")
      end
      vim.list_extend(out, { key, "" })
      vim.list_extend(out, sub)
      found = true
    end
  end
  return found
end

--- Collect unfinished tasks from the carried sections of `lines`.
---
--- Tasks keep the `###`/`####`/... headings they belong to, and nested tasks
--- keep their indentation. Headings with the same path (e.g. in both Plan and
--- TODO) are merged, and headings without unfinished tasks are dropped. An
--- unfinished task under a finished one moves up to the nearest carried
--- ancestor's level.
---@param lines string[]
---@return string[]
function M.unfinished_tasks(lines)
  local root = { tasks = {}, children = {}, order = {} }
  local carried = false
  local headings = {} -- stack of { level, node } below the `##` section
  local parents = {} -- stack of { indent, out_indent } of carried tasks
  for _, line in ipairs(lines) do
    local hashes, title = line:match("^(#+)%s+(.-)%s*$")
    if hashes then
      local level = #hashes
      if level <= 2 then
        carried = level == 2 and CARRIED_SECTIONS[title] or false
        headings = {}
      else
        while #headings > 0 and headings[#headings].level >= level do
          table.remove(headings)
        end
        local parent = #headings > 0 and headings[#headings].node or root
        table.insert(headings, { level = level, node = child(parent, hashes .. " " .. title) })
      end
      parents = {}
    elseif carried then
      local indent, rest = line:match("^(%s*)[-*+]%s+(.*)$")
      if indent then
        while #parents > 0 and #parents[#parents].indent >= #indent do
          table.remove(parents)
        end
        local state, text = rest:match("^%[([ /])%]%s+(%S.*)$")
        if state then
          local top = parents[#parents]
          local out_indent = top and (top.out_indent .. indent:sub(#top.indent + 1)) or ""
          table.insert(parents, { indent = indent, out_indent = out_indent })
          local node = #headings > 0 and headings[#headings].node or root
          table.insert(node.tasks, string.format("%s- [%s] %s", out_indent, state, text))
        end
      end
    end
  end

  local out = {}
  render(root, out)
  return out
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
