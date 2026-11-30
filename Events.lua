local addonName, ns = ...

local pairs, next, type = pairs, next, type

local Events = {}
ns.Events = Events

local eventFrame
-- event -> { [owner] = handler }
local eventHandlers = {}
-- message -> { [owner] = handler }
local messageHandlers = {}

-- Calls every handler registered for a game event; handlers get (owner, event, ...).
local function DispatchEvent(_, event, ...)
  local handlers = eventHandlers[event]
  if not handlers then
    return
  end
  -- Removing entries during pairs() is safe in Lua, so handlers may unregister themselves.
  for owner, handler in pairs(handlers) do
    handler(owner, event, ...)
  end
end

-- Subscribes owner to a game event; one handler per owner and event.
function Events:Register(owner, event, handler)
  if not eventFrame then
    eventFrame = CreateFrame("Frame")
    eventFrame:SetScript("OnEvent", DispatchEvent)
  end
  local handlers = eventHandlers[event]
  if not handlers then
    handlers = {}
    eventHandlers[event] = handlers
    eventFrame:RegisterEvent(event)
  end
  handlers[owner] = handler
end

-- Removes owner's handler for a game event.
function Events:Unregister(owner, event)
  local handlers = eventHandlers[event]
  if not handlers then
    return
  end
  handlers[owner] = nil
  if next(handlers) == nil then
    eventHandlers[event] = nil
    eventFrame:UnregisterEvent(event)
  end
end

-- Subscribes owner to a suite message.
function Events:RegisterMessage(owner, message, handler)
  local handlers = messageHandlers[message]
  if not handlers then
    handlers = {}
    messageHandlers[message] = handlers
  end
  handlers[owner] = handler
end

-- Removes owner's handler for a suite message.
function Events:UnregisterMessage(owner, message)
  local handlers = messageHandlers[message]
  if handlers then
    handlers[owner] = nil
  end
end

-- Delivers a suite message to every subscriber; handlers get (owner, message, ...).
function Events:SendMessage(message, ...)
  local handlers = messageHandlers[message]
  if not handlers then
    return
  end
  for owner, handler in pairs(handlers) do
    handler(owner, message, ...)
  end
end

-- Finds the function to call: an explicit function, a method name, or the method named key.
local function ResolveHandler(module, key, handler, caller)
  if handler == nil then
    handler = key
  end
  if type(handler) == "string" then
    handler = module[handler]
  end
  if type(handler) ~= "function" then
    error(("Jukahama: %s(%q) on module %q found no handler function")
      :format(caller, tostring(key), module.name), 3)
  end
  return handler
end

-- Validates that a name argument is a non-empty string.
local function CheckName(value, caller)
  if type(value) ~= "string" or value == "" then
    error(("Jukahama: %s needs a non-empty name string"):format(caller), 3)
  end
end

local ModulePrototype = ns.ModulePrototype

-- Registers a game event; the handler defaults to the module method named after the event.
function ModulePrototype:RegisterEvent(event, handler)
  CheckName(event, "RegisterEvent")
  Events:Register(self, event, ResolveHandler(self, event, handler, "RegisterEvent"))
end

-- Stops listening to a game event.
function ModulePrototype:UnregisterEvent(event)
  CheckName(event, "UnregisterEvent")
  Events:Unregister(self, event)
end

-- Registers a suite message; the handler defaults to the method named after the message.
function ModulePrototype:RegisterMessage(message, handler)
  CheckName(message, "RegisterMessage")
  Events:RegisterMessage(self, message, ResolveHandler(self, message, handler, "RegisterMessage"))
end

-- Stops listening to a suite message.
function ModulePrototype:UnregisterMessage(message)
  CheckName(message, "UnregisterMessage")
  Events:UnregisterMessage(self, message)
end

-- Sends a suite message to every module listening for it.
function ModulePrototype:SendMessage(message, ...)
  CheckName(message, "SendMessage")
  Events:SendMessage(message, ...)
end
