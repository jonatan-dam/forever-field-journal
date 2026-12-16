-- The journal's pages: which creatures share a page, and the journal's own
-- words about them. Pure data and a lookup: no WoW API calls, so the tests
-- can run it outside the game.
--
-- The NPC IDs were checked against Questie's creature database (QuestieDB,
-- https://github.com/Questie/Questie, GPL-3.0), and the IDs of creatures new
-- in Forever were taken from it. The titles, hints and notes are written for
-- this addon; the directions in the hints were checked against its spawn points.
-- Which rare creatures there are was also checked against SilverDragon's lists.
--
-- The chapters themselves are in the files after this one, one for each group
-- on the contents page. They call Pages.Add for each zone, in the order the
-- journal shows them:
--   title      the zone's name
--   continent  the heading it stands under on the contents page
--   mapID      the zone's map, so the journal can open where the player is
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
--   hint    where it lives, without naming it
--   note    the author's diary, without naming it either: both show while
--           the page is still locked
local _, ns = ...

local Pages = {}
ns.Pages = Pages

-- Filled by Pages.Add: the chapters and all the pages in order, and the page of
-- a creature, the page with an ID and the chapter of a map.
Pages.chapters, Pages.list = {}, {}
Pages.byNpc, Pages.byID, Pages.byMap = {}, {}, {}

-- Adds a chapter after the others. A mistake in the data is an error here, so
-- the tests find it.
function Pages.Add(chapter)
  assert(not Pages.byMap[chapter.mapID], "two chapters for map " .. chapter.mapID)
  Pages.byMap[chapter.mapID] = chapter
  Pages.chapters[#Pages.chapters + 1] = chapter
  chapter.first = #Pages.list + 1
  for _, page in ipairs(chapter.pages) do
    assert(not Pages.byID[page.id], "page added twice: " .. page.id)
    Pages.byID[page.id] = page
    Pages.list[#Pages.list + 1] = page
    page.chapter, page.index = chapter, #Pages.list
    for _, npcID in ipairs(page.npcs) do
      assert(not Pages.byNpc[npcID], "creature on two pages: " .. npcID)
      Pages.byNpc[npcID] = page
    end
  end
end
