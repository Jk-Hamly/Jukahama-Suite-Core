local addonName, ns = ...

-- The suite's single global; modules reach the core through it.
Jukahama = ns
ns.name = addonName

-- Missing translations fall back to the English key.
ns.L = setmetatable({}, {
  __index = function(_, key)
    return key
  end,
})

-- Methods every module gets; Events.lua adds RegisterEvent, RegisterMessage and friends.
local ModulePrototype = {}
ns.ModulePrototype = ModulePrototype
local MODULE_METATABLE = { __index = ModulePrototype }

local modules = {}
-- Registered while their addon loads; initialized on that addon's ADDON_LOADED.
local pendingInitialize = {}
-- Initialized before login; enabled on PLAYER_LOGIN.
local pendingEnable = {}

-- Writes a user-requested message to chat; diagnostics belong in Debug, not here.
function Jukahama:Print(...)
  print("|c" .. ns.Style.Colors.CHAT_PREFIX .. ns.L["Jukahama"] .. "|r:", ...)
end

-- Writes a diagnostic to chat while debug messages are on (/juka debug), and to the debug log
-- while it records (DebugLog.lua), each switched on its own; silent otherwise, so code can say
-- why something quietly did not happen without bothering players.
function Jukahama:Debug(...)
  local core = ns.Database.core
  if not core then
    return
  end
  if core.debug then
    self:Print(ns.L["Debug:"], ...)
  end
  if core.logRecording then
    local text = ""
    for i = 1, select("#", ...) do
      text = (i > 1 and text .. " " or text) .. tostring((select(i, ...)))
    end
    ns.DebugLog:AddDebug(text)
  end
end

-- Registers a module and returns its object; its settings (module.db, in the character's
-- profile) come from options.defaults, and its account-wide data, which no profile holds
-- (module.global), from options.global when it keeps any.
function Jukahama:RegisterModule(name, options)
  if type(name) ~= "string" or name == "" then
    error("Jukahama: RegisterModule(name, options) needs a non-empty name string", 2)
  end
  if modules[name] then
    error(("Jukahama: module %q is already registered"):format(name), 2)
  end
  if type(options) ~= "table" or type(options.defaults) ~= "table" then
    error(("Jukahama: module %q needs an options table with a defaults table"):format(name), 2)
  end
  if type(options.defaults.enabled) ~= "boolean" then
    error(("Jukahama: module %q defaults must contain a boolean 'enabled'"):format(name), 2)
  end
  if options.global ~= nil and type(options.global) ~= "table" then
    error(("Jukahama: module %q global must be a table of defaults"):format(name), 2)
  end

  local module = setmetatable({
    name = name,
    defaults = options.defaults,
    globalDefaults = options.global,
    isEnabled = false,
  }, MODULE_METATABLE)
  modules[name] = module
  pendingInitialize[#pendingInitialize + 1] = module
  return module
end

-- Returns the registered module with this name, or nil.
function Jukahama:GetModule(name)
  if type(name) ~= "string" then
    error("Jukahama: GetModule(name) needs a name string", 2)
  end
  return modules[name]
end

-- Runs a module's OnEnable when its settings have it switched on.
local function EnableModule(module)
  if not module.db.enabled then
    return
  end
  module.isEnabled = true
  if module.OnEnable then
    module:OnEnable()
  end
end

-- Gives every newly loaded module its settings and runs OnInitialize.
local function InitializePendingModules()
  local count = #pendingInitialize
  for i = 1, count do
    local module = pendingInitialize[i]
    pendingInitialize[i] = nil
    ns.Database:ConnectModule(module)
    if module.OnInitialize then
      module:OnInitialize()
    end
    -- Load-on-demand modules arrive after login and are enabled straight away.
    if IsLoggedIn() then
      EnableModule(module)
    else
      pendingEnable[#pendingEnable + 1] = module
    end
  end
end

-- Lets every module re-apply its settings after the profile changed (its settings were rewritten
-- in place), then the options pages show the new values. A module without OnProfileChanged (an
-- older one) only picks the change up after a reload, which the player is told.
function Jukahama:NotifyProfileChanged()
  local needsReload = false
  for _, module in pairs(modules) do
    if module.db then
      if module.OnProfileChanged then
        module:OnProfileChanged()
      else
        needsReload = true
      end
    end
  end
  if needsReload then
    self:Print(ns.L["Some modules take the new profile after a reload (/reload)."])
  end
  ns.Options:RefreshPages()
end

-- Enables every module that was initialized before login.
local function EnablePendingModules()
  local count = #pendingEnable
  for i = 1, count do
    local module = pendingEnable[i]
    pendingEnable[i] = nil
    EnableModule(module)
  end
end

-- Sets up the core when it loads, then drives the module lifecycle.
local function OnEvent(frame, event, ...)
  if event == "ADDON_LOADED" then
    local loadedName = ...
    if loadedName == addonName then
      ns.version = C_AddOns.GetAddOnMetadata(addonName, "Version")
      ns.Database:Initialize()
      ns.Combat:Initialize()
      ns.Commands:Initialize()
      ns.MinimapButton:Initialize()
      ns.OptionsGeneral:Register()
    end
    -- Stays registered: every module addon's ADDON_LOADED initializes its modules.
    InitializePendingModules()
  elseif event == "PLAYER_LOGIN" then
    frame:UnregisterEvent(event)
    -- Recording starts before the modules enable, so their messages are in the log.
    ns.DebugLog:Apply()
    EnablePendingModules()
  end
end

-- The core needs one frame of its own to drive startup and the module lifecycle.
local bootFrame = CreateFrame("Frame")
bootFrame:RegisterEvent("ADDON_LOADED")
bootFrame:RegisterEvent("PLAYER_LOGIN")
bootFrame:SetScript("OnEvent", OnEvent)
