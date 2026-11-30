local addonName, ns = ...

local InCombatLockdown = InCombatLockdown

local Movers = {}
ns.Movers = Movers

-- frame -> layout table { isPlaced, point, relativePoint, x, y [, width, height] }
local layouts = {}
-- frame -> function that applies its layout, made once so the combat queue can dedupe it.
local applyFunctions = {}
-- handle or grip -> the frame it moves or sizes
local targets = {}
-- frame -> true while the player is moving or sizing it
local isMoving = {}
-- Blizzard panel -> stand-in state, and suite window -> the same state (see StandInFor).
local standInsByPanel = {}
-- Blizzard panel -> its own width, while a module has it widened (see SetPanelWidth).
local originalPanelWidths = {}
local standInsByWindow = {}

-- True when the frame cannot be touched until combat ends.
local function IsLocked(frame)
  return InCombatLockdown() and frame:IsProtected()
end

-- Limits value to [minimum, maximum]; a maximum of 0 means unbounded.
local function Clamp(value, minimum, maximum)
  if value < minimum then
    return minimum
  end
  if maximum > 0 and value > maximum then
    return maximum
  end
  return value
end

-- Anchors (and sizes, when the layout stores a size) a frame from its saved layout.
local function ApplyLayout(frame)
  local layout = layouts[frame]
  if not layout.isPlaced then
    return
  end
  frame:ClearAllPoints()
  frame:SetPoint(layout.point, UIParent, layout.relativePoint, layout.x, layout.y)
  if layout.width and layout.height then
    local minWidth, minHeight, maxWidth, maxHeight = frame:GetResizeBounds()
    frame:SetSize(Clamp(layout.width, minWidth, maxWidth),
      Clamp(layout.height, minHeight, maxHeight))
  end
end

-- Copies the frame's current anchor (and size) into its layout.
local function SaveLayout(frame)
  local layout = layouts[frame]
  local point, _, relativePoint, x, y = frame:GetPoint(1)
  layout.point, layout.relativePoint, layout.x, layout.y = point, relativePoint, x, y
  layout.isPlaced = true
  if layout.width and layout.height then
    layout.width, layout.height = frame:GetSize()
  end
end

-- True while a stand-in's Blizzard panel is shown for a session the suite window handles.
local function IsStandInActive(state)
  return state.panel:IsShown() and (not state.isActive or state.isActive())
end

-- Sends a stand-in's Blizzard panel off screen; it must stay shown, but never be seen or clicked.
local function MovePanelAway(state)
  state.isMovingPanel = true
  state.panel:ClearAllPoints()
  state.panel:SetPoint("TOPRIGHT", UIParent, "TOPLEFT", ns.Style.Window.OFFSCREEN_OFFSET_X, 0)
  state.isMovingPanel = false
end

-- Moves a stand-in window to where the panel manager last put the Blizzard panel, unless the
-- player dragged the window.
local function DockStandIn(state)
  local window = state.window
  if not window or state.layout.isPlaced or not state.dockPoint then
    return
  end
  local scale = window:GetScale()
  window:ClearAllPoints()
  window:SetPoint(state.dockPoint, UIParent, state.dockRelativePoint, state.dockX / scale,
    state.dockY / scale)
end

-- Gives the Blizzard panel the window's size while docked, so other panels open beside it, or a
-- sliver once the window was dragged, so they take its place. The panel manager reads the size.
local function SyncPanelSize(state)
  local window = state.window
  if not window or not IsStandInActive(state) then
    return
  end
  local panel = state.panel
  if not state.originalWidth then
    state.originalWidth, state.originalHeight = panel:GetSize()
  end
  if state.layout.isPlaced then
    panel:SetWidth(ns.Style.Window.DETACHED_PANEL_WIDTH)
  else
    panel:SetSize(window:GetSize())
  end
end

-- The panel manager placed the Blizzard panel: remember the spot, dock the window there and send
-- the panel back off screen.
local function OnPanelPlaced(panel, point, relativeTo, relativePoint, x, y)
  local state = standInsByPanel[panel]
  if state.isMovingPanel or (state.isActive and not state.isActive()) then
    return
  end
  if (relativeTo == "UIParent" or relativeTo == UIParent) and type(x) == "number" then
    -- The manager divides by the panel's scale; keep the spot in screen terms.
    local scale = panel:GetScale()
    state.dockPoint, state.dockRelativePoint = point, relativePoint
    state.dockX, state.dockY = x * scale, y * scale
    DockStandIn(state)
  end
  MovePanelAway(state)
end

-- The Blizzard panel opened for a session the suite window handles: keep it out of sight.
local function OnPanelShow(panel)
  local state = standInsByPanel[panel]
  if IsStandInActive(state) then
    MovePanelAway(state)
    SyncPanelSize(state)
  end
end

-- The session ended: give the Blizzard panel its own size back for whoever opens it next.
local function OnPanelHide(panel)
  local state = standInsByPanel[panel]
  if state.originalWidth then
    panel:SetSize(state.originalWidth, state.originalHeight)
    state.originalWidth, state.originalHeight = nil, nil
  end
end

-- Keeps the Blizzard panel's size in step with the window's.
local function OnStandInSizeChanged(window)
  SyncPanelSize(standInsByWindow[window])
end

-- A drag only lasts while the window is open; next time it opens where Blizzard puts it.
local function OnStandInHide(window)
  local state = standInsByWindow[window]
  state.layout.isPlaced = false
  DockStandIn(state)
end

-- Ends a move or resize and stores the result.
local function FinishMoving(frame)
  if not isMoving[frame] then
    return
  end
  isMoving[frame] = nil
  frame:StopMovingOrSizing()
  -- The layout is saved by us; keep the client's layout cache from restoring it as well.
  frame:SetUserPlaced(false)
  SaveLayout(frame)
  -- A dragged stand-in no longer takes room among Blizzard's panels.
  local state = standInsByWindow[frame]
  if state then
    SyncPanelSize(state)
  end
end

-- Starts moving the target frame when its handle is dragged.
local function OnHandleDragStart(handle)
  local frame = targets[handle]
  if IsLocked(frame) then
    return
  end
  isMoving[frame] = true
  frame:StartMoving()
end

-- Stops moving when the handle drag ends.
local function OnHandleDragStop(handle)
  FinishMoving(targets[handle])
end

-- Starts resizing from the bottom-right corner on a left click.
local function OnGripMouseDown(grip, mouseButton)
  local frame = targets[grip]
  if mouseButton ~= "LeftButton" or IsLocked(frame) then
    return
  end
  isMoving[frame] = true
  frame:StartSizing("BOTTOMRIGHT")
end

-- Stops resizing when the grip is released.
local function OnGripMouseUp(grip)
  FinishMoving(targets[grip])
end

-- Closing a frame mid-drag would otherwise leave it stuck to the cursor.
local function OnTargetHide(frame)
  FinishMoving(frame)
end

-- Checks the arguments shared by the public functions.
local function CheckFrame(frame, caller)
  if type(frame) ~= "table" or type(frame.SetPoint) ~= "function" then
    error(("Jukahama: Movers:%s needs a frame"):format(caller), 3)
  end
end

-- Puts a frame under Movers' control and applies its layout.
function Movers:Register(frame, layout)
  CheckFrame(frame, "Register")
  if type(layout) ~= "table" or type(layout.isPlaced) ~= "boolean" then
    error("Jukahama: Movers:Register(frame, layout) needs a layout with boolean isPlaced", 2)
  end
  if not applyFunctions[frame] then
    applyFunctions[frame] = function()
      ApplyLayout(frame)
    end
    frame:HookScript("OnHide", OnTargetHide)
  end
  layouts[frame] = layout
  self:Apply(frame)
end

-- Re-applies a registered frame's layout, waiting for combat to end if the frame is protected.
function Movers:Apply(frame)
  CheckFrame(frame, "Apply")
  if not layouts[frame] then
    error("Jukahama: Movers:Apply(frame) called for a frame that was never registered", 2)
  end
  if IsLocked(frame) then
    ns.Combat:Queue(applyFunctions[frame])
  else
    ApplyLayout(frame)
  end
end

-- Restores a registered frame's layout from a defaults table and applies it.
function Movers:Reset(frame, defaultLayout)
  CheckFrame(frame, "Reset")
  local layout = layouts[frame]
  if not layout then
    error("Jukahama: Movers:Reset(frame) called for a frame that was never registered", 2)
  end
  for key, value in pairs(defaultLayout) do
    layout[key] = value
  end
  self:Apply(frame)
  local state = standInsByWindow[frame]
  if state then
    DockStandIn(state)
    SyncPanelSize(state)
  end
end

-- Takes over a Blizzard panel that has to stay shown while a suite window replaces it (its OnHide
-- ends an NPC session). Call once the panel exists, before the window does. isActive() may say
-- when the suite handles a session; when it returns false the panel is left alone.
function Movers:StandInFor(panel, isActive)
  CheckFrame(panel, "StandInFor")
  if standInsByPanel[panel] then
    error("Jukahama: Movers:StandInFor was already called for this panel", 2)
  end
  if isActive ~= nil and type(isActive) ~= "function" then
    error("Jukahama: Movers:StandInFor(panel, isActive) needs isActive to be a function", 2)
  end
  standInsByPanel[panel] = { panel = panel, isActive = isActive }
  hooksecurefunc(panel, "SetPoint", OnPanelPlaced)
  panel:HookScript("OnShow", OnPanelShow)
  panel:HookScript("OnHide", OnPanelHide)
end

-- Docks a registered window where Blizzard shows the panel it stands in for, until the player
-- drags it; the drag lasts until the window closes. Its Movers layout's isPlaced marks the drag.
function Movers:DockToPanel(window, panel)
  CheckFrame(window, "DockToPanel")
  local state = standInsByPanel[panel]
  if not state then
    error("Jukahama: Movers:DockToPanel needs a panel passed to Movers:StandInFor first", 2)
  end
  if not layouts[window] then
    error("Jukahama: Movers:DockToPanel needs a window registered with Movers:Register", 2)
  end
  state.window = window
  state.layout = layouts[window]
  standInsByWindow[window] = state
  window:HookScript("OnSizeChanged", OnStandInSizeChanged)
  window:HookScript("OnHide", OnStandInHide)
  DockStandIn(state)
end

-- Lets the player drag a registered frame by a handle frame.
function Movers:AttachDragHandle(frame, handle)
  CheckFrame(frame, "AttachDragHandle")
  if not layouts[frame] then
    error("Jukahama: Movers:AttachDragHandle needs a registered frame", 2)
  end
  targets[handle] = frame
  frame:SetMovable(true)
  handle:EnableMouse(true)
  handle:RegisterForDrag("LeftButton")
  handle:SetScript("OnDragStart", OnHandleDragStart)
  handle:SetScript("OnDragStop", OnHandleDragStop)
end

-- Lets the player resize a registered frame with a grip; the layout must store a size.
function Movers:AttachResizeGrip(frame, grip)
  CheckFrame(frame, "AttachResizeGrip")
  local layout = layouts[frame]
  if not layout or not layout.width or not layout.height then
    error("Jukahama: Movers:AttachResizeGrip needs a registered frame whose layout has a size", 2)
  end
  targets[grip] = frame
  frame:SetResizable(true)
  grip:SetScript("OnMouseDown", OnGripMouseDown)
  grip:SetScript("OnMouseUp", OnGripMouseUp)
end

-- Widens a Blizzard panel a module builds onto (a tab of its own in it) to width while that
-- part is on show; width nil gives the panel its own width back. Modules never resize Blizzard
-- panels themselves (CLAUDE.md section 8).
function Movers:SetPanelWidth(panel, width)
  CheckFrame(panel, "SetPanelWidth")
  if width ~= nil and type(width) ~= "number" then
    error("Jukahama: Movers:SetPanelWidth(panel, width) needs width to be a number or nil", 2)
  end
  if width then
    if not originalPanelWidths[panel] then
      originalPanelWidths[panel] = panel:GetWidth()
    end
    panel:SetWidth(width)
  elseif originalPanelWidths[panel] then
    panel:SetWidth(originalPanelWidths[panel])
    originalPanelWidths[panel] = nil
  end
end
