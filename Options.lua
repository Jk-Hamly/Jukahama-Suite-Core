local addonName, ns = ...

local L = ns.L

-- The options shell: the suite's control window, with a navigation column (the General page,
-- then a "Modules" group of each module's page) and the chosen page on the right, scrolling
-- when it runs long. Pages lay out their controls with the helpers below, which give every
-- setting the same look, a tooltip saying what it does, and its value again after a profile
-- change (when it is given as a function that reads it).
local Options = {}
ns.Options = Options

-- Registered pages in registration order: { key, title, build, icon, isCore, panel, navButton }.
local pages = {}
local pagesByKey = {}
local selectedPage
-- True while controls are set from the settings (RefreshPages), so their handlers stay quiet.
local isRefreshing = false

-- Returns a control's value: value itself, or what it returns when it is a function.
local function Resolve(value)
  if type(value) == "function" then
    return value()
  end
  return value
end

-- Shows the tooltip of the setting under the pointer: its name, and what it does.
local function ShowSettingTooltip(owner)
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  GameTooltip_SetTitle(GameTooltip, owner.tooltipTitle)
  GameTooltip_AddNormalLine(GameTooltip, owner.tooltipText, true)
  GameTooltip:Show()
end

-- Hides a setting's tooltip.
local function HideSettingTooltip()
  GameTooltip:Hide()
end

-- Gives region a tooltip (title and text) while the pointer is over it; none without text.
local function AttachTooltip(region, title, text)
  if not text then
    return
  end
  region.tooltipTitle, region.tooltipText = title, text
  region:HookScript("OnEnter", ShowSettingTooltip)
  region:HookScript("OnLeave", HideSettingTooltip)
end

-- Adds a function that sets a control from the settings again after a profile change.
local function AddRefresher(layout, refresh)
  local refreshers = layout.panel.refreshers
  refreshers[#refreshers + 1] = refresh
end

-- Builds a page the first time it is shown, its height from what it laid out.
local function BuildPage(page)
  local metrics = ns.Style.Options
  local panel = CreateFrame("Frame", nil, Options.window.scrollChild)
  panel:SetPoint("TOPLEFT", metrics.PAGE_INSET, -metrics.PAGE_INSET)
  panel:SetPoint("RIGHT", -metrics.PAGE_INSET, 0)
  panel.refreshers = {}
  page.build(panel)
  -- A page that set its own height (part of it hidden) keeps it.
  if not panel.isHeightSet then
    panel:SetHeight(math.max(1, panel.layout and panel.layout.offset or 1))
  end
  page.panel = panel
end

-- Shows one page and hides the rest, building it the first time, from the top.
local function SelectPage(page)
  if not page.panel then
    BuildPage(page)
  end
  for i = 1, #pages do
    local other = pages[i]
    if other.panel then
      other.panel:SetShown(other == page)
    end
    ns.Style:SetRowSelected(other.navButton, other == page)
  end
  selectedPage = page
  local window = Options.window
  window.scrollChild:SetHeight(page.panel:GetHeight() + ns.Style.Options.PAGE_INSET * 2)
  window.scrollFrame:SetVerticalScroll(0)
end

-- Selects the page whose navigation entry was clicked.
local function OnNavButtonClick(button)
  if button.page ~= selectedPage then
    C_Sound.PlaySound(ns.Style.ClickSounds.ON)
    SelectPage(button.page)
  end
end

-- Makes a page's entry in the navigation column: its icon (an atlas name, or an icon file
-- cropped inside its border) and title, with the list rows' highlights.
local function CreateNavButton(page)
  local Style = ns.Style
  local metrics = Style.Options
  local button = CreateFrame("Button", nil, Options.window.nav)
  button:SetHeight(metrics.NAV_ROW_HEIGHT)
  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetSize(metrics.NAV_ICON_SIZE, metrics.NAV_ICON_SIZE)
  icon:SetPoint("LEFT", metrics.NAV_TEXT_INSET, 0)
  if type(page.icon) == "string" then
    icon:SetAtlas(page.icon)
  elseif page.icon then
    icon:SetTexture(page.icon)
    icon:SetTexCoord(unpack(metrics.NAV_ICON_TEXCOORD))
  end
  local text = Style:CreateText(button, "BODY")
  -- Titles line up whether or not a page has an icon.
  text:SetPoint("LEFT", icon, "RIGHT", Style.Layout.SPACING, 0)
  text:SetPoint("RIGHT", -metrics.NAV_TEXT_INSET, 0)
  text:SetWordWrap(false)
  text:SetText(page.title)
  button.page = page
  button:SetScript("OnClick", OnNavButtonClick)
  Style:SetUpRowHighlight(button)
  page.navButton = button
end

-- Stacks the navigation column: the core's pages, then the "Modules" heading and each module's
-- page, in the order they registered.
local function LayoutNav()
  local metrics = ns.Style.Options
  local window = Options.window
  local y = 0
  local function Place(button)
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", 0, -y)
    button:SetPoint("RIGHT")
    y = y + metrics.NAV_ROW_HEIGHT
  end
  local hasModules = false
  for _, page in ipairs(pages) do
    if page.isCore then
      Place(page.navButton)
    else
      hasModules = true
    end
  end
  window.modulesHeading:SetShown(hasModules)
  if hasModules then
    y = y + metrics.NAV_GROUP_GAP
    window.modulesHeading:SetPoint("TOPLEFT", metrics.NAV_TEXT_INSET, -y)
    y = y + window.modulesHeading:GetStringHeight() + metrics.HEADING_GAP
    for _, page in ipairs(pages) do
      if not page.isCore then
        Place(page.navButton)
      end
    end
  end
end

-- Builds the main window: navigation column on the left, the selected page on the right.
local function CreateMainWindow()
  local Style = ns.Style
  local metrics = Style.Options

  local window = Style:CreateWindow("Jukahama_MainWindow", L["Jukahama Suite"],
    Style.Textures.SUITE_ICON)
  window:SetResizeBounds(metrics.MIN_WIDTH, metrics.MIN_HEIGHT, Style.Window.MAX_WIDTH,
    Style.Window.MAX_HEIGHT)
  Options.window = window

  local nav = CreateFrame("Frame", nil, window.content)
  nav:SetPoint("TOPLEFT")
  nav:SetPoint("BOTTOMLEFT")
  nav:SetWidth(metrics.NAV_WIDTH)
  window.nav = nav
  local modulesHeading = Style:CreateText(nav, "HEADER")
  modulesHeading:SetText(L["Modules"])
  window.modulesHeading = modulesHeading
  local divider = window.content:CreateTexture(nil, "ARTWORK")
  divider:SetColorTexture(unpack(metrics.DIVIDER_COLOR))
  divider:SetWidth(metrics.DIVIDER_HEIGHT)
  divider:SetPoint("TOPLEFT", nav, "TOPRIGHT", Style.Window.PADDING, 0)
  divider:SetPoint("BOTTOMLEFT", nav, "BOTTOMRIGHT", Style.Window.PADDING, 0)

  local scrollFrame, scrollChild = Style:CreateScrollFrame(window.content)
  scrollFrame:SetPoint("TOPLEFT", divider, "TOPRIGHT", Style.Window.PADDING, 0)
  -- Blizzard's scroll frame draws its bar outside itself, on the right: leave it room.
  scrollFrame:SetPoint("BOTTOMRIGHT", -Style.Layout.SCROLLBAR_GAP, 0)
  window.scrollFrame, window.scrollChild = scrollFrame, scrollChild

  local emptyText = Style:CreateText(scrollChild, "MUTED")
  emptyText:SetPoint("TOPLEFT", metrics.PAGE_INSET, -metrics.PAGE_INSET)
  emptyText:SetText(L["No settings to show yet."])
  window.emptyText = emptyText

  ns.Movers:Register(window, ns.Database.core.window)
  ns.Movers:AttachDragHandle(window, window.titleBar)
  ns.Movers:AttachResizeGrip(window, Style:CreateResizeGrip(window))

  for _, page in ipairs(pages) do
    CreateNavButton(page)
  end
  LayoutNav()
  if pages[1] then
    emptyText:Hide()
    SelectPage(pages[1])
  end

  -- Appending (not replacing) lets Escape close the window like Blizzard panels.
  table.insert(UISpecialFrames, window:GetName())
  return window
end

-- Adds a page; isCore puts it among the core's own pages, above the modules'.
local function AddPage(key, title, build, icon, isCore)
  if type(key) ~= "string" or key == "" then
    error("Jukahama: Options:RegisterPage(key, title, build) needs a key string", 3)
  end
  if pagesByKey[key] then
    error(("Jukahama: options page %q is already registered"):format(key), 3)
  end
  if type(title) ~= "string" then
    error(("Jukahama: options page %q needs a title string"):format(key), 3)
  end
  if type(build) ~= "function" then
    error(("Jukahama: options page %q needs a build function"):format(key), 3)
  end

  local page = { key = key, title = title, build = build, icon = icon, isCore = isCore }
  -- The core's pages come first, whenever they register.
  if isCore then
    local index = 1
    while pages[index] and pages[index].isCore do
      index = index + 1
    end
    table.insert(pages, index, page)
  else
    pages[#pages + 1] = page
  end
  pagesByKey[key] = page
  -- Load-on-demand modules can register after the window already exists.
  local window = Options.window
  if window then
    CreateNavButton(page)
    LayoutNav()
    if not selectedPage then
      window.emptyText:Hide()
      SelectPage(page)
    end
  end
end

-- Adds a module's settings page to the main window; build(panel) creates its controls with the
-- layout helpers below, the first time it is shown. icon, shown beside its title in the
-- navigation column, is an atlas name or an icon file ID (optional).
function Options:RegisterPage(key, title, build, icon)
  AddPage(key, title, build, icon, false)
end

-- Adds one of the core's own pages (the General page), listed above the modules' pages.
function Options:RegisterCorePage(key, title, build, icon)
  AddPage(key, title, build, icon, true)
end

-- Changes a page's height after part of it showed or hid, and the scroll range when it is the
-- page on show.
function Options:SetPageHeight(panel, height)
  panel.isHeightSet = true
  panel:SetHeight(math.max(1, height))
  if selectedPage and selectedPage.panel == panel then
    self.window.scrollChild:SetHeight(panel:GetHeight() + ns.Style.Options.PAGE_INSET * 2)
  end
end

-- Sets every built page's controls from the settings again, after a profile change; pages not
-- built yet read them when first shown.
function Options:RefreshPages()
  isRefreshing = true
  for _, page in ipairs(pages) do
    if page.panel then
      for _, refresh in ipairs(page.panel.refreshers) do
        refresh()
      end
    end
  end
  isRefreshing = false
end

-- Page layout: pages place their controls top to bottom with these, so every page lines up the
-- same way and its code reads in the order the page shows. A layout is { panel, offset, indent }.
-- A control's value may be a function returning it, so the control follows a profile change;
-- tooltip, a short sentence saying what the setting does, is shown while the pointer is on it.

-- Starts laying out controls at the top of a page panel.
function Options:CreateLayout(panel)
  local layout = { panel = panel, offset = 0, indent = 0 }
  -- Pages built outside the window (none yet) still get somewhere to keep refreshers.
  panel.refreshers = panel.refreshers or {}
  panel.layout = layout
  return layout
end

-- Places region at the layout's next free line, indent pixels in, and moves down by height.
function Options:Place(layout, region, indent, height)
  region:SetPoint("TOPLEFT", layout.panel, "TOPLEFT", indent, -layout.offset)
  layout.offset = layout.offset + height + ns.Style.Options.ROW_GAP
end

-- Adds a heading in a Style font: the page's title (HEADING), or a section's (any other), which
-- gets room above it and a line under it, and indents what follows.
function Options:AddHeading(layout, text, fontKey)
  local Style = ns.Style
  local metrics = Style.Options
  local isTitle = fontKey == "HEADING"
  if layout.offset > 0 then
    layout.offset = layout.offset + (isTitle and metrics.HEADING_GAP or metrics.SECTION_GAP)
  end
  local heading = Style:CreateText(layout.panel, fontKey)
  heading:SetText(text)
  heading:SetPoint("TOPLEFT", layout.panel, "TOPLEFT", 0, -layout.offset)
  layout.offset = layout.offset + heading:GetStringHeight() + metrics.HEADING_GAP
  if not isTitle then
    local line = layout.panel:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(unpack(metrics.DIVIDER_COLOR))
    line:SetSize(metrics.TEXT_WIDTH, metrics.DIVIDER_HEIGHT)
    line:SetPoint("TOPLEFT", layout.panel, "TOPLEFT", 0, -layout.offset)
    layout.offset = layout.offset + metrics.DIVIDER_HEIGHT + metrics.HEADING_GAP
  end
  layout.indent = isTitle and 0 or metrics.CONTROL_INDENT
end

-- Adds a line or two of plain text explaining the page or section above it; returns it.
function Options:AddDescription(layout, text)
  local Style = ns.Style
  local description = Style:CreateText(layout.panel, "SMALL")
  description:SetWidth(Style.Options.TEXT_WIDTH - layout.indent)
  description:SetText(text)
  self:Place(layout, description, layout.indent, description:GetStringHeight())
  return description
end

-- Adds a label with a control beside it, in the page's control column; returns the label.
function Options:AddRow(layout, text, control, tooltip, labelWidth)
  local Style = ns.Style
  local rowHeight = math.max(Style.Checkbox.SIZE, control:GetHeight())
  local label = Style:CreateText(layout.panel, "BODY")
  label:SetText(text)
  label:SetSize(labelWidth or Style.Options.LABEL_WIDTH, rowHeight)
  control:SetPoint("LEFT", label, "RIGHT")
  self:Place(layout, label, layout.indent, rowHeight)
  if tooltip then
    -- Font strings take no pointer: a frame over the label shows the tooltip, letting clicks by.
    local hover = CreateFrame("Frame", nil, layout.panel)
    hover:SetAllPoints(label)
    hover:SetMouseMotionEnabled(true)
    hover:SetMouseClickEnabled(false)
    AttachTooltip(hover, text, tooltip)
    AttachTooltip(control, text, tooltip)
  end
  return label
end

-- Adds a button to the right of a row's control (AddRow, AddDropdown...), so a row's action sits
-- beside what it acts on; every such button is the same width, so they line up down the page.
-- Returns the button.
function Options:AddRowButton(control, text, onClick, tooltip)
  local Style = ns.Style
  local button = Style:CreateButton(control:GetParent(), text)
  button:SetPoint("LEFT", control, "RIGHT", Style.Layout.SPACING, 0)
  button:SetScript("OnClick", onClick)
  AttachTooltip(button, text, tooltip)
  return button
end

-- Adds a checkbox, which carries its own label, under the current heading; value is a boolean or
-- a function returning it. Returns the checkbox.
function Options:AddCheckbox(layout, text, value, onClick, tooltip)
  local Style = ns.Style
  local checkbox = Style:CreateCheckbox(layout.panel, text)
  checkbox:SetChecked(Resolve(value))
  checkbox:SetScript("OnClick", onClick)
  -- Its name is part of it: clicking or pointing at the name works as on the box.
  checkbox:SetHitRectInsets(0, -checkbox.Text:GetStringWidth() - Style.Layout.SPACING, 0, 0)
  AttachTooltip(checkbox, text, tooltip)
  if type(value) == "function" then
    AddRefresher(layout, function()
      checkbox:SetChecked(value())
    end)
  end
  self:Place(layout, checkbox, layout.indent, Style.Checkbox.SIZE)
  return checkbox
end

-- Adds a labelled whole-number slider; value is a number or a function returning it, and
-- onChange(value) runs as the player moves it. Returns the label.
function Options:AddSlider(layout, text, value, minValue, maxValue, onChange, tooltip)
  local slider = ns.Style:CreateSlider(layout.panel, Resolve(value), minValue, maxValue,
    function(newValue)
      if not isRefreshing then
        onChange(newValue)
      end
    end)
  if type(value) == "function" then
    AddRefresher(layout, function()
      slider:SetValue(value())
    end)
  end
  return self:AddRow(layout, text, slider, tooltip)
end

-- Adds a list of sliders that each pick one of the same steps, the steps named once, over their
-- stops, in a row above them (Town, Zone, Region... over every slider). rows: { label, get
-- (returns a step's index), set(index), tooltip } each, top to bottom.
function Options:AddStepSliders(layout, stepNames, rows)
  local Style = ns.Style
  local metrics = Style.Options
  local slider = Style.Slider
  local labelWidth, width = metrics.STEP_LABEL_WIDTH, metrics.STEP_SLIDER_WIDTH
  local count = #stepNames
  local firstStop = slider.TRACK_INSET + slider.THUMB_WIDTH / 2
  local stopSpacing = (width - 2 * slider.TRACK_INSET - slider.THUMB_WIDTH) / (count - 1)

  local header = CreateFrame("Frame", nil, layout.panel)
  local nameHeight = 0
  for index, name in ipairs(stepNames) do
    local text = Style:CreateText(header, "SMALL")
    text:SetText(name)
    text:SetPoint("BOTTOM", header, "BOTTOMLEFT",
      labelWidth + firstStop + (index - 1) * stopSpacing, 0)
    nameHeight = math.max(nameHeight, text:GetStringHeight())
  end
  header:SetSize(labelWidth + width, nameHeight + metrics.STEP_NAME_GAP)
  self:Place(layout, header, layout.indent, header:GetHeight())

  for _, row in ipairs(rows) do
    local control = Style:CreateSlider(layout.panel, row.get(), 1, count, function(index)
      if not isRefreshing then
        row.set(index)
      end
    end, true)
    control:SetWidth(width)
    AddRefresher(layout, function()
      control:SetValue(row.get())
    end)
    self:AddRow(layout, row.label, control, row.tooltip, labelWidth)
  end
end

-- Adds a labelled dropdown filled by generator (whose choices read the settings, so it follows a
-- profile change); returns the dropdown.
function Options:AddDropdown(layout, text, generator, tooltip)
  local dropdown = ns.Style:CreateDropdown(layout.panel, ns.Style.Options.DROPDOWN_WIDTH)
  dropdown:SetupMenu(generator)
  -- A hidden dropdown builds its menu as it shows (CLAUDE.md section 9).
  AddRefresher(layout, function()
    if dropdown:IsVisible() then
      dropdown:GenerateMenu()
    end
  end)
  self:AddRow(layout, text, dropdown, tooltip)
  return dropdown
end

-- Adds a button, as wide as its label needs, under the current heading; returns it.
function Options:AddButton(layout, text, onClick, tooltip)
  local Style = ns.Style
  local button = Style:CreateButton(layout.panel, text)
  Style:FitButtonToLabels(button, text)
  button:SetWidth(math.max(button:GetWidth(), Style.Button.WIDE_WIDTH))
  button:SetScript("OnClick", onClick)
  AttachTooltip(button, text, tooltip)
  self:Place(layout, button, layout.indent, Style.Button.HEIGHT)
  return button
end

-- Opens the main window, or closes it if it is already open.
function Options:Toggle()
  if not self.window then
    CreateMainWindow()
  end
  self.window:SetShown(not self.window:IsShown())
end
