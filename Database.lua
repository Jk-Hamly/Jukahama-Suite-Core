local addonName, ns = ...

-- Saved settings. JukahamaDB holds:
--   core         the core's own, for the whole account (debug, the minimap button, the window)
--   profiles     name -> { module name -> that module's settings }
--   profileKeys  "Name - Realm" -> the profile that character uses (none: DEFAULT_PROFILE)
--   global       module name -> its account-wide data, which no profile holds (map pins)
--   defaultsVersion  the shipped defaults' version the Default profile was last reset to
--   debugLog     { lines = { ... }, next } the debug log, kept only while log recording is on
--                (DebugLog.lua); not a setting
-- A module's settings table (module.db) stays the same table for the whole session: switching,
-- copying or resetting a profile rewrites it in place, nested tables included, so whatever
-- holds on to part of it (a window's layout, a button's angle) sees the new values.
local Database = {}
ns.Database = Database

-- The shared profile every character starts on.
Database.DEFAULT_PROFILE = "Default"

-- The shipped defaults' version. A Default profile saved under an older one is reset once to the
-- shipped defaults (Defaults.lua) as the settings load; raise this when a new Defaults.lua must
-- reach everyone on the Default profile. Other profiles are never reset.
Database.DEFAULTS_VERSION = 1

-- Settings of a module's own that an export leaves out: always on, and the screen's window spots.
local EXPORT_SKIPPED = { enabled = true, layout = true }

-- Connected modules (they have module.db), in the order they loaded.
local connected = {}
-- Module name -> its defaults with the shipped defaults (Defaults.lua) laid over them.
local effectiveDefaults = {}
-- The shipped tables standing in for a default that starts empty (a set, a map): given whole
-- where a profile has no such setting yet, never merged into one it has, so an entry a player
-- removed stays removed.
local seeded = setmetatable({}, { __mode = "k" })
local characterKey

-- Returns a copy of value, nested tables copied too.
local function DeepCopy(value)
  if type(value) ~= "table" then
    return value
  end
  local copy = {}
  for key, inner in pairs(value) do
    copy[key] = DeepCopy(inner)
  end
  return copy
end

-- Copies every key missing from target out of defaults, recursing into nested tables; a shipped
-- set or map (seeded) is copied whole where target has none, and left alone where it has one.
local function ApplyDefaults(target, defaults)
  for key, value in pairs(defaults) do
    if type(value) == "table" then
      if seeded[value] then
        if type(target[key]) ~= "table" then
          target[key] = DeepCopy(value)
        end
      else
        if type(target[key]) ~= "table" then
          target[key] = {}
        end
        ApplyDefaults(target[key], value)
      end
    elseif target[key] == nil then
      target[key] = value
    end
  end
end

-- Makes target hold exactly what source holds, in place: keys source lacks go, and nested tables
-- both have stay the same tables, rewritten the same way.
local function Overwrite(target, source)
  for key in pairs(target) do
    if source[key] == nil then
      target[key] = nil
    end
  end
  for key, value in pairs(source) do
    if type(value) == "table" and type(target[key]) == "table" then
      Overwrite(target[key], value)
    else
      target[key] = DeepCopy(value)
    end
  end
end

-- Returns a module's built-in defaults with the shipped ones laid over: only settings the
-- module has, of the same type; a table that starts empty (a set, a map) is taken whole.
local function Merge(defaults, shipped)
  local result = {}
  for key, value in pairs(defaults) do
    local override = shipped and shipped[key]
    if type(value) == "table" then
      if next(value) == nil and type(override) == "table" then
        result[key] = DeepCopy(override)
        seeded[result[key]] = true
      else
        result[key] = Merge(value, type(override) == "table" and override or nil)
      end
    elseif override ~= nil and type(override) == type(value) then
      result[key] = override
    else
      result[key] = value
    end
  end
  return result
end

-- Returns the settings in current that differ from defaults, or nil when none do; skipped names
-- top-level settings to leave out.
local function Diff(current, defaults, skipped)
  local out
  for key, default in pairs(defaults) do
    local value = current[key]
    local changed
    if skipped and skipped[key] then
      changed = nil
    elseif type(default) == "table" then
      if type(value) == "table" then
        if next(default) == nil then
          changed = next(value) ~= nil and DeepCopy(value) or nil
        else
          changed = Diff(value, default)
        end
      end
    elseif value ~= nil and value ~= default then
      changed = value
    end
    if changed ~= nil then
      out = out or {}
      out[key] = changed
    end
  end
  return out
end

-- Returns a key as written in Lua source: a bare name where it is one, else bracketed.
local function FormatKey(key)
  if type(key) == "string" and key:match("^[%a_][%w_]*$") then
    return key
  end
  if type(key) == "string" then
    return ("[%q]"):format(key)
  end
  return "[" .. tostring(key) .. "]"
end

-- Sorts keys of mixed types: numbers first, then strings, each in order.
local function CompareKeys(a, b)
  if type(a) ~= type(b) then
    return type(a) == "number"
  end
  return a < b
end

-- Appends value to lines as Lua source, nested tables indented, keys sorted so it reads well.
local function Serialize(value, indent)
  if type(value) == "string" then
    return ("%q"):format(value)
  end
  if type(value) ~= "table" then
    return tostring(value)
  end
  local keys = {}
  for key in pairs(value) do
    keys[#keys + 1] = key
  end
  table.sort(keys, CompareKeys)
  local inner = indent .. "  "
  local parts = { "{" }
  for _, key in ipairs(keys) do
    parts[#parts + 1] = ("%s%s = %s,"):format(inner, FormatKey(key),
      Serialize(value[key], inner))
  end
  parts[#parts + 1] = indent .. "}"
  return table.concat(parts, "\n")
end

-- Builds the core's own defaults; sizes come from Style so they are defined once.
local function BuildCoreDefaults()
  local Style = ns.Style
  return {
    -- Shows Jukahama:Debug messages in chat; switched with /juka debug or on the General page.
    debug = false,
    -- Keeps the debug log (DebugLog.lua) in the saved settings; switched with /juka log on and
    -- off, or on the General page.
    logRecording = false,
    -- Shows the General page's debug tools (installed modules and their debug views, the shipped
    -- defaults export).
    debugMode = false,
    minimap = {
      angle = Style.Minimap.DEFAULT_ANGLE,
    },
    window = {
      isPlaced = true,
      point = "CENTER",
      relativePoint = "CENTER",
      x = 0,
      y = 0,
      width = Style.Options.WINDOW_WIDTH,
      height = Style.Options.WINDOW_HEIGHT,
    },
  }
end

-- Loads JukahamaDB, moves settings saved before profiles into the default profile, and fills
-- in any missing core settings.
function Database:Initialize()
  if type(JukahamaDB) ~= "table" then
    JukahamaDB = {}
  end
  for _, key in ipairs({ "core", "profiles", "profileKeys", "global", "debugLog" }) do
    if type(JukahamaDB[key]) ~= "table" then
      JukahamaDB[key] = {}
    end
  end
  -- Before profiles every character shared one set of settings; it becomes the default profile.
  if type(JukahamaDB.modules) == "table" then
    JukahamaDB.profiles[self.DEFAULT_PROFILE] = JukahamaDB.profiles[self.DEFAULT_PROFILE]
      or JukahamaDB.modules
    JukahamaDB.modules = nil
  end
  -- A Default profile from before these shipped defaults starts over on them; modules fill it
  -- in again from their defaults as they connect.
  if (tonumber(JukahamaDB.defaultsVersion) or 0) < self.DEFAULTS_VERSION then
    JukahamaDB.profiles[self.DEFAULT_PROFILE] = {}
    JukahamaDB.defaultsVersion = self.DEFAULTS_VERSION
  end
  if type(JukahamaDB.profiles[self.DEFAULT_PROFILE]) ~= "table" then
    JukahamaDB.profiles[self.DEFAULT_PROFILE] = {}
  end
  -- The same form AceDB uses, read as the saved settings load.
  characterKey = UnitName("player") .. " - " .. GetRealmName()
  ApplyDefaults(JukahamaDB.core, BuildCoreDefaults())
  self.core = JukahamaDB.core
  if type(JukahamaDB.debugLog.lines) ~= "table" then
    JukahamaDB.debugLog.lines = {}
  end
  self.debugLog = JukahamaDB.debugLog
end

-- Returns this character's key ("Name - Realm"), which is also its own profile's name.
function Database:GetCharacterKey()
  return characterKey
end

-- Returns the name of the profile this character uses.
function Database:GetProfileName()
  local name = JukahamaDB.profileKeys[characterKey]
  if name and JukahamaDB.profiles[name] then
    return name
  end
  return self.DEFAULT_PROFILE
end

-- Returns every profile's name, sorted, the default profile first.
function Database:GetProfileNames()
  local names = {}
  for name in pairs(JukahamaDB.profiles) do
    if name ~= self.DEFAULT_PROFILE then
      names[#names + 1] = name
    end
  end
  table.sort(names)
  table.insert(names, 1, self.DEFAULT_PROFILE)
  return names
end

-- Returns the module's defaults with the shipped defaults laid over, worked out once.
local function GetEffectiveDefaults(module)
  local defaults = effectiveDefaults[module.name]
  if not defaults then
    defaults = Merge(module.defaults, ns.SHIPPED_DEFAULTS and ns.SHIPPED_DEFAULTS[module.name])
    effectiveDefaults[module.name] = defaults
  end
  return defaults
end

-- Makes a module's live settings hold source (a profile's saved settings; nil: none), in place,
-- with every missing setting at its default.
local function LoadInto(module, source)
  local filled = DeepCopy(source or {})
  ApplyDefaults(filled, GetEffectiveDefaults(module))
  Overwrite(module.db, filled)
end

-- Gives a module its settings from this character's profile (module.db) and, when it keeps
-- account-wide data, that too (module.global). Data that used to live in its settings moves out
-- of every profile the first time.
function Database:ConnectModule(module)
  local profile = JukahamaDB.profiles[self:GetProfileName()]
  if type(profile[module.name]) ~= "table" then
    profile[module.name] = {}
  end
  if module.globalDefaults then
    local store = JukahamaDB.global[module.name]
    if type(store) ~= "table" then
      store = {}
      JukahamaDB.global[module.name] = store
    end
    for key in pairs(module.globalDefaults) do
      if store[key] == nil then
        store[key] = profile[module.name][key]
      end
      for _, other in pairs(JukahamaDB.profiles) do
        if type(other[module.name]) == "table" then
          other[module.name][key] = nil
        end
      end
    end
    ApplyDefaults(store, module.globalDefaults)
    module.global = store
  end
  module.db = profile[module.name]
  ApplyDefaults(module.db, GetEffectiveDefaults(module))
  connected[#connected + 1] = module
end

-- Returns true when a profile may change now, else false and why not.
local function CheckCanChange()
  -- Windows and Blizzard's bag bar move as settings change; protected frames cannot in combat.
  if InCombatLockdown() then
    return false, ns.L["Profiles cannot change during combat."]
  end
  return true
end

-- Switches this character to the named profile, made as a copy of the current one if it does
-- not exist yet. Returns true, or false and why not.
function Database:SetProfile(name)
  local canChange, reason = CheckCanChange()
  if not canChange then
    return false, reason
  end
  if type(name) ~= "string" or name == "" then
    error("Jukahama: Database:SetProfile(name) needs a profile name", 2)
  end
  local profiles = JukahamaDB.profiles
  local oldName = self:GetProfileName()
  if name == oldName then
    return true
  end
  if not profiles[name] then
    profiles[name] = DeepCopy(profiles[oldName])
  end
  for _, module in ipairs(connected) do
    -- The old profile keeps a copy; the live table now belongs to the new one.
    profiles[oldName][module.name] = DeepCopy(module.db)
    LoadInto(module, profiles[name][module.name])
    profiles[name][module.name] = module.db
  end
  JukahamaDB.profileKeys[characterKey] = name ~= self.DEFAULT_PROFILE and name or nil
  ns:NotifyProfileChanged()
  return true
end

-- Puts every setting of this character's profile back to its default (with the shipped
-- defaults). Returns true, or false and why not.
function Database:ResetProfile()
  local canChange, reason = CheckCanChange()
  if not canChange then
    return false, reason
  end
  local current = JukahamaDB.profiles[self:GetProfileName()]
  -- Modules not loaded on this character take their defaults when they next load.
  for moduleName in pairs(current) do
    current[moduleName] = nil
  end
  for _, module in ipairs(connected) do
    LoadInto(module, nil)
    current[module.name] = module.db
  end
  ns:NotifyProfileChanged()
  return true
end

-- Makes a new profile as a copy of another (fromName), named "<name> (copy)" (numbered if that
-- is taken), and returns its name. This character's profile does not change.
function Database:DuplicateProfile(fromName)
  local profiles = JukahamaDB.profiles
  if not profiles[fromName] then
    error("Jukahama: Database:DuplicateProfile(fromName) needs an existing profile", 2)
  end
  local name = ns.L["%s (copy)"]:format(fromName)
  local number = 1
  while profiles[name] do
    number = number + 1
    name = ns.L["%s (copy %d)"]:format(fromName, number)
  end
  profiles[name] = DeepCopy(profiles[fromName])
  return name
end

-- Deletes a profile that is neither the default nor this character's; characters that used it
-- go back to the default profile.
function Database:DeleteProfile(name)
  if name == self.DEFAULT_PROFILE or name == self:GetProfileName()
      or not JukahamaDB.profiles[name] then
    error("Jukahama: Database:DeleteProfile(name) needs another character's or a custom profile",
      2)
  end
  JukahamaDB.profiles[name] = nil
  for character, profileName in pairs(JukahamaDB.profileKeys) do
    if profileName == name then
      JukahamaDB.profileKeys[character] = nil
    end
  end
end

-- Returns this profile's settings that differ from the modules' built-in defaults, as the Lua
-- source of Defaults.lua: whether to ship them as every player's starting settings is for the
-- suite's author. Modules not loaded here are left out; so are always-on switches and window
-- positions.
function Database:ExportShippedDefaults()
  local shipped = {}
  for _, module in ipairs(connected) do
    shipped[module.name] = Diff(module.db, module.defaults, EXPORT_SKIPPED)
  end
  return table.concat({
    "local addonName, ns = ...",
    "",
    "-- The suite's shipped defaults: settings that start differently from each module's built-in",
    "-- defaults, for every new install, every new profile made from scratch and every profile",
    "-- reset.",
    "-- Players' saved settings are never changed by this. Made in game: General page, \"Export as",
    "-- shipped defaults\", whose text replaces this table. By module name, then setting.",
    "ns.SHIPPED_DEFAULTS = " .. Serialize(shipped, ""),
    "",
  }, "\n")
end
