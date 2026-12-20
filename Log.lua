-- Fills in pages: targeting a living creature that has a page logs it, once
-- for the account and once for each character. In a dungeon the game hides who
-- every creature is, so there the pages are those of boss fights, and winning
-- the fight fills one in. The two journals are kept apart:
--   "account"    ForeverFieldJournalDB.pages, shared by all characters
--   "character"  ForeverFieldJournalCharDB.pages, this character's own
-- Each holds pages[page id] = { npcID, time, name, zone, met }, the first
-- meeting. name and zone are absent when the game hid them or gave no plain
-- text. When a page covers several kinds of creature, met[npcID] = { time,
-- name, zone } is the first meeting with each of the others.
--
-- A hidden identity logs nothing. Values from the game go through Probe.Read,
-- which replaces a hidden one before anything else looks at it.
--
-- A won fight whose ID no page has is kept in ForeverFieldJournalDB.fights, so
-- the player can report it (/fj fights) and the page can learn the ID.
local _, ns = ...

local Log = {}
ns.Log = Log

Log.SCOPES = { "account", "character" }

local Read, IsMarker = ns.Probe.Read, ns.Probe.IsMarker

-- The saved variables of a journal.
local function Store(scope)
  if scope == "account" then return ns.db end
  assert(scope == "character", "unknown journal")
  return ns.charDb
end

-- Plain text from the game, or nil. The value may be hidden, so whether it is
-- readable is asked first.
local function Text(value)
  if ns.IsPlainText(value) and not IsMarker(value) then return value end
end

-- A copy of what a journal holds for a page, each field checked, or nil while
-- the page is locked there. npcID is always one of the page's creatures: if the
-- one that was met has moved to another page, it and its name are left out.
function Log.Entry(scope, page)
  local pages = Store(scope).pages
  local saved = pages and pages[page.id]
  if type(saved) ~= "table" then return nil end
  local npcID, name = saved.npcID, Text(saved.name)
  if type(npcID) ~= "number" or ns.Pages.byNpc[npcID] ~= page then npcID, name = page.model, nil end
  return {
    npcID = npcID,
    time = type(saved.time) == "number" and saved.time or nil,
    name = name,
    zone = Text(saved.zone),
  }
end

-- The kinds of creature met on a page, in a journal: a list of { npcID, time,
-- name, zone }, each field checked, the first one met first and the others in
-- the page's order. A creature that has moved to another page is left out, and
-- a boss fight has no kinds: which creatures were in it is hidden.
function Log.Kinds(scope, page)
  local pages = Store(scope).pages
  local saved = pages and pages[page.id]
  local kinds, seen = {}, {}
  if type(saved) ~= "table" or page.encounter then return kinds end
  local function Add(npcID, meeting)
    if type(npcID) ~= "number" or type(meeting) ~= "table" or ns.Pages.byNpc[npcID] ~= page then return end
    local kind = ns.Pages.KindOf(page, npcID)
    if seen[kind] then return end
    seen[kind] = true
    kinds[#kinds + 1] = {
      npcID = npcID,
      time = type(meeting.time) == "number" and meeting.time or nil,
      name = Text(meeting.name),
      zone = Text(meeting.zone),
    }
  end
  Add(saved.npcID, saved)
  if type(saved.met) == "table" then
    for _, npcID in ipairs(page.npcs) do Add(npcID, saved.met[npcID]) end
  end
  return kinds
end

-- What a journal holds about a creature of a page, as Log.Kinds gives it, or
-- nil while its kind has not been met.
function Log.Kind(scope, page, npcID)
  local kind = ns.Pages.KindOf(page, npcID)
  for _, met in ipairs(Log.Kinds(scope, page)) do
    if ns.Pages.KindOf(page, met.npcID) == kind then return met end
  end
end

-- How many pages are filled in in a journal, and how many there are: in a
-- chapter, or without one in the whole journal.
function Log.Count(scope, chapter)
  local pages, filled = chapter and chapter.pages or ns.Pages.list, 0
  for _, page in ipairs(pages) do
    if Log.Entry(scope, page) then filled = filled + 1 end
  end
  return filled, #pages
end

-- The page of the creature with a GUID that is not hidden, and its NPC ID; nil
-- for anything else. A tamed creature has a Pet GUID, so a hunter's pet does
-- not count.
function Log.PageOf(guid)
  local kind, npcID = ns.GUID.Parse(guid)
  if kind ~= "Creature" and kind ~= "Vehicle" then return nil end
  local page = ns.Pages.byNpc[npcID]
  if page then return page, npcID end
end

-- The same for the target. A corpse does not count: the creature has to be
-- met alive. Nor does a boss whose fight has to be won.
local function TargetPage()
  local guid = Read(UnitGUID, "target")
  if IsMarker(guid) then return nil end
  local page, npcID = Log.PageOf(guid)
  if not page or page.encounter or Read(UnitIsDead, "target") == true then return nil end
  return page, npcID
end

-- A meeting that happens now. `name` may be hidden.
local function Meeting(name)
  local now = Read(time)
  return {
    time = type(now) == "number" and now or nil,
    name = Text(name),
    zone = Text((Read(GetRealZoneText))),
  }
end

-- Fills in a page in each journal where it is still locked, and where it is
-- not, adds the creature to the kinds met on it. `name` may be hidden. Returns
-- nil when nothing is new, or else the page, the journals where the page is new,
-- as { account = true, character = true }, or nil when it is new in neither, and
-- the NPC ID with the journals where only its kind is new, in the same way.
local function Save(page, npcID, name)
  local new, newKind
  for _, scope in ipairs(Log.SCOPES) do
    if not Log.Entry(scope, page) then
      local store, meeting = Store(scope), Meeting(name)
      store.pages = store.pages or {}
      meeting.npcID = npcID
      store.pages[page.id] = meeting
      new = new or {}
      new[scope] = true
    elseif not page.encounter and not Log.Kind(scope, page, npcID) then
      local saved = Store(scope).pages[page.id]
      if type(saved.met) ~= "table" then saved.met = {} end
      saved.met[npcID] = Meeting(name)
      newKind = newKind or {}
      newKind[scope] = true
    end
  end
  if new or newKind then return page, new, npcID, newKind end
end

-- Logs the target, and returns what Save does.
function Log.Target()
  local page, npcID = TargetPage()
  if page then return Save(page, npcID, (Read(UnitName, "target"))) end
end

-- The page of a boss fight, by the encounter ID and name the game gave, or nil.
-- The game has given IDs that no list had (the Emperor of Blackrock Depths), so
-- a fight with an unknown ID is looked up by its name. That works only where
-- the client's language is English.
function Log.BossPage(encounterID, name)
  if not ns.Readable(encounterID) or type(encounterID) ~= "number" then return nil end
  return ns.Pages.byEncounter[encounterID] or Text(name) and ns.Pages.byFightName[name:lower()] or nil
end

-- Logs a boss fight that was won, and returns what Save does. Nobody can tell
-- which creatures were in it, so the page shows its own.
function Log.Beaten(encounterID, name)
  local page = Log.BossPage(encounterID, name)
  if page then return Save(page, page.model, name) end
end

local function InstanceID() return (select(8, GetInstanceInfo())) end

-- The ID of the dungeon or raid the player is in, or nil when it cannot be told.
function Log.InstanceID()
  local id = Read(InstanceID)
  if type(id) == "number" then return id end
end

local MAX_FIGHTS = 100

-- Whether a readable value can be an ID: a whole number that %d can print.
local function IsID(id)
  return type(id) == "number" and id >= 0 and id < 2 ^ 31 and id == math.floor(id)
end

-- Keeps a won fight whose ID no page has, as fights[encounter ID] = { name,
-- zone, instanceID, time }, once for each ID. True if it is a new one. Saved
-- entries that are damaged, or whose fight a page knows by now, make room.
function Log.KeepUnknown(encounterID, name)
  if not ns.Readable(encounterID) or not IsID(encounterID) or ns.Pages.byEncounter[encounterID] then return false end
  local fights = ns.db.fights or {}
  local saved = fights[encounterID]
  if type(saved) == "table" then
    -- The fight's other event may bring the name that the first one lacked.
    if not Text(saved.name) then saved.name = Text(name) end
    return false
  end
  local count = 0
  for id, entry in pairs(fights) do
    if type(entry) ~= "table" or not IsID(id) or ns.Pages.byEncounter[id] then
      fights[id] = nil
    else
      count = count + 1
    end
  end
  if count >= MAX_FIGHTS then return false end
  local now = Read(time)
  ns.db.fights = fights
  fights[encounterID] = {
    name = Text(name),
    zone = Text((Read(GetRealZoneText))),
    instanceID = Log.InstanceID(),
    time = type(now) == "number" and now or nil,
  }
  return true
end

-- "2790 Emperor Dagran Thaurissan, Blackrock Depths (230)", with what is known.
local function FightLine(encounterID, saved)
  local line = ("%d %s"):format(encounterID, Text(saved.name) or "(no name)")
  if Text(saved.zone) then line = line .. ", " .. saved.zone end
  if IsID(saved.instanceID) then line = ("%s (%d)"):format(line, saved.instanceID) end
  return line
end

-- The saved fights that no page knows, as lines of text in the order of their
-- IDs. A fight that a newer version of the journal knows is left out.
function Log.UnknownFights()
  local ids, lines = {}, {}
  for encounterID, saved in pairs(ns.db.fights or {}) do
    if IsID(encounterID) and type(saved) == "table" and not ns.Pages.byEncounter[encounterID] then
      ids[#ids + 1] = encounterID
    end
  end
  table.sort(ids)
  for i, encounterID in ipairs(ids) do lines[i] = FightLine(encounterID, ns.db.fights[encounterID]) end
  return lines
end

-- Tells the player about another kind met on a page that was filled in before:
-- a line in chat, and no notice, because there are many.
local function AnnounceKind(page, npcID, new)
  local scope = new.account and "account" or "character"
  local met = Log.Kind(scope, page, npcID)
  ns.Print(("%s: %s (%s, %d of %d)."):format(new.account and "new kind" or "new kind for this character",
    met and met.name or "another one", page.title, #Log.Kinds(scope, page), page.kinds))
  ns.Journal.OnNewKind(page, npcID)
  ns.Tooltip.OnNewPage(page)
end

-- Tells the player about a page that was filled in, or a kind that was met.
local function Announce(page, new, npcID, newKind)
  if not page then return end
  if not new then return AnnounceKind(page, npcID, newKind) end
  local scope = new.account and "account" or "character"
  local filled, total = Log.Count(scope, page.chapter)
  ns.Print(("%s: %s (%s, %d of %d). Type /fj to read it."):format(
    new.account and "new page" or "new page for this character", page.title, page.chapter.title, filled, total))
  ns.Journal.OnNewPage(page, new)
  ns.Tooltip.OnNewPage(page)
  -- The open journal turns to the page itself.
  if not ns.Journal.IsOpen() then ns.Notice.Show(page, new, filled, total) end
end

ns.OnEvent("PLAYER_TARGET_CHANGED", function()
  if ns.db then Announce(Log.Target()) end
end)

-- A fight found by its name alone is kept too, but without a word: its page
-- works. Only a fight without a page asks to be reported.
local function OnWon(encounterID, name)
  if not ns.db then return end
  local new = Log.KeepUnknown(encounterID, name)
  Announce(Log.Beaten(encounterID, name))
  if new and not Log.BossPage(encounterID, name) then
    ns.Print("you won a boss fight that the journal does not know. /fj fights shows it, so you can report it.")
  end
end

-- The game may tell of a won fight by either event, or by both: the second
-- finds the page filled in. ENCOUNTER_END also comes when the fight is lost.
ns.OnEvent("ENCOUNTER_END", function(_, encounterID, name, _, _, success)
  if not ns.Readable(success) then return end
  if success == 1 or success == true then OnWon(encounterID, name) end
end)
ns.OnEvent("BOSS_KILL", function(_, encounterID, name) OnWon(encounterID, name) end)

-- Shows the fights to report in a window to copy them from.
function Log.ShowUnknownFights()
  local lines = Log.UnknownFights()
  if #lines == 0 then
    ns.Print("no won boss fight whose number the journal does not know. If a boss filled in no page, please leave its name on the addon's CurseForge page.")
    return
  end
  ns.CopyBox.Show("Boss fights to report",
    "Press Ctrl+C to copy, and please leave the text on the addon's CurseForge page. Press Esc to close.",
    ns.CopyBox.About() .. "\n" .. table.concat(lines, "\n"))
end

ns.AddCommand("fights", "/fj fights - show the boss fights you won whose number the journal does not know, to copy and report them",
  Log.ShowUnknownFights)
