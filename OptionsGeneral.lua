local addonName, ns = ...

local L = ns.L

-- The options window's General page, the core's own: which profile this character's settings
-- come from (and making, copying, resetting and deleting profiles), the suite's installed
-- addons with their versions, debug messages, and exporting this profile as the suite's
-- shipped defaults (Defaults.lua).
local General = {}
ns.OptionsGeneral = General

-- Every suite addon's folder name starts with this, and its title with TITLE_PREFIX (a pattern),
-- which the list leaves off.
local SUITE_PREFIX = "Jukahama_Suite_"
local TITLE_PREFIX = "^Jukahama Suite %- "

-- The page's controls that change with the profiles: the profile menus, and the buttons that ask
-- for a second click to confirm.
local controls = {}
-- The profile chosen in the copy and delete menus (nil: none chosen yet).
local duplicateFrom, deleteName
local exportPanel

-- Says why a profile change did not happen, if it did not.
local function Report(isDone, reason)
  if not isDone and reason then
    ns:Print(reason)
  end
end

-- True when a profile of that name exists.
local function ProfileExists(name)
  for _, existing in ipairs(ns.Database:GetProfileNames()) do
    if existing == name then
      return true
    end
  end
  return false
end

-- Rebuilds the profile menus that are on show, after a profile was deleted (a profile change
-- rebuilds them through Options:RefreshPages).
local function RefreshProfileMenus()
  for _, dropdown in ipairs({ controls.profile, controls.duplicate, controls.delete }) do
    if dropdown:IsVisible() then
      dropdown:GenerateMenu()
    end
  end
end

-- Makes a button ask for a second click before it acts: the first click changes its label, and
-- a second one within Style.Options.CONFIRM_SECONDS runs action; otherwise it goes back.
local function MakeConfirmButton(button, label, action)
  local timer
  local function Restore()
    timer = nil
    button:SetText(label)
  end
  button:SetScript("OnClick", function()
    if timer then
      timer:Cancel()
      Restore()
      action()
    else
      button:SetText(L["Click again to confirm"])
      timer = C_Timer.NewTimer(ns.Style.Options.CONFIRM_SECONDS, Restore)
    end
  end)
  -- Leaving the page drops a half-made confirmation.
  button:HookScript("OnHide", function()
    if timer then
      timer:Cancel()
      Restore()
    end
  end)
end

-- Fills the profile menu: every profile, and this character's own one even before it exists;
-- picking one switches this character to it.
local function BuildProfileMenu(_, root)
  local Database = ns.Database
  local names = Database:GetProfileNames()
  local own = Database:GetCharacterKey()
  local hasOwn = false
  for _, name in ipairs(names) do
    hasOwn = hasOwn or name == own
  end
  if not hasOwn then
    names[#names + 1] = own
  end
  for _, name in ipairs(names) do
    local text = name
    if name == Database.DEFAULT_PROFILE then
      text = L["Default (shared)"]
    elseif name == own then
      text = L["%s (this character)"]:format(name)
    end
    root:CreateRadio(text, function(value)
      return Database:GetProfileName() == value
    end, function(value)
      Report(Database:SetProfile(value))
    end, name)
  end
end

-- Returns a menu builder listing the profiles, checking the one stored by choose: every one but
-- the current one (with withCurrent, that too) and, with withoutDefault, the default one. With
-- none to list it says so, rather than opening empty.
local function OtherProfilesMenu(isChosen, choose, withoutDefault, withCurrent)
  return function(_, root)
    local Database = ns.Database
    local current = Database:GetProfileName()
    local count = 0
    for _, name in ipairs(Database:GetProfileNames()) do
      if (withCurrent or name ~= current)
          and not (withoutDefault and name == Database.DEFAULT_PROFILE) then
        root:CreateRadio(name, isChosen, choose, name)
        count = count + 1
      end
    end
    if count == 0 then
      root:CreateTitle(L["No other profiles yet"])
    end
  end
end

-- Creates a profile from the name typed in, as a copy of the current one, and switches to it.
local function CreateNamedProfile()
  local box = controls.newName
  local name = strtrim(box:GetText())
  if name == "" then
    return
  end
  box:SetText("")
  box:ClearFocus()
  Report(ns.Database:SetProfile(name))
end

-- Shows the export panel over the window with this profile's settings as Defaults.lua's source,
-- selected for copying.
local function ShowExport()
  exportPanel.box:SetText(ns.Database:ExportShippedDefaults())
  exportPanel:Show()
  exportPanel.box:SetFocus()
  exportPanel.box:HighlightText()
end

-- Creates the export panel, hidden: a floating panel over the options window holding the text,
-- what to do with it, and a close button. Closed with the window.
local function CreateExportPanel()
  local Style = ns.Style
  local metrics = Style.Options
  local padding = Style.Window.PADDING
  local window = ns.Options.window
  exportPanel = CreateFrame("Frame", nil, window, Style.Templates.FLOATING_PANEL)
  exportPanel:SetSize(metrics.EXPORT_WIDTH, metrics.EXPORT_HEIGHT)
  exportPanel:SetPoint("CENTER")
  exportPanel:SetFrameLevel(window:GetFrameLevel() + metrics.EXPORT_LEVEL_OFFSET)
  exportPanel:EnableMouse(true)
  exportPanel:Hide()
  Style:RegisterPopup(exportPanel)

  local text = Style:CreateText(exportPanel, "SMALL")
  text:SetPoint("TOPLEFT", padding, -padding)
  text:SetPoint("RIGHT", -padding, 0)
  text:SetText(L["Copy this (Ctrl+C) into Jukahama_Suite_Core/Defaults.lua, replacing its text."])
  local close = Style:CreateButton(exportPanel, L["Close"])
  close:SetPoint("BOTTOMRIGHT", -padding, padding)
  close:SetScript("OnClick", function()
    exportPanel:Hide()
  end)
  local scrollFrame, box = Style:CreateTextArea(exportPanel)
  scrollFrame:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -padding)
  -- Blizzard's scroll frame draws its bar outside itself, on the right: leave it room.
  scrollFrame:SetPoint("BOTTOMRIGHT", close, "TOPRIGHT", -Style.Layout.SCROLLBAR_GAP, padding)
  exportPanel.box = box
end

-- Returns the module an installed suite addon registered (Jukahama_Suite_Quest_Log ->
-- "QuestLog"), or nil for one that registers none (a data addon) or is not loaded.
local function GetAddonModule(addon)
  local name = addon:sub(#SUITE_PREFIX + 1):gsub("_", "")
  return ns:GetModule(name)
end

-- Switches a module's own debug view from its row's checkbox.
local function OnModuleDebugClick(checkbox)
  checkbox.module:SetDebugShown(checkbox:GetChecked())
end

-- Says what a module's Debug checkbox does.
local function OnModuleDebugEnter(checkbox)
  GameTooltip:SetOwner(checkbox, "ANCHOR_RIGHT")
  GameTooltip_SetTitle(GameTooltip, L["Debug"])
  GameTooltip_AddNormalLine(GameTooltip, L["Shows this module's own debug view (the map's: its "
    .. "detail level and yards per pixel)."], true)
  GameTooltip:Show()
end

-- Hides the Debug checkbox's tooltip.
local function OnModuleDebugLeave()
  GameTooltip:Hide()
end

-- Adds the installed modules as a list under column headings: name, version, a checkmark when
-- loaded, and a checkbox switching the module's own debug view where it has one (a module
-- offers one with SetDebugShown and IsDebugShown). Returns the debug checkboxes.
local function AddModuleList(Options, layout)
  local Style = ns.Style
  local columns = Style.Options.MODULE_COLUMNS
  local rowHeight = Style.Checkbox.SIZE
  local panel = layout.panel
  local checkboxes = {}

  -- Places a row's cell text at a column's offset from the row's left.
  local function AddCell(row, offset, fontKey, text)
    local cell = Style:CreateText(row, fontKey)
    cell:SetPoint("LEFT", offset, 0)
    cell:SetText(text)
    return cell
  end

  local header = CreateFrame("Frame", nil, panel)
  header:SetSize(Style.Options.TEXT_WIDTH - layout.indent, rowHeight)
  AddCell(header, 0, "HEADER", L["Module"])
  AddCell(header, columns.VERSION, "HEADER", L["Version"])
  AddCell(header, columns.LOADED, "HEADER", L["Loaded"])
  AddCell(header, columns.DEBUG, "HEADER", L["Debug"])
  Options:Place(layout, header, layout.indent, rowHeight)

  for index = 1, C_AddOns.GetNumAddOns() do
    local name, title = C_AddOns.GetAddOnInfo(index)
    if name:sub(1, #SUITE_PREFIX) == SUITE_PREFIX then
      local row = CreateFrame("Frame", nil, panel)
      row:SetSize(Style.Options.TEXT_WIDTH - layout.indent, rowHeight)
      AddCell(row, 0, "BODY", (title or name):gsub(TITLE_PREFIX, "") or name)
      AddCell(row, columns.VERSION, "BODY", C_AddOns.GetAddOnMetadata(name, "Version") or "-")
      if C_AddOns.IsAddOnLoaded(name) then
        local check = row:CreateTexture(nil, "ARTWORK")
        check:SetAtlas(Style.Atlases.CHECKMARK)
        check:SetSize(Style.Options.CHECK_SIZE, Style.Options.CHECK_SIZE)
        check:SetPoint("LEFT", columns.LOADED, 0)
      else
        AddCell(row, columns.LOADED, "MUTED", "-")
      end
      local module = C_AddOns.IsAddOnLoaded(name) and GetAddonModule(name)
      if module and module.SetDebugShown then
        local checkbox = Style:CreateCheckbox(row, "")
        checkbox:SetPoint("LEFT", columns.DEBUG, 0)
        checkbox.module = module
        checkbox:SetScript("OnClick", OnModuleDebugClick)
        checkbox:SetScript("OnEnter", OnModuleDebugEnter)
        checkbox:SetScript("OnLeave", OnModuleDebugLeave)
        checkboxes[#checkboxes + 1] = checkbox
      else
        AddCell(row, columns.DEBUG, "MUTED", "-")
      end
      Options:Place(layout, row, layout.indent, rowHeight)
    end
  end
  return checkboxes
end

-- Builds the page the first time it is shown.
local function BuildPage(panel)
  local Options = ns.Options
  local Database = ns.Database
  local Style = ns.Style
  local layout = Options:CreateLayout(panel)
  Options:AddHeading(layout, L["General"], "HEADING")
  Options:AddDescription(layout, L["Settings for the whole suite: profiles, the installed "
    .. "modules and their versions, and the defaults new players start with."])

  Options:AddHeading(layout, L["Profile"], "HEADER")
  Options:AddDescription(layout, L["A profile holds every module's settings. Every character "
    .. "starts on the shared Default profile, so changing it changes all characters on it; a "
    .. "character can have a profile of its own, or share a named one with others."])
  controls.profile = Options:AddDropdown(layout, L["Current profile"], BuildProfileMenu,
    L["The profile this character's settings come from. Picking this character's own profile "
    .. "the first time makes it as a copy of the current one."])

  -- The text box's art reaches past its left edge: set it in so it lines up with the dropdowns.
  local inset = Style.Options.EDIT_BOX_ART_INSET
  local boxHolder = CreateFrame("Frame", nil, layout.panel)
  boxHolder:SetSize(Style.Options.DROPDOWN_WIDTH, Style.Toolbar.SEARCH_HEIGHT)
  controls.newName = Style:CreateEditBox(boxHolder, Style.Options.DROPDOWN_WIDTH - inset)
  controls.newName:SetPoint("LEFT", inset, 0)
  controls.newName:SetScript("OnEnterPressed", CreateNamedProfile)
  controls.newName:SetScript("OnEscapePressed", controls.newName.ClearFocus)
  local newTooltip = L["Type a name, then Create (or press Enter): a new profile, starting as a "
    .. "copy of the current one, which this character switches to and others can choose too."]
  Options:AddRow(layout, L["New profile"], boxHolder, newTooltip)
  Options:AddRowButton(boxHolder, L["Create"], CreateNamedProfile, newTooltip)

  local duplicateTooltip = L["Choose a profile, then Duplicate: a copy of it is made under a new "
    .. "name, which any character can then choose. This character's profile does not change."]
  controls.duplicate = Options:AddDropdown(layout, L["Duplicate profile"], OtherProfilesMenu(
    function(name) return duplicateFrom == name end,
    function(name) duplicateFrom = name end, false, true), duplicateTooltip)
  -- Shown until a profile is chosen, and again after the chosen one is gone.
  controls.duplicate:SetDefaultText(L["Choose a profile"])
  Options:AddRowButton(controls.duplicate, L["Duplicate"], function()
    if duplicateFrom and ProfileExists(duplicateFrom) then
      ns:Print(L["Made the profile %s."]:format(Database:DuplicateProfile(duplicateFrom)))
      RefreshProfileMenus()
    end
  end, duplicateTooltip)

  local deleteTooltip = L["Choose a profile, then Delete (click twice). Characters using it, "
    .. "this one too, go back to the Default profile, which cannot be deleted."]
  controls.delete = Options:AddDropdown(layout, L["Delete profile"], OtherProfilesMenu(
    function(name) return deleteName == name end,
    function(name) deleteName = name end, true, true), deleteTooltip)
  controls.delete:SetDefaultText(L["Choose a profile"])
  local delete = Options:AddRowButton(controls.delete, L["Delete"], nil, deleteTooltip)
  MakeConfirmButton(delete, L["Delete"], function()
    if deleteName and ProfileExists(deleteName) then
      -- The profile this character is on: back to Default first, then it can go.
      if deleteName == Database:GetProfileName() then
        local isDone, reason = Database:SetProfile(Database.DEFAULT_PROFILE)
        if not isDone then
          Report(isDone, reason)
          return
        end
      end
      Database:DeleteProfile(deleteName)
      if duplicateFrom == deleteName then
        duplicateFrom = nil
      end
      deleteName = nil
      RefreshProfileMenus()
    end
  end)

  -- No control to choose from: an empty one keeps the button in the buttons' column.
  local resetHolder = CreateFrame("Frame", nil, layout.panel)
  resetHolder:SetSize(Style.Options.DROPDOWN_WIDTH, Style.Button.HEIGHT)
  local resetTooltip = L["Puts every setting of the current profile back to the suite's "
    .. "defaults (click twice). Other profiles, and your map pins, are left alone."]
  Options:AddRow(layout, L["Reset current profile"], resetHolder, resetTooltip)
  local reset = Options:AddRowButton(resetHolder, L["Reset"], nil, resetTooltip)
  MakeConfirmButton(reset, L["Reset"], function()
    Report(Database:ResetProfile())
  end)

  Options:AddHeading(layout, L["Troubleshooting"], "HEADER")
  local debugBlock, debugTop, debugBottom, moduleChecks

  -- Shows the debug block (installed modules, defaults export) while debug mode is on, the
  -- page's height following; switching debug mode off (isSwitched) also closes every module's
  -- debug view.
  local function ApplyDebugMode(isSwitched)
    local isOn = Database.core.debugMode
    debugBlock:SetShown(isOn)
    Options:SetPageHeight(panel, isOn and debugBottom or debugTop)
    if isSwitched and not isOn then
      for _, checkbox in ipairs(moduleChecks) do
        if checkbox.module:IsDebugShown() then
          checkbox.module:SetDebugShown(false)
        end
      end
    end
  end

  Options:AddCheckbox(layout, L["Enable debug mode"], function()
    return Database.core.debugMode
  end, function(checkbox)
    Database.core.debugMode = checkbox:GetChecked()
    ApplyDebugMode(true)
  end, L["Shows the tools below for finding problems: the installed modules with their "
    .. "versions and debug views, and the shipped defaults export."])
  Options:AddCheckbox(layout, L["Enable debug messages in chatlog"], function()
    return Database.core.debug
  end, function(checkbox)
    Database.core.debug = checkbox:GetChecked()
  end, L["Writes to chat why the suite quietly did not do something (also /juka debug). For "
    .. "the whole account."])
  Options:AddCheckbox(layout, L["Enable logs recording"], function()
    return Database.core.logRecording
  end, function(checkbox)
    Database.core.logRecording = checkbox:GetChecked()
    ns.DebugLog:Apply()
  end, L["Keeps a log of the suite's debug messages, windows' opening times, stutters, frame "
    .. "rate and memory in the saved settings, written on /reload or logout, to help track "
    .. "down a problem (also /juka log on and off). For the whole account."])

  -- The debug block: its own layout in a frame at the end of the page, so hiding it only
  -- shortens the page.
  debugTop = layout.offset
  local gap = Style.Options.SECTION_GAP
  debugBlock = CreateFrame("Frame", nil, panel)
  debugBlock:SetPoint("TOPLEFT", 0, -(debugTop + gap))
  debugBlock:SetPoint("RIGHT")
  local block = Options:CreateLayout(debugBlock)
  block.indent = Style.Options.CONTROL_INDENT
  Options:AddHeading(block, L["Installed modules"], "HEADER")
  moduleChecks = AddModuleList(Options, block)
  -- A module's debug view can also be switched by its own command (/juka debug-map).
  debugBlock:SetScript("OnShow", function()
    for _, checkbox in ipairs(moduleChecks) do
      checkbox:SetChecked(checkbox.module:IsDebugShown())
    end
  end)
  Options:AddHeading(block, L["Defaults for new players"], "HEADER")
  Options:AddDescription(block, L["For the suite's author: the settings of this profile that "
    .. "differ from the built-in defaults, as the text of Jukahama_Suite_Core/Defaults.lua. "
    .. "Shipped with the suite, they become the starting settings of new players, new "
    .. "profiles and reset profiles; saved settings are never changed. Window positions are "
    .. "left out."])
  Options:AddButton(block, L["Export as shipped defaults"], ShowExport)
  CreateExportPanel()
  debugBlock:SetHeight(math.max(1, block.offset))
  debugBottom = debugTop + gap + block.offset
  -- The page's own layout ends where the block does; ApplyDebugMode sets the height it shows.
  layout.offset = debugBottom
  panel.layout = layout
  ApplyDebugMode(false)
end

-- Builds the Credits page: every source the suite's data and art come from (ns.CREDITS), with
-- what it is used for, its licence and where it lives; those reached through another under it.
local function BuildCreditsPage(panel)
  local Options, Style = ns.Options, ns.Style
  local layout = Options:CreateLayout(panel)
  Options:AddHeading(layout, L["Credits"], "HEADING")
  Options:AddDescription(layout, L["The suite's data and art come from these sources, with "
    .. "thanks. Their licences travel with the data that uses them."])
  local nameHex, mutedHex = Style.Colors.NAME_HEX, Style.Colors.MUTED_HEX
  local reached = {}
  for _, credit in ipairs(ns.CREDITS) do
    if credit.through then
      reached[#reached + 1] = credit
    else
      Options:AddDescription(layout, ("%s: %s %s"):format(Style:Colorize(credit.name, nameHex),
        credit.use, Style:Colorize(("(%s; %s)"):format(credit.licence, credit.url), mutedHex)))
    end
  end
  -- The sources reached through another, under the one they came through.
  local throughName
  for _, credit in ipairs(reached) do
    if credit.through ~= throughName then
      throughName = credit.through
      Options:AddDescription(layout, L["Through %s:"]:format(throughName))
    end
    Options:AddDescription(layout, ("  %s %s"):format(Style:Colorize(credit.name, nameHex),
      Style:Colorize(("(%s; %s)"):format(credit.licence, credit.url), mutedHex)))
  end
end

-- Registers the General page, first in the options window, and the Credits page under it.
function General:Register()
  local icons = ns.Style.Options.NAV_ICONS
  ns.Options:RegisterCorePage("General", L["General"], BuildPage, icons.general)
  ns.Options:RegisterCorePage("Credits", L["Credits"], BuildCreditsPage, icons.credits)
end
