-- Fills in pages: targeting a creature that has a page logs it, once. What is
-- logged is saved in ForeverFieldJournalDB.pages, shared by all characters:
--   pages[page id] = { npcID, time, name, zone }
-- name and zone are absent when the game hid them or gave no plain text.
--
-- A hidden identity logs nothing. Values from the game go through Probe.Read,
-- which replaces a hidden one before anything else looks at it.
local _, ns = ...

local Log = {}
ns.Log = Log

local Read, IsMarker = ns.Probe.Read, ns.Probe.IsMarker

-- Plain text from the game, or nil.
local function Text(value)
  if not IsMarker(value) and ns.IsPlainText(value) then return value end
end

-- A copy of what is saved for a page, each field checked, or nil while the
-- page is locked. npcID is always one of the page's creatures.
function Log.Entry(page)
  local saved = ns.db.pages and ns.db.pages[page.id]
  if type(saved) ~= "table" then return nil end
  local npcID = saved.npcID
  if type(npcID) ~= "number" or ns.Pages.byNpc[npcID] ~= page then npcID = page.model end
  return {
    npcID = npcID,
    time = type(saved.time) == "number" and saved.time or nil,
    name = Text(saved.name),
    zone = Text(saved.zone),
  }
end

-- How many pages are filled in, and how many there are.
function Log.Count()
  local filled = 0
  for _, page in ipairs(ns.Pages.list) do
    if Log.Entry(page) then filled = filled + 1 end
  end
  return filled, #ns.Pages.list
end

-- The page of the targeted creature, and its NPC ID; nil for anything else. A
-- tamed creature has a Pet GUID, so a hunter's pet does not count.
local function TargetPage()
  local guid = Read(UnitGUID, "target")
  if IsMarker(guid) then return nil end
  local kind, npcID = ns.GUID.Parse(guid)
  if kind ~= "Creature" and kind ~= "Vehicle" then return nil end
  return ns.Pages.byNpc[npcID], npcID
end

-- Logs the target if its page is still locked. Returns the page when it was
-- filled in just now.
function Log.Target()
  local page, npcID = TargetPage()
  if not page or Log.Entry(page) then return nil end
  local now = Read(time)
  if type(ns.db.pages) ~= "table" then ns.db.pages = {} end
  ns.db.pages[page.id] = {
    npcID = npcID,
    time = type(now) == "number" and now or nil,
    name = Text((Read(UnitName, "target"))),
    zone = Text((Read(GetRealZoneText))),
  }
  return page
end

ns.OnEvent("PLAYER_TARGET_CHANGED", function()
  if not ns.db then return end
  local page = Log.Target()
  if not page then return end
  local filled, total = Log.Count()
  ns.Print(("new page: %s (%d of %d). Type /fj to read it."):format(page.title, filled, total))
  ns.Journal.OnNewPage(page)
end)
