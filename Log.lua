-- Fills in pages: targeting a living creature that has a page logs it, once
-- for the account and once for each character. The two journals are kept apart:
--   "account"    ForeverFieldJournalDB.pages, shared by all characters
--   "character"  ForeverFieldJournalCharDB.pages, this character's own
-- Each holds pages[page id] = { npcID, time, name, zone }. name and zone are
-- absent when the game hid them or gave no plain text.
--
-- A hidden identity logs nothing. Values from the game go through Probe.Read,
-- which replaces a hidden one before anything else looks at it.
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

-- Plain text from the game, or nil.
local function Text(value)
  if not IsMarker(value) and ns.IsPlainText(value) then return value end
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
-- met alive.
local function TargetPage()
  local guid = Read(UnitGUID, "target")
  if IsMarker(guid) then return nil end
  local page, npcID = Log.PageOf(guid)
  if not page or Read(UnitIsDead, "target") == true then return nil end
  return page, npcID
end

-- Logs the target in each journal where its page is still locked. Returns the
-- page and the journals it is new in, as { account = true, character = true },
-- or nil when it is new in neither.
function Log.Target()
  local page, npcID = TargetPage()
  if not page then return nil end
  local new
  for _, scope in ipairs(Log.SCOPES) do
    if not Log.Entry(scope, page) then
      local store, now = Store(scope), Read(time)
      store.pages = store.pages or {}
      store.pages[page.id] = {
        npcID = npcID,
        time = type(now) == "number" and now or nil,
        name = Text((Read(UnitName, "target"))),
        zone = Text((Read(GetRealZoneText))),
      }
      new = new or {}
      new[scope] = true
    end
  end
  if new then return page, new end
end

ns.OnEvent("PLAYER_TARGET_CHANGED", function()
  if not ns.db then return end
  local page, new = Log.Target()
  if not page then return end
  local scope = new.account and "account" or "character"
  local filled, total = Log.Count(scope, page.chapter)
  ns.Print(("%s: %s (%s, %d of %d). Type /fj to read it."):format(
    new.account and "new page" or "new page for this character", page.title, page.chapter.title, filled, total))
  ns.Journal.OnNewPage(page, new)
  ns.Tooltip.OnNewPage(page)
  -- The open journal turns to the page itself.
  if not ns.Journal.IsOpen() then ns.Notice.Show(page, new, filled, total) end
end)
