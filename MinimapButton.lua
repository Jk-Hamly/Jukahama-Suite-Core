local addonName, ns = ...

local L = ns.L

-- Used every frame while dragging.
local math_atan2, math_cos, math_sin = math.atan2, math.cos, math.sin
local math_rad, math_deg = math.rad, math.deg
local GetCursorPosition, IsControlKeyDown = GetCursorPosition, IsControlKeyDown
local math_floor = math.floor
local Minimap = Minimap

local MinimapButton = {}
ns.MinimapButton = MinimapButton

-- Places the button on the minimap rim at an angle in degrees (0 = east, counter-clockwise).
local function PlaceAtAngle(button, angle)
  local radius = Minimap:GetWidth() / 2 + ns.Style.Minimap.RADIUS_OFFSET
  local radians = math_rad(angle)
  -- SetPoint offsets are in the button's own units, which its scale enlarges.
  local scale = button:GetScale()
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math_cos(radians) * radius / scale,
    math_sin(radians) * radius / scale)
end

-- Returns the cursor's angle around the minimap centre, in degrees.
local function GetCursorAngle()
  local centerX, centerY = Minimap:GetCenter()
  local scale = Minimap:GetEffectiveScale()
  local cursorX, cursorY = GetCursorPosition()
  return math_deg(math_atan2(cursorY / scale - centerY, cursorX / scale - centerX))
end

-- Button on the rim -> its settings (their angle is where it sits), and the function saying
-- whether it is locked in place (nil: never).
local rimSettings, lockChecks = {}, {}

-- Moves the button to follow the cursor and stores the new angle; with Ctrl held, the angle
-- snaps to the nearest step of Style.Minimap.SNAP_DEGREES.
local function FollowCursor(button)
  local settings = rimSettings[button]
  local angle = GetCursorAngle()
  if IsControlKeyDown() then
    local step = ns.Style.Minimap.SNAP_DEGREES
    angle = math_floor(angle / step + 0.5) * step
  end
  settings.angle = angle
  PlaceAtAngle(button, settings.angle)
end

-- Follows the cursor while dragging, throttled to the Style drag rate.
local function OnDragUpdate(button, elapsed)
  button.dragElapsed = button.dragElapsed + elapsed
  if button.dragElapsed < ns.Style.Minimap.DRAG_INTERVAL then
    return
  end
  button.dragElapsed = 0
  FollowCursor(button)
end

-- Begins dragging the button around the minimap rim, unless it is locked.
local function OnDragStart(button)
  local isLocked = lockChecks[button]
  if isLocked and isLocked() then
    return
  end
  GameTooltip:Hide()
  button.dragElapsed = 0
  button:SetScript("OnUpdate", OnDragUpdate)
end

-- Ends dragging and places the button exactly where it was dropped.
local function OnDragStop(button)
  if not button:GetScript("OnUpdate") then
    return
  end
  button:SetScript("OnUpdate", nil)
  FollowCursor(button)
end

-- Puts a round button (Style:CreateMinimapButton) on the minimap's rim at settings.angle, and
-- lets the player drag it round the rim, storing the new angle in settings. isLocked, if given,
-- is asked as each drag starts; while it returns true the button stays put.
function MinimapButton:AttachToRim(button, settings, isLocked)
  if type(settings) ~= "table" or type(settings.angle) ~= "number" then
    error("Jukahama: MinimapButton:AttachToRim(button, settings) needs settings with an angle", 2)
  end
  rimSettings[button], lockChecks[button] = settings, isLocked
  button:RegisterForDrag("LeftButton")
  button:SetScript("OnDragStart", OnDragStart)
  button:SetScript("OnDragStop", OnDragStop)
  PlaceAtAngle(button, settings.angle)
end

-- Toggles the main window.
local function OnClick()
  ns.Options:Toggle()
end

-- Shows the button's tooltip.
local function OnEnter(button)
  GameTooltip:SetOwner(button, "ANCHOR_LEFT")
  GameTooltip_SetTitle(GameTooltip, L["Jukahama Suite"])
  GameTooltip_AddInstructionLine(GameTooltip, L["Click to open or close the control panel."])
  GameTooltip_AddInstructionLine(GameTooltip, L["Drag to move this button (Ctrl snaps it)."])
  GameTooltip:Show()
end

-- Hides the button's tooltip.
local function OnLeave()
  GameTooltip:Hide()
end

-- Puts a button attached with AttachToRim back on the rim, after its scale changed.
function MinimapButton:UpdatePosition(button)
  PlaceAtAngle(button, rimSettings[button].angle)
end

-- Creates the minimap button at its saved angle.
function MinimapButton:Initialize()
  local Style = ns.Style
  local button = Style:CreateMinimapButton("Jukahama_MinimapButton", Style.Textures.SUITE_ICON)
  button:RegisterForClicks("LeftButtonUp")
  button:SetScript("OnClick", OnClick)
  button:SetScript("OnEnter", OnEnter)
  button:SetScript("OnLeave", OnLeave)
  self:AttachToRim(button, ns.Database.core.minimap)
  self.button = button
end
