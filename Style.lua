local addonName, ns = ...

-- The suite's look is Blizzard's own: every factory here builds on a stock template, font
-- object or atlas, so suite windows match the default interface.
local Style = {}
ns.Style = Style

Style.Templates = {
  WINDOW = "ButtonFrameTemplate",
  RESIZE_GRIP = "PanelResizeButtonTemplate",
  BUTTON = "UIPanelButtonTemplate",
  CHECKBOX = "UICheckButtonTemplate",
  LIST = "WowScrollBoxList",
  -- Forever's own Camelot panels use the minimal bar for their scrolling lists.
  SCROLL_BAR = "MinimalScrollBar",
  -- Blizzard's tabs along the bottom edge of a panel, as on the merchant frame.
  TAB = "PanelTabButtonTemplate",
  SEARCH_BOX = "SearchBoxTemplate",
  -- A plain scrolling area with Blizzard's scroll bar, for text that runs long (quest details).
  SCROLL_FRAME = "ScrollFrameTemplate",
  -- The tooltip's dark bordered panel, for small panels floating over other content.
  FLOATING_PANEL = "TooltipBackdropTemplate",
  DROPDOWN = "WowStyle1DropdownTemplate",
  -- The settings panel's slider with arrow steppers either side.
  SLIDER = "MinimalSliderWithSteppersTemplate",
  -- The Auction House's clickable column headers.
  COLUMN_HEADER = "ColumnDisplayButtonShortTemplate",
  -- The Professions window's skill bar, themed to each profession.
  PROFESSION_RANK_BAR = "ProfessionsRankBarTemplate",
  -- Blizzard's small edit box that takes digits only, and its plain text one.
  NUMBER_BOX = "NumericInputBoxTemplate",
  EDIT_BOX = "InputBoxTemplate",
  -- A nine-slice border, and the inset look Blizzard's panels give their lists.
  NINE_SLICE = "NineSlicePanelTemplate",
  INSET_LAYOUT = "InsetFrameTemplate",
  -- Blizzard's red X that hides its parent when clicked.
  CLOSE_BUTTON = "UIPanelCloseButton",
  -- Blizzard's square refresh button, and the spinner its lists show while they load.
  REFRESH_BUTTON = "RefreshButtonTemplate",
  SPINNER = "SpinnerTemplate",
  -- The auction house's own category buttons, styled by AuctionHouseFilterButton_SetUp.
  AUCTION_CATEGORY_BUTTON = "AuctionCategoryButtonTemplate",
}

Style.Fonts = {
  HEADING = "GameFontNormalLarge",
  -- The large "Searching" over a list while it loads, as on Blizzard's auction house.
  HUGE = "GameFontNormalHuge4",
  HEADER = "GameFontNormal",
  BODY = "GameFontHighlight",
  SMALL = "GameFontHighlightSmall",
  MUTED = "GameFontDisable",
  -- Outlined numbers over an icon, as on Blizzard's bag and item buttons.
  COUNT = "NumberFontNormal",
}

Style.Colors = {
  -- AARRGGBB, for the "|c" chat escape in front of suite messages.
  CHAT_PREFIX = "ff33ccff",
  -- AARRGGBB, for "|c" escapes on dark panels: failed, unaffordable or not met.
  FAILURE_HEX = "ffff4040",
  -- AARRGGBB, for "|c" escapes on dark panels: done or no longer relevant, such as learned.
  MUTED_HEX = "ff808080",
  -- AARRGGBB, for "|c" escapes naming something in running text on dark panels (a credit's
  -- source), in Blizzard's gold.
  NAME_HEX = "ffffd100",
}

Style.Atlases = {
  -- Blizzard's auction house checkmark, beside the price of an item the player has listed.
  OWNED_AUCTION = "auctionhouse-icon-checkmark",
  -- Blizzard's cave map marker, on the map's "Caves and mines" button.
  CAVES_ICON = "ui-eventpoi-cave",
  -- Blizzard's group finder person, on the map's "Center on me" button.
  CENTER_ICON = "groupfinder-icon-friend",
  -- Blizzard's communities search glass, on the map's "Legend" button.
  LEGEND_ICON = "communities-icon-searchmagnifyingglass",
  -- The map's button that opens the quest log beside it: Blizzard's quest giver mark.
  QUEST_LOG_ICON = "questnormal",
  -- The Auction House's row art: a soft hover highlight and a distinct selected highlight, for
  -- every clickable list row and grid tile (Style:SetUpRowHighlight).
  ROW_HIGHLIGHT = "auctionhouse-ui-row-highlight",
  ROW_SELECTED = "auctionhouse-ui-row-select",
  -- A plain checkmark, as in Blizzard's own lists.
  CHECKMARK = "common-icon-checkmark",
  -- Blizzard's merchant action icons.
  REPAIR = "spellicon-256x256-repair",
  REPAIR_ALL = "spellicon-256x256-repairall",
  REPAIR_ALL_GUILD = "spellicon-256x256-repairallguild",
  SELL_JUNK = "spellicon-256x256-selljunk",
  SORT_ARROW = "auctionhouse-ui-sortarrow",
  -- Blizzard's white raid blip, tinted by class for each group member on the map.
  GROUP_MEMBER = "WhiteCircle-RaidBlips",
  -- Blizzard's map pins: one of the player's own, and the active waypoint.
  MAP_PIN = "Waypoint-MapPin-Untracked",
  WAYPOINT = "Waypoint-MapPin-Tracked",
  -- The quest log's heading icons: open a closed heading, close an open one.
  QUEST_EXPAND = "questlog-icon-expand",
  QUEST_COLLAPSE = "questlog-icon-shrink",
  -- Blizzard's badge for the focused (super-tracked) quest, beside its title in the quest log.
  QUEST_FOCUS = "ui-questpoi-questnumber-supertracked",
}

Style.Textures = {
  MINIMAP_BORDER = 136430, -- interface/minimap/minimap-trackingborder
  -- The minimap's own border sheet (its ring, with and without the north marker).
  MINIMAP_FRAME = 8026705, -- interface/hud/uiminimapc60
  MINIMAP_BACKGROUND = 136467, -- interface/minimap/ui-minimap-background
  MINIMAP_HIGHLIGHT = 136477, -- interface/minimap/ui-minimap-zoombutton-highlight
  SUITE_ICON = 134063, -- interface/icons/inv_misc_gear_01
  BAG_ICON = 7349174, -- interface/icons/ui-hud-actionbar-bag, Blizzard's backpack button
  DRAWER_ICON = 644388, -- interface/icons/inv_misc_lockboxghostiron
  MENU_ICON = 939375, -- interface/icons/wow_store
  CALENDAR_ICON = 1500878, -- interface/icons/inv_misc_scrollunrolled01b
  TRACKING_ICON = 132327, -- interface/icons/ability_townwatch
  -- A white disc on clear; the bag button's fill ring sweeps it.
  ROUND_MASK = 130924, -- interface/characterframe/tempportraitalphamask
  MERCHANT_ICON = 133784, -- interface/icons/inv_misc_coin_01
  BUYBACK_ICON = 136417, -- interface/merchantframe/ui-buyback-icon
  TRAINER_ICON = 133743, -- interface/icons/inv_misc_book_11
  WORK_ORDERS_ICON = 134332, -- interface/icons/inv_misc_note_06
  PLAYER_ARROW = 136431, -- interface/minimap/minimaparrow
  -- The map's round buttons.
  -- The corpse marker: Blizzard's map draws it from this sheet, cut by Map.CORPSE_TEXCOORD.
  CORPSE = 136441, -- interface/minimap/poiicons
  EMPTY_SLOT = 130766, -- interface/buttons/ui-emptyslot
  SLOT_PUSHED = 130839, -- interface/buttons/ui-quickslot-depress
  SLOT_HIGHLIGHT = 130718, -- interface/buttons/buttonhilight-square
}

-- The check box sounds Blizzard's lists play as an item is picked or ticked (ON), or unticked.
Style.ClickSounds = {
  ON = SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON,
  OFF = SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF,
  -- A book's page turning (the spellbook's), as a page of the suite's book-style panels changes
  -- for another (the quest log beside the map: its list and a quest's details).
  PAGE_TURN = SOUNDKIT.IG_ABILITY_PAGE_TURN,
  -- A seal pressed onto a work order as it posts, as the seal lands: a housing charter being
  -- signed, with a profession dialog's confirmation under it.
  STAMP = SOUNDKIT.HOUSING_CHARTER_REQUEST_SIGN,
  STAMP_CONFIRM = SOUNDKIT.UI_PROFESSION_QUALITY_DIALOG_CONFIRM,
}
-- Open and close sounds for windows, matching the Blizzard window each kind stands in for.
Style.Sounds = {
  -- Menu-style panels such as settings and the friends list.
  MENU = { open = SOUNDKIT.IG_MAINMENU_OPEN, close = SOUNDKIT.IG_MAINMENU_CLOSE },
  -- Character-style panels.
  CHARACTER = {
    open = SOUNDKIT.IG_CHARACTER_INFO_OPEN,
    close = SOUNDKIT.IG_CHARACTER_INFO_CLOSE,
  },
  -- The world map.
  MAP = { open = SOUNDKIT.IG_QUEST_LOG_OPEN, close = SOUNDKIT.IG_QUEST_LOG_CLOSE },
  -- The quest log.
  QUEST_LOG = { open = SOUNDKIT.IG_QUEST_LOG_OPEN, close = SOUNDKIT.IG_QUEST_LOG_CLOSE },
}

Style.Window = {
  DEFAULT_WIDTH = 640,
  DEFAULT_HEIGHT = 480,
  MIN_WIDTH = 360,
  MIN_HEIGHT = 240,
  MAX_WIDTH = 1600,
  MAX_HEIGHT = 1200,
  -- Blizzard's own panels (merchant, character, map) sit in MEDIUM; HIGH and DIALOG belong to
  -- the quantity box and confirmation pop-ups, which must stay above windows.
  STRATA = "MEDIUM",
  -- Space between the inset's edge and the content inside it.
  PADDING = 8,
  -- Resize grip position, tucked inside the bottom-right corner of the border.
  GRIP_OFFSET_X = -4,
  GRIP_OFFSET_Y = 4,
  -- How far above its window the grip sits, over everything in the window (the map's controls
  -- are 120 levels up), so nothing ever covers it or takes its clicks.
  GRIP_LEVEL = 500,
  -- Where the bottom strip's right end stops in a window with a grip: left of the grip (16px
  -- wide, from Blizzard's PanelResizeButtonTemplate) with a 4px gap.
  GRIP_CLEAR_OFFSET_X = -24,
  -- First button's position in the bottom button bar, matching Blizzard's button frames.
  BUTTON_BAR_OFFSET_X = 6,
  BUTTON_BAR_OFFSET_Y = 4,
  -- Where the button bar's right end (a browser window's money) stops, clear of the border.
  BUTTON_BAR_RIGHT_OFFSET_X = -10,
  -- A browser window's bottom strip, taller than Blizzard's 26px so its buttons, skill bar and
  -- money have room.
  BROWSER_BUTTON_BAR_HEIGHT = 36,
  -- Where a Blizzard panel waits while a suite window stands in for it (Movers:StandInFor), and
  -- the width it reports once that window is dragged, so other panels ignore it.
  OFFSCREEN_OFFSET_X = -10000,
  DETACHED_PANEL_WIDTH = 1,
  -- The attic: the strip between the title bar and the inset, 36px tall (Blizzard's inset
  -- sits 60px down with it, 24px without). Its left part is beside the portrait, so attic
  -- bars start this far right of the inset's left edge, clear of the portrait's 60px.
  ATTIC_HEIGHT = 36,
  ATTIC_LEFT_OFFSET = 66,
  ATTIC_RIGHT_OFFSET = -4,
}

Style.Layout = {
  SPACING = 6,
  -- A list's scroll bar (Blizzard's MinimalScrollBar, 8px wide) sits this far right of the list,
  -- and keeps this margin from whatever is right of it.
  SCROLLBAR_SPACING = 6,
  SCROLLBAR_WIDTH = 8,
  SCROLLBAR_MARGIN = 6,
}
-- Room kept on the right of a scrolling area for its scroll bar and the margins either side of
-- it. Every module leaves this beside its lists (CLAUDE.md section 6).
Style.Layout.SCROLLBAR_GAP = Style.Layout.SCROLLBAR_SPACING + Style.Layout.SCROLLBAR_WIDTH
  + Style.Layout.SCROLLBAR_MARGIN

-- Menus that close by themselves (Style:AutoClose): after this many seconds with the pointer off
-- them, checked this often while they are open.
Style.Popups = {
  AUTO_CLOSE_SECONDS = 8,
  CHECK_SECONDS = 0.5,
}

-- A search with suggestions (Style:CreateSuggestionSearch: the map's place search, the work order
-- form's item search): the most suggestions shown at once, and the size of a suggestion's icon.
Style.Suggestions = {
  MAX_ROWS = 8,
  ICON_SIZE = 18,
}

-- The spellbook look (Forever's spellbook: Blizzard's two-page parchment book, its ink, fonts and
-- entry art), for windows written as a book (the Warband Journal). Made with
-- Style:CreateSpellbookPages, CreateSpellbookText, AddSpellbookHeading and SetSpellbookEntry.
Style.Spellbook = {
  -- The book's two halves: Blizzard's spellbook pages (atlases spellbook-page-left-c60 and
  -- -right-c60), cropped below the dark leather band across their tops (measured: the book's top
  -- rim starts at texel 51 of the 1024 files; the pages are texels 1-811 x 1-683).
  PAGE_LEFT_FILE = 8116696, -- interface/spellbook/spellbookbackgroundpageleftc60
  PAGE_RIGHT_FILE = 8116698, -- interface/spellbook/spellbookbackgroundpagerightc60
  PAGE_TEXCOORD = { 1 / 1024, 811 / 1024, 51 / 1024, 683 / 1024 },
  -- Where a page's own content sits on its half of the book (inside the page art's edges).
  PAGE_INSET_LEFT = 42,
  PAGE_INSET_RIGHT = 26,
  PAGE_INSET_TOP = 30,
  PAGE_INSET_BOTTOM = 28,
  -- How far a list's scroll bar sits out past a page's writing area, into its blank margin (the
  -- list's right edge moves with it, keeping Style.Layout.SCROLLBAR_GAP between them).
  SCROLLBAR_SHIFT = 12,
  -- The spellbook's ink (SPELLBOOK_FONT_COLOR when the game has one), and the share of full
  -- strength a thing not reached yet is drawn at, as the spellbook draws spells not learned.
  TEXT_COLOR = { 0.24, 0.14, 0.05 },
  INACTIVE_ALPHA = 0.6,
  -- The spellbook's fonts: a page's title, an entry's name, an entry's second line.
  FONT_TITLE = "SystemFont_Huge2",
  FONT_NAME = "SystemFont_Large",
  FONT_DETAIL = "SystemFont_Med1",
  -- A heading: its text, the spellbook's line under it and the gap round them.
  DIVIDER_ATLAS = "spellbook-divider",
  DIVIDER_HEIGHT = 11,
  HEADING_GAP = 6,
  -- An entry (a spell-like row): its height, its icon in the spellbook's frame (the frame's art is
  -- not centred on the icon, so it is anchored off by these texels, as Blizzard does), and the
  -- gap between its icon and its text.
  ENTRY_HEIGHT = 54,
  ENTRY_ICON_SIZE = 36,
  ENTRY_ICON_FRAME_ATLAS = "spellbook-item-iconframe",
  ENTRY_ICON_FRAME_INACTIVE_ATLAS = "spellbook-item-iconframe-inactive",
  ENTRY_ICON_MASK_ATLAS = "spellbook-item-spellicon-mask",
  ENTRY_ICON_FRAME_OFFSETS = { -11, 1, 1, -7 },
  ENTRY_TEXT_GAP = 12,
  -- The gap between an entry's name and its second line, which sit either side of the icon's
  -- middle so the text is centred on the icon.
  ENTRY_LINE_GAP = 2,
  -- How far an entry's text sits under the icon's middle: the frame's art hangs 7 below the
  -- icon (ENTRY_ICON_FRAME_OFFSETS), so the frame's visible middle is lower than the icon's.
  ENTRY_TEXT_DROP = 3,
}

-- The options window (Options.lua): its first and least size; its navigation column (width, row
-- height, the text's inset, the gap above a group's heading); and its pages: their inset in the
-- scrolling area, the column labels sit in, the gaps between rows, under a heading and above a
-- section, how far controls sit in under a heading, how wide wrapped text runs, the line under a
-- section heading (height, r, g, b, a), the profile name box and dropdowns, the export panel (and
-- how far above the window it sits), how long a button waits for its second, confirming click
-- (seconds), and the installed modules list: its columns' offsets and the Loaded checkmark's size.
Style.Options = {
  -- The least width fits the navigation column beside the widest row (indent, label, slider) and
  -- the scroll bar; a smaller saved size is raised to it (Movers clamps to the resize bounds).
  WINDOW_WIDTH = 800,
  WINDOW_HEIGHT = 560,
  MIN_WIDTH = 780,
  MIN_HEIGHT = 360,
  NAV_WIDTH = 180,
  NAV_ROW_HEIGHT = 26,
  NAV_TEXT_INSET = 12,
  NAV_GROUP_GAP = 14,
  -- Each page's icon in the navigation column: its size, and the crop of an icon file's border
  -- (an atlas is drawn whole). The pages' icons, Blizzard atlases unless noted, checked by
  -- exporting them: the quest log's gear, the auctioneer's coins, the quest log's map scroll,
  -- the bag button's own bag (Textures.BAG_ICON), the quest "!", the profession book and the
  -- banker's coin sacks.
  NAV_ICON_SIZE = 16,
  NAV_ICON_TEXCOORD = { 0.08, 0.92, 0.08, 0.92 },
  NAV_ICONS = {
    general = "questlog-icon-setting",
    credits = "questlog-storylineicon",
    auction = "auctioneer",
    map = "questlog-tab-icon-maplegend",
    questLog = "questnormal",
    trainer = "profession",
    vendor = "banker",
    workOrders = "poi-workorders",
  },
  PAGE_INSET = 12,
  LABEL_WIDTH = 230,
  ROW_GAP = 8,
  HEADING_GAP = 6,
  SECTION_GAP = 22,
  CONTROL_INDENT = 14,
  TEXT_WIDTH = 480,
  DIVIDER_HEIGHT = 1,
  DIVIDER_COLOR = { 1, 0.82, 0, 0.3 },
  EDIT_BOX_WIDTH = 200,
  -- How far Blizzard's text box art reaches left of the box (InputBoxVisualTemplate's left edge
  -- at x = -5): the box sits this far in, so its art lines up with the dropdowns above and below.
  EDIT_BOX_ART_INSET = 5,
  DROPDOWN_WIDTH = 200,
  EXPORT_WIDTH = 560,
  EXPORT_HEIGHT = 360,
  EXPORT_LEVEL_OFFSET = 50,
  CONFIRM_SECONDS = 4,
  MODULE_COLUMNS = { VERSION = 200, LOADED = 290, DEBUG = 360 },
  CHECK_SIZE = 16,
  -- Step sliders (Options:AddStepSliders): the width of their names' column and of the sliders,
  -- wide enough that the step names over their stops stay apart, and the room under the names.
  STEP_LABEL_WIDTH = 150,
  STEP_SLIDER_WIDTH = 320,
  STEP_NAME_GAP = 2,
}

Style.List = {
  -- Matches the height of Blizzard's list header art.
  ROW_HEIGHT = 22,
  ITEM_INDENT = 16,
  -- The selected highlight's opacity, as on the Auction House's rows.
  SELECTED_ALPHA = 0.8,
}

Style.Button = {
  WIDTH = 120,
  WIDE_WIDTH = 170,
  HEIGHT = 22,
  -- Room around the label of a button sized to its text.
  TEXT_PADDING = 24,
}

Style.Checkbox = {
  SIZE = 26,
  -- How far in from its frame Blizzard's check box art starts (UICheckButtonTemplate at this size,
  -- measured on screen), so a box below can line up with it.
  ART_INSET = 3,
}

-- Square icon buttons on an empty bag-slot background, like the merchant's repair buttons.
Style.SlotButton = {
  SIZE = 36,
  -- The size that fits a browser window's bottom strip.
  BAR_SIZE = 26,
  -- The slot art is a 64px texture whose visible square starts 13px in.
  ART_SIZE = 64,
  ART_OFFSET_X = -13,
  ART_OFFSET_Y = 14,
}

-- Every browser window's size and content (Jukahama.Browser: the vendor and trainer windows),
-- in one place so they always match. A window is sized from these: its grid from the tile size,
-- its list from the row height and measured columns, never narrower than the minimums below.
Style.ItemGrid = {
  -- A tile: an icon with the name and price beside it, a little roomier than Blizzard's 153x44.
  CELL_WIDTH = 184,
  CELL_HEIGHT = 52,
  -- Blizzard's ItemButton is drawn at 37px; tiles show it slightly larger.
  ICON_SIZE = 42,
  SPACING = 6,
  -- A list row, and the icon at the start of it.
  LIST_ROW_HEIGHT = 26,
  LIST_ICON_SIZE = 22,
  -- Style fonts: names (tiles and a list's first column) and values (tile details, other columns).
  NAME_FONT = "BODY",
  VALUE_FONT = "BODY",
  -- List columns are as wide as their widest text; the name column never gets narrower than
  -- this, even when a very wide list has to fit the widest window.
  LIST_NAME_MIN_WIDTH = 180,
  -- Coin icon height inside money text.
  COIN_SIZE = 14,
  -- Item names wrap onto at most this many lines inside a tile.
  NAME_LINES = 2,
  -- Narrowest a list gets, so names and prices both stay readable.
  LIST_MIN_WIDTH = 520,
  -- Narrowest a browser window's content gets, so its attic bar and footer fit.
  MIN_CONTENT_WIDTH = 440,
  -- Blizzard's merchant tints: red for unusable items, grey for sold-out ones.
  UNUSABLE_TINT = { 0.9, 0, 0 },
  SOLD_OUT_TINT = { 0.5, 0.5, 0.5 },
  NORMAL_TINT = { 1, 1, 1 },
}

Style.Toolbar = {
  DROPDOWN_WIDTH = 120,
  SEARCH_HEIGHT = 20,
  -- The search box art sits a few pixels outside its frame on the left.
  SEARCH_INSET = 6,
  -- The search box's hint ("Search quests") until something is typed: lighter than Blizzard's
  -- dim grey, so it reads on the box's dark field.
  PLACEHOLDER_COLOR = { 0.78, 0.78, 0.78 },
}

-- Column headers above a list, as in the Auction House.
-- The Jukahama tab in Blizzard's auction house (800 x 538): its panes sit where Blizzard's own
-- do, between the search row under the title bar and the money display along the bottom.
Style.Auction = {
  -- The auction house's width while the tab shows (Blizzard's own is 800), for room for the stat
  -- columns; Movers:SetPanelWidth gives it back its own width when the tab is left.
  WIDE_WIDTH = 1060,
  -- From the auction house's top left: the search row, level with Blizzard's search bar.
  SEARCH_TOP = -31,
  -- The panes start below the search row and the window's portrait, as Blizzard's lists do.
  PANES_TOP = -63,
  -- Clear of the money display, whose inset rises 27px from the bottom.
  PANES_BOTTOM = 30,
  EDGE = 4,
  -- The category list, as Blizzard's on the Buy tab: its width, where its background and list
  -- sit inside its inset, and its rows' height (Blizzard's category button's).
  CATEGORY_WIDTH = 168,
  -- Blizzard's lists draw their background art this far inside their inset border.
  BACKGROUND_INSET = 3,
  CATEGORY_LIST_LEFT = 3,
  CATEGORY_LIST_TOP = 6,
  CATEGORY_LIST_RIGHT = 25,
  CATEGORY_LIST_BOTTOM = 2,
  CATEGORY_LIST_PADDING = 3,
  CATEGORY_ROW_HEIGHT = 21,
  -- The results list, as Blizzard's on the Buy tab: its headers' inset from the top and sides
  -- (the right leaving room for the scroll bar), the gap under them, and the list's foot.
  RESULTS_HEADER_LEFT = 4,
  RESULTS_HEADER_TOP = 1,
  RESULTS_HEADER_RIGHT = 26,
  RESULTS_LIST_GAP = 6,
  RESULTS_LIST_BOTTOM = 3,
  -- The stats pane fits its widest stat name, between these widths.
  STATS_MIN_WIDTH = 200,
  STATS_MAX_WIDTH = 300,
  -- Results list columns fit their header and contents; the name takes what is left, but never
  -- less than this.
  NAME_MIN_WIDTH = 140,
  -- Below this name width the window grows for more columns instead, up to SCREEN_MARGIN from
  -- the screen's right edge.
  NAME_PREFERRED_WIDTH = 220,
  SCREEN_MARGIN = 20,
  -- The stats pane's minimum boxes.
  NUMBER_BOX_WIDTH = 36,
  -- The status line, right of Blizzard's money display, which ends 167px in.
  STATUS_LEFT = 175,
  STATUS_BOTTOM = 8,
  -- The results list's messages, as on Blizzard's: the text this far below the list's top, the
  -- loading spinner's size and the gap above it for "Searching"; the owned-listing checkmark's
  -- size; and the refresh button's size, in the strip along the bottom.
  MESSAGE_TOP = 45,
  -- The item view: the item's icon in its top row, the price histogram's box, the listings'
  -- quantity and time left columns, and the buy panel's quantity box.
  ITEM_ICON_SIZE = 24,
  HISTOGRAM_HEIGHT = 120,
  LISTING_QUANTITY_WIDTH = 90,
  LISTING_TIME_WIDTH = 120,
  QUANTITY_BOX_WIDTH = 80,
  -- The buy panel's label column (Quantity, Unit price, Total), narrow enough that a price in
  -- gold, silver and copper fits beside it on one line.
  BUY_LABEL_WIDTH = 76,
  -- How long (seconds) a purchase may wait for the server's answer before the listings are
  -- checked to learn whether it went through, and how long that check may take.
  PURCHASE_ANSWER_SECONDS = 5,
  SPINNER_SIZE = 90,
  SEARCHING_GAP = 10,
  OWNED_ICON_SIZE = 16,
  REFRESH_SIZE = 22,
  -- Time per frame for reading items' stats as results arrive (milliseconds), and how often the
  -- list is redrawn meanwhile (seconds).
  FRAME_BUDGET_MS = 2,
  LOAD_REFRESH_SECONDS = 0.2,
}

Style.ColumnHeader = {
  HEIGHT = 19,
  -- The header template insets its label this far; column text below lines up with it.
  TEXT_INSET = 8,
  ARROW_GAP = 3,
  -- The arrow art points down; these flip it to point up for ascending order.
  ASCENDING_TEXCOORD = { 0, 1, 1, 0 },
  DESCENDING_TEXCOORD = { 0, 1, 0, 1 },
}

Style.Tabs = {
  -- First tab below a window, matching the merchant frame's first tab.
  FIRST_POINT = "CENTER",
  FIRST_OFFSET_X = 50,
  FIRST_OFFSET_Y = -15,
}

Style.Slider = {
  WIDTH = 240,
  HEIGHT = 20,
  -- Blizzard's MinimalSliderWithSteppersTemplate: its bar starts this far in from either end
  -- (past the stepper arrows), and its thumb (Minimal_SliderBar_Button) is this wide, so a stop's
  -- middle is TRACK_INSET + THUMB_WIDTH / 2 in, then evenly spaced.
  TRACK_INSET = 19,
  THUMB_WIDTH = 20,
}

Style.ProfessionRankBar = {
  -- The bar's template lives in this Blizzard addon, which loads on demand.
  TEMPLATES_ADDON = "Blizzard_ProfessionsTemplates",
  -- How far below the bar frame's middle its visible body is centred: the template's fill runs
  -- 3-21px down its 29px art (the rest is a lip and shadow), and it centres its rank text 3px
  -- low to match. Anchoring the bar this far up centres it beside other controls.
  CENTER_OFFSET = 3,
  -- Its scale in a browser window's bottom strip, so the 29px art fits the strip's 32px with room.
  BUTTON_BAR_SCALE = 0.9,
}

-- The map window (Jukahama_Suite_Map): its first size, what is drawn on it, its search panel
-- floating over the map's top-left corner and its round buttons down the top-right corner.
Style.Map = {
  -- Zoomed in past this many yards per screen pixel, a MapGen level shows instead of the next,
  -- coarser one; levels not listed show up to 2x their own yards per pixel. Level 1 stays on
  -- past that, down to 33% size, as level 2 is 4x coarser.
  LEVEL_MAX_YARDS_PER_PIXEL = { [1] = 3.144 },
  -- The share of the map's width and height on each side drawn from the next coarser level, so
  -- only the middle loads the zoom's own, sharper tiles.
  DETAIL_EDGE_SHARE = 0.2,
  -- Milliseconds per frame the map's layers share for their work (making tiles, listing and
  -- placing icons), tiles first; the rest carries on next frame.
  FRAME_BUDGET_MS = 4,
  DEFAULT_WIDTH = 960,
  DEFAULT_HEIGHT = 680,
  -- Default sizes of the player arrow and group members' blips; each is a setting, between
  -- ICON_SIZE_MIN and ICON_SIZE_MAX.
  ARROW_SIZE = 40,
  GROUP_MEMBER_SIZE = 16,
  -- The group members' size before it was made smaller; settings still on it move to the new one.
  OLD_GROUP_MEMBER_SIZE = 22,
  ICON_SIZE_MIN = 8,
  ICON_SIZE_MAX = 64,
  -- The player's pins, the waypoint and the corpse: their size, and the corpse's cut of its sheet.
  MARKER_SIZE = 24,
  CORPSE_TEXCOORD = { 0.56640625, 0.6328125, 0.001953125, 0.03515625 },
  -- The map's opacity while the player moves, in percent: the range of its setting.
  FADE_OPACITY_MIN = 10,
  FADE_OPACITY_MAX = 100,
  -- The map art's brightness setting's range, in percent (Map module's brightness).
  BRIGHTNESS_MIN = 30,
  BRIGHTNESS_MAX = 100,
  -- The water behind the map's tiles, #3C607E as r, g, b (0-1).
  SEA_COLOR = { 0x3C / 255, 0x60 / 255, 0x7E / 255 },
  -- What draws over what, as frame levels above the map's own (its tiles sit at 1-2). Other
  -- addons' icons are brought into a band ADDON_ICON_BAND levels deep, keeping their own order,
  -- so the player, the group and the map's controls always draw over them.
  -- Above the map's four tile canvases (MapTiles.lua: levels 1 to 4).
  FRAME_LEVELS = {
    GATHER_NODES = 5,
    PLACES = 6,
    ADDON_ICONS = 7,
    ADDON_ICON_BAND = 100,
    QUESTS = 108,
    MARKERS = 109,
    PLAYER = 111,
    -- The instance view (MapInstance.lua), over the whole world map in dungeons and raids.
    INSTANCE = 115,
    CONTROLS = 121,
  },
  -- The instance view: the parchment behind the floor maps (MapGen's 226, 214, 180, which its
  -- pieces fade into), how dim the floors under the one on show are drawn, and how far past its
  -- finest level a dungeon zooms in (a share of that level's yards per pixel).
  INSTANCE_PARCHMENT = { 226 / 255, 214 / 255, 180 / 255, 1 },
  INSTANCE_FLOOR_DIM = 0.55,
  INSTANCE_ZOOM_IN_FACTOR = 0.25,
  -- The instance view's markers: Blizzard's minimap icons for a door and a boss.
  INSTANCE_ENTRANCE_ATLAS = "poi-door",
  INSTANCE_BOSS_ATLAS = "dungeonskull",
  -- A boss with a known model shows it as Blizzard's map pins do (EncounterJournalPinTemplate):
  -- a round portrait of its creature inside the Adventure Guide's ring (a 50 x 49 ring round a
  -- 36 portrait), this many times the place icon size, glowing with the ring's own highlight.
  INSTANCE_BOSS_RING_FILE = 522972, -- interface/encounterjournal/ui-encounterjournaltextures
  INSTANCE_BOSS_RING_TEXCOORD = { 0.84960938, 0.97070313, 0.42871094, 0.48828125 },
  INSTANCE_BOSS_GLOW_TEXCOORD = { 0.68945313, 0.81054688, 0.33300781, 0.39257813 },
  INSTANCE_BOSS_PORTRAIT_SHARE = 36 / 50,
  INSTANCE_BOSS_SCALE = 2,
  -- The player's marker in their own instance, against a group member's on the world map (the
  -- group members' size setting).
  INSTANCE_PLAYER_SCALE = 1.75,
  -- The instance view's floor buttons, stacked top floor highest: each rectangle's size, how
  -- much it grows under the pointer, the gap between rows, the room for its name (1F, 2F...),
  -- its colour (r, g, b, a), the floor on show's, and its glow under the pointer (added).
  INSTANCE_FLOOR_BUTTON = {
    WIDTH = 44,
    HEIGHT = 12,
    GROW = 1.3,
    GAP = 4,
    LABEL_WIDTH = 24,
    COLOR = { 0.45, 0.38, 0.26, 1 },
    SELECTED_COLOR = { 1, 0.82, 0, 1 },
    HOVER_COLOR = { 1, 1, 1, 0.25 },
  },
  -- The wing picker in an instance made of wings (Scarlet Monastery), above the floor buttons: a
  -- row per wing (and the whole instance), its size and gap, and its glow under the pointer.
  INSTANCE_WING_BUTTON = {
    WIDTH = 110,
    HEIGHT = 18,
    GAP = 2,
    HOVER_COLOR = { 1, 1, 1, 0.15 },
  },
  -- Going out of a dungeon's map to the world map shows a square this many yards wide round its
  -- entrance.
  DUNGEON_EXIT_YARDS = 1500,
  SEARCH_WIDTH = 280,
  -- Gap between the map's edges and the panels and buttons floating over it.
  EDGE_OFFSET = 10,
  -- How far inside the map's edge the player and group icons are held while their unit is off
  -- the map on show (pixels, beyond half the icon's size): the default and the setting's range.
  EDGE_ICON_INSET = 30,
  EDGE_ICON_INSET_MIN = 0,
  EDGE_ICON_INSET_MAX = 100,
  -- The gold ring round the player arrow while it is held on the edge (the minimap's border):
  -- its inside as a percentage of the arrow's size, the default and the setting's range.
  PLAYER_RING_SIZE = 65,
  PLAYER_RING_SIZE_MIN = 30,
  PLAYER_RING_SIZE_MAX = 200,
  -- The ring's art cropped to a square round its measured middle (Style.Minimap.RING_CENTER_X/Y:
  -- texels 4-37 x 3.25-36.25 of its 64), so it centres on the arrow; its clear inside is this
  -- share of its width. The round buttons' hover glow, cropped to its art (texels 3-29 x 2-28 of
  -- its 32), covers the same square.
  PLAYER_RING_TEXCOORD = { 4 / 64, 37 / 64, 3.25 / 64, 36.25 / 64 },
  PLAYER_RING_INSIDE = 0.625,
  -- The map's ring round the player is the minimap's own border, without its north marker
  -- (atlas ui-hud-minimap-frame-circle-c60 in Textures.MINIMAP_FRAME), cropped to its ring
  -- (texels 278-488 x 23-233 of the 512 sheet, measured: centred, 210 wide); its clear inside is
  -- this share of its width (94 of 105 texels).
  PLAYER_FINDER_TEXCOORD = { 278 / 512, 488 / 512, 23 / 512, 233 / 512 },
  PLAYER_FINDER_INSIDE = 94 / 105,
  -- Its inner highlight, filling the ring's clear inside: a ring brightest at its edge and fading
  -- inwards (measured: centred in its 46 texels), drawn white (desaturated) and in its own blue
  -- while the pointer is on the ring.
  PLAYER_FINDER_HIGHLIGHT_ATLAS = "Artifacts-PerkRing-Highlight",
  -- The minimap's north pointer (atlas ui-hud-minimap-frame-pointer-c60, drawn on the ring's own
  -- square), cropped to the triangle (texels 113-144 x 268-289 of the sheet, measured): its width
  -- and height as shares of the ring's width (31 and 21 of 210 texels). Its base sits on the
  -- ring's inner edge (PLAYER_FINDER_INSIDE) and its tip points out; its size is a setting, a
  -- percentage of its own, with the default and range below.
  PLAYER_FINDER_POINTER_TEXCOORD = { 113 / 512, 144 / 512, 268 / 512, 289 / 512 },
  PLAYER_FINDER_POINTER_WIDTH = 31 / 210,
  PLAYER_FINDER_POINTER_HEIGHT = 21 / 210,
  PLAYER_POINTER_SIZE = 100,
  PLAYER_POINTER_SIZE_MIN = 50,
  PLAYER_POINTER_SIZE_MAX = 300,
  -- While the arrow is held on the edge, a copy of its ring pulses in onto it: from this many
  -- times its size, over PLAYER_PULSE_SECONDS, every PLAYER_PULSE_INTERVAL seconds (a setting,
  -- between its MIN and MAX). It fades in, and starts fading out once its inside is this share of
  -- the ring's width (PLAYER_PULSE_END_GAP) beyond the ring's edge, just before it reaches the
  -- ring; it is gone as it settles onto it, so it seems to sink into the ring.
  PLAYER_PULSE_START_SCALE = 3,
  PLAYER_PULSE_END_GAP = 0.05,
  -- The ring (and its pulses) also shows wherever the map is zoomed out past this (yards per
  -- pixel: beyond a zone), where the arrow is easily missed.
  PLAYER_RING_MIN_YARDS_PER_PIXEL = 6,
  -- Seconds the ring takes to fade in as it appears, and out as it goes.
  PLAYER_RING_FADE_SECONDS = 0.15,
  PLAYER_PULSE_SECONDS = 0.64,
  -- A place picked in the search gets this many of the same pulses landing on it, one after
  -- another: rings PLACE_PULSE_SIZE wide as they land, from PLAYER_PULSE_START_SCALE times that,
  -- fading out over the last PLACE_PULSE_FADE_OUT share of each.
  PLACE_PULSE_COUNT = 3,
  PLACE_PULSE_SIZE = 40,
  PLACE_PULSE_FADE_OUT = 0.35,
  PLAYER_PULSE_INTERVAL = 2,
  PLAYER_PULSE_INTERVAL_MIN = 1,
  PLAYER_PULSE_INTERVAL_MAX = 10,
  PLAYER_RING_GLOW_TEXCOORD = { 3 / 32, 29 / 32, 2 / 32, 28 / 32 },
  SEARCH_PADDING = 8,
  -- A switched-off toggle's icon is dimmed to this brightness, besides being greyed out.
  OFF_ICON_BRIGHTNESS = 0.5,
  -- The round buttons down the map's top-right corner are the minimap button's art at this scale.
  BUTTON_SCALE = 1.3,
  -- Places drawn on the map (flight paths; their default size, a setting too), and the legend
  -- panel that lists them with a smaller copy of each icon.
  POINT_SIZE = 20,
  -- The legend panel is a compact list sized to its names: rows this tall, with this gap between
  -- checkbox, icon and name, and under the title.
  LEGEND_ROW_HEIGHT = 20,
  LEGEND_GAP = 4,
  -- The debug panel's (/juka debug-map) level dropdown, wide enough for "Level 9 (99.99 yd/px)".
  DEBUG_DROPDOWN_WIDTH = 190,
  LEGEND_ICON_SIZE = 16,
  -- GatherMate2's nodes: the size its own world map draws them at, before its scale setting.
  GATHER_NODE_SIZE = 12,
  -- HandyNotes' notes, at the size its own world map draws them before its scale settings, and
  -- RareScanner's copied icons.
  HANDYNOTES_NODE_SIZE = 12,
  RARE_NODE_SIZE = 20,
  -- The zooms a kind of marker can be hidden past (the map options' "Hide when zoomed out
  -- past"), in order, each the most zoomed-out view (yards per pixel) it still shows at: a town
  -- fills the map, a zone, a region of zones, a continent; "never" has none.
  ZOOM_STOPS = {
    { key = "town", yardsPerPixel = 3 },
    { key = "zone", yardsPerPixel = 6 },
    { key = "region", yardsPerPixel = 12 },
    { key = "continent", yardsPerPixel = 30 },
    { key = "never" },
  },
  -- A townsfolk or dungeon picked in the search is shown in a square this many yards wide. The
  -- suggestions are sorted by distance again this often (seconds) while the map is open, once
  -- the player has moved this many yards.
  SEARCH_POINT_YARDS = 300,
  SEARCH_RESORT_SECONDS = 0.5,
  -- Seconds a map icon takes to fade in as it appears, or out as it goes (its zoom reached or
  -- passed, panned into or out of view, or switched in the filter).
  ICON_FADE_SECONDS = 0.25,
  SEARCH_RESORT_YARDS = 5,
  -- Blizzard's minimap tracking icons for dungeon and raid entrances.
  DUNGEON_ATLAS = "dungeon",
  RAID_ATLAS = "raid",
  -- Ports' icons by the faction their boats or zeppelins serve (N: both): Blizzard's round
  -- transport icons from its maps, in the faction's colour; the legend shows the neutral one.
  PORT_ICONS = {
    A = "taxinode_continent_alliance",
    H = "taxinode_continent_horde",
    N = "taxinode_continent_neutral",
  },
  PORT_ATLAS = "taxinode_continent_neutral",
  -- Each townsfolk kind's icon (MapPlaces.lua): Blizzard's minimap tracking atlas where the game
  -- has one, else an item or spell icon, cropped by ICON_TEXCOORD to inside its border.
  PLACE_ICONS = {
    auctioneers = { atlas = "auctioneer" },
    bankers = { atlas = "banker" },
    innkeepers = { atlas = "innkeeper" },
    mailboxes = { atlas = "mailbox" },
    stableMasters = { atlas = "stablemaster" },
    guildMasters = { texture = 135026 }, -- interface/icons/inv_shirt_guildtabard_01
    battlemasters = { atlas = "battlemaster" },
    classTrainers = { atlas = "class" },
    professionTrainers = { atlas = "profession" },
    weaponMasters = { texture = 135274 }, -- interface/icons/inv_sword_04
    ridingTrainers = { texture = 132261 }, -- interface/icons/ability_mount_ridinghorse
    petTrainers = { texture = 132164 }, -- interface/icons/ability_hunter_beasttaming
    repair = { atlas = "repair" },
    ammo = { atlas = "ammunition" },
    food = { atlas = "food" },
    reagents = { atlas = "reagents" },
    poisons = { atlas = "poisons" },
    tradeSupplies = { texture = 132889 }, -- interface/icons/inv_fabric_linen_01
    weapons = { texture = 132395 }, -- interface/icons/inv_axe_04
    armor = { texture = 132624 }, -- interface/icons/inv_chest_chain
    generalGoods = { texture = 133639 }, -- interface/icons/inv_misc_bag_10
  },
  ICON_TEXCOORD = { 0.08, 0.92, 0.08, 0.92 },
  -- The space between the legend panel's columns, and between its rows; it and the addon drawer
  -- sit this many levels above their round button.
  LEGEND_COLUMN_GAP = 40,
  LEGEND_ROW_SPACING = 4,
  PANEL_LEVEL_OFFSET = 5,
  -- The drawer of other addons' map buttons: its icon (the Misc module's minimap drawer's), its
  -- columns and the size of a cell.
  ADDON_DRAWER_ICON = 644388, -- interface/icons/inv_misc_lockboxghostiron
  ADDON_DRAWER_COLUMNS = 4,
  ADDON_DRAWER_CELL_SIZE = 36,
}
-- The quest log window (Jukahama_Suite_Quest_Log): its first size, its quest list, and the card
-- showing where the selected quest's objective is.
Style.QuestLog = {
  DEFAULT_WIDTH = 900,
  DEFAULT_HEIGHT = 640,
  MIN_WIDTH = 700,
  MIN_HEIGHT = 460,
  LIST_WIDTH = 300,
  -- A zone heading and a quest in the list.
  HEADER_HEIGHT = 24,
  QUEST_HEIGHT = 20,
  QUEST_INDENT = 14,
  -- A line of a quest's objectives under it, a heading's open/close icon, and a quest's track box.
  OBJECTIVE_HEIGHT = 14,
  -- Room after each quest's objectives, so quests stand apart.
  QUEST_GAP = 6,
  ICON_SIZE = 14,
  -- The location card above the quest details, and the map scale it shows (a MapGen level).
  CARD_HEIGHT = 150,
  CARD_LEVEL = 2,
  -- The map's detail when the card opens it on the quest: level 0, its finest, the most zoomed in.
  MAP_LEVEL = 0,
  CARD_PADDING = 4,
  -- Where Blizzard's quest giver portrait hangs beside the window, as on its pop-up quest window.
  PORTRAIT_OFFSET_X = 1,
  PORTRAIT_OFFSET_Y = -42,
  -- The card's location label: the dark band behind it, and the band's margin round the text.
  LABEL_BACKDROP_ALPHA = 0.6,
  LABEL_PADDING = 4,
  -- How much the card brightens under the pointer.
  CARD_HOVER_ALPHA = 0.12,
  -- Blizzard's quest text colours for its parchment (dark ink), which the details sit on.
  TEXT_MATERIAL = "Parchment",
  -- The quest log docked beside the map, on a spellbook page as the Warband Journal's boss loot
  -- beside it: its width (one of the journal's pages), its close button in the page's top-right
  -- margin, and its top bar (the back button to the list) with the back button's width.
  MAP_PANEL_WIDTH = 490,
  MAP_PANEL_CLOSE_OFFSET = { -12, -4 },
  MAP_PANEL_BAR_HEIGHT = 26,
  BACK_BUTTON_WIDTH = 80,
  -- On that page the list is written in a near-black ink (darker than the spellbook's, so it reads
  -- clearly over the parchment), a quest's level tag alone in its difficulty colour (made for dark
  -- panels) darkened to this share of itself; and text has no shadow.
  INK_COLOR = { 0.1, 0.06, 0.02 },
  INK_DIFFICULTY_SHADE = 0.2,
}
-- The book window modules share (Book.lua: the Warband Journal, Work Orders): fixed in size,
-- like the spellbook, and its side tabs down its right edge (Blizzard's
-- LargeSideTabButtonTemplate): the first one's distance from the top, and the gap between them.
Style.Book = {
  WINDOW_WIDTH = 980,
  WINDOW_HEIGHT = 680,
  TAB_OFFSET_Y = -60,
  TAB_GAP = 2,
}
-- The Work Orders module's book (Style.Book): its work order form's labels and controls (the
-- search's results, the chosen item's row, how tall the item dropdown's menu grows before it
-- scrolls), a list row of recipes or items and its icon, the gap between the form's rows, the
-- fulfilling page's filter menu, and the side tabs' icons.
Style.WorkOrders = {
  LABEL_WIDTH = 100,
  -- The browsing pages' refresh button, right of their search.
  REFRESH_SIZE = 22,
  CONTROL_WIDTH = 280,
  ITEM_MENU_HEIGHT = 400,
  -- The work order form's cards (search, browse, agreement, selected item): the agreement's
  -- height (its three rows; search and browse fit their controls, the selected item takes the
  -- rest), the room inside a card's edge, its title's height, the gap between cards, the width its
  -- controls span, a row of the agreement, its faint tint on the parchment, and where the second
  -- materials tick starts.
  FORM_CARD_HEIGHT = 128,
  FORM_CARD_PADDING = 6,
  FORM_CARD_TITLE_HEIGHT = 20,
  FORM_CARD_GAP = 6,
  FORM_ROW_HEIGHT = 32,
  FORM_CARD_INNER_WIDTH = 372,
  FORM_CARD_TINT = { 0.36, 0.22, 0.08, 0.1 },
  FORM_CARD_BORDER_SIZE = 1,
  FORM_CARD_BORDER_COLOR = { 0.24, 0.14, 0.05, 0.45 },
  FORM_CHECK_COLUMN = 120,
  -- At the page's foot: the large Post button in the middle (level with the seal's centre), and
  -- the faction's wax seal in the page's bottom-left corner (the suite's own art, in
  -- the core's Media).
  SEAL_SIZE = 76,
  -- The seal on a browsing page's bottom-right corner, where a crafter's offer presses it.
  OFFER_SEAL_SIZE = 96,
  -- How far left of the page's edge the seal sits, and its tilt (radians, anticlockwise); on a
  -- browsing page's bottom-right corner, where a crafter's offer presses it, as far right of the
  -- edge and tilted the other way.
  SEAL_OFFSET_X = -12,
  SEAL_ROTATION = 0.2,
  -- The seal's stamp as a work order posts or an offer is sent: how large it starts, and how long
  -- it takes to land.
  SEAL_STAMP_SCALE = 1.8,
  SEAL_STAMP_SECONDS = 0.3,
  -- The item search's frame level over the page, so its suggestions drop over the cards below.
  SEARCH_FRAME_LEVEL = 20,
  -- The gap between a form card's title and its first row. The selected item card: the bag
  -- slot's scale (Blizzard's slot made as tall as the item's three lines), the gaps between its
  -- lines, above the materials' heading and under it, a material's icon, and how many materials a
  -- grid row holds (8 at most, in 3 rows).
  CONTENT_GAP = 6,
  CHOSEN_SLOT_SCALE = 1.25,
  CHOSEN_LINE_GAP = 2,
  MATERIALS_GAP = 14,
  MATERIALS_LIST_GAP = 6,
  MATERIAL_ICON_SIZE = 16,
  MATERIAL_COLUMNS = 3,
  FACTION_SEALS = {
    Alliance = "Interface/AddOns/Jukahama_Suite_Core/Media/Alliance_Wax_Stamp",
    Horde = "Interface/AddOns/Jukahama_Suite_Core/Media/Horde_Wax_Stamp",
  },
  POST_BUTTON_WIDTH = 200,
  POST_BUTTON_HEIGHT = 32,
  POST_BUTTON_FONT = "GameFontNormalLarge",
  POST_BUTTON_DISABLED_FONT = "GameFontDisableLarge",
  RECIPE_ROW_HEIGHT = 22,
  RECIPE_ICON_SIZE = 18,
  FILTER_WIDTH = 160,
  -- The smaller, lighter word after a post's title (a service's recipe count, an order's
  -- profession), a step under the entry's detail font; in a mid brown, lighter than the book's ink
  -- but clear on the parchment.
  ROW_ASIDE_FONT = "SystemFont_Small2",
  ROW_ASIDE_COLOR = { 0.33, 0.22, 0.11 },
  -- The browsing pages' right page, in cards under its heading, each as tall as what it shows: a
  -- row of the agreement's card, how many lines its note may take, and the gap before the offers
  -- (the client's, then the player's). The page's foot holds the Whisper button and, on the work
  -- orders page, the faction's seal (always shown, stamped as an offer is sent).
  DETAIL_ROW_HEIGHT = 20,
  DETAIL_NOTE_LINES = 2,
  DETAIL_SECTION_GAP = 12,
  -- Each of the three filter dropdowns in a row above the services' search (professions, fee,
  -- materials), so the three fit the page's width.
  SERVICE_FILTER_WIDTH = 132,
  -- A profession's card on the services page (four fit the page): its height and the gap under it;
  -- its one-line title (icon, name, known recipes, Post switch: the title's height, which the icon
  -- is centred in, and the icon's size); where the first row starts and how far apart the rows
  -- are (Materials, Fee, Note: rows a tick box apart and a little more, so none touch); the
  -- labels' width, where the second materials tick starts, and the note's width; and how far
  -- right of the fee's box the materials' cost note starts (Blizzard's money input frame is
  -- 176 wide, its copper box reaching 10 past it).
  CARD_HEIGHT = 124,
  CARD_GAP = 8,
  CARD_TITLE_HEIGHT = 26,
  CARD_ICON_SIZE = 22,
  CARD_HEADER_HEIGHT = 36,
  CARD_ROW_HEIGHT = 28,
  CARD_COST_OFFSET = 18,
  CARD_LABEL_WIDTH = 80,
  CARD_CHECK_COLUMN = 150,
  CARD_NOTE_WIDTH = 300,
  -- The browsing pages' Whisper button, wide enough for "Whisper" and a name with its realm (a
  -- work order's offer buttons, stacked above it, as wide).
  WHISPER_BUTTON_WIDTH = 220,
  TAB_ICONS = {
    post = 134332, -- interface/icons/inv_misc_note_06
    find = 134442, -- interface/icons/inv_misc_spyglass_03
    services = 136241, -- interface/icons/trade_blacksmithing
    fulfil = 133784, -- interface/icons/inv_misc_coin_01
  },
  -- Each profession's icon (by skill line), for a service of the whole profession.
  PROFESSION_ICONS = {
    [129] = 135966, [164] = 136241, [165] = 136247, [171] = 136240, [182] = 136246,
    [185] = 133971, [186] = 136248, [197] = 136249, [202] = 136243, [333] = 136244,
    [356] = 136245, [393] = 134366,
  },
}
-- The Misc module's rim buttons (bag, addon drawer): the minimap buttons' gold ring, cropped to
-- a square round its measured middle (Map.PLAYER_RING_TEXCOORD; its clear inside is
-- Map.PLAYER_RING_INSIDE of its width), with every layer centred on the button.
Style.RingButton = {
  SIZE = 32,
  -- The ring: Blizzard's day/night indicator's on the minimap (Blizzard_Minimap's Diel.lua,
  -- atlas UI-HUD-Minimap-Frame-Cycle), taken from its sheet by texels (the 2x sheet
  -- interface/hud/uiminimap2xc60, 1024 square: texels 509-593 x 557-641), as the atlas name the
  -- client lists for it does not load. Centred in its art (measured: its solid band spans 67 of
  -- the art's 84 texels, its hole 59). Drawn this big, its band is the button's size.
  RING_FILE = 8026708,
  RING_TEXCOORD = { 509 / 1024, 593 / 1024, 557 / 1024, 641 / 1024 },
  RING_SIZE = 40,
  -- The dark disc (and a fill's) under the ring, a little wider than its hole (28 at this size),
  -- so the ring covers their edge. An icon fills it all; one with a fill is smaller, cut round,
  -- leaving a band of the fill showing between it and the ring.
  FILL_SIZE = 30,
  FILL_ICON_SIZE = 23,
  DISC_COLOR = { 0, 0, 0, 0.8 },
}

Style.Minimap = {
  BUTTON_SIZE = 31,
  BORDER_SIZE = 53,
  BACKGROUND_SIZE = 20,
  ICON_SIZE = 18,
  -- The gold ring's middle in its 64-texel art, measured: halfway between its outer edge's middle
  -- (20, 19) and its hole's (21, 20.5), the band being thicker at the top left. The dark disc and
  -- the icon both centre here.
  RING_CENTER_X = 20.5,
  RING_CENTER_Y = 19.75,
  RING_TEXELS = 64,
  -- The ring's outer width in those texels: the hover glow covers it.
  RING_DIAMETER = 33,
  -- Trims the baked-in border off standard 64x64 spell/item icons.
  ICON_TEXCOORD = { 0.08, 0.92, 0.08, 0.92 },
  STRATA = "MEDIUM",
  FRAME_LEVEL = 8,
  -- Distance outside the minimap's edge, so the button sits on the rim.
  RADIUS_OFFSET = 5,
  -- Degrees, counter-clockwise from east: 225 is the lower-left of the minimap.
  DEFAULT_ANGLE = 225,
  -- The Misc module's bag button: its default spot (the lower right, clear of the suite's
  -- button), and its free slot count, centred this far below the button's middle.
  BAG_DEFAULT_ANGLE = 315,
  -- The Misc module's addon drawer: its button's default spot (the left), and the drawer, a
  -- grid of DRAWER_COLUMNS cells holding other addons' minimap buttons. Its frame level sits
  -- below the minimap buttons' (FRAME_LEVEL), so the buttons draw over it.
  DRAWER_DEFAULT_ANGLE = 180,
  DRAWER_CELL_SIZE = 44,
  -- The line showing where a dragged button will land, between two buttons: its width, colour
  -- (Blizzard's gold, r, g, b, a) and how many frame levels above the buttons it is drawn.
  DRAWER_DROP_LINE_WIDTH = 2,
  DRAWER_DROP_LINE_COLOR = { 1, 0.82, 0, 1 },
  DRAWER_DROP_LINE_LEVEL = 5,
  DRAWER_PADDING = 8,
  DRAWER_COLUMNS = 6,
  DRAWER_FRAME_LEVEL = 5,
  -- The Misc module's menu button: its default spot (the bottom), and its menu, a row per
  -- Blizzard micro button: the menu's width, the room inside its edge, a row's height, the micro
  -- button's art in it (their art is 64 x 82), and how faded a row is while its button is off.
  MENU_DEFAULT_ANGLE = 270,
  -- With Blizzard's zone name hidden, the minimap's box in HUD Edit Mode fits the minimap, this
  -- far outside its edge (its gold border).
  EDIT_MODE_BOX_PAD = 6,
  -- The Misc module's calendar button: its default spot (the upper left).
  CALENDAR_DEFAULT_ANGLE = 135,
  -- The Misc module's minimap markers filter button: its default spot (the right).
  TRACKING_DEFAULT_ANGLE = 0,
  -- The Misc options page's minimap icons table: where its columns start (size, lock, hide
  -- Blizzard's), its icons' size and its size sliders' width; and the day/night indicator's art
  -- for its row (Blizzard's day sun, Blizzard_Minimap's Diel.lua).
  -- The size column leaves room for the longest name; the lock column starts past the slider's
  -- value, shown at its right.
  OPTIONS_COLUMNS = { SIZE = 160, LOCK = 400, HIDE = 470 },
  OPTIONS_ICON_SIZE = 20,
  OPTIONS_SLIDER_WIDTH = 180,
  DAY_NIGHT_ATLAS = "UI-HUD-Minimap-DayCycle",
  -- Blizzard's day/night indicator (its sun or moon), which the Misc module lets the player drag
  -- round the rim: the angle it falls back to when its own spot cannot be measured (the top
  -- right, where it sits).
  DAY_NIGHT_DEFAULT_ANGLE = 45,
  MENU_WIDTH = 230,
  MENU_PADDING = 8,
  MENU_ROW_HEIGHT = 24,
  MENU_ICON_SIZE = { 16, 20 },
  MENU_DISABLED_ALPHA = 0.5,
  -- The menu button's ring, always whole, coloured by the player's latency (the higher of home
  -- and world, as Blizzard's menu does): checked this often (seconds), each colour up to its
  -- latency in ms (r, g, b), red above the last, at the bag ring's opacity.
  MENU_PING_INTERVAL = 5,
  MENU_PING_COLORS = {
    { 130, { 0, 1, 0 } },
    { 150, { 0.6, 1, 0.4 } },
    { 180, { 1, 0.55, 0 } },
  },
  MENU_PING_HIGH_COLOR = { 1, 0, 0 },
  -- As the latency turns red, the button pulses red this many seconds, a pulse starting every
  -- MENU_PING_PULSE_EVERY seconds: the map's search pulse (Map.PLAYER_PULSE_*, PLACE_PULSE_*),
  -- tinted red, landing on the button's ring.
  MENU_PING_ALERT_SECONDS = 15,
  MENU_PING_PULSE_EVERY = 1,
  -- The pulse's strata and level in it: over the minimap and everything on it, however high
  -- other addons raise the minimap (in game, HIGH still drew under its day/night indicator).
  MENU_PING_PULSE_STRATA = "FULLSCREEN_DIALOG",
  MENU_PING_PULSE_LEVEL = 100,
  -- The Misc module's rim buttons' size in percent of the other minimap buttons: the default
  -- and the setting's range.
  MISC_BUTTON_SCALE = 125,
  MISC_BUTTON_SCALE_MIN = 50,
  MISC_BUTTON_SCALE_MAX = 200,
  FREE_SLOTS_OFFSET_Y = -8,
  -- The opacity of the band inside the bag button's ring that fills as the bags fill.
  BAG_FILL_ALPHA = 0.9,
  -- Dragged with Ctrl held, a rim button snaps to this many degrees (24 spots round the rim).
  SNAP_DEGREES = 15,
  -- Caps drag repositioning at 60 updates per second.
  DRAG_INTERVAL = 1 / 60,
}

-- Plays a window's open sound.
local function PlayOpenSound(window)
  C_Sound.PlaySound(window.sounds.open)
end

-- Plays a window's close sound; not for a panel hidden only because the window holding it closed
-- (still shown itself), which that window's own sound covers.
local function PlayCloseSound(window)
  if not window:IsShown() then
    C_Sound.PlaySound(window.sounds.close)
  end
end

-- Gives a frame a window's open and close sounds (soundKind: a key of Style.Sounds), as
-- Style:CreateWindow does: for a panel that is not a window of its own but opens and closes like
-- one (a page docked beside the map). Call it while the frame is hidden, so it makes no sound.
function Style:AddWindowSounds(frame, soundKind)
  local sounds = self.Sounds[soundKind]
  if not sounds then
    error(("Jukahama: Style:AddWindowSounds got unknown sound kind %q"):format(
      tostring(soundKind)), 2)
  end
  frame.sounds = sounds
  frame:HookScript("OnShow", PlayOpenSound)
  frame:HookScript("OnHide", PlayCloseSound)
end

-- The panels that open over a window (a module's legend, a drawer), registered with
-- Style:RegisterPopup: a set.
local popups = {}

-- True when region is frame or lies inside it.
local function IsInside(region, frame)
  while region do
    if region == frame then
      return true
    end
    region = region:GetParent()
  end
  return false
end

-- Closes what was left open in frame (a window or pane that just closed), so it opens clean next
-- time: the panels registered inside it (Style:RegisterPopup), and Blizzard's dropdown menu (a
-- filter menu, an addon's map button's) when one of frame's own controls opened it. Every
-- Style:CreateWindow window does this as it hides; a module's pane in a Blizzard window (the
-- auction house's) calls it from its own OnHide.
function Style:ClosePopupsIn(frame)
  for popup in pairs(popups) do
    if popup:IsShown() and IsInside(popup, frame) then
      popup:Hide()
    end
  end
  local manager = Menu and Menu.GetManager()
  local menu = manager and manager:GetOpenMenu()
  local owner = menu and menu:GetOwnerRegion()
  if owner and IsInside(owner, frame) then
    manager:CloseMenus()
  end
end

-- A window closed: closes what was left open in it.
local function ClosePopups(window)
  Style:ClosePopupsIn(window)
end

-- Registers a panel that opens over a window (on a button's click), so it is closed whenever its
-- window closes.
function Style:RegisterPopup(frame)
  popups[frame] = true
end

-- Closes a menu (a drawer, a filter panel, a search's suggestions) once the pointer has been off
-- it, and off owner (the button that opened it), for Popups.AUTO_CLOSE_SECONDS, so one left open
-- goes by itself. isOpen() tells whether it is open and close() closes it; without them the menu is
-- panel itself, open while shown. The wait starts as panel shows; the returned function starts
-- it again (a menu that opens without showing, like a search's suggestions, or a key typed in).
function Style:AutoClose(panel, owner, isOpen, close)
  local metrics = self.Popups
  local idleSeconds, ticker = 0, nil
  isOpen = isOpen or function()
    return panel:IsShown()
  end
  close = close or function()
    panel:Hide()
  end

  -- Counts the time the pointer has been away; closes the menu when it is up, or stops counting
  -- once the menu has closed some other way.
  local function Check()
    if not isOpen() then
      ticker:Cancel()
      ticker = nil
    elseif panel:IsMouseOver() or (owner and owner:IsMouseOver()) then
      idleSeconds = 0
    else
      idleSeconds = idleSeconds + metrics.CHECK_SECONDS
      if idleSeconds >= metrics.AUTO_CLOSE_SECONDS then
        ticker:Cancel()
        ticker = nil
        close()
      end
    end
  end

  -- Starts the wait over.
  local function Restart()
    idleSeconds = 0
    if not ticker then
      ticker = C_Timer.NewTicker(metrics.CHECK_SECONDS, Check)
    end
  end

  panel:HookScript("OnShow", Restart)
  return Restart
end

-- Creates a hidden Blizzard portrait window: stone border, title bar, close button, inset.
-- Closing it closes what was left open in it (ClosePopups).
-- portrait is its icon (nil only for the map and quest log windows); soundKind is a key of
-- Style.Sounds and defaults to MENU.
function Style:CreateWindow(name, title, portrait, soundKind)
  local sounds = self.Sounds[soundKind or "MENU"]
  if not sounds then
    error(("Jukahama: Style:CreateWindow got unknown sound kind %q"):format(soundKind), 2)
  end
  local window = CreateFrame("Frame", name, UIParent, self.Templates.WINDOW)
  window:SetFrameStrata(self.Window.STRATA)
  window:SetToplevel(true)
  window:SetClampedToScreen(true)
  -- Swallow clicks so they do not fall through to the game world.
  window:EnableMouse(true)
  ButtonFrameTemplate_HideButtonBar(window)
  if portrait then
    -- The round portrait hangs about 55px down from the top-left corner. The attic (the strip
    -- between title bar and inset) is what keeps the inset, and everything in it, clear of it.
    ButtonFrameTemplate_ShowAttic(window)
    window:SetPortraitToAsset(portrait)
  else
    -- Without a portrait (approved for the map and quest log windows only, CLAUDE.md section 6),
    -- nothing needs the attic, and the inset starts right under the title bar. The attic goes
    -- first: it re-anchors the inset's top-left at the portrait frame's left offset, and hiding
    -- the portrait then moves it in to the thinner no-portrait border, as Blizzard places it.
    ButtonFrameTemplate_HideAttic(window)
    ButtonFrameTemplate_HidePortrait(window)
    -- Without a portrait the title bar reaches over the close button, and as a drag handle
    -- (Movers:AttachDragHandle) it would take the button's clicks; keep the button on top.
    window.CloseButton:SetFrameLevel(window.TitleContainer:GetFrameLevel() + 1)
  end
  window.TitleContainer.TitleText:SetText(title)
  window:Hide()
  -- Hooked after the initial Hide, so creating a window makes no sound.
  window.sounds = sounds
  window:HookScript("OnShow", PlayOpenSound)
  window:HookScript("OnHide", PlayCloseSound)
  window:HookScript("OnHide", ClosePopups)

  window.titleBar = window.TitleContainer

  -- Content area inside the inset, padded off its border.
  local padding = self.Window.PADDING
  local content = CreateFrame("Frame", nil, window.Inset)
  content:SetPoint("TOPLEFT", padding, -padding)
  content:SetPoint("BOTTOMRIGHT", -padding, padding)
  window.content = content

  return window
end

-- Makes a window's content fill its inset edge to edge, with no padding: for a map, which runs
-- up to the window's border on every side.
function Style:FillInset(window)
  window.content:ClearAllPoints()
  window.content:SetAllPoints(window.Inset)
end

-- Changes the text in a window's title bar.
function Style:SetWindowTitle(window, title)
  window.TitleContainer.TitleText:SetText(title)
end

-- Opens the strip along the bottom of a window for action buttons; height (pixels from the
-- window's bottom to the inset) defaults to Blizzard's own.
function Style:ShowButtonBar(window, height)
  if height then
    FrameTemplate_SetButtonBarHeight(window, height)
  else
    ButtonFrameTemplate_ShowButtonBar(window)
  end
end

-- Creates a bar filling a window's attic to the right of the portrait, for a search box and
-- small controls. Approved for browser windows only (CLAUDE.md section 6).
function Style:CreateAtticBar(window)
  local metrics = self.Window
  local bar = CreateFrame("Frame", nil, window)
  bar:SetPoint("BOTTOMLEFT", window.Inset, "TOPLEFT", metrics.ATTIC_LEFT_OFFSET, 0)
  bar:SetPoint("BOTTOMRIGHT", window.Inset, "TOPRIGHT", metrics.ATTIC_RIGHT_OFFSET, 0)
  bar:SetHeight(metrics.ATTIC_HEIGHT)
  return bar
end

-- Sizes a button to fit the widest of the labels it switches between, so it never changes
-- size (and never moves what is anchored to it) when its label changes.
function Style:FitButtonToLabels(button, ...)
  local widest = 0
  for i = 1, select("#", ...) do
    button:SetText((select(i, ...)))
    widest = math.max(widest, button:GetTextWidth())
  end
  button:SetWidth(widest + self.Button.TEXT_PADDING)
end

-- Creates Blizzard's resize grip in the bottom-right corner of a window.
function Style:CreateResizeGrip(window)
  local grip = CreateFrame("Button", nil, window, self.Templates.RESIZE_GRIP)
  grip:SetPoint("BOTTOMRIGHT", self.Window.GRIP_OFFSET_X, self.Window.GRIP_OFFSET_Y)
  -- Above everything in the window, the inset and its content included.
  grip:SetFrameLevel(window:GetFrameLevel() + self.Window.GRIP_LEVEL)
  return grip
end

-- Creates a standard red Blizzard push button with a label.
function Style:CreateButton(parent, text)
  local button = CreateFrame("Button", nil, parent, self.Templates.BUTTON)
  button:SetSize(self.Button.WIDTH, self.Button.HEIGHT)
  button:SetText(text)
  return button
end

-- Creates a labelled Blizzard checkbox.
function Style:CreateCheckbox(parent, text)
  local checkbox = CreateFrame("CheckButton", nil, parent, self.Templates.CHECKBOX)
  checkbox:SetSize(self.Checkbox.SIZE, self.Checkbox.SIZE)
  checkbox.Text:SetFontObject(self.Fonts.BODY)
  checkbox.Text:SetText(text)
  return checkbox
end

-- Wraps text in a "|c" colour escape; hex is AARRGGBB, such as a Style.Colors value.
function Style:Colorize(text, hex)
  return "|c" .. hex .. text .. "|r"
end

-- How an item's cost (price, buyout, training cost) lines up wherever it is shown: always on
-- the left, so the coins start in one place down a list or a grid (CLAUDE.md section 6).
Style.Money = {
  COST_JUSTIFY_H = "LEFT",
  -- Blizzard's money input (MoneyInputFrameTemplate): its gold and other boxes' own widths, kept
  -- in proportion when it is given a width, and the gap between boxes.
  INPUT_GOLD_WIDTH = 70,
  INPUT_COIN_WIDTH = 48,
  INPUT_BOX_GAP = 10,
}

-- Formats copper as gold, silver and copper with coin icons; red when canAfford is false. Text
-- showing an item's cost is justified Style.Money.COST_JUSTIFY_H.
function Style:FormatMoney(copper, canAfford)
  local text = C_CurrencyInfo.GetCoinTextureString(copper, self.ItemGrid.COIN_SIZE)
  if canAfford == false then
    return self:Colorize(text, self.Colors.FAILURE_HEX)
  end
  return text
end

-- Formats copper as gold, silver and copper, every coin shown even at 0 ("5g 0s 0c"), with the
-- coins Blizzard's own money text uses (GOLD_AMOUNT_TEXTURE and the others, the text's height),
-- for a fee that reads the same whatever its size.
function Style:FormatMoneyFull(copper)
  local gold = math.floor(copper / COPPER_PER_GOLD)
  local silver = math.floor((copper % COPPER_PER_GOLD) / COPPER_PER_SILVER)
  return ("%s %s %s"):format(GOLD_AMOUNT_TEXTURE:format(gold, 0, 0),
    SILVER_AMOUNT_TEXTURE:format(silver, 0, 0),
    COPPER_AMOUNT_TEXTURE:format(copper % COPPER_PER_SILVER, 0, 0))
end

-- Creates Blizzard's money input (gold, silver and copper boxes with their coins). Its boxes are
-- named after it, so it needs a name of its own (Jukahama_...). Read it with
-- MoneyInputFrame_GetCopper, empty it with MoneyInputFrame_ResetMoney. With width, the three boxes
-- share it (from the gold box's left to the copper box's right) as Blizzard's do, gold the widest.
function Style:CreateMoneyInput(parent, name, width)
  if type(name) ~= "string" or not name:match("^Jukahama_") then
    error("Jukahama: Style:CreateMoneyInput(parent, name) needs a name starting Jukahama_", 2)
  end
  local input = CreateFrame("Frame", name, parent, "MoneyInputFrameTemplate")
  if width then
    self:SetMoneyInputWidth(input, width)
  end
  return input
end

-- Shares a width among a money input's three boxes (from the gold box's left to the copper box's
-- right) as Blizzard's do, gold the widest; for an input whose room changes with its parent.
function Style:SetMoneyInputWidth(input, width)
  local metrics = self.Money
  local boxes = width - 2 * metrics.INPUT_BOX_GAP
  local total = metrics.INPUT_GOLD_WIDTH + 2 * metrics.INPUT_COIN_WIDTH
  input.gold:SetDesiredWidth(boxes * metrics.INPUT_GOLD_WIDTH / total)
  input.silver:SetDesiredWidth(boxes * metrics.INPUT_COIN_WIDTH / total)
  input.copper:SetDesiredWidth(boxes * metrics.INPUT_COIN_WIDTH / total)
  input:SetWidth(width)
end

-- Creates a font string in one of the Style fonts.
function Style:CreateText(parent, fontKey)
  local text = parent:CreateFontString(nil, "ARTWORK", self.Fonts[fontKey or "BODY"])
  text:SetJustifyH("LEFT")
  return text
end

-- Shows entries (a list; copied, so it may be reused) in a scroll list or grid, replacing what
-- it showed in one step and keeping its scroll position, as Blizzard's own lists do. Emptying a
-- list's data provider and filling it again instead scrolls it to the top and back and draws
-- every row twice, so lists change their entries only through this (CLAUDE.md section 9).
function Style:SetListEntries(scrollBox, entries)
  scrollBox:SetDataProvider(CreateDataProvider(entries), ScrollBoxConstants.RetainScrollPosition)
end

-- rowHeight defaults to List.ROW_HEIGHT, the height of Blizzard's list header art.
function Style:CreateScrollList(parent, rowHeight)
  local scrollBox = CreateFrame("Frame", nil, parent, self.Templates.LIST)
  local scrollBar = CreateFrame("EventFrame", nil, parent, self.Templates.SCROLL_BAR)
  scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", self.Layout.SCROLLBAR_SPACING, 0)
  scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", self.Layout.SCROLLBAR_SPACING, 0)

  local view = CreateScrollBoxListLinearView()
  view:SetElementExtent(rowHeight or self.List.ROW_HEIGHT)
  ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
  -- Shows the bar only while there is something to scroll.
  ScrollUtil.AddManagedScrollBarVisibilityBehavior(scrollBox, scrollBar)
  self:EnableSmoothScrolling(scrollBox, scrollBar)
  return scrollBox, view
end

-- Makes a scroll box and its bar glide to each new position (Blizzard's built-in ease-out)
-- instead of jumping. Blizzard's set-up turns this off unless both sides allow it, so it is
-- switched on after set-up, on both.
function Style:EnableSmoothScrolling(scrollBox, scrollBar)
  scrollBox:SetInterpolateScroll(true)
  scrollBar:SetInterpolateScroll(true)
end

-- Creates a scrolling grid of identical cells that pools its frames; returns box and view.
function Style:CreateScrollGrid(parent, columns, cellWidth, cellHeight)
  local scrollBox = CreateFrame("Frame", nil, parent, self.Templates.LIST)
  local scrollBar = CreateFrame("EventFrame", nil, parent, self.Templates.SCROLL_BAR)
  scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", self.Layout.SCROLLBAR_SPACING, 0)
  scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", self.Layout.SCROLLBAR_SPACING, 0)

  local spacing = self.ItemGrid.SPACING
  local view = CreateScrollBoxListGridView(columns, 0, 0, 0, 0, spacing, spacing)
  view:SetElementSize(cellWidth, cellHeight)
  ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
  -- Shows the bar only while there is something to scroll.
  ScrollUtil.AddManagedScrollBarVisibilityBehavior(scrollBox, scrollBar)
  self:EnableSmoothScrolling(scrollBox, scrollBar)
  return scrollBox, view
end

-- Changes how many columns a scroll grid lays out and redraws it.
function Style:SetScrollGridColumns(scrollBox, view, columns)
  view:SetStride(columns)
  scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
end

-- Creates Blizzard tabs below a window's bottom edge, one per label, with tab 1 selected.
-- onClick(window, tabIndex) runs after a tab is selected.
function Style:CreateTabs(window, labels, onClick)
  local metrics = self.Tabs
  local function OnTabClick(tab)
    PanelTemplates_SetTab(window, tab:GetID())
    onClick(window, tab:GetID())
  end
  for i = 1, #labels do
    -- The template adds each tab to window.Tabs, which Blizzard's tab functions read.
    local tab = CreateFrame("Button", nil, window, self.Templates.TAB)
    tab:SetID(i)
    tab:SetText(labels[i])
    tab:SetScript("OnClick", OnTabClick)
    if i == 1 then
      tab:SetPoint(metrics.FIRST_POINT, window, "BOTTOMLEFT", metrics.FIRST_OFFSET_X,
        metrics.FIRST_OFFSET_Y)
    end
  end
  PanelTemplates_SetNumTabs(window, #labels)
  PanelTemplates_SetTab(window, 1)
end

-- Selects a window's tab without running its click handler.
function Style:SelectTab(window, tabIndex)
  PanelTemplates_SetTab(window, tabIndex)
end

-- Creates a clickable column header with a sort arrow beside its label.
function Style:CreateColumnHeader(parent, text)
  local metrics = self.ColumnHeader
  local header = CreateFrame("Button", nil, parent, self.Templates.COLUMN_HEADER)
  header:SetHeight(metrics.HEIGHT)
  header:SetText(text)
  local arrow = header:CreateTexture(nil, "OVERLAY")
  arrow:SetAtlas(self.Atlases.SORT_ARROW, true)
  arrow:SetPoint("LEFT", header.Text, "RIGHT", metrics.ARROW_GAP, 0)
  arrow:Hide()
  header.Arrow = arrow
  return header
end

-- Shows a header's arrow pointing up or down, or hides it when the column is not sorted.
function Style:SetColumnSortArrow(header, isSorted, isDescending)
  local metrics = self.ColumnHeader
  header.Arrow:SetShown(isSorted)
  if isSorted then
    header.Arrow:SetTexCoord(unpack(isDescending and metrics.DESCENDING_TEXCOORD
      or metrics.ASCENDING_TEXCOORD))
  end
end

-- Creates Blizzard's search box with the magnifier and clear button, its hint lightened.
function Style:CreateSearchBox(parent)
  local box = CreateFrame("EditBox", nil, parent, self.Templates.SEARCH_BOX)
  box:SetHeight(self.Toolbar.SEARCH_HEIGHT)
  box.Instructions:SetTextColor(unpack(self.Toolbar.PLACEHOLDER_COLOR))
  return box
end

-- Creates a search panel: a search box on a floating panel, the suggestions for what is typed
-- dropping under it (the panel grows to hold them, over what lies below) and closing by themselves
-- once the pointer has been off it a while. The arrow keys move the highlight, Enter or a click
-- picks one: its name goes in the box and pick(entry) runs. find(text, matches) fills matches
-- (emptied first) with the entries matching the typed text, best first; describe(entry) returns a
-- suggestion's text, the text on its right, and optionally an icon (file ID or path) on its left. Returns the panel, with searchBox and matches, and
-- its methods ShowMatches(keepEntry) (draws the matches again, the highlight kept on keepEntry),
-- GetHighlighted() and Close() (closes the suggestions and leaves the box; the text stays). The
-- caller places it.
function Style:CreateSuggestionSearch(parent, padding, prompt, find, describe, pick)
  local panel = CreateFrame("Frame", nil, parent, self.Templates.FLOATING_PANEL)
  -- Clicks on the panel must not reach what lies under it (the map's panning).
  panel:EnableMouse(true)
  local matches, rows, highlighted = {}, {}, 1
  panel.matches = matches
  local maxRows, rowHeight = self.Suggestions.MAX_ROWS, self.List.ROW_HEIGHT
  local restartAutoClose

  -- Shows the best matches, the highlighted one marked, and sizes the panel to them; while any
  -- show, they close by themselves once the pointer has been off the panel a while.
  local function ShowRows()
    local shown = math.min(#matches, maxRows)
    if shown > 0 and restartAutoClose then
      restartAutoClose()
    end
    for i, row in ipairs(rows) do
      if i <= shown then
        row.entry = matches[i]
        local text, aside, icon = describe(matches[i])
        row.label:SetText(text)
        row.aside:SetText(aside or "")
        row.icon:SetTexture(icon)
        row.icon:SetShown(icon ~= nil)
        -- The name starts after the icon, or where the box's text starts without one.
        row.label:SetPoint("LEFT", icon and row.icon or row, icon and "RIGHT" or "LEFT",
          icon and self.Layout.SPACING or self.Toolbar.SEARCH_INSET, 0)
        self:SetRowSelected(row, i == highlighted)
        row:Show()
      else
        row:Hide()
      end
    end
    panel:SetHeight(padding * 2 + self.Toolbar.SEARCH_HEIGHT + shown * rowHeight)
  end

  function panel:ShowMatches(keepEntry)
    highlighted = 1
    for i = 1, math.min(#matches, maxRows) do
      if matches[i] == keepEntry then
        highlighted = i
      end
    end
    ShowRows()
  end

  function panel:GetHighlighted()
    return matches[highlighted]
  end

  function panel:Close()
    wipe(matches)
    ShowRows()
    panel.searchBox:ClearFocus()
  end

  -- Picks a suggestion: its name in the box, the suggestions closed.
  local function Pick(entry)
    panel.searchBox:SetText(entry.name)
    panel:Close()
    pick(entry)
  end

  restartAutoClose = self:AutoClose(panel, nil, function()
    return #matches > 0
  end, function()
    panel:Close()
  end)

  local box = self:CreateSearchBox(panel)
  panel.searchBox = box
  box:SetPoint("TOPLEFT", padding + self.Toolbar.SEARCH_INSET, -padding)
  box:SetPoint("TOPRIGHT", -padding, -padding)
  box.Instructions:SetText(prompt)
  -- Typing updates the suggestions; text set by code (a picked entry) leaves them closed, except
  -- that clearing the box always closes them.
  box:HookScript("OnTextChanged", function(_, isUserInput)
    local text = box:GetText()
    if isUserInput or text == "" then
      wipe(matches)
      find(text, matches)
      panel:ShowMatches()
    end
  end)
  box:HookScript("OnEnterPressed", function()
    if matches[highlighted] then
      Pick(matches[highlighted])
    end
  end)
  box:HookScript("OnArrowPressed", function(_, key)
    local shown = math.min(#matches, maxRows)
    if shown == 0 then
      return
    end
    if key == "UP" then
      highlighted = highlighted > 1 and highlighted - 1 or shown
    elseif key == "DOWN" then
      highlighted = highlighted < shown and highlighted + 1 or 1
    end
    ShowRows()
  end)

  local function OnRowClick(row)
    Pick(row.entry)
  end
  for i = 1, maxRows do
    local row = CreateFrame("Button", nil, panel)
    row:SetHeight(rowHeight)
    row:SetPoint("TOPLEFT", padding, -(padding + self.Toolbar.SEARCH_HEIGHT + (i - 1) * rowHeight))
    row:SetPoint("RIGHT", -padding, 0)
    -- The text on the right, whole; the name fills what is left and is cut short.
    local aside = self:CreateText(row, "SMALL")
    aside:SetPoint("RIGHT")
    aside:SetJustifyH("RIGHT")
    row.aside = aside
    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(self.Suggestions.ICON_SIZE, self.Suggestions.ICON_SIZE)
    icon:SetPoint("LEFT", self.Toolbar.SEARCH_INSET, 0)
    row.icon = icon
    local label = self:CreateText(row, "BODY")
    label:SetPoint("RIGHT", aside, "LEFT", -self.Layout.SPACING, 0)
    label:SetWordWrap(false)
    row.label = label
    self:SetUpRowHighlight(row)
    row:SetScript("OnClick", OnRowClick)
    row:Hide()
    rows[i] = row
  end
  ShowRows()
  return panel
end

-- Creates a scrolling area with Blizzard's scroll bar, which sits inside its right edge; returns
-- the scroll frame and the child its content goes in. The child is as wide as the frame, less
-- the bar.
function Style:CreateScrollFrame(parent)
  local scrollFrame = CreateFrame("ScrollFrame", nil, parent, self.Templates.SCROLL_FRAME)
  -- Shows the bar only while there is something to scroll, as the suite's lists do.
  scrollFrame.ScrollBar:SetHideIfUnscrollable(true)
  local child = CreateFrame("Frame", nil, scrollFrame)
  child:SetSize(1, 1)
  scrollFrame:SetScrollChild(child)
  scrollFrame:HookScript("OnSizeChanged", function(_, width)
    child:SetWidth(math.max(1, width - self.Layout.SCROLLBAR_GAP))
  end)
  return scrollFrame, child
end

-- Creates Blizzard's small digits-only edit box, width pixels wide.
function Style:CreateNumberBox(parent, width)
  local box = CreateFrame("EditBox", nil, parent, self.Templates.NUMBER_BOX)
  box:SetSize(width, self.Toolbar.SEARCH_HEIGHT)
  box:SetAutoFocus(false)
  return box
end

-- Creates Blizzard's one-line text box, width pixels wide; Escape and Enter leave it.
function Style:CreateEditBox(parent, width)
  local box = CreateFrame("EditBox", nil, parent, self.Templates.EDIT_BOX)
  box:SetSize(width, self.Toolbar.SEARCH_HEIGHT)
  box:SetAutoFocus(false)
  box:SetFontObject(self.Fonts.BODY)
  return box
end

-- Creates a scrolling box of many lines of text (Blizzard's scroll frame round a multi-line edit
-- box) filling parent; returns the scroll frame and the edit box. The text can be selected and
-- copied; Escape leaves it.
function Style:CreateTextArea(parent)
  local scrollFrame = CreateFrame("ScrollFrame", nil, parent, self.Templates.SCROLL_FRAME)
  scrollFrame.ScrollBar:SetHideIfUnscrollable(true)
  local box = CreateFrame("EditBox", nil, scrollFrame)
  box:SetMultiLine(true)
  box:SetAutoFocus(false)
  box:SetFontObject(self.Fonts.SMALL)
  box:SetScript("OnEscapePressed", box.ClearFocus)
  scrollFrame:SetScrollChild(box)
  scrollFrame:HookScript("OnSizeChanged", function(_, width)
    box:SetWidth(math.max(1, width - self.Layout.SCROLLBAR_GAP))
  end)
  return scrollFrame, box
end

-- Creates Blizzard's dropdown button; fill it with dropdown:SetupMenu(generator).
function Style:CreateDropdown(parent, width)
  local dropdown = CreateFrame("DropdownButton", nil, parent, self.Templates.DROPDOWN)
  dropdown:SetWidth(width or self.Toolbar.DROPDOWN_WIDTH)
  return dropdown
end

-- Creates a whole-number slider with steppers and its value shown on the right (none with
-- hideValue, where something else names the steps). onChange(value) runs whenever the value
-- changes.
function Style:CreateSlider(parent, value, minValue, maxValue, onChange, hideValue)
  local slider = CreateFrame("Frame", nil, parent, self.Templates.SLIDER)
  slider:SetSize(self.Slider.WIDTH, self.Slider.HEIGHT)
  local formatters = {}
  if not hideValue then
    formatters[MinimalSliderWithSteppersMixin.Label.Right] = tostring
  end
  slider:Init(value, minValue, maxValue, maxValue - minValue, formatters)
  slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged,
    function(_, newValue)
      onChange(math.floor(newValue + 0.5))
    end, slider)
  return slider
end

-- Creates a square icon button on an empty bag slot, like the merchant's repair buttons. size
-- defaults to SlotButton.SIZE; the slot art scales with it.
function Style:CreateSlotButton(parent, atlas, size)
  local metrics = self.SlotButton
  size = size or metrics.SIZE
  local scale = size / metrics.SIZE
  local button = CreateFrame("Button", nil, parent)
  button:SetSize(size, size)

  local slot = button:CreateTexture(nil, "BACKGROUND")
  slot:SetTexture(self.Textures.EMPTY_SLOT)
  slot:SetSize(metrics.ART_SIZE * scale, metrics.ART_SIZE * scale)
  slot:SetPoint("TOPLEFT", metrics.ART_OFFSET_X * scale, metrics.ART_OFFSET_Y * scale)

  local icon = button:CreateTexture(nil, "BORDER")
  icon:SetAllPoints()
  icon:SetAtlas(atlas)
  button.Icon = icon

  button:SetPushedTexture(self.Textures.SLOT_PUSHED)
  button:SetHighlightTexture(self.Textures.SLOT_HIGHLIGHT, "ADD")
  return button
end

-- Enables or disables a slot button, greying its icon while disabled.
function Style:SetSlotButtonEnabled(button, isEnabled)
  button:SetEnabled(isEnabled)
  button.Icon:SetDesaturated(not isEnabled)
end

-- Stretches a profession skill bar's art to the bar's width, as the template does for a fixed
-- width; runs whenever the bar is resized, however it is anchored.
local function FitProfessionRankBarArt(bar, width)
  bar.Background:SetWidth(width)
  bar.Border:SetWidth(width)
  bar.Mask:SetWidth(bar:GetMaskWidth(bar.ratio or 0))
end

-- Creates Blizzard's profession skill bar (as in the Professions window), themed to whichever
-- profession bar:Update(professionInfo) is given. Its art follows its width, so it can be
-- anchored to stretch. Returns nil when Blizzard's professions templates cannot be loaded.
function Style:CreateProfessionRankBar(parent)
  local addon = self.ProfessionRankBar.TEMPLATES_ADDON
  if not C_AddOns.IsAddOnLoaded(addon) then
    local isLoaded, reason = C_AddOns.LoadAddOn(addon)
    if not isLoaded then
      ns:Debug("Profession skill bar unavailable:", addon, reason)
      return nil
    end
  end
  local bar = CreateFrame("Frame", nil, parent, self.Templates.PROFESSION_RANK_BAR)
  -- The template sits in the BACKGROUND strata, which draws it behind any window it is in;
  -- Blizzard raises it wherever it embeds one. Give it the parent's strata, above the parent,
  -- with its rank text above the bar's art.
  bar:SetFrameStrata(parent:GetFrameStrata())
  bar:SetFrameLevel(parent:GetFrameLevel() + 1)
  bar.Rank:SetFrameLevel(bar:GetFrameLevel() + 1)
  -- Shows the profession its owner gives it, not the one open in Blizzard's crafting window,
  -- which is what the bar would otherwise switch to on skill changes. Read when it is shown.
  bar.ownerManagesEvents = true
  -- Switching expansions belongs to Blizzard's crafting window.
  bar.ExpansionDropdownButton:Hide()
  bar:HookScript("OnSizeChanged", FitProfessionRankBarArt)
  return bar
end

-- Creates Blizzard's item icon button (icon, count, stock and quality border).
function Style:CreateItemButton(parent)
  return CreateFrame("ItemButton", nil, parent)
end

-- Shows a row's hover highlight.
local function ShowRowHover(button)
  button.hoverHighlight:Show()
end

-- Hides a row's hover highlight, also when the row is hidden under the mouse.
local function HideRowHover(button)
  button.hoverHighlight:Hide()
end

-- Creates one highlight texture behind everything else on a row, so its text stays on top.
local function CreateRowHighlightTexture(button, atlas, subLevel)
  local texture = button:CreateTexture(nil, "BACKGROUND", nil, subLevel)
  texture:SetAtlas(atlas)
  texture:SetBlendMode("ADD")
  texture:SetAllPoints()
  texture:Hide()
  return texture
end

-- Gives a clickable list row or grid tile the suite's highlights, as on the Auction House's rows:
-- a soft one while the mouse is over it, and a distinct one while selected (SetRowSelected).
-- Both are plain textures on the BACKGROUND layer, as the Auction House does it, because a
-- button's own highlight texture always draws above its text. Call this after setting the
-- row's OnEnter and OnLeave scripts, since it hooks them. Safe to call again on a reused
-- pooled frame; the highlights are made only once.
function Style:SetUpRowHighlight(button)
  if button.selectedHighlight then
    return
  end
  local selected = CreateRowHighlightTexture(button, self.Atlases.ROW_SELECTED, 1)
  selected:SetAlpha(self.List.SELECTED_ALPHA)
  button.selectedHighlight = selected
  -- Above the selected highlight, so hovering the selected row still shows.
  button.hoverHighlight = CreateRowHighlightTexture(button, self.Atlases.ROW_HIGHLIGHT, 2)
  button:HookScript("OnEnter", ShowRowHover)
  button:HookScript("OnLeave", HideRowHover)
  button:HookScript("OnHide", HideRowHover)
end

-- Shows or hides a row's or tile's selected highlight (see SetUpRowHighlight).
function Style:SetRowSelected(button, isSelected)
  button.selectedHighlight:SetShown(isSelected)
end

-- Shows a ring button's glow while the pointer is over it.
local function ShowRingGlow(button)
  button.glow:Show()
end

-- Hides a ring button's glow.
local function HideRingGlow(button)
  button.glow:Hide()
end

-- Creates a round minimap button in the ring of Blizzard's day/night indicator (Style.RingButton),
-- every layer centred on the button: a dark disc; with hasFill, button.fill, a Cooldown whose
-- swipe can show a share of the disc (hidden until the feature uses it); the icon (a file ID or
-- an atlas, button.icon) cut round, filling the ring's inside, or smaller round a fill; the ring;
-- and, under the pointer, a round glow the ring's size. Anything drawn over the icon goes on
-- button.art, the frame holding it.
function Style:CreateMinimapRingButton(name, icon, hasFill)
  local metrics = self.RingButton
  local textures = self.Textures
  local button = CreateFrame("Button", name, Minimap)
  button:SetSize(metrics.SIZE, metrics.SIZE)
  button:SetFrameStrata(self.Minimap.STRATA)
  button:SetFrameLevel(self.Minimap.FRAME_LEVEL)

  local disc = button:CreateTexture(nil, "BACKGROUND")
  disc:SetTexture(textures.ROUND_MASK)
  disc:SetVertexColor(unpack(metrics.DISC_COLOR))
  disc:SetSize(metrics.FILL_SIZE, metrics.FILL_SIZE)
  disc:SetPoint("CENTER")

  if hasFill then
    local fill = CreateFrame("Cooldown", nil, button)
    fill:SetSize(metrics.FILL_SIZE, metrics.FILL_SIZE)
    fill:SetPoint("CENTER")
    fill:SetFrameLevel(button:GetFrameLevel() + 1)
    fill:SetSwipeTexture(textures.ROUND_MASK)
    fill:SetDrawEdge(false)
    fill:SetDrawBling(false)
    fill:SetHideCountdownNumbers(true)
    fill:Hide()
    button.fill = fill
  end

  -- Above any fill, so the icon and the ring cover all of it but the band between them.
  local art = CreateFrame("Frame", nil, button)
  art:SetAllPoints()
  art:SetFrameLevel(button:GetFrameLevel() + 2)
  button.art = art

  local iconTexture = art:CreateTexture(nil, "ARTWORK")
  if type(icon) == "string" then
    iconTexture:SetAtlas(icon)
  else
    iconTexture:SetTexture(icon)
    iconTexture:SetTexCoord(unpack(self.Minimap.ICON_TEXCOORD))
  end
  local iconSize = hasFill and metrics.FILL_ICON_SIZE or metrics.FILL_SIZE
  iconTexture:SetSize(iconSize, iconSize)
  iconTexture:SetPoint("CENTER")
  local mask = art:CreateMaskTexture()
  mask:SetTexture(textures.ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  mask:SetAllPoints(iconTexture)
  iconTexture:AddMaskTexture(mask)
  button.icon = iconTexture

  local ring = art:CreateTexture(nil, "OVERLAY")
  ring:SetTexture(metrics.RING_FILE)
  ring:SetTexCoord(unpack(metrics.RING_TEXCOORD))
  ring:SetSize(metrics.RING_SIZE, metrics.RING_SIZE)
  ring:SetPoint("CENTER")

  -- The art frame covers the button's own highlight layer, so the glow is shown by hand.
  local glow = art:CreateTexture(nil, "OVERLAY", nil, 1)
  glow:SetTexture(textures.MINIMAP_HIGHLIGHT)
  glow:SetTexCoord(unpack(self.Map.PLAYER_RING_GLOW_TEXCOORD))
  glow:SetBlendMode("ADD")
  glow:SetSize(metrics.SIZE, metrics.SIZE)
  glow:SetPoint("CENTER")
  glow:Hide()
  button.glow = glow
  button:HookScript("OnEnter", ShowRingGlow)
  button:HookScript("OnLeave", HideRingGlow)
  button:HookScript("OnHide", HideRingGlow)
  return button
end

-- Creates the suite's round minimap button: a rim button (CreateMinimapRingButton) with an icon.
function Style:CreateMinimapButton(name, icon)
  return self:CreateMinimapRingButton(name, icon)
end

-- Creates a round icon button in the minimap buttons' art (a gold ring on a dark disc); icon is
-- an icon file or an atlas name, and its texture is button.icon. name is optional.
function Style:CreateRoundButton(parent, icon, name)
  local metrics = self.Minimap
  local textures = self.Textures

  local button = CreateFrame("Button", name, parent)
  button:SetSize(metrics.BUTTON_SIZE, metrics.BUTTON_SIZE)
  button:SetHighlightTexture(textures.MINIMAP_HIGHLIGHT)

  -- The ring is drawn at the button's top left; the disc and the icon centre on its middle.
  local ringScale = metrics.BORDER_SIZE / metrics.RING_TEXELS
  local centerX, centerY = metrics.RING_CENTER_X * ringScale, -metrics.RING_CENTER_Y * ringScale

  -- The hover glow, cropped to its round art, over the ring.
  local glow = button:GetHighlightTexture()
  glow:SetTexCoord(unpack(self.Map.PLAYER_RING_GLOW_TEXCOORD))
  glow:ClearAllPoints()
  glow:SetSize(metrics.RING_DIAMETER * ringScale, metrics.RING_DIAMETER * ringScale)
  glow:SetPoint("CENTER", button, "TOPLEFT", centerX, centerY)

  local background = button:CreateTexture(nil, "BACKGROUND")
  background:SetTexture(textures.MINIMAP_BACKGROUND)
  background:SetSize(metrics.BACKGROUND_SIZE, metrics.BACKGROUND_SIZE)
  background:SetPoint("CENTER", button, "TOPLEFT", centerX, centerY)

  local iconTexture = button:CreateTexture(nil, "ARTWORK")
  -- An atlas name is drawn whole; an icon file has its baked-in border trimmed.
  if type(icon) == "string" then
    iconTexture:SetAtlas(icon)
  else
    iconTexture:SetTexture(icon)
    iconTexture:SetTexCoord(unpack(metrics.ICON_TEXCOORD))
  end
  iconTexture:SetSize(metrics.ICON_SIZE, metrics.ICON_SIZE)
  iconTexture:SetPoint("CENTER", button, "TOPLEFT", centerX, centerY)
  button.icon = iconTexture

  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture(textures.MINIMAP_BORDER)
  border:SetSize(metrics.BORDER_SIZE, metrics.BORDER_SIZE)
  border:SetPoint("TOPLEFT")

  return button
end

-- Gives a font string the spellbook's ink: the game's own colour when it has one, else
-- Style.Spellbook's.
function Style:ApplySpellbookTextColor(text)
  local color = SPELLBOOK_FONT_COLOR
  if type(color) == "table" and color.GetRGB then
    text:SetTextColor(color:GetRGB())
  else
    text:SetTextColor(unpack(self.Spellbook.TEXT_COLOR))
  end
end

-- Creates a font string in one of the spellbook's fonts (a Style.Spellbook FONT_ value), in its
-- ink, left-justified.
function Style:CreateSpellbookText(parent, font)
  local text = parent:CreateFontString(nil, "ARTWORK", font)
  text:SetJustifyH("LEFT")
  self:ApplySpellbookTextColor(text)
  return text
end

-- Lays the spellbook's two parchment pages under parent and returns the two areas inside them
-- that content is written in, left and right.
function Style:CreateSpellbookPages(parent)
  local book = self.Spellbook
  local left = parent:CreateTexture(nil, "BACKGROUND")
  left:SetTexture(book.PAGE_LEFT_FILE)
  left:SetTexCoord(unpack(book.PAGE_TEXCOORD))
  left:SetPoint("TOPLEFT")
  left:SetPoint("BOTTOMRIGHT", parent, "BOTTOM")
  local right = parent:CreateTexture(nil, "BACKGROUND")
  right:SetTexture(book.PAGE_RIGHT_FILE)
  right:SetTexCoord(unpack(book.PAGE_TEXCOORD))
  right:SetPoint("TOPLEFT", parent, "TOP")
  right:SetPoint("BOTTOMRIGHT")

  local leftArea = CreateFrame("Frame", nil, parent)
  leftArea:SetPoint("TOPLEFT", left, "TOPLEFT", book.PAGE_INSET_LEFT, -book.PAGE_INSET_TOP)
  leftArea:SetPoint("BOTTOMRIGHT", left, "BOTTOMRIGHT", -book.PAGE_INSET_RIGHT,
    book.PAGE_INSET_BOTTOM)
  local rightArea = CreateFrame("Frame", nil, parent)
  rightArea:SetPoint("TOPLEFT", right, "TOPLEFT", book.PAGE_INSET_RIGHT, -book.PAGE_INSET_TOP)
  rightArea:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", -book.PAGE_INSET_LEFT,
    book.PAGE_INSET_BOTTOM)
  return leftArea, rightArea
end

-- Lays one spellbook page (the book's right-hand page) over the whole of parent, behind its
-- content, and returns the area inside its edges where a page's content goes.
function Style:CreateSpellbookPage(parent)
  local book = self.Spellbook
  local art = parent:CreateTexture(nil, "BACKGROUND")
  art:SetTexture(book.PAGE_RIGHT_FILE)
  art:SetTexCoord(unpack(book.PAGE_TEXCOORD))
  art:SetAllPoints()
  local area = CreateFrame("Frame", nil, parent)
  area:SetPoint("TOPLEFT", book.PAGE_INSET_RIGHT, -book.PAGE_INSET_TOP)
  area:SetPoint("BOTTOMRIGHT", -book.PAGE_INSET_LEFT, book.PAGE_INSET_BOTTOM)
  return area
end

-- Writes a spellbook heading at the top of area (or under below, another of its regions): the
-- title in the spellbook's title font and its line under it. Returns the heading's text and its
-- line, which what follows anchors under.
function Style:AddSpellbookHeading(area, title, below)
  local book = self.Spellbook
  local text = self:CreateSpellbookText(area, book.FONT_TITLE)
  text:SetText(title)
  if below then
    text:SetPoint("TOPLEFT", below, "BOTTOMLEFT", 0, -book.HEADING_GAP * 2)
  else
    text:SetPoint("TOPLEFT")
  end
  text:SetPoint("RIGHT", area, "RIGHT")
  local line = area:CreateTexture(nil, "ARTWORK")
  line:SetAtlas(book.DIVIDER_ATLAS)
  line:SetHeight(book.DIVIDER_HEIGHT)
  line:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -book.HEADING_GAP)
  line:SetPoint("RIGHT", area, "RIGHT")
  return text, line
end

-- Creates a spellbook icon on parent, unplaced: the icon texture (returned) masked to the
-- spellbook's shape, and its frame round it (returned second; SetSpellbookEntry swaps its art for
-- the inactive frame on entries not reached).
function Style:CreateSpellbookIcon(parent)
  local book = self.Spellbook
  local icon = parent:CreateTexture(nil, "ARTWORK")
  icon:SetSize(book.ENTRY_ICON_SIZE, book.ENTRY_ICON_SIZE)
  local mask = parent:CreateMaskTexture()
  mask:SetAtlas(book.ENTRY_ICON_MASK_ATLAS)
  mask:SetAllPoints(icon)
  icon:AddMaskTexture(mask)
  local frame = parent:CreateTexture(nil, "OVERLAY")
  frame:SetAtlas(book.ENTRY_ICON_FRAME_ATLAS)
  local offsets = book.ENTRY_ICON_FRAME_OFFSETS
  frame:SetPoint("TOPLEFT", icon, "TOPLEFT", offsets[1], offsets[2])
  frame:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", offsets[3], offsets[4])
  return icon, frame
end

-- Builds a spellbook entry's parts on a list row the first time it is used: its icon, masked and
-- set in the spellbook's frame, its name and its second line.
local function SetUpSpellbookEntry(row)
  local book = Style.Spellbook
  local icon, frame = Style:CreateSpellbookIcon(row)
  icon:SetPoint("LEFT", book.ENTRY_TEXT_GAP / 2, 0)
  -- The name is placed as each entry shows (SetSpellbookEntry); the second line hangs just under
  -- the icon's middle.
  local name = Style:CreateSpellbookText(row, book.FONT_NAME)
  name:SetWordWrap(false)
  local detail = Style:CreateSpellbookText(row, book.FONT_DETAIL)
  detail:SetPoint("TOPLEFT", icon, "RIGHT", book.ENTRY_TEXT_GAP,
    -book.ENTRY_LINE_GAP / 2 - book.ENTRY_TEXT_DROP)
  detail:SetPoint("RIGHT")
  detail:SetWordWrap(false)
  row.icon, row.iconFrame, row.name, row.detail = icon, frame, name, detail
end

-- Shows a spellbook entry on a list row: its icon, name and second line, drawn faded with the
-- inactive frame when not reached (not earned, a level ahead), as the spellbook draws spells not
-- learned.
function Style:SetSpellbookEntry(row, icon, name, detail, isReached)
  local book = self.Spellbook
  if not row.icon then
    SetUpSpellbookEntry(row)
  end
  row.icon:SetTexture(icon)
  row.iconFrame:SetAtlas(isReached and book.ENTRY_ICON_FRAME_ATLAS
    or book.ENTRY_ICON_FRAME_INACTIVE_ATLAS)
  row.name:SetText(name)
  row.detail:SetText(detail or "")
  -- Two lines sit either side of the icon's middle; a name alone sits on it.
  local hasDetail = detail and detail ~= ""
  row.name:ClearAllPoints()
  row.name:SetPoint(hasDetail and "BOTTOMLEFT" or "LEFT", row.icon, "RIGHT", book.ENTRY_TEXT_GAP,
    (hasDetail and book.ENTRY_LINE_GAP / 2 or 0) - book.ENTRY_TEXT_DROP)
  row.name:SetPoint("RIGHT", row, "RIGHT")
  row:SetAlpha(isReached and 1 or book.INACTIVE_ALPHA)
end
