-- The journal's pages: which creatures share a page, and the journal's own
-- words about them. Pure data and a lookup: no WoW API calls, so the tests
-- can run it outside the game.
--
-- The NPC IDs were checked against Questie's creature database (QuestieDB,
-- https://github.com/Questie/Questie, GPL-3.0), and the IDs of creatures new
-- in Forever were taken from it. The titles, hints and notes are written for
-- this addon; the directions in the hints were checked against its spawn points.
-- Which rare creatures there are was also checked against SilverDragon's lists,
-- and the types of some creatures new in Forever against Wowhead's.
--
-- The chapters themselves are in the files after this one, one for each group
-- on the contents page. They call Pages.Add for each zone, in the order the
-- journal shows them:
--   title      the zone's name
--   continent  the heading it stands under on the contents page
--   mapID      the zone's map, so the journal can open where the player is
--   instanceID for a dungeon or raid, instead of mapID: the game gives no map
--              inside one
--   pages      its pages, in order, the rare creatures last
--
-- A creature found in several zones has one page, in the chapter where
-- players usually meet it first. Meeting it anywhere fills that page in.
--
-- A page:
--   id      its key in the saved variables. Never change or reuse one: the
--           player's progress is saved under it.
--   title   shown once the page is filled in
--   family  English creature family, for the fallback icon; nil for none
--   rare    true for a rare creature, which stands under a heading of its own
--   glows   true for a creature with parts that shine by themselves, such as
--           fire, ghosts and elementals: they ignore the light, so it cannot be
--           made a silhouette. Its locked page shows the "?" icon instead
--   npcs    the NPC IDs that fill in this page
--   model   the one of them whose model is the silhouette
--   same    when the game has several IDs for one creature, the others and the
--           one they count as: { [252087] = 385 }. A filled-in page says how many
--           of its kinds were met, so the same creature must not count twice
--   hint    where it lives, without naming it
--   note    the author's diary, without naming it either: both show while
--           the page is still locked
--   encounter  in a dungeon or raid, the ID of a boss fight, or a list when the
--           game has several for it: winning it fills in the page, and targeting
--           the boss does not
--   tale    for a great boss (every one of a raid, the final one of a dungeon or
--           wing): a few more words, which show only once the page is filled in,
--           so they may name it. Its hint, note and tale are at most 90
--           characters each, to fit the page together
local _, ns = ...

local Pages = {}
ns.Pages = Pages

-- Filled by Pages.Add: the chapters and all the pages in order, and the page of
-- a creature, the page with an ID, the chapter of a map or a dungeon, and the
-- page of a boss fight, by its encounter ID and by its title in lowercase.
Pages.chapters, Pages.list = {}, {}
Pages.byNpc, Pages.byID, Pages.byMap = {}, {}, {}
Pages.byInstance, Pages.byEncounter, Pages.byFightName = {}, {}, {}

-- The NPC ID a creature of a page counts as: its own, unless the game has
-- several for it. page.kinds is how many there are.
function Pages.KindOf(page, npcID) return page.same and page.same[npcID] or npcID end

-- Adds a chapter after the others. A mistake in the data is an error here, so
-- the tests find it.
function Pages.Add(chapter)
  local places, place = Pages.byMap, chapter.mapID
  if chapter.instanceID then places, place = Pages.byInstance, chapter.instanceID end
  assert(not places[place], "two chapters for map or dungeon " .. place)
  places[place] = chapter
  Pages.chapters[#Pages.chapters + 1] = chapter
  chapter.first = #Pages.list + 1
  for _, page in ipairs(chapter.pages) do
    assert(not Pages.byID[page.id], "page added twice: " .. page.id)
    Pages.byID[page.id] = page
    Pages.list[#Pages.list + 1] = page
    page.chapter, page.index = chapter, #Pages.list
    local fights = page.encounter or {}
    if type(fights) == "number" then fights = { fights } end
    for _, encounterID in ipairs(fights) do
      assert(not Pages.byEncounter[encounterID], "boss fight on two pages: " .. encounterID)
      Pages.byEncounter[encounterID] = page
    end
    if page.encounter then
      local name = page.title:lower()
      assert(not Pages.byFightName[name], "two boss fights called " .. name)
      Pages.byFightName[name] = page
    end
    for _, npcID in ipairs(page.npcs) do
      assert(not Pages.byNpc[npcID], "creature on two pages: " .. npcID)
      Pages.byNpc[npcID] = page
    end
    page.kinds = 0
    for _, npcID in ipairs(page.npcs) do
      if Pages.KindOf(page, npcID) == npcID then page.kinds = page.kinds + 1 end
    end
    for npcID, kind in pairs(page.same or {}) do
      assert(Pages.byNpc[npcID] == page and Pages.byNpc[kind] == page and not page.same[kind],
        "not the same creature: " .. npcID)
    end
  end
end
