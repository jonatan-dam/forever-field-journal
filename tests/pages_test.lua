-- Tests Pages.lua outside the game: every page is complete, no creature is on
-- two pages, and a locked page does not give its creature away.
-- Run from the repository root:  lua tests/pages_test.lua
local ns = {}
assert(loadfile("Pages.lua"))("ForeverFieldJournal", ns)
local Pages = ns.Pages

local PLACE_WORDS = { snow = true, winter = true, ice = true, black = true,
  the = true }

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then
    failures = failures + 1
    print("FAIL: " .. msg)
  end
end
local function plain(text)
  return type(text) == "string" and text ~= "" and not text:find("[%z\1-\31\127|]")
end

check(#Pages.list > 0, "there are pages")
local creatures = {}
for _, page in ipairs(Pages.list) do
  local id = tostring(page.id)
  check(plain(page.id) and page.id:find("^[a-z][a-z%-]+$"), id .. ": the ID is lowercase words")
  for _, field in ipairs({ "title", "hint", "note" }) do
    check(plain(page[field]), id .. ": " .. field .. " is plain text")
  end
  check(#page.hint <= 120 and #page.note <= 120, id .. ": the hint and note fit on the page")
  check(page.family == nil or plain(page.family), id .. ": family is plain text or absent")
  check(Pages.byID[page.id] == page, id .. ": found by its ID")

  local hasModel = false
  check(#page.npcs > 0, id .. ": has creatures")
  for _, npcID in ipairs(page.npcs) do
    check(type(npcID) == "number" and npcID >= 1 and npcID == math.floor(npcID), id .. ": NPC IDs are whole numbers")
    check(not creatures[npcID], id .. ": creature " .. tostring(npcID) .. " is on one page only")
    creatures[npcID] = true
    check(Pages.byNpc[npcID] == page, id .. ": found by creature " .. tostring(npcID))
    if npcID == page.model then hasModel = true end
  end
  check(hasModel, id .. ": the silhouette is one of its creatures")

  -- The hint and note show while the page is locked, so they use no word of
  -- the title or family, except those that only describe the place, and "the".
  local words = (page.hint .. " " .. page.note):lower()
  for word in (page.title .. " " .. (page.family or "")):lower():gmatch("%a+") do
    if not PLACE_WORDS[word] then
      check(not words:find("%f[%a]" .. word), id .. ": the hint and note do not say " .. word)
    end
  end
end

-- Chapters: one for each zone, chapters of a continent together, and every
-- page knowing its place.
local index, continents, last = 0, {}, nil
for _, chapter in ipairs(Pages.chapters) do
  local title = tostring(chapter.title)
  check(plain(chapter.title) and plain(chapter.continent), title .. ": title and continent are plain text")
  check(type(chapter.mapID) == "number" and Pages.byMap[chapter.mapID] == chapter, title .. ": found by its map")
  check(#chapter.pages > 0 and chapter.first == index + 1, title .. ": has pages, and knows the first")
  if chapter.continent ~= last then
    last = chapter.continent
    check(not continents[last], last .. " is one group on the contents page")
    continents[last] = true
  end
  local prefix = title:lower():gsub("[^a-z]", "")
  local rare = false
  for _, page in ipairs(chapter.pages) do
    index = index + 1
    check(page.rare == nil or page.rare == true, page.id .. ": rare is true or absent")
    check(page.rare or not rare, page.id .. ": common creatures stand before the rare ones")
    rare = page.rare or rare
    check(page.chapter == chapter and page.index == index and Pages.list[index] == page, page.id .. ": knows its place")
    check(page.id:sub(1, #prefix + 1) == prefix .. "-", page.id .. ": named after its chapter")
  end
end
check(index == #Pages.list, "every page is in a chapter")

print(failures == 0 and ("pages test passed (%d checks)"):format(checks) or (failures .. " pages failures"))
os.exit(failures == 0 and 0 or 1)
