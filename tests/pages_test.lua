-- Tests Pages.lua outside the game: every page is complete, no creature is on
-- two pages, and a locked page does not give its creature away.
-- Run from the repository root:  lua tests/pages_test.lua
local ns = {}
assert(loadfile("Pages.lua"))("ForeverFieldJournal", ns)
local Pages = ns.Pages

local PLACE_WORDS = { snow = true, winter = true, ice = true, black = true }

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
  for _, field in ipairs({ "title", "zone", "hint", "note" }) do
    check(plain(page[field]), id .. ": " .. field .. " is plain text")
  end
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
  -- the title or family, except those that only describe the place.
  local words = (page.hint .. " " .. page.note):lower()
  for word in (page.title .. " " .. (page.family or "")):lower():gmatch("%a+") do
    if not PLACE_WORDS[word] then
      check(not words:find("%f[%a]" .. word), id .. ": the hint and note do not say " .. word)
    end
  end
end

print(failures == 0 and ("pages test passed (%d checks)"):format(checks) or (failures .. " pages failures"))
os.exit(failures == 0 and 0 or 1)
