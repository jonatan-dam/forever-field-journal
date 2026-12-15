-- Reads a unit GUID. Pure: no WoW API calls, so the tests run it outside the
-- game. The caller makes sure the GUID is not a secret value first: this file
-- only ever sees plain strings.
--
-- GUID shapes (fields separated by "-"):
--   Creature-0-<server>-<instance>-<zone>-<npcID>-<spawn>   also Vehicle, Pet
--   Player-<server>-<id>
-- Other kinds (GameObject, Item, ...) are reported by kind, without an NPC ID.
local _, ns = ...

local GUID = {}
ns.GUID = GUID

-- Kinds whose sixth field is the creature's NPC ID. A hunter's pet keeps the
-- ID of the creature it was tamed from.
local NPC_KINDS = { Creature = true, Vehicle = true, Pet = true }

local MAX_LENGTH = 80 -- real GUIDs are well under this
GUID.MAX_NPC_ID = 10000000 -- far above any real NPC ID; keeps IDs small whole numbers

-- Returns kind, npcID, spawn for a creature, vehicle or pet; kind alone for
-- any other well-formed GUID; nil for anything malformed.
function GUID.Parse(guid)
  if type(guid) ~= "string" or #guid > MAX_LENGTH then return nil end
  local kind = guid:match("^(%a+)%-")
  if not kind then return nil end
  if NPC_KINDS[kind] then
    local npc, spawn = guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)%-(%x+)$")
    local npcID = tonumber(npc)
    if not npcID or npcID < 1 or npcID > GUID.MAX_NPC_ID then return nil end
    return kind, npcID, spawn
  end
  if kind == "Player" then
    if not guid:match("^Player%-%d+%-%x+$") then return nil end
    return kind
  end
  -- Other kinds: well-formed means letters, digits and hex fields only.
  if not guid:match("^%a+%-[%x%-]+$") or guid:find("%-%-") or guid:sub(-1) == "-" then return nil end
  return kind
end

-- The NPC ID of a creature, vehicle or pet GUID, or nil.
function GUID.NpcID(guid)
  local kind, npcID = GUID.Parse(guid)
  if kind then return npcID end
end
