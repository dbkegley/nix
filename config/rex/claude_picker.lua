-- Claude Code block picker: lists every block, in every session, where
-- Claude Code reports its status, and focuses the block you pick.

local function call(sid, bid, method)
  return rex.call("block.method", { session_id = sid, block_id = bid, method = method })
end

-- Claude Code reports its state over OSC 7501 with app "claude-code".
-- Return that state (such as working or blocked), or nil for other blocks.
local function claude_state(sid, bid)
  local res = call(sid, bid, "program_status")
  for _, r in ipairs(res and res.records or {}) do
    if (r.effective_app or r.app) == "claude-code" then return r.state end
  end
end

rex.action{
  name     = "claude_blocks",
  title    = "Go to Claude Code Session…",
  keywords = "claude agent block pane buffer switch",
  run      = function(ctx)
    local items, targets = {}, {}
    local list = rex.call("session.list") or {}
    for _, s in ipairs(list.sessions or {}) do
      local blocks = rex.session.list_blocks{ session_id = s.session_id } or {}
      for _, b in ipairs(blocks.blocks or {}) do
        local state = b.placement == "placed" and claude_state(s.session_id, b.block_id)
        if state then
          local title = call(s.session_id, b.block_id, "title") or {}
          targets[b.block_id] = { session_id = s.session_id, window_id = b.window_id }
          items[#items + 1] = {
            id       = b.block_id,
            title    = title.title ~= "" and title.title or "Claude Code",
            subtitle = s.label,
            detail   = state,
            icon     = "terminal",
          }
        end
      end
    end

    local id = rex.ui.pick{
      title       = #items > 0 and "Claude Code sessions" or "No Claude Code sessions",
      placeholder = "Filter Claude Code sessions",
      items       = items,
    }
    if id == nil then return end

    -- The app can only be told which session and tab to show, not which
    -- pane. focus_block sets the tab's focused pane on the server, and the
    -- app uses it unless it remembers another pane for that tab.
    local t = targets[id]
    rex.session.focus_block{ session_id = t.session_id, block_id = id }
    rex.client.queue("session.select", { session_id = t.session_id, window_id = t.window_id })
  end,
}
