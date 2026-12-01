local addonName, ns = ...

-- A book window shared by modules (the Warband Journal, Work Orders): a fixed-size window in the
-- spellbook's size, with no portrait (and so no strip under its title bar), whose pages fill it
-- one at a time, chosen with Blizzard's side tabs down its right edge
-- (LargeSideTabButtonTemplate, as Forever's Legacy window has them). A page is built the first
-- time it shows, and filled on the window's first update after opening (FinishOpening), so the
-- opening itself stays quick. Pages write on the spellbook's parchment (Style:CreateSpellbookPages).
local Book = {}
ns.Book = Book

local BookPrototype = {}
local BOOK_METATABLE = { __index = BookPrototype }

-- Shows one page (building it the first time) and marks its tab; arg goes to the page.
local function ShowPage(book, key, arg)
  local pages = book.pages
  if book.shownPage and book.shownPage ~= key and pages[book.shownPage].Hide then
    pages[book.shownPage]:Hide()
  end
  local frames = book.pageFrames
  if not frames[key] then
    local frame = CreateFrame("Frame", nil, book.window.content)
    frame:SetAllPoints()
    pages[key]:Create(frame)
    frames[key] = frame
  end
  for otherKey, frame in pairs(frames) do
    frame:SetShown(otherKey == key)
  end
  for _, tab in ipairs(book.tabs) do
    tab:SetChecked(tab.pageKey == key)
  end
  book.shownPage, book.lastPage = key, key
  pages[key]:Show(arg)
end

-- Fills the window on its first update after opening: still before that frame is drawn, so it
-- never shows empty, but outside the key press or click that opened it.
local function FinishOpening(window)
  window:SetScript("OnUpdate", nil)
  local book = window.book
  book.isOpening = false
  local start = debugprofilestop()
  ShowPage(book, book.pendingPage, book.pendingArg)
  book.pendingArg = nil
  ns:Debug(("%s: finished opening on its first update in %.1f ms"):format(book.displayName,
    debugprofilestop() - start))
end

local function OnWindowShow(window)
  window.book.isOpening = true
  window:SetScript("OnUpdate", FinishOpening)
end

-- Lets the shown page stop following the game.
local function OnWindowHide(window)
  local book = window.book
  if book.shownPage and book.pages[book.shownPage].Hide then
    book.pages[book.shownPage]:Hide()
  end
  book.shownPage = nil
end

-- Creates the side tabs down the window's right edge, one per page, in order.
local function CreateTabs(book, order)
  local metrics = ns.Style.Book
  local previous
  for _, key in ipairs(order) do
    local page = book.pages[key]
    local tab = CreateFrame("Frame", nil, book.window, "LargeSideTabButtonTemplate")
    tab.pageKey = key
    tab.tooltipText = page.title
    tab.Icon:SetTexture(page.icon)
    tab:SetFillToInterior(true)
    if previous then
      tab:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, -metrics.TAB_GAP)
    else
      tab:SetPoint("TOPLEFT", book.window, "TOPRIGHT", 0, metrics.TAB_OFFSET_Y)
    end
    -- The tab plays Blizzard's tab sound itself.
    tab:SetCustomOnMouseUpHandler(function(_, button, upInside)
      if button == "LeftButton" and upInside and key ~= book.shownPage then
        ShowPage(book, key)
      end
    end)
    book.tabs[#book.tabs + 1] = tab
    previous = tab
  end
end

-- Creates a hidden book window. spec fields:
--   name, title, soundKind  as for Style:CreateWindow (no portrait)
--   displayName     the module's name in debug lines ("Warband Journal")
--   layout          the window's saved place (Movers:Register's layout)
--   pages           page key -> { title, icon (its tab's), Create(page, frame), Show(page, arg),
--                   Hide(page) optional }
--   order           the page keys in the side tabs' order, top to bottom
function Book:Create(spec)
  if type(spec) ~= "table" or type(spec.pages) ~= "table" or type(spec.order) ~= "table"
      or type(spec.layout) ~= "table" or type(spec.displayName) ~= "string" then
    error("Jukahama: Book:Create(spec) needs name, title, displayName, layout, pages and order", 2)
  end
  local Style, metrics = ns.Style, ns.Style.Book
  local window = Style:CreateWindow(spec.name, spec.title, nil, spec.soundKind)
  window:SetSize(metrics.WINDOW_WIDTH, metrics.WINDOW_HEIGHT)
  local book = setmetatable({ window = window, pages = spec.pages, displayName = spec.displayName,
    pageFrames = {}, tabs = {}, lastPage = spec.order[1], isOpening = false }, BOOK_METATABLE)
  window.book = book
  CreateTabs(book, spec.order)
  ns.Movers:Register(window, spec.layout)
  ns.Movers:AttachDragHandle(window, window.titleBar)
  if window:GetNumPoints() == 0 then
    window:SetPoint("CENTER")
  end
  window:HookScript("OnShow", OnWindowShow)
  window:HookScript("OnHide", OnWindowHide)
  -- Appending (not replacing) lets Escape close the window like Blizzard panels.
  table.insert(UISpecialFrames, window:GetName())
  return book
end

-- Opens the book on a page (the last one shown without it); arg goes to the page. Already open,
-- the page switches on the next frame, outside the click or key press.
function BookPrototype:Open(pageKey, arg)
  self.pendingPage, self.pendingArg = pageKey or self.lastPage, arg
  if self.window:IsShown() and not self.isOpening then
    C_Timer.After(0, function()
      ShowPage(self, self.pendingPage, self.pendingArg)
      self.pendingArg = nil
    end)
  else
    self.window:Show()
  end
end

-- Returns the page key on show, or nil while the window is closed.
function BookPrototype:GetShownPage()
  return self.window:IsShown() and self.shownPage or nil
end
