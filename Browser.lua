local addonName, ns = ...

local L = ns.L

local math_max, math_min, math_ceil = math.max, math.min, math.ceil
local string_find, string_lower = string.find, string.lower

local Columns = ns.BrowserColumns
-- What a view shows while it has nothing (never changed).
local NO_ENTRIES = {}

-- A window that shows a module's things (a vendor's wares, a trainer's skills) as tiles in a grid
-- or as rows in a list with sortable columns. Its attic holds a search box, an optional filter
-- menu and the grid/list toggle; its bottom strip holds the module's buttons and the player's
-- money. Modules supply the data, the tile and row contents, the buttons and the filter menu;
-- the window's settings live in the module's own db (see CreateDefaults).
local Browser = {}
ns.Browser = Browser

-- Bounds for the grid and list size settings.
Browser.LIMITS = {
  MIN_COLUMNS = 1,
  MAX_COLUMNS = 8,
  MIN_ROWS = 2,
  MAX_ROWS = 12,
  MIN_LIST_ROWS = 6,
  MAX_LIST_ROWS = 30,
}

-- The sort key that keeps the module's own order.
Browser.DEFAULT_SORT = "DEFAULT"

-- Not placed: a window standing in for a Blizzard panel sits where Blizzard puts the panel; a
-- drag places it until the window closes (see Movers:DockToPanel).
local DEFAULT_LAYOUT = {
  isPlaced = false,
  point = "CENTER",
  relativePoint = "CENTER",
  x = 0,
  y = 0,
}

local BrowserPrototype = {}
local BROWSER_METATABLE = { __index = BrowserPrototype }

-- Returns a fresh defaults table with every setting a browser window reads, for RegisterModule.
function Browser:CreateDefaults()
  local layout = {}
  for key, value in pairs(DEFAULT_LAYOUT) do
    layout[key] = value
  end
  return {
    enabled = true,
    -- "GRID" for tiles, "LIST" for one sortable row per thing.
    viewMode = "GRID",
    gridColumns = 3,
    -- The rows shown; with autoSize on, the most rows shown before the view scrolls.
    gridRows = 5,
    listRows = 14,
    -- Shrinks the window to fit the things on show, up to the rows above.
    autoSize = false,
    -- Browser.DEFAULT_SORT, or the sortKey of one of the list's columns.
    sortKey = Browser.DEFAULT_SORT,
    sortDescending = false,
    layout = layout,
  }
end

-- Returns pool[index], a reusable entry table for a module's collect, made the first time.
-- Reusing them means a refresh makes no new tables.
function Browser.AcquireEntry(pool, index)
  local entry = pool[index]
  if not entry then
    entry = {}
    pool[index] = entry
  end
  return entry
end

-- Resets the settings a browser window must not carry over from the last session; call from
-- the module's OnInitialize (and Browser:OnProfileChanged does after a profile change). A drag
-- lasts only until the window closes, so a session that ended mid-drag starts docked. Browser
-- modules are always on (CLAUDE.md section 7 exception): there is no switch, so this undoes one
-- set before.
function Browser:PrepareSettings(db)
  db.layout.isPlaced = false
  db.enabled = true
end

-- Re-applies a browser module's settings after the profile changed (they were rewritten in
-- place); call from the module's OnProfileChanged.
function Browser:OnProfileChanged(module)
  self:PrepareSettings(module.db)
  if module.browser then
    module.browser:ApplySettings()
  end
end

-- True when the list view is showing rather than the grid.
local function IsListView(browser)
  return browser.db.viewMode == "LIST"
end

-- Returns the width of the configured grid of tiles.
local function GetGridWidth(browser)
  local metrics = ns.Style.ItemGrid
  local columns = browser.db.gridColumns
  return columns * metrics.CELL_WIDTH + (columns - 1) * metrics.SPACING
end

-- Returns how many rows the view shows: the configured rows, or with resizing on, just enough for
-- itemCount things, up to the configured rows.
local function GetVisibleRows(browser, itemCount)
  local db = browser.db
  local isList = IsListView(browser)
  local rows = isList and db.listRows or db.gridRows
  if not db.autoSize then
    return rows
  end
  local neededRows = isList and itemCount or math_ceil(itemCount / db.gridColumns)
  -- An empty view still keeps one row, so the window never collapses to just its frame.
  return math_min(rows, math_max(1, neededRows))
end

-- Sizes the window to fit itemCount things in the active view.
local function ApplyWindowSize(browser, itemCount)
  local Style = ns.Style
  local metrics = Style.ItemGrid
  local rows = GetVisibleRows(browser, itemCount)
  local viewWidth, viewHeight = GetGridWidth(browser), nil
  if IsListView(browser) then
    viewWidth = browser.listWidth or metrics.LIST_MIN_WIDTH
    viewHeight = Style.ColumnHeader.HEIGHT + rows * metrics.LIST_ROW_HEIGHT
  else
    viewHeight = rows * metrics.CELL_HEIGHT + (rows - 1) * metrics.SPACING
  end
  local contentWidth = math_max(metrics.MIN_CONTENT_WIDTH, viewWidth + Style.Layout.SCROLLBAR_GAP)
  browser.window:SetSize(contentWidth + browser.chromeWidth, viewHeight + browser.chromeHeight)
end

-- Shows the filter menu when the module wants it; the search box takes the space left of it
-- and of the view toggle.
local function UpdateToolbar(browser)
  local toolbar = browser.toolbar
  local search = toolbar.search
  local rightNeighbour = toolbar.viewToggle
  local filter = toolbar.filter
  if filter then
    -- The dropdown builds its menu itself as it is shown (Blizzard's DropdownSelectionTextMixin),
    -- so only one already on show needs rebuilding, for the new tab's filters.
    local wasVisible = filter:IsVisible()
    filter:SetShown(browser.isFilterShown)
    if browser.isFilterShown then
      if wasVisible then
        filter:GenerateMenu()
      end
      rightNeighbour = filter
    end
  end
  search:ClearAllPoints()
  search:SetPoint("LEFT", ns.Style.Toolbar.SEARCH_INSET, 0)
  search:SetPoint("RIGHT", rightNeighbour, "LEFT", -ns.Style.Layout.SPACING, 0)
end

-- Shows the sort arrow on the list column the list is sorted by.
local function UpdateSortArrows(browser)
  local db = browser.db
  local headers = browser.headers
  for i = 1, #headers do
    local header = headers[i]
    ns.Style:SetColumnSortArrow(header, header.sortKey == db.sortKey, db.sortDescending)
  end
end

-- Shows the active view, sized for its rows and columns, and refreshes it from the top.
local function ApplyView(browser)
  local isList = IsListView(browser)
  browser.gridPane:SetShown(not isList)
  browser.listPane:SetShown(isList)
  -- The hidden view keeps no rows, so it costs nothing while the other is used.
  ns.Style:SetListEntries(isList and browser.gridBox or browser.listBox, NO_ENTRIES)
  ns.Style:SetScrollGridColumns(browser.gridBox, browser.gridView, browser.db.gridColumns)
  browser.toolbar.viewToggle:SetText(isList and L["Grid view"] or L["List view"])
  UpdateToolbar(browser)
  UpdateSortArrows(browser)
  -- Refreshing also sizes the window, once the things are counted.
  browser:RefreshFromTop()
end

-- Sorts the list by the clicked column: ascending, then descending, then the default order.
local function OnHeaderClick(header)
  local browser = header.browser
  local db = browser.db
  if db.sortKey ~= header.sortKey then
    db.sortKey, db.sortDescending = header.sortKey, false
  elseif not db.sortDescending then
    db.sortDescending = true
  else
    db.sortKey, db.sortDescending = Browser.DEFAULT_SORT, false
  end
  UpdateSortArrows(browser)
  browser:RefreshFromTop()
end

-- Swaps between the grid and list views.
local function OnViewToggleClick(button)
  local browser = button.browser
  browser.db.viewMode = IsListView(browser) and "GRID" or "LIST"
  ApplyView(browser)
end

-- Filters the shown things by name as the player types.
local function OnSearchChanged(box)
  local browser = box.browser
  local text = box:GetText()
  if text == browser.searchText then
    return
  end
  browser.searchText = text
  browser:RefreshFromTop()
end

-- Builds the attic bar: search box, optional filter menu and the grid/list toggle.
local function CreateToolbar(browser, filterMenu)
  local Style = ns.Style
  local toolbar = Style:CreateAtticBar(browser.window)
  browser.toolbar = toolbar

  local viewToggle = Style:CreateButton(toolbar, L["List view"])
  Style:FitButtonToLabels(viewToggle, L["List view"], L["Grid view"])
  viewToggle:SetPoint("RIGHT")
  viewToggle:SetScript("OnClick", OnViewToggleClick)
  viewToggle.browser = browser
  toolbar.viewToggle = viewToggle

  if filterMenu then
    local filter = Style:CreateDropdown(toolbar)
    filter:SetPoint("RIGHT", viewToggle, "LEFT", -Style.Layout.SPACING, 0)
    filter:SetupMenu(filterMenu)
    toolbar.filter = filter
    browser.isFilterShown = true
  end

  local search = Style:CreateSearchBox(toolbar)
  -- Hooked, not set: the template's own handler shows and hides the clear button.
  search:HookScript("OnTextChanged", OnSearchChanged)
  search.browser = browser
  toolbar.search = search
end

-- Builds the window's narrow bottom bar: the module's buttons from the left (createButtons, made
-- in the bar) and the player's money on the right.
local function CreateButtonBar(browser, createButtons)
  local Style = ns.Style
  local metrics = Style.Window
  local window = browser.window
  local bar = CreateFrame("Frame", nil, window)
  bar:SetPoint("BOTTOMLEFT", metrics.BUTTON_BAR_OFFSET_X, metrics.BUTTON_BAR_OFFSET_Y)
  bar:SetPoint("BOTTOMRIGHT", metrics.BUTTON_BAR_RIGHT_OFFSET_X, metrics.BUTTON_BAR_OFFSET_Y)
  -- Up to the inset's bottom edge, as Blizzard's own bottom buttons reach, so the bar's middle
  -- (where every control in it is centred) is the strip's middle.
  bar:SetHeight(metrics.BROWSER_BUTTON_BAR_HEIGHT - metrics.BUTTON_BAR_OFFSET_Y)
  -- Above the window's own art, which shares its frame level.
  bar:SetFrameLevel(window:GetFrameLevel() + 1)
  browser.buttonBar = bar

  local money = Style:CreateText(bar, "BODY")
  money:SetPoint("RIGHT")
  money:SetJustifyH("RIGHT")
  bar.money = money

  if createButtons then
    createButtons(bar)
  end
end

-- Returns the entries whose names contain the search text, in a list the browser reuses. The
-- grid keeps the module's order; the list is sorted after this.
local function FilterBySearch(browser, entries)
  local shown = browser.shownEntries
  for i = #shown, 1, -1 do
    shown[i] = nil
  end
  local search = string_lower(browser.searchText)
  for i = 1, #entries do
    local entry = entries[i]
    if search == "" or string_find(string_lower(entry.name), search, 1, true) then
      shown[#shown + 1] = entry
    end
  end
  return shown
end

-- Creates a pane for one view filling the content, so the view's scroll bar hides with it.
local function CreatePane(browser)
  local pane = CreateFrame("Frame", nil, browser.window.content)
  pane:SetAllPoints()
  return pane
end

-- Builds the grid of tiles and the list with its column headers.
local function CreateViews(browser, spec)
  local Style = ns.Style
  local metrics = Style.ItemGrid

  browser.gridPane = CreatePane(browser)
  browser.gridBox, browser.gridView = Style:CreateScrollGrid(browser.gridPane,
    browser.db.gridColumns, metrics.CELL_WIDTH, metrics.CELL_HEIGHT)
  -- Up to the scroll bar's gap on the right, so the bar keeps to the window's edge however much
  -- wider than its columns the window is (its least width, a resize).
  browser.gridBox:SetPoint("TOPLEFT")
  browser.gridBox:SetPoint("BOTTOMRIGHT", -Style.Layout.SCROLLBAR_GAP, 0)
  browser.gridView:SetElementInitializer("Button", spec.initCell)
  Style:SetListEntries(browser.gridBox, NO_ENTRIES)

  local pane = CreatePane(browser)
  browser.listPane = pane
  local columns = spec.columns
  local headers = {}
  -- Placed and sized from their content on each refresh (see BrowserColumns.lua).
  for i = 1, #columns do
    local column = columns[i]
    local header = Style:CreateColumnHeader(pane, column.label)
    header.sortKey = column.sortKey
    header.browser = browser
    header:SetScript("OnClick", OnHeaderClick)
    headers[i] = header
  end
  browser.headers = headers

  local initRow = spec.initRow
  -- The module fills the row's first column; the browser lines up and fills the rest.
  local function InitializeRow(row, entry)
    initRow(row, entry)
    Columns.FillRow(browser, row, entry)
  end

  local listView
  browser.listBox, listView = Style:CreateScrollList(pane, metrics.LIST_ROW_HEIGHT)
  browser.listBox:SetPoint("TOPLEFT", 0, -Style.ColumnHeader.HEIGHT)
  browser.listBox:SetPoint("BOTTOMRIGHT", -Style.Layout.SCROLLBAR_GAP, 0)
  listView:SetElementInitializer("Button", InitializeRow)
  Style:SetListEntries(browser.listBox, NO_ENTRIES)
end

-- Checks the fields Browser:Create needs.
local function CheckSpec(spec)
  if type(spec) ~= "table" then
    error("Jukahama: Browser:Create(spec) needs a spec table", 3)
  end
  for _, key in ipairs({ "name", "title", "db", "columns", "initCell", "initRow", "collect" }) do
    if spec[key] == nil then
      error(("Jukahama: Browser:Create spec is missing %q"):format(key), 3)
    end
  end
  if type(spec.db.layout) ~= "table" or spec.db.viewMode == nil then
    error("Jukahama: Browser:Create needs a db made from Browser:CreateDefaults", 3)
  end
  for i, column in ipairs(spec.columns) do
    if type(column.text) ~= "function" or type(column.sortValue) ~= "function" then
      error(("Jukahama: Browser:Create column %d needs text and sortValue functions"):format(i),
        3)
    end
  end
  if spec.events and not spec.module then
    error("Jukahama: Browser:Create needs the module that registers its events", 3)
  end
end

-- Starts following the module's events while the window is shown.
local function OnWindowShow(window)
  local browser = window.browser
  local events = browser.events
  for i = 1, #events do
    browser.module:RegisterEvent(events[i], browser.eventHandler)
  end
end

-- Stops following them when it closes, and lets the module end its session.
local function OnWindowHide(window)
  local browser = window.browser
  local events = browser.events
  for i = 1, #events do
    browser.module:UnregisterEvent(events[i])
  end
  if browser.onClose then
    browser.onClose(browser)
  end
end

-- Creates a hidden browser window. spec fields:
--   name, title, portrait, soundKind  as for Style:CreateWindow
--   db              the module's settings, made from Browser:CreateDefaults
--   panel           optional Blizzard panel the window stands in for (Movers:StandInFor first)
--   module          the module that owns the window and its events
--   columns         list columns, left to right: { label, sortKey, text, sortValue }, where
--                   text(entry) is the column's text and sortValue(entry) what sorting by it
--                   compares. Fonts come from Style.ItemGrid. Each column is as wide as its
--                   widest text. The browser fills every column but the first; text for the
--                   first is only measured, as initRow draws it.
--   initCell, initRow  fill a pooled grid tile, or a list row's first column: (frame, entry)
--   collect(browser)   returns every entry to show, in the module's own order, each with a
--                   name and an index (that order); the browser applies the search and sort
--   events          optional game events followed while the window is shown
--   onEvent(browser, event, ...)  optional; handles them (default: queue a refresh)
--   onClose(browser)   optional; runs when the window closes, to end the module's session
--   createButtons(bar)  optional; makes the module's buttons in the window's narrow bottom bar,
--                   packed from its left. The bar's right holds the player's money.
--   getMoneyText()  optional; the money shown in the bottom bar (default: the player's gold)
--   filterMenu      optional dropdown menu generator for the attic's filter menu
--   onRefresh(browser, entries)  optional, runs after every refresh fills the view
function Browser:Create(spec)
  CheckSpec(spec)
  local Style = ns.Style
  local metrics = Style.Window
  local browser = setmetatable({
    db = spec.db,
    columns = spec.columns,
    columnWidths = {},
    measurers = {},
    collect = spec.collect,
    shownEntries = {},
    onRefresh = spec.onRefresh,
    getMoneyText = spec.getMoneyText,
    module = spec.module,
    events = spec.events or {},
    onClose = spec.onClose,
    searchText = "",
    isRefreshQueued = false,
    isFilterShown = false,
  }, BROWSER_METATABLE)
  browser.refreshCallback = function()
    browser:Refresh()
  end
  local onEvent = spec.onEvent
  -- Made once, so following events adds no closures while the window is used.
  browser.eventHandler = function(_, event, ...)
    if onEvent then
      onEvent(browser, event, ...)
    else
      browser:QueueRefresh()
    end
  end

  local window = Style:CreateWindow(spec.name, spec.title, spec.portrait, spec.soundKind)
  browser.window = window
  -- Blizzard's strip along the bottom, made taller, for the buttons and money (CreateButtonBar).
  Style:ShowButtonBar(window, metrics.BROWSER_BUTTON_BAR_HEIGHT)
  ns.Movers:Register(window, spec.db.layout)
  ns.Movers:AttachDragHandle(window, window.titleBar)
  if spec.panel then
    ns.Movers:DockToPanel(window, spec.panel)
  end
  if window:GetNumPoints() == 0 then
    window:SetPoint("CENTER")
  end
  -- Measured once the window has a position; until then its children report no size.
  window:SetSize(metrics.DEFAULT_WIDTH, metrics.DEFAULT_HEIGHT)
  browser.chromeWidth = metrics.DEFAULT_WIDTH - window.content:GetWidth()
  browser.chromeHeight = metrics.DEFAULT_HEIGHT - window.content:GetHeight()

  CreateToolbar(browser, spec.filterMenu)
  CreateButtonBar(browser, spec.createButtons)
  CreateViews(browser, spec)

  window.browser = browser
  window:HookScript("OnShow", OnWindowShow)
  window:HookScript("OnHide", OnWindowHide)
  -- Appending (not replacing) lets Escape close the window like Blizzard panels.
  table.insert(UISpecialFrames, window:GetName())
  return browser
end

-- Rebuilds the active view from the module's data and sizes the window to it.
function BrowserPrototype:Refresh()
  self.isRefreshQueued = false
  if not self.window:IsShown() then
    return
  end
  local entries = FilterBySearch(self, self.collect(self))
  local isList = IsListView(self)
  if isList then
    Columns.Sort(self, entries, self.db.sortKey, self.db.sortDescending)
    -- Before the rows are filled, so every row lines up with the new widths.
    Columns.Measure(self, entries)
    Columns.LayoutHeaders(self)
  end
  ns.Style:SetListEntries(isList and self.listBox or self.gridBox, entries)
  if self.onRefresh then
    self.onRefresh(self, entries)
  end
  self.buttonBar.money:SetText(self.getMoneyText and self.getMoneyText()
    or ns.Style:FormatMoney(GetMoney()))
  ApplyWindowSize(self, #entries)
end

-- Coalesces bursts of game events into one refresh on the next frame.
function BrowserPrototype:QueueRefresh()
  if self.isRefreshQueued then
    return
  end
  self.isRefreshQueued = true
  C_Timer.After(0, self.refreshCallback)
end

-- Refreshes from the top, for a new search, sort, filter or tab. The jump is instant: new
-- results gliding up from where the old ones were would look like the list moving by itself.
function BrowserPrototype:RefreshFromTop()
  local box = IsListView(self) and self.listBox or self.gridBox
  box:ScrollToBegin(ScrollBoxConstants.NoScrollInterpolation)
  self:Refresh()
end

-- Runs fn(frame) for every tile or row the active view has on screen, to update them in place
-- (a selection highlight, say) without rebuilding the view.
function BrowserPrototype:ForEachVisibleFrame(fn)
  local box = IsListView(self) and self.listBox or self.gridBox
  box:ForEachFrame(fn)
end

-- Shows or hides the attic's filter menu, for modules that only filter some of their tabs.
function BrowserPrototype:SetFilterShown(isShown)
  self.isFilterShown = isShown and self.toolbar.filter ~= nil
  UpdateToolbar(self)
end

-- Fills the window on its first update after opening: still before that frame is drawn, so it
-- never shows empty, but outside the click or event that opened it.
local function FinishOpening(window)
  window:SetScript("OnUpdate", nil)
  local start = debugprofilestop()
  local browser = window.browser
  ApplyView(browser)
  ns:Debug(("%s: finished opening on its first update in %.1f ms"):format(
    browser.module.name, debugprofilestop() - start))
end

-- Opens the window with an empty search, in the configured view and size. The view is filled on
-- the window's first update (FinishOpening), so opening itself stays quick.
function BrowserPrototype:Open()
  self.searchText = ""
  self.toolbar.search:SetText("")
  -- Hidden while the window shows, the filter menu is built as ApplyView shows it again, on the
  -- first update, instead of in the opening (the dropdown builds its menu as it is shown).
  local filter = self.toolbar.filter
  if filter then
    filter:Hide()
  end
  self.window:Show()
  self.window:SetScript("OnUpdate", FinishOpening)
end

-- Closes the window if it is open.
function BrowserPrototype:Close()
  if self.window:IsShown() then
    self.window:Hide()
  end
end

-- Re-applies the saved position, view, grid size and sort to the window.
function BrowserPrototype:ApplySettings()
  ns.Movers:Register(self.window, self.db.layout)
  if self.window:IsShown() then
    ApplyView(self)
  end
end

-- Puts the window back where it opens by default (where Blizzard shows the panel it stands in for).
function BrowserPrototype:ResetLayout()
  ns.Movers:Reset(self.window, DEFAULT_LAYOUT)
end

-- Builds a grid tile's parts: Blizzard's item icon button on the left, the name beside it (up to
-- two lines) and a detail line under the name. Sets cell.itemButton, nameText and detailText.
function Browser:CreateTileParts(cell)
  local Style = ns.Style
  local metrics = Style.ItemGrid
  local itemButton = Style:CreateItemButton(cell)
  itemButton:SetSize(metrics.ICON_SIZE, metrics.ICON_SIZE)
  itemButton:SetPoint("LEFT")
  -- The whole tile takes the clicks, so the icon must not swallow them.
  itemButton:EnableMouse(false)
  cell.itemButton = itemButton

  local name = Style:CreateText(cell, metrics.NAME_FONT)
  name:SetPoint("TOPLEFT", itemButton, "TOPRIGHT", metrics.SPACING, 0)
  name:SetPoint("RIGHT")
  name:SetMaxLines(metrics.NAME_LINES)
  cell.nameText = name

  local detail = Style:CreateText(cell, metrics.VALUE_FONT)
  detail:SetPoint("BOTTOMLEFT", itemButton, "BOTTOMRIGHT", metrics.SPACING, 0)
  detail:SetPoint("RIGHT")
  detail:SetWordWrap(false)
  cell.detailText = detail
end

-- Builds a list row's first column: a small icon and the name. The browser sets where the name
-- ends, from the measured column widths. Sets row.icon and row.nameText.
function Browser:CreateRowLabel(row)
  local Style = ns.Style
  local metrics = Style.ItemGrid
  local icon = row:CreateTexture(nil, "ARTWORK")
  icon:SetSize(metrics.LIST_ICON_SIZE, metrics.LIST_ICON_SIZE)
  icon:SetPoint("LEFT", Style.ColumnHeader.TEXT_INSET, 0)
  row.icon = icon

  local name = Style:CreateText(row, Columns.GetFont(1))
  name:SetPoint("LEFT", icon, "RIGHT", metrics.SPACING, 0)
  name:SetWordWrap(false)
  row.nameText = name
end
