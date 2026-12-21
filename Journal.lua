-- The journal window (/fj): an open book. The left page lists the creatures
-- of a chapter (a zone or a dungeon), or on the contents page the chapters; the
-- right page is the selected creature's. The words at the top left choose the account's
-- journal or the character's. A locked page shows a black silhouette, the
-- hint and the note; a filled-in page shows the creature, its name, and when
-- and where it was logged, and for a great boss the tale. When several kinds
-- of creature share the page, "<" and ">" turn to the others that were met.
-- The left page can also search: the zones, and the creatures already met.
--
-- Display only: plain frames and PlayerModels, nothing secure, nothing that
-- touches action bars. Every model call runs under pcall.
local ADDON, ns = ...

local Journal = {}
ns.Journal = Journal

local FRAME_NAME = "ForeverFieldJournalFrame"
-- The book's art is drawn for this size by tools/render-book.js: the left
-- page's text runs from LEFT_X, the right page's from RIGHT_X.
local WIDTH, HEIGHT = 800, 560
local LEFT_X, LEFT_W, RIGHT_X, RIGHT_W = 66, 300, 424, 308
local LIST_TOP, ROW_H, ROWS = 128, 18, 19
local INDENT = 8 -- from a row's edge to its text
local MODEL_TOP, MODEL_H = 104, 226
local ART = "Interface\\AddOns\\" .. ADDON .. "\\Textures\\"
Journal.ROWS = ROWS

-- The client may not have the model of a creature the player has not met yet,
-- and asking again a little later can help (ForeverDungeonJournal does too).
local RETRY_SECONDS, MAX_TRIES = 2.5, 5

-- Zoom steps, one for each notch of the mouse wheel.
local ZOOM_IN, ZOOM_OUT = 10, -5

local INK, FADED = { 0.22, 0.13, 0.06 }, { 0.45, 0.34, 0.22 }
local BRASS = { 0.78, 0.60, 0.36 } -- the close button, on the leather

local Call = ns.Model.Call
local frame
local scope = "character" -- the journal on show, one of Log.SCOPES
local selected = 1     -- the page on show, as its index in Pages.list
local kind             -- the NPC ID of the kind on show, or nil for the first one met
local mode = "chapter" -- what the left page lists: "chapter", "contents" or "search"
local query = ""       -- what is searched for, trimmed and in lowercase
local results          -- the list found for it, until something changes
local offset = 0       -- rows of the left page scrolled past
local lastRead = {}    -- chapter -> index of the page last read in it
local newPage = false  -- a page was filled in while the window was closed
local opening = false  -- the player is opening the window

local function PageTurn()
  if type(PlaySound) ~= "function" then return end
  pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_ABILITY_PAGE_TURN or 836)
end

---------------------------------------------------------------------------
-- The model
---------------------------------------------------------------------------

-- Two models, because nothing is known about giving a model its normal light
-- back: `dark` only ever shows silhouettes, `lit` is never darkened. The "?"
-- icon lies behind them and shows until a model has loaded.
--
-- frame.model is the state of the model on show:
--   shown    the model frame in use; nil without one, or once given up on
--   npcID    the creature asked for
--   ready    whether it has loaded
--   called   whether OnModelLoaded fired for it
--   before   the display ID the frame had before asking, which may be stale
--   loaded   the last creature each model frame has loaded
--   tries, waited   how often it was asked for, and seconds since the last time
--   facing   how far the player has turned it
--   zoom     how far the player has zoomed: 0 is the whole creature, up to
--            ZOOM_IN is closer, down to ZOOM_OUT is farther away

local function GiveUp()
  local state = frame.model
  if state.shown == frame.dark then frame.mark:Show() end
  state.shown:Hide()
  state.shown = nil
  frame.icon:Show()
  frame.help:Hide()
end

-- Darkens the model if it is the silhouette. False if that failed: it must
-- not be shown then, as it would give the creature away.
local function KeepDark()
  local model = frame.model.shown
  if model ~= frame.dark or ns.Model.Darken(model) == "ok" then return true end
  GiveUp()
  return false
end

-- The model's display ID, or 0 while it has none.
local function DisplayID(model)
  local ok, id = pcall(model.GetDisplayInfo, model)
  if ok and ns.Readable(id) and type(id) == "number" then return id end
  return 0
end

-- Turns and zooms the model as the player left it. SetPortraitZoom goes from
-- 0 (the whole creature) to 1 (its face) and no farther out, so zooming out
-- moves the camera away instead.
local function Pose()
  local state = frame.model
  local model = state.shown
  if not model then return end
  Call(model, "SetCamDistanceScale", 1 + math.max(-state.zoom, 0) * 0.2)
  Call(model, "SetPortraitZoom", math.max(state.zoom, 0) / ZOOM_IN)
  Call(model, "SetFacing", state.facing)
  KeepDark() -- in case moving the camera resets the light
end

-- OnModelLoaded alone is not trusted: other Forever addons look at the
-- display ID too. Without the callback the ID must also be a new one, because
-- a cleared model may still report its last.
local function CheckLoaded()
  local state = frame.model
  if state.ready or not state.shown then return end
  local id = DisplayID(state.shown)
  if id <= 0 or not (state.called or id ~= state.before) then return end
  state.ready = true
  state.loaded[state.shown] = state.npcID
  frame.icon:Hide()
  frame.mark:Hide()
  Pose() -- loading may reset it, and not every load is announced
end

local function OnModelLoaded(model)
  local state = frame.model
  if model ~= state.shown or not KeepDark() then return end -- loading may reset the light
  Pose()
  state.called = true
  CheckLoaded()
end

-- Asks the client for the creature. The model may load at once, or later.
local function Ask()
  local state = frame.model
  local model = state.shown
  state.tries, state.waited = state.tries + 1, 0
  if not KeepDark() then return end
  if Call(model, "SetCreature", state.npcID) ~= "ok" then
    if state.shown then GiveUp() end
    return
  end
  if not state.shown or not KeepDark() then return end
  Pose()
  CheckLoaded()
end

-- Runs each frame while the window is open. The silhouette is darkened every
-- time, so a load the client does not announce cannot light it up.
local function UpdateModel(elapsed)
  local state = frame.model
  if not state.shown or not KeepDark() then return end
  CheckLoaded()
  if state.ready or state.tries >= MAX_TRIES then return end
  state.waited = state.waited + elapsed
  if state.waited >= RETRY_SECONDS then Ask() end
end

-- The creature a page shows: one of the kinds met, or the silhouette.
local function ShowModel(page, npcID)
  local state = frame.model
  -- A creature that glows would show through the silhouette, so its locked
  -- page has no model, only the icon.
  local model
  if npcID then model = frame.lit elseif not page.glows then model = frame.dark end

  frame.icon:SetTexture(ns.Model.FamilyIcon(page.family))
  local shade = npcID and 1 or 0.2
  frame.icon:SetVertexColor(shade, shade, shade)
  frame.icon:Show()
  if npcID then frame.mark:Hide() else frame.mark:Show() end

  for _, key in ipairs({ "lit", "dark" }) do
    local other = frame[key]
    if other and other ~= model then
      Call(other, "ClearModel")
      other:Hide()
    end
  end
  state.shown, state.npcID = model, npcID or page.model
  state.ready, state.called, state.tries = false, false, 0
  state.facing, state.zoom = 0, 0
  if not model then
    frame.help:Hide()
    return
  end
  Call(model, "ClearModel")
  -- For the same creature again, the ID it left behind is the right one.
  state.before = state.loaded[model] == state.npcID and 0 or DisplayID(model)
  model:Show()
  Ask()
end

---------------------------------------------------------------------------
-- Filling the window
---------------------------------------------------------------------------

-- "Logged 2026-12-15 21:18, Dun Morogh", with what is known.
local function LoggedLine(entry)
  local parts = {}
  if entry.time and type(date) == "function" then
    local ok, text = pcall(date, "%Y-%m-%d %H:%M", entry.time)
    if ok and ns.IsPlainText(text) then parts[#parts + 1] = text end
  end
  parts[#parts + 1] = entry.zone
  return #parts > 0 and "Logged " .. table.concat(parts, ", ") or "Logged"
end

-- What the contents page lists: each chapter under its continent's heading, a
-- plain string. Made once: the chapters never change.
local contentsItems
local function ContentsItems()
  if contentsItems then return contentsItems end
  contentsItems = {}
  local continent
  for _, chapter in ipairs(ns.Pages.chapters) do
    if chapter.continent ~= continent then
      continent = chapter.continent
      contentsItems[#contentsItems + 1] = continent
    end
    contentsItems[#contentsItems + 1] = chapter
  end
  return contentsItems
end

-- What a chapter lists: its pages, and a heading before the rare creatures.
local chapterItems = {}
local function ChapterItems(chapter)
  local items = chapterItems[chapter]
  if items then return items end
  items = {}
  local rare
  for _, page in ipairs(chapter.pages) do
    if page.rare and not rare then
      rare = true
      items[#items + 1] = "Rare"
    end
    items[#items + 1] = page
  end
  chapterItems[chapter] = items
  return items
end

local function IsFound(name) return ns.Lower(name):find(query, 1, true) ~= nil end

-- Whether a filled-in page is the one searched for: by its title, or by the
-- name of a kind met on it, which is in the client's own language. Then the
-- kind's NPC ID is the second value, so the page can show it.
local function Matches(page)
  if IsFound(page.title) then return true end
  for _, met in ipairs(ns.Log.Kinds(scope, page)) do
    if met.name and IsFound(met.name) then return true, met.npcID end
  end
  return false
end

-- What a search finds: the chapters and the filled-in pages with the text in
-- their name. A locked page is never found, as that would give its name away.
local function SearchItems()
  if results then return results end
  results = { found = 0, kinds = {} } -- kinds[page]: the kind it was found by
  if query == "" then return results end
  local function Add(heading, list, Found)
    local first = true
    for _, item in ipairs(list) do
      if Found(item) then
        if first then results[#results + 1] = heading end
        first = false
        results[#results + 1] = item
        results.found = results.found + 1
      end
    end
  end
  Add("Chapters", ns.Pages.chapters, function(chapter) return IsFound(chapter.title) end)
  Add("Creatures", ns.Pages.list, function(page)
    if not ns.Log.Entry(scope, page) then return false end
    local found, npcID = Matches(page)
    results.kinds[page] = npcID
    return found
  end)
  return results
end

-- What the left page lists: headings, and pages or chapters, or both.
local function Items()
  if mode == "search" then return SearchItems() end
  if mode == "contents" then return ContentsItems() end
  return ChapterItems(ns.Pages.list[selected].chapter)
end

local function SetColor(text, color) text:SetTextColor(color[1], color[2], color[3]) end

local function OfTotal(chapter) return ("%d of %d"):format(ns.Log.Count(scope, chapter)) end

local function FillRow(row, item)
  local heading = type(item) == "string"
  local isChapter = not heading and item.pages ~= nil
  local page = ns.Pages.list[selected]
  row.item = item
  row.number:SetText("")
  row.count:SetText("")
  SetColor(row.label, INK)
  if heading then
    row.label:SetText(item)
  elseif isChapter then
    row.label:SetText(item.title)
    row.count:SetText(OfTotal(item))
  elseif mode == "search" then
    row.label:SetText(item.title)
    row.count:SetText(item.chapter.title)
  else
    local found = ns.Log.Entry(scope, item) ~= nil
    row.number:SetText(tostring(item.index - item.chapter.first + 1))
    row.label:SetText(found and item.title or "???")
    if not found then SetColor(row.label, FADED) end
  end
  -- Names stand after the number; only a chapter's list has them. A long name
  -- ends before the words on the right.
  local indent = INDENT + (heading and 0 or mode == "chapter" and 30 or 12)
  row.label:SetPoint("LEFT", indent, 0)
  row.label:SetWidth(LEFT_W - indent - INDENT - 6 - math.ceil(row.count:GetStringWidth() or 0))
  row:EnableMouse(not heading)
  if item == page or item == page.chapter and mode ~= "search" then row.mark:Show() else row.mark:Hide() end
  row:Show()
end

local function RefreshList()
  local items, chapter = Items(), ns.Pages.list[selected].chapter
  offset = math.max(0, math.min(offset, #items - ROWS))
  for i, row in ipairs(frame.rows) do
    local item = items[offset + i]
    if item then FillRow(row, item) else row:Hide() end
  end
  local searching = mode == "search"
  frame.heading:SetLabel(mode == "contents" and "Contents" or chapter.title)
  frame.heading:SetShown(not searching)
  frame.searchBox:SetShown(searching)
  frame.contents:SetLabel(mode == "contents" and "Back" or "Contents")
  frame.search:SetLabel(searching and "Back" or "Search")
  if searching then
    frame.count:SetText(query ~= "" and ("%d found"):format(items.found) or "")
    frame.nothing:SetText(query == "" and "Write the name of a zone or dungeon, or of a creature in this journal."
      or items.found == 0 and "Nothing found. A creature that is not in this journal yet cannot be found." or "")
  else
    frame.count:SetText(OfTotal(mode == "chapter" and chapter or nil))
    frame.nothing:SetText("")
  end
  -- A list too long for the page says so, and the word turns it.
  if #items > ROWS then
    frame.more:SetLabel(offset < #items - ROWS and "More" or "To the top")
    frame.more:Show()
  else
    frame.more:Hide()
  end
end

-- The kinds met on the page on show, and the place of the one on show.
local function KindsOnShow()
  local kinds = ns.Log.Kinds(scope, ns.Pages.list[selected])
  for i, met in ipairs(kinds) do
    if met.npcID == kind then return kinds, i end
  end
  return kinds, 1
end

local function RefreshPage()
  local page = ns.Pages.list[selected]
  local entry = ns.Log.Entry(scope, page)
  -- A boss fight has no kinds: the name saved for it is the fight's, not a
  -- creature's. Nor has a page whose creature has moved to another one.
  local kinds, place = KindsOnShow()
  local met = kinds[place]
  frame.pageTitle:SetText(entry and page.title or "???")
  if entry then
    local other = met and (#kinds > 1 or met.name ~= page.title) and met.name
    frame.kind:SetText(other and (place == 1 and "First met: " or "Also met: ") .. other or "")
    frame.logged:SetText(LoggedLine(met or entry))
  else
    frame.kind:SetText(page.tale and "A great foe. Beat it, and there is more to read here." or "")
    local account = scope == "account"
    if page.encounter then
      frame.logged:SetText(account and "Not yet beaten. Win the fight to fill in this page."
        or "Not yet beaten by this character. Win the fight.")
    else
      frame.logged:SetText(account and "Not yet met. Target one alive to fill in this page."
        or "Not yet met by this character. Target one alive.")
    end
  end
  frame.zone:SetText(page.chapter.title .. (page.rare and ", rare" or "")
    .. (met and page.kinds > 1 and (", %d of %d kinds met"):format(#kinds, page.kinds) or ""))
  frame.kind:SetWidth(#kinds > 1 and RIGHT_W - 56 or RIGHT_W) -- clear of the arrows
  frame.kindBefore:SetShown(#kinds > 1)
  frame.kindAfter:SetShown(#kinds > 1)
  frame.hint:SetText(page.hint)
  frame.note:SetText(page.note)
  frame.tale:SetText(entry and page.tale or "")
  ShowModel(page, met and met.npcID or entry and entry.npcID)
end

local function RefreshTabs()
  for _, tab in ipairs(frame.tabs) do
    tab:SetLabel(tab.text) -- sized again: hidden text may have had no width yet
    tab.open = tab.scope == scope
    SetColor(tab.label, tab.open and INK or FADED)
    if tab.open then tab.line:Show() else tab.line:Hide() end
  end
end

local function Refresh()
  results = nil
  RefreshTabs()
  RefreshList()
  RefreshPage()
end

-- Scrolls the list to the selected page, or on the contents page its chapter.
local function ScrollToSelected()
  local page, items = ns.Pages.list[selected], Items()
  for i, item in ipairs(items) do
    if item == page or item == page.chapter then
      local top = type(items[i - 1]) == "string" and i - 1 or i -- with the heading above it
      offset = math.max(i - ROWS, math.min(offset, top - 1))
      return
    end
  end
end

-- Changes what the left page lists. The search box must not keep the keyboard
-- once it is gone.
local function SetMode(newMode)
  mode = newMode
  if frame and mode ~= "search" then frame.searchBox:ClearFocus() end
end

-- Picks a page: the first kind met on it shows.
local function Pick(index)
  selected = math.max(1, math.min(index, #ns.Pages.list))
  kind = nil
  lastRead[ns.Pages.list[selected].chapter] = selected
end

-- Goes to a page and its chapter without showing them yet.
local function GoTo(index)
  Pick(index)
  SetMode("chapter")
  ScrollToSelected()
end

-- Turns to a page by its place in the journal, and shows its chapter.
function Journal.Select(index)
  GoTo(index)
  if frame and frame:IsShown() then Refresh() end
end

-- Opens a chapter where it was left, or at its first page.
local function GoToChapter(chapter) GoTo(lastRead[chapter] or chapter.first) end

-- Turns the left page to the contents, or back to the chapter.
function Journal.ShowContents(show)
  SetMode(show and "contents" or "chapter")
  ScrollToSelected()
  if frame and frame:IsShown() then RefreshList() end
end

-- Turns the left page to the search, ready to type in, or back to the chapter.
-- The last search is still there, and typing replaces it.
local function ShowSearch(show)
  if not show then return Journal.ShowContents(false) end
  SetMode("search")
  offset, results = 0, nil
  RefreshList()
  frame.searchBox:SetFocus()
  frame.searchBox:HighlightText()
end

-- Turns to the kind so many places on, of those met on the page.
local function TurnKind(step)
  local kinds, place = KindsOnShow()
  if #kinds == 0 then return end
  kind = kinds[(place - 1 + step) % #kinds + 1].npcID
  RefreshPage()
end

-- Shows the account's journal or the character's, at the same page.
function Journal.ShowTab(newScope)
  scope, kind = newScope, nil
  if frame and frame:IsShown() then Refresh() end
end

-- The chapter of the dungeon or zone the player is in, or nil. A dungeon is
-- known by its instance ID, as it has no map. A cave or a town may have a map
-- of its own, so the maps around it are looked at as well.
function Journal.PlayerChapter()
  local instanceID = ns.Log.InstanceID()
  if instanceID and ns.Pages.byInstance[instanceID] then return ns.Pages.byInstance[instanceID] end
  local mapID = ns.Probe.Read(C_Map and C_Map.GetBestMapForUnit, "player")
  for _ = 1, 5 do
    if type(mapID) ~= "number" then return nil end
    if ns.Pages.byMap[mapID] then return ns.Pages.byMap[mapID] end
    mapID = ns.Probe.MapField(mapID, "parentMapID")
  end
end

-- The journal opens at the page filled in since it was last open, or at the
-- chapter of the zone the player is in, or else where it was left.
-- The window also shows again when the whole interface was hidden for a while:
-- then it stays as it was.
local function OnShow()
  if not opening then return Refresh() end
  opening = false
  local chapter = not newPage and Journal.PlayerChapter()
  newPage = false
  SetMode("chapter")
  if chapter and chapter ~= ns.Pages.list[selected].chapter then GoToChapter(chapter) end
  ScrollToSelected()
  Refresh()
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------

-- Dark ink on paper: the game's own font objects (they know every alphabet),
-- without their bright color and shadow.
local function Ink(parent, font, color)
  local text = parent:CreateFontString(nil, "OVERLAY", font)
  SetColor(text, color)
  text:SetShadowColor(0, 0, 0, 0)
  return text
end

-- One of the journal's own images, a white one in the color and strength given.
local function Art(parent, layer, name, color, alpha)
  local texture = parent:CreateTexture(nil, layer)
  texture:SetTexture(ART .. name)
  if color then texture:SetVertexColor(color[1], color[2], color[3], alpha) end
  return texture
end

-- A thin line that fades out at both ends.
local function Rule(parent, x, y, width)
  local line = Art(parent, "ARTWORK", "Fade", INK, 0.6)
  line:SetSize(width, 1)
  line:SetPoint("TOPLEFT", x, -y)
end

-- Words on the page that can be clicked. They darken under the cursor.
local function WordButton(parent, font, text, onClick)
  local button = CreateFrame("Button", nil, parent)
  button.label = Ink(button, font, FADED)
  button.label:SetPoint("CENTER", 0, 0)
  function button:SetLabel(label)
    self.label:SetText(label)
    self:SetSize(math.max(self.label:GetStringWidth() or 0, 30) + 8, 22)
  end
  button:SetLabel(text)
  button:SetScript("OnEnter", function(self) SetColor(self.label, INK) end)
  button:SetScript("OnLeave", function(self) SetColor(self.label, self.open and INK or FADED) end)
  button:SetScript("OnClick", function(self)
    PageTurn()
    onClick(self)
  end)
  return button
end

-- A page found by a search shows beside the list of what was found.
local function OnRowClick(self)
  PageTurn()
  if self.item.pages then
    GoToChapter(self.item)
  elseif mode == "search" then
    frame.searchBox:ClearFocus()
    Pick(self.item.index)
    kind = SearchItems().kinds[self.item]
  else
    GoTo(self.item.index)
  end
  Refresh()
end

local function CreateRow(parent, i)
  local row = CreateFrame("Button", nil, parent)
  row:SetSize(LEFT_W, ROW_H)
  row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
  row.mark = Art(row, "BACKGROUND", "Fade", INK, 0.2)
  row.mark:SetAllPoints(row)
  Art(row, "HIGHLIGHT", "Fade", INK, 0.1):SetAllPoints(row)
  row.number = Ink(row, "GameFontNormal", FADED)
  row.number:SetPoint("LEFT", INDENT, 0)
  row.count = Ink(row, "GameFontNormalSmall", FADED)
  row.count:SetPoint("RIGHT", -INDENT, 0)
  row.label = Ink(row, "GameFontNormal", INK)
  row.label:SetJustifyH("LEFT")
  row.label:SetWordWrap(false)
  row:SetScript("OnClick", OnRowClick)
  return row
end

local TABS = { { scope = "character", text = "This character" }, { scope = "account", text = "Account" } }

local function CreateTabs(f)
  f.tabs = {}
  for i, info in ipairs(TABS) do
    local tab = WordButton(f, "GameFontNormal", info.text, function(self)
      ns.db.tab = self.scope -- the one to open next time
      Journal.ShowTab(self.scope)
    end)
    if i == 1 then
      tab:SetPoint("TOPLEFT", LEFT_X + INDENT - 4, -54)
    else
      tab:SetPoint("LEFT", f.tabs[i - 1], "RIGHT", 12, 0)
    end
    tab.scope, tab.text = info.scope, info.text
    tab.line = tab:CreateTexture(nil, "ARTWORK")
    tab.line:SetColorTexture(INK[1], INK[2], INK[3], 1)
    tab.line:SetPoint("TOPLEFT", tab.label, "BOTTOMLEFT", 0, -2)
    tab.line:SetPoint("TOPRIGHT", tab.label, "BOTTOMRIGHT", 0, -2)
    tab.line:SetHeight(1)
    f.tabs[i] = tab
  end
end

-- Where the chapter's name stands otherwise. The text typed is only compared
-- with names, never run or sent anywhere.
local function CreateSearch(f)
  f.search = WordButton(f, "GameFontNormalSmall", "Search", function() ShowSearch(mode ~= "search") end)
  f.search:SetPoint("RIGHT", f.contents, "LEFT", -2, 0)
  local box = CreateFrame("EditBox", nil, f)
  box:SetAutoFocus(false)
  box:SetFontObject("GameFontNormalLarge")
  SetColor(box, INK)
  box:SetShadowColor(0, 0, 0, 0)
  box:SetMaxLetters(40)
  box:SetSize(LEFT_W - 2 * INDENT - 70, 24)
  box:SetPoint("LEFT", f, "TOPLEFT", LEFT_X + INDENT, -107)
  box:SetScript("OnTextChanged", function(self)
    local text = ns.Lower(self:GetText() or ""):match("^%s*(.-)%s*$")
    if text == query then return end
    query, results, offset = text, nil, 0
    if mode == "search" then RefreshList() end
  end)
  box:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
  box:SetScript("OnEscapePressed", box.ClearFocus)
  box:SetScript("OnEnterPressed", box.ClearFocus)
  Art(box, "BACKGROUND", "Fade", INK, 0.12):SetAllPoints(box) -- where to click to type again
  box:Hide()
  f.searchBox = box
  f.nothing = Ink(f, "GameFontNormal", FADED)
  f.nothing:SetPoint("TOPLEFT", LEFT_X + INDENT, -LIST_TOP - 10)
  f.nothing:SetWidth(LEFT_W - 2 * INDENT)
  f.nothing:SetJustifyH("LEFT")
end

local function CreateLeftPage(f)
  CreateTabs(f)
  local function Turn() Journal.ShowContents(mode ~= "contents") end
  f.contents = WordButton(f, "GameFontNormalSmall", "Contents", Turn)
  f.contents:SetPoint("TOPRIGHT", f, "TOPLEFT", LEFT_X + LEFT_W - INDENT + 4, -54)
  CreateSearch(f)
  f.heading = WordButton(f, "GameFontNormalHuge", "", Turn)
  f.heading.open = true -- always in full ink
  SetColor(f.heading.label, INK)
  f.heading:SetPoint("LEFT", f, "TOPLEFT", LEFT_X + INDENT - 4, -107)
  f.count = Ink(f, "GameFontNormalSmall", FADED)
  f.count:SetPoint("RIGHT", f, "TOPLEFT", LEFT_X + LEFT_W - INDENT, -108)
  Rule(f, LEFT_X, LIST_TOP - 4, LEFT_W)

  local list = CreateFrame("Frame", nil, f)
  list:SetPoint("TOPLEFT", LEFT_X, -LIST_TOP)
  list:SetSize(LEFT_W, ROWS * ROW_H)
  f.rows = {}
  for i = 1, ROWS do f.rows[i] = CreateRow(list, i) end
  list:EnableMouseWheel(true)
  list:SetScript("OnMouseWheel", function(_, delta)
    offset = offset - delta * 3
    RefreshList()
  end)
  f.list = list
  -- One row stays in view, to read on from; after the end comes the top.
  f.more = WordButton(f, "GameFontNormal", "More", function()
    offset = offset < #Items() - ROWS and offset + ROWS - 1 or 0
    RefreshList()
  end)
  f.more:SetPoint("RIGHT", f, "TOPLEFT", LEFT_X + LEFT_W - INDENT + 4, -489)
end

local function CreateModel(parent)
  local ok, model = pcall(CreateFrame, "PlayerModel", nil, parent)
  if not ok or not model then return nil end
  model:SetAllPoints(parent)
  model:Hide()
  Call(model, "SetScript", "OnModelLoaded", OnModelLoaded)
  return model
end

local function CreateModelBox(f)
  local box = CreateFrame("Frame", nil, f)
  box:SetSize(RIGHT_W, MODEL_H)
  box:SetPoint("TOPLEFT", RIGHT_X, -MODEL_TOP)
  f.box = box
  f.icon = box:CreateTexture(nil, "ARTWORK")
  f.icon:SetSize(96, 96)
  f.icon:SetPoint("CENTER", 0, 0)
  f.mark = box:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
  f.mark:SetPoint("CENTER", f.icon, "CENTER", 0, 0)
  f.mark:SetText("?")
  f.model = { ready = false, called = false, tries = 0, waited = 0, facing = 0, zoom = 0, loaded = {} }
  f.lit, f.dark = CreateModel(box), CreateModel(box)
  ns.Model.EnableTurning(box, function(delta)
    f.model.facing = f.model.facing + delta
    Pose()
  end)
  box:EnableMouseWheel(true)
  box:SetScript("OnMouseWheel", function(_, delta)
    f.model.zoom = math.max(ZOOM_OUT, math.min(ZOOM_IN, f.model.zoom + delta))
    Pose()
  end)
  -- How to handle the creature, only while the cursor is on it and it has a
  -- model to handle.
  f.help = Ink(f, "GameFontNormalSmall", FADED)
  f.help:SetPoint("LEFT", f, "TOPLEFT", RIGHT_X + INDENT, -489)
  f.help:SetText("Drag to turn it, scroll to zoom.")
  f.help:Hide()
  box:SetScript("OnEnter", function() if f.model.shown then f.help:Show() end end)
  box:SetScript("OnLeave", function() f.help:Hide() end)
end

local function CreateRightPage(f)
  -- Text centered on the page, its top y below the window's.
  local function Line(font, color, y)
    local text = Ink(f, font, color)
    text:SetPoint("TOP", f, "TOPLEFT", RIGHT_X + RIGHT_W / 2, -y)
    text:SetWidth(RIGHT_W)
    return text
  end
  f.zone = Line("GameFontNormalSmall", FADED, 59)
  f.zone:SetWordWrap(false)
  f.pageTitle = Line("GameFontNormalHuge", INK, 76)
  f.pageTitle:SetWordWrap(false)
  CreateModelBox(f)
  f.kind = Line("GameFontNormalSmall", FADED, 332)
  f.kind:SetWordWrap(false)
  -- At the ends of that line, when more than one kind was met.
  f.kindBefore = WordButton(f, "GameFontNormalLarge", "<", function() TurnKind(-1) end)
  f.kindBefore:SetPoint("LEFT", f, "TOPLEFT", RIGHT_X - 14, -338)
  f.kindAfter = WordButton(f, "GameFontNormalLarge", ">", function() TurnKind(1) end)
  f.kindAfter:SetPoint("RIGHT", f, "TOPLEFT", RIGHT_X + RIGHT_W + 14, -338)
  f.logged = Line("GameFontNormal", FADED, 346)
  f.logged:SetWordWrap(false)
  Rule(f, RIGHT_X, 367, RIGHT_W)
  f.hint = Line("GameFontNormal", INK, 377)
  f.note = Ink(f, "GameFontNormal", FADED)
  f.note:SetPoint("TOP", f.hint, "BOTTOM", 0, -10)
  f.note:SetWidth(RIGHT_W)
  f.tale = Ink(f, "GameFontNormal", INK)
  f.tale:SetPoint("TOP", f.note, "BOTTOM", 0, -10)
  f.tale:SetWidth(RIGHT_W)
end

-- The size in percent, from the smallest to the largest allowed.
Journal.MIN_SIZE, Journal.MAX_SIZE = 60, 130

-- The size in percent, a whole number. A damaged one is reset; "not (a and b)"
-- also catches NaN.
function Journal.Size()
  local db = ns.db
  if not (db.windowSize >= Journal.MIN_SIZE and db.windowSize <= Journal.MAX_SIZE) then
    db.windowSize = ns.DEFAULTS.windowSize
  end
  return math.floor(db.windowSize)
end

-- Puts the window where the player left it, in the size chosen. A damaged
-- place is reset.
local function Place(f)
  local db, defaults = ns.db, ns.DEFAULTS
  if not (math.abs(db.windowX) < 10000 and math.abs(db.windowY) < 10000) then
    db.windowX, db.windowY = defaults.windowX, defaults.windowY
  end
  local scale = Journal.Size() / 100
  f:SetScale(scale)
  f:ClearAllPoints()
  -- The place is saved in the screen's units, and SetPoint takes the window's.
  f:SetPoint("CENTER", UIParent, "CENTER", db.windowX / scale, db.windowY / scale)
end

-- Keeps the place where the window was dropped. The game's own memory of it is
-- turned off, so the two cannot disagree.
local function OnDropped(f)
  f:StopMovingOrSizing()
  if f.SetUserPlaced then f:SetUserPlaced(false) end
  local x, y = f:GetCenter()
  local middleX, middleY = UIParent:GetCenter()
  if not x or not y or not middleX or not middleY then return end
  local scale = f:GetScale()
  ns.db.windowX = math.floor(x * scale - middleX + 0.5)
  ns.db.windowY = math.floor(y * scale - middleY + 0.5)
  Place(f)
end

-- Sets the size in percent, kept within what is allowed, and returns it.
function Journal.SetSize(percent)
  ns.db.windowSize = math.max(Journal.MIN_SIZE, math.min(Journal.MAX_SIZE, math.floor(percent + 0.5)))
  if frame then Place(frame) end
  return ns.db.windowSize
end

-- Back to the normal size, in the middle of the screen.
function Journal.ResetWindow()
  local db, defaults = ns.db, ns.DEFAULTS
  db.windowX, db.windowY, db.windowSize = defaults.windowX, defaults.windowY, defaults.windowSize
  if frame then Place(frame) end
end

local function CreateWindow()
  local f = CreateFrame("Frame", FRAME_NAME, UIParent)
  f:SetSize(WIDTH, HEIGHT)
  f:SetFrameStrata("HIGH")
  f:SetToplevel(true)
  for i, name in ipairs({ "BookLeft", "BookRight" }) do
    local half = Art(f, "BACKGROUND", name)
    half:SetSize(WIDTH / 2, HEIGHT)
    half:SetPoint("TOPLEFT", (i - 1) * WIDTH / 2, 0)
  end
  f:EnableMouse(true)
  f:SetMovable(true)
  f:SetClampedToScreen(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", OnDropped)
  if f.SetDontSavePosition then f:SetDontSavePosition(true) end
  Place(f)
  f:Hide()

  f.close = CreateFrame("Button", nil, f)
  f.close:SetSize(24, 24)
  f.close:SetPoint("CENTER", f, "TOPRIGHT", -28, -22)
  local cross = Art(f.close, "ARTWORK", "Close", BRASS, 0.9)
  cross:SetSize(16, 16)
  cross:SetPoint("CENTER", 0, 0)
  local bright = Art(f.close, "HIGHLIGHT", "Close", { 1, 0.9, 0.7 }, 1)
  bright:SetSize(16, 16)
  bright:SetPoint("CENTER", 0, 0)
  f.close:SetScript("OnClick", function() f:Hide() end)

  CreateLeftPage(f)
  CreateRightPage(f)

  -- Past the last page comes the first, and the other way round.
  local function Turn(label, step)
    return WordButton(f, "GameFontNormal", label, function()
      Journal.Select((selected - 1 + step) % #ns.Pages.list + 1)
    end)
  end
  f.previous = Turn("Previous", -1)
  f.previous:SetPoint("LEFT", f, "TOPLEFT", LEFT_X + INDENT - 4, -489)
  f.next = Turn("Next", 1)
  f.next:SetPoint("RIGHT", f, "TOPLEFT", RIGHT_X + RIGHT_W - INDENT + 4, -489)

  f:SetScript("OnUpdate", function(_, elapsed)
    UpdateModel(elapsed)
  end)
  f:SetScript("OnHide", function()
    f.help:Hide()
    f.searchBox:ClearFocus()
  end)
  -- A hidden model may drop its creature, so the page is filled on each show.
  f:SetScript("OnShow", function() ns.Try(OnShow) end)
  -- Last, so a window that failed halfway is not listed twice when the next
  -- /fj makes it again.
  tinsert(UISpecialFrames, FRAME_NAME)
  return f
end

-- Opens the journal, or closes it when it is open.
function Journal.Toggle()
  frame = frame or CreateWindow()
  opening = not frame:IsShown()
  if opening then
    ns.Notice.Hide()
    frame:Show()
  else
    frame:Hide()
  end
end

-- Whether the journal is open on the screen.
function Journal.IsOpen()
  return frame ~= nil and frame:IsShown()
end

-- A page was filled in just now: it is the one to read next. `new` says in
-- which journals; if it is not new in the one on show, the other one opens.
function Journal.OnNewPage(page, new)
  PageTurn()
  if not new[scope] then scope = new.account and "account" or "character" end
  newPage = not Journal.IsOpen()
  Journal.Select(page.index)
end

-- Another kind was met just now on a page that was filled in before. The open
-- journal shows it only if it is open at that page: the player may be reading.
function Journal.OnNewKind(page, npcID)
  results = nil
  if not Journal.IsOpen() then return end
  if ns.Pages.list[selected] == page then
    if ns.Log.Kind(scope, page, npcID) then kind = npcID end
    RefreshPage()
  end
  if mode == "search" then RefreshList() end
end

-- The journal that was open last time opens first.
ns.OnEvent("PLAYER_LOGIN", function()
  if not ns.db then return end
  for _, info in ipairs(TABS) do
    if info.scope == ns.db.tab then scope = info.scope end
  end
end)

ns.AddCommand("size", "/fj size [60 to 130] - the journal's size in percent; without a number, back to normal and to the middle of the screen",
  function(rest)
    if rest == "" then
      Journal.ResetWindow()
      ns.Print("the journal has its normal size and place again.")
      return
    end
    local percent = rest:match("^(%d%d?%d?)%%?$")
    if not percent then
      ns.Print(("the size is a number from %d to %d, not %s."):format(Journal.MIN_SIZE, Journal.MAX_SIZE, ns.Quote(rest)))
      return
    end
    ns.Print(("the journal's size is %d percent."):format(Journal.SetSize(tonumber(percent))))
  end)
