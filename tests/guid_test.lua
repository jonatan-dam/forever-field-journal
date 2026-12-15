-- Checks the GUID parser (GUID.lua), which needs no WoW API. Run from the
-- repository root with any Lua 5.1+ interpreter:  lua tests/guid_test.lua
local ns = {}
assert(loadfile("GUID.lua"))("ForeverFieldJournal", ns)
local GUID = ns.GUID

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then
    failures = failures + 1
    print("FAIL: " .. msg)
  end
end

local function parses(guid, kind, npcID, spawn)
  local k, id, s = GUID.Parse(guid)
  check(k == kind and id == npcID and s == spawn,
    ("%s: expected %s %s %s, got %s %s %s"):format(tostring(guid), tostring(kind), tostring(npcID), tostring(spawn),
      tostring(k), tostring(id), tostring(s)))
end

-- Creatures, vehicles and pets carry the NPC ID in the sixth field.
parses("Creature-0-4372-0-21-299-00003A5E2F", "Creature", 299, "00003A5E2F")
parses("Creature-0-1465-0-12-1922-0000C7B12A", "Creature", 1922, "0000C7B12A")
parses("Vehicle-0-3767-571-24-28605-0000526E35", "Vehicle", 28605, "0000526E35")
parses("Pet-0-4234-0-6610-165189-0202F0E28B", "Pet", 165189, "0202F0E28B")
check(GUID.NpcID("Creature-0-4372-0-21-299-00003A5E2F") == 299, "NpcID gives the creature's ID")

-- Players have no NPC ID.
parses("Player-970-0002FD64", "Player")
check(GUID.NpcID("Player-970-0002FD64") == nil, "a player has no NPC ID")

-- Other well-formed kinds are named, without an ID.
parses("GameObject-0-4372-0-21-1617-00003A5E2F", "GameObject")
check(GUID.NpcID("GameObject-0-4372-0-21-1617-00003A5E2F") == nil, "a game object has no NPC ID")

-- Malformed: nothing.
for _, bad in ipairs({
  "", "Creature", "Creature-0-4372-0-21", "Creature-0-4372-0-21-abc-00003A5E2F",
  "Creature-0-4372-0-21-0-00003A5E2F",       -- NPC ID 0
  "Creature-0-4372-0-21-10000001-00003A5E2F", -- NPC ID above the cap
  "Creature-0-4372-0-21-" .. string.rep("9", 40) .. "-0A", -- an ID too big for a whole number
  "Creature-0-4372-0-21-299-",               -- no spawn
  "Creature-0-4372-0-21-299-00003A5E2F-9",   -- a field too many
  "Creature-0-4372-0-21-299-XYZ",            -- spawn not hex
  "Creature-0-4372-0-21-299-00003A5E2F\n",   -- a line break after it
  " Creature-0-4372-0-21-299-00003A5E2F",
  "Player-970", "Player-970-0002FD64-1", "Player--0002FD64",
  "GameObject-", "GameObject--1", "-0-1-2",
  "Creature-0-4372-0-21-" .. string.rep("9", 80) .. "-00003A5E2F", -- too long
}) do
  check(GUID.Parse(bad) == nil, "malformed GUID refused: " .. ("%q"):format(bad))
end
for _, notString in ipairs({ 299, true, {} }) do
  check(GUID.Parse(notString) == nil, "a " .. type(notString) .. " is refused")
end
check(GUID.Parse(nil) == nil, "nil is refused")

print(failures == 0 and ("guid test passed (" .. checks .. " checks)") or (failures .. " guid failures"))
os.exit(failures == 0 and 0 or 1)
