local addonName, ns = ...

local L = ns.L

-- The settings every browser window shares, as option page sections (see Browser.lua).
local Browser = ns.Browser

-- Adds a browser's settings to an options page (General, Grid view and List view sections): those
-- the window does not set itself. spec: db, onChange (runs after any change).
function Browser:AddOptions(layout, spec)
  local Options = ns.Options
  local db, onChange = spec.db, spec.onChange
  local limits = self.LIMITS
  local controls = {}

  -- Names the row sliders for what they do: the window's height, or its limit while resizing.
  local function UpdateRowLabels()
    local text = db.autoSize and L["Most rows"] or L["Rows"]
    controls.gridRowsLabel:SetText(text)
    controls.listRowsLabel:SetText(text)
  end

  -- Stores a setting and lets the module re-apply its settings.
  local function SetValue(key, value)
    db[key] = value
    onChange()
  end

  -- Returns a function reading one setting, so a control follows a profile change.
  local function Get(key)
    return function()
      return db[key]
    end
  end

  -- The view (grid or list) and the sort are set in the window itself (its toggle and column
  -- headers), so they have no control here.
  Options:AddHeading(layout, L["Window"], "HEADER")
  Options:AddDescription(layout, L["Switch between the grid and the list, and sort the list, in "
    .. "the window itself."])
  Options:AddCheckbox(layout, L["Resize to fit what is on show"], Get("autoSize"), function(box)
    db.autoSize = box:GetChecked()
    UpdateRowLabels()
    onChange()
  end, L["The window shrinks to the things on show, up to the most rows below, instead of "
    .. "keeping its size."])

  Options:AddHeading(layout, L["Grid view"], "HEADER")
  Options:AddSlider(layout, L["Columns"], Get("gridColumns"), limits.MIN_COLUMNS,
    limits.MAX_COLUMNS, function(value) SetValue("gridColumns", value) end,
    L["How many tiles side by side."])
  controls.gridRowsLabel = Options:AddSlider(layout, L["Rows"], Get("gridRows"),
    limits.MIN_ROWS, limits.MAX_ROWS, function(value) SetValue("gridRows", value) end,
    L["How many rows of tiles show before the grid scrolls."])

  Options:AddHeading(layout, L["List view"], "HEADER")
  controls.listRowsLabel = Options:AddSlider(layout, L["Rows"], Get("listRows"),
    limits.MIN_LIST_ROWS, limits.MAX_LIST_ROWS, function(value) SetValue("listRows", value) end,
    L["How many rows show before the list scrolls."])

  UpdateRowLabels()
  -- The row labels name what the sliders do, which the resize setting changes.
  local refreshers = layout.panel.refreshers
  refreshers[#refreshers + 1] = UpdateRowLabels
end

-- Registers a module's whole options page for its browser window, with its icon in the options
-- window's navigation: its title and description, the shared settings above, then a button that
-- puts the window back where it opens by default. addOptions(layout), if given, adds the
-- module's own settings after the shared ones. The module needs Browser:CreateDefaults
-- settings, and its window, once made, in module.browser.
function Browser:RegisterOptionsPage(module, title, description, icon, addOptions)
  local Options = ns.Options

  -- Lets the module's window, if it has one yet, pick up a changed setting.
  local function OnSettingChanged()
    if module.browser then
      module.browser:ApplySettings()
    end
  end

  -- Puts the module's window back where it opens by default.
  local function OnResetClick()
    if module.browser then
      module.browser:ResetLayout()
    end
  end

  -- Builds the page the first time it is shown.
  local function BuildPage(panel)
    local layout = Options:CreateLayout(panel)
    Options:AddHeading(layout, title, "HEADING")
    if description then
      Options:AddDescription(layout, description)
    end
    self:AddOptions(layout, { db = module.db, onChange = OnSettingChanged })
    if addOptions then
      addOptions(layout)
    end
    Options:AddHeading(layout, L["Position"], "HEADER")
    Options:AddButton(layout, L["Reset window position"], OnResetClick,
      L["Puts the window back where it opens by default, beside where Blizzard's would be."])
  end

  Options:RegisterPage(module.name, title, BuildPage, icon)
end
