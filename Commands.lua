local addonName, ns = ...

local L = ns.L

local Commands = {}
ns.Commands = Commands

-- Lower-case command name -> { handler = fn, description = string }.
local commands = {}
-- Sorted command names, for the help listing.
local commandNames = {}

-- Adds a "/juka <name>" subcommand; handler receives the rest of the input line.
function Jukahama:RegisterCommand(name, description, handler)
  if type(name) ~= "string" or not name:match("^[%w%-]+$") then
    error("Jukahama: RegisterCommand(name, description, handler) needs a one-word name", 2)
  end
  if type(description) ~= "string" then
    error(("Jukahama: command %q needs a description string"):format(name), 2)
  end
  if type(handler) ~= "function" then
    error(("Jukahama: command %q needs a handler function"):format(name), 2)
  end
  local key = name:lower()
  if commands[key] then
    error(("Jukahama: command %q is already registered"):format(key), 2)
  end

  commands[key] = { handler = handler, description = description }
  commandNames[#commandNames + 1] = key
  table.sort(commandNames)
end

-- Lists every registered subcommand with its description.
local function PrintHelp()
  ns:Print(L["Available commands:"])
  for i = 1, #commandNames do
    local key = commandNames[i]
    ns:Print(("/juka %s - %s"):format(key, commands[key].description))
  end
end

-- Runs the subcommand named by the first word of "/juka ...", or shows help.
local function OnSlashCommand(input)
  local name, rest = input:match("^%s*(%S*)%s*(.-)%s*$")
  local command = commands[name:lower()]
  if command then
    command.handler(rest)
    return
  end
  if name ~= "" then
    ns:Print(L["Unknown command: %s"]:format(name))
  end
  PrintHelp()
end

-- Prints the installed core version.
local function PrintVersion()
  ns:Print(L["Core version %s"]:format(ns.version))
end

-- Switches debug messages on or off, and says which.
local function ToggleDebug()
  local core = ns.Database.core
  core.debug = not core.debug
  ns:Print(core.debug and L["Debug messages on."] or L["Debug messages off."])
end

-- /juka log: the debug log's state; "on" or "off" to switch recording, "clear" to empty it.
local function RunLogCommand(input)
  ns.DebugLog:RunCommand(input:lower())
end

-- Registers /juka with the chat system and adds the core's own subcommands.
function Commands:Initialize()
  SLASH_JUKA1 = "/juka"
  SlashCmdList.JUKA = OnSlashCommand
  ns:RegisterCommand("version", L["Show the installed core version."], PrintVersion)
  ns:RegisterCommand("debug", L["Switch debug messages on or off."], ToggleDebug)
  ns:RegisterCommand("log", L["Debug log: 'on' or 'off' records it, 'clear' empties it; alone, "
    .. "notes memory use and shows its size."], RunLogCommand)
end
