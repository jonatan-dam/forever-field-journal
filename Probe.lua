-- /fj probe: records what the game reports about your target, to learn
-- whether an addon can tell which creature it is in Forever. Forever runs an
-- engine that can hide values from addons ("secret values"), so every value
-- is stored as one of:
--   the value itself      when the game let the addon read it
--   "SECRET"              the game hid it
--   "ERROR"               the call failed
--   "MISSING"             the client has no such function
--   (absent)              the call returned nil
-- Entries are kept in ForeverFieldJournalDB.probe (newest last, at most
-- MAX_ENTRIES), which the game writes to disk on /reload or logout.
--
-- A hidden value is never compared, used in arithmetic or as a table key: it
-- is replaced by "SECRET" before anything else looks at it.
local _, ns = ...

local Probe = {}
ns.Probe = Probe

local SECRET, ERROR, MISSING = "SECRET", "ERROR", "MISSING"
Probe.SECRET, Probe.ERROR, Probe.MISSING = SECRET, ERROR, MISSING
Probe.MAX_ENTRIES = 200

---------------------------------------------------------------------------
-- Reading values safely
---------------------------------------------------------------------------

-- A value as it may be stored: plain values as they are, hidden ones as
-- "SECRET". Other types (tables, functions) are stored by their type name.
local function Clean(value)
  if not ns.Readable(value) then return SECRET end
  local kind = type(value)
  if kind == "string" or kind == "number" or kind == "boolean" or kind == "nil" then return value end
  return "TYPE:" .. kind
end

-- Calls fn(...) under pcall and returns its first two results, cleaned.
local function Read(fn, ...)
  if type(fn) ~= "function" then return MISSING, MISSING end
  local ok, a, b = pcall(fn, ...)
  if not ok then return ERROR, ERROR end
  return Clean(a), Clean(b)
end
Probe.Read = Read

-- The name of a map, from C_Map.GetMapInfo(mapID).name.
local function MapName(mapID)
  if type(mapID) ~= "number" then return nil end
  local getInfo = C_Map and C_Map.GetMapInfo
  if type(getInfo) ~= "function" then return MISSING end
  local ok, info = pcall(getInfo, mapID)
  if not ok then return ERROR end
  if not ns.Readable(info) then return SECRET end
  if issecrettable then
    local checked, secret = pcall(issecrettable, info)
    if not checked or secret then return SECRET end
  end
  if type(info) ~= "table" then return nil end
  local read, name = pcall(function() return info.name end)
  if not read then return ERROR end
  return Clean(name)
end

---------------------------------------------------------------------------
-- One probe
---------------------------------------------------------------------------

-- The fields an entry may hold, in the order the summary lists hidden ones.
Probe.FIELDS = { "guid", "name", "creatureType", "family", "classification", "level", "identitySecret",
  "mapID", "mapName", "zoneText", "inCombat", "inInstance", "instanceType", "controlled", "time" }

-- Reads the target and returns its entry, or nil and why not.
function Probe.Capture(how)
  local exists = Read(UnitExists, "target")
  if exists == false or exists == nil then return nil, "no target" end
  -- Players and their pets are skipped: the journal is about creatures, and
  -- a player's name and GUID are theirs. A hidden answer cannot tell, so the
  -- GUID below is checked too.
  local controlled = Read(UnitPlayerControlled, "target")
  if controlled == true then return nil, "player" end

  local e = { how = how, controlled = controlled }
  e.guid = Read(UnitGUID, "target")
  if e.guid ~= SECRET and e.guid ~= ERROR and e.guid ~= MISSING then
    local kind, npcID = ns.GUID.Parse(e.guid)
    e.kind, e.npcID = kind, npcID
    if type(e.guid) == "string" and not kind then e.kind = "MALFORMED" end
    if kind == "Player" then return nil, "player" end
  end
  e.name = Read(UnitName, "target")
  e.creatureType = Read(UnitCreatureType, "target")
  e.family = Read(UnitCreatureFamily, "target")
  e.classification = Read(UnitClassification, "target")
  e.level = Read(UnitLevel, "target")
  e.identitySecret = Read(C_Secrets and C_Secrets.ShouldUnitIdentityBeSecret, "target")
  e.mapID = Read(C_Map and C_Map.GetBestMapForUnit, "player")
  e.mapName = MapName(e.mapID)
  e.zoneText = Read(GetRealZoneText)
  e.inCombat = Read(UnitAffectingCombat, "player")
  e.inInstance, e.instanceType = Read(IsInInstance)
  e.time = Read(time)
  return e
end

---------------------------------------------------------------------------
-- Saving and the chat line
---------------------------------------------------------------------------

local function Entries()
  if type(ns.db.probe) ~= "table" then ns.db.probe = {} end
  return ns.db.probe
end

local function Add(entry)
  local list = Entries()
  list[#list + 1] = entry
  while #list > Probe.MAX_ENTRIES do table.remove(list, 1) end
  return #list
end

-- A stored value for the chat line. Client text is shown only if it is
-- plain text.
local function Show(value)
  if value == SECRET then return ns.Color("ff6060", "hidden") end
  if value == ERROR then return ns.Color("ff6060", "error") end
  if value == MISSING then return "n/a" end
  if value == nil then return "-" end
  if value == true then return "yes" end
  if value == false then return "no" end
  if type(value) == "number" then return tostring(value) end
  if ns.IsPlainText(value) then return value end
  return "(not plain text)"
end

local function Summary(e, count)
  local npc
  if type(e.npcID) == "number" then
    npc = ("npc %d (%s)"):format(e.npcID, Show(e.kind))
  else
    npc = "npc " .. Show(e.guid == SECRET and SECRET or e.kind)
  end
  local zone = e.mapName ~= nil and e.mapName or e.zoneText
  local line = ("#%d %s - %s, %s / %s, level %s %s, %s, %s"):format(count, Show(e.name), npc,
    Show(e.creatureType), Show(e.family), Show(e.level), Show(e.classification), Show(zone),
    e.inCombat == true and "in combat" or (e.inCombat == false and "out of combat" or ("combat " .. Show(e.inCombat))))
  local hidden = {}
  for _, field in ipairs(Probe.FIELDS) do
    if e[field] == SECRET or e[field] == ERROR then hidden[#hidden + 1] = field .. "=" .. e[field] end
  end
  if #hidden > 0 then line = line .. " | " .. ns.Color("ff6060", table.concat(hidden, ", ")) end
  return line
end

-- Probes the target, saves the entry and prints a line. Quiet without a
-- target when automatic.
function Probe.Record(how)
  local entry, why = Probe.Capture(how)
  if not entry then
    if how ~= "auto" then
      if why == "player" then
        ns.Print("the probe records creatures; players and their pets are skipped.")
      else
        ns.Print("no target. Target a creature, then /fj probe.")
      end
    end
    return nil
  end
  local count = Add(entry)
  ns.Print(Summary(entry, count))
  return entry
end

-- The NPC ID of the newest entry that has one, or nil.
function Probe.LastNpcID()
  local list = ns.db and ns.db.probe
  if type(list) ~= "table" then return nil end
  for i = #list, 1, -1 do
    local e = list[i]
    if type(e) == "table" and type(e.npcID) == "number" and e.npcID >= 1 and e.npcID == math.floor(e.npcID) then
      return e.npcID
    end
  end
end

---------------------------------------------------------------------------
-- Events and the command
---------------------------------------------------------------------------

ns.OnEvent("PLAYER_TARGET_CHANGED", function()
  if ns.db and ns.db.probeAuto then Probe.Record("auto") end
end)

local function OnOff(value)
  return value and ns.Color("40ff40", "on") or ns.Color("ff4040", "off")
end

ns.AddCommand("probe",
  "/fj probe [auto [on||off]||clear] - record what the game reports about your target; auto records each new target",
  function(rest)
    local sub, arg = rest:lower():match("^(%S*)%s*(.-)$")
    if sub == "" then
      Probe.Record("manual")
    elseif sub == "auto" then
      if arg == "on" then
        ns.db.probeAuto = true
      elseif arg == "off" then
        ns.db.probeAuto = false
      elseif arg == "" then
        ns.db.probeAuto = not ns.db.probeAuto
      else
        ns.Print("use /fj probe auto on or /fj probe auto off, not " .. ns.Quote(arg) .. ".")
        return
      end
      ns.Print("automatic probe " .. OnOff(ns.db.probeAuto) .. ": each new target is recorded.")
    elseif sub == "clear" then
      local count = #Entries()
      ns.db.probe = {}
      ns.Print(("cleared %d probe entries."):format(count))
    else
      ns.Print("unknown probe option " .. ns.Quote(sub) .. ": use /fj probe, /fj probe auto or /fj probe clear.")
    end
  end)
