local addonName, ns = ...

local math_max, math_min, math_ceil = math.max, math.min, math.ceil
local table_sort = table.sort

-- A browser window's list columns (see Browser.lua): measuring them to fit their widest text,
-- placing their headers, lining rows up under them, and sorting entries by one of them. Private
-- to the core: Browser.lua is its only user.
local Columns = {}
ns.BrowserColumns = Columns

-- Returns the Style font for list column index: names in the first, values in the rest.
function Columns.GetFont(index)
  local metrics = ns.Style.ItemGrid
  return index == 1 and metrics.NAME_FONT or metrics.VALUE_FONT
end

-- Returns a hidden font string in a Style font, made once per font, for measuring text widths.
local function GetMeasurer(browser, fontKey)
  local measurer = browser.measurers[fontKey]
  if not measurer then
    measurer = ns.Style:CreateText(browser.window, fontKey)
    measurer:Hide()
    browser.measurers[fontKey] = measurer
  end
  return measurer
end

-- Works out each list column's width from its widest content, so no value is cut off: the
-- header (with room for its sort arrow) and every entry's text, plus the label inset either
-- side. The first column also holds the row icon, and takes any room left over. Only if the
-- columns together would pass the widest window does the first column give way.
function Columns.Measure(browser, entries)
  local Style = ns.Style
  local metrics = Style.ItemGrid
  local headerMetrics = Style.ColumnHeader
  local inset = headerMetrics.TEXT_INSET
  local columns, headers, widths = browser.columns, browser.headers, browser.columnWidths
  local total = 0
  for i = 1, #columns do
    local header = headers[i]
    local width = header.Text:GetUnboundedStringWidth() + headerMetrics.ARROW_GAP
      + header.Arrow:GetWidth()
    local measurer = GetMeasurer(browser, Columns.GetFont(i))
    local getText = columns[i].text
    for e = 1, #entries do
      width = math_max(width, measurer:GetUnboundedStringWidthForText(getText(entries[e])))
    end
    width = math_ceil(width) + inset * 2
    if i == 1 then
      width = math_max(width + metrics.LIST_ICON_SIZE + metrics.SPACING,
        metrics.LIST_NAME_MIN_WIDTH)
    end
    widths[i] = width
    total = total + width
  end

  local maxWidth = Style.Window.MAX_WIDTH - browser.chromeWidth - Style.Layout.SCROLLBAR_GAP
  if total > maxWidth then
    widths[1] = math_max(metrics.LIST_NAME_MIN_WIDTH, widths[1] - (total - maxWidth))
  elseif total < metrics.LIST_MIN_WIDTH then
    widths[1] = widths[1] + metrics.LIST_MIN_WIDTH - total
  end
  browser.listWidth = math_max(math_min(total, maxWidth), metrics.LIST_MIN_WIDTH)
end

-- Places the column headers side by side at their measured widths.
function Columns.LayoutHeaders(browser)
  local headers, widths = browser.headers, browser.columnWidths
  local x = 0
  for i = 1, #headers do
    local header = headers[i]
    header:ClearAllPoints()
    header:SetPoint("TOPLEFT", browser.listPane, "TOPLEFT", x, 0)
    header:SetWidth(widths[i])
    x = x + widths[i]
  end
end

-- Lines a list row up with the headers and fills its columns after the first; the module fills
-- the first column (icon and name) in its own row initializer.
function Columns.FillRow(browser, row, entry)
  local Style = ns.Style
  local inset = Style.ColumnHeader.TEXT_INSET
  local columns, widths = browser.columns, browser.columnWidths
  local texts = row.columnTexts
  if not texts then
    texts = {}
    for i = 2, #columns do
      local text = Style:CreateText(row, Columns.GetFont(i))
      text:SetWordWrap(false)
      texts[i] = text
    end
    row.columnTexts = texts
  end
  if row.nameText then
    row.nameText:SetPoint("RIGHT", row, "LEFT", widths[1] - inset, 0)
  end
  local x = widths[1]
  for i = 2, #columns do
    local text = texts[i]
    text:ClearAllPoints()
    text:SetPoint("LEFT", row, "LEFT", x + inset, 0)
    text:SetWidth(widths[i] - inset * 2)
    -- Every column, costs included, lines up on the left (Style.Money.COST_JUSTIFY_H).
    text:SetJustifyH(Style.Money.COST_JUSTIFY_H)
    text:SetText(columns[i].text(entry))
    x = x + widths[i]
  end
end

-- Returns the column whose sortKey is key, or nil (the default order has no column).
local function FindSortColumn(columns, key)
  for i = 1, #columns do
    if columns[i].sortKey == key then
      return columns[i]
    end
  end
end

-- The column and direction the comparison below sorts by; set by Columns.Sort for one sort.
local sortValue, isSortDescending

-- Orders entries by the sort column's value, falling back to the module's own order (index).
local function CompareEntries(a, b)
  if sortValue then
    local valueA, valueB = sortValue(a), sortValue(b)
    if valueA ~= valueB then
      if isSortDescending then
        return valueA > valueB
      end
      return valueA < valueB
    end
  elseif isSortDescending then
    return a.index > b.index
  end
  return a.index < b.index
end

-- Sorts entries in place by the column with sortKey (its sortValue(entry)), or by the module's
-- own order for the default key or a key no column has.
function Columns.Sort(browser, entries, sortKey, descending)
  local column = FindSortColumn(browser.columns, sortKey)
  sortValue = column and column.sortValue
  isSortDescending = descending
  if sortValue or isSortDescending then
    table_sort(entries, CompareEntries)
  end
end
