-- SUPER+SHIFT+F: fullscreen the focused window on a workspace of its own.
--
-- Fullscreen covers the other windows on its workspace. So a window that shares
-- its workspace first moves to a free one (focus follows) and goes fullscreen
-- there. When it leaves fullscreen, by this bind or on its own (an app's F11 or
-- Escape), it moves back to the workspace it came from. A window that's alone on
-- its workspace just goes fullscreen in place.
--
-- Fullscreen an app requests by itself (a video's fullscreen button, a game)
-- stays in place. A config reload forgets where moved windows came from.

local M = {}

-- Workspaces to move to: the ones the Quickshell bar shows (Config.workspaceCount).
local FIRST, LAST = 1, 9

-- Window address -> id of the workspace it was moved away from.
local origin = {}

-- First workspace id that doesn't exist yet, so moving there creates it on the
-- current monitor. (An existing empty workspace is one shown on some monitor.)
local function freeWorkspace()
    for id = FIRST, LAST do
        if not hl.get_workspace(id) then
            return id
        end
    end
end

function M.toggle()
    local win = hl.get_active_window()
    if not win then
        return
    end

    if (win.fullscreen or 0) >= 2 then
        -- The window.fullscreen handler below moves it back.
        hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "unset", window = win }))
        return
    end

    local ws = win.workspace
    if ws and not ws.special and ws.windows > 1 then
        local target = freeWorkspace()
        if target then
            origin[win.address] = ws.id
            hl.dispatch(hl.dsp.window.move({ workspace = target, window = win }))
        end
    end
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "set", window = win }))
end

hl.on("window.fullscreen", function(win)
    local from = win and origin[win.address]
    if not from or (win.fullscreen or 0) ~= 0 then
        return
    end
    origin[win.address] = nil
    hl.dispatch(hl.dsp.window.move({ workspace = from, window = win }))
end)

hl.on("window.close", function(win)
    if win then
        origin[win.address] = nil
    end
end)

hl.bind("SUPER + SHIFT + F", M.toggle)

return M
