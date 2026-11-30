local addonName, ns = ...

local InCombatLockdown = InCombatLockdown

local Combat = {}
ns.Combat = Combat

-- Functions waiting for combat to end, in the order they were queued.
local queue = {}
-- Set of queued functions, so queuing the same function twice runs it once.
local isQueued = {}

-- Runs everything that was deferred during combat.
local function RunQueue()
  local count = #queue
  for i = 1, count do
    local fn = queue[i]
    queue[i] = nil
    isQueued[fn] = nil
    fn()
  end
end

-- Runs fn now when out of combat, otherwise once on PLAYER_REGEN_ENABLED.
function Combat:Queue(fn)
  if type(fn) ~= "function" then
    error("Jukahama: Combat:Queue(fn) needs a function", 2)
  end
  if not InCombatLockdown() then
    fn()
    return
  end
  if isQueued[fn] then
    return
  end
  isQueued[fn] = true
  queue[#queue + 1] = fn
end

-- Starts listening for the end of combat.
function Combat:Initialize()
  ns.Events:Register(Combat, "PLAYER_REGEN_ENABLED", RunQueue)
end
