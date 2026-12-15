-- The journal window (/fj): the list of pages on the left, the selected page
-- on the right, and a tab for each journal, the account's and the
-- character's. A locked page shows a black silhouette, the hint and the
-- note; a filled-in page shows the creature, its name, and when and where it
-- was logged.
--
-- Display only: plain frames and PlayerModels, nothing secure, nothing that
-- touches action bars. Every model call runs under pcall.
local _, ns = ...

local Journal = {}
ns.Journal = Journal

local FRAME_NAME = "ForeverFieldJournalFrame"
local WIDTH, HEIGHT = 700, 500
local LIST_W, ROW_H, TAB_H = 210, 24, 22
local TOP, BOTTOM, SIDE = 44, 48, 18
local MODEL_W, MODEL_H = 260, 210
local TEXT_W = WIDTH - 2 * SIDE - LIST_W - 10 - 40
local ROWS = math.floor((HEIGHT - TOP - BOTTOM) / ROW_H)
Journal.ROWS = ROWS

-- The client may not have the model of a creature the player has not met yet,
-- and asking again a little later can help (ForeverDungeonJournal does too).
local RETRY_SECONDS, MAX_TRIES = 2.5, 5

-- Zoom steps, one for each notch of the mouse wheel.
local ZOOM_IN, ZOOM_OUT = 10, -5

local INK, FADED = { 0.22, 0.13, 0.06 }, { 0.45, 0.34, 0.22 }
local PAPER, PAPER_DARK, PAPER_SHUT = { 0.87, 0.79, 0.62 }, { 0.78, 0.69, 0.51 }, { 0.58, 0.50, 0.36 }

local Call = ns.Model.Call
local frame
local scope = "account" -- the journal on show, one of Log.SCOPES
local selected = 1 -- index in Pages.list
local offset = 0   -- rows scrolled past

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

local function ShowModel(page, entry)
  local state = frame.model
  local model, other = frame.lit, frame.dark
  if not entry then model, other = other, model end

  frame.icon:SetTexture(ns.Model.FamilyIcon(page.family))
  local shade = entry and 1 or 0.2
  frame.icon:SetVertexColor(shade, shade, shade)
  frame.icon:Show()
  if entry then frame.mark:Hide() else frame.mark:Show() end

  if other then
    Call(other, "ClearModel")
    other:Hide()
  end
  state.shown, state.npcID = model, entry and entry.npcID or page.model
  state.ready, state.called, state.tries = false, false, 0
  state.facing, state.zoom = 0, 0
  if not model then return end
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

local function RefreshList()
  local list = ns.Pages.list
  offset = math.max(0, math.min(offset, #list - ROWS))
  for i, row in ipairs(frame.rows) do
    local index = offset + i
    local page = list[index]
    if page then
      local found = ns.Log.Entry(scope, page) ~= nil
      row.index = index
      row.label:SetText(("%d.  %s"):format(index, found and page.title or "???"))
      local color = found and INK or FADED
      row.label:SetTextColor(color[1], color[2], color[3])
      if index == selected then row.mark:Show() else row.mark:Hide() end
      row:Show()
    else
      row:Hide()
    end
  end
  frame.count:SetText(("Pages filled in: %d of %d"):format(ns.Log.Count(scope)))
end

local function RefreshPage()
  local page = ns.Pages.list[selected]
  local entry = ns.Log.Entry(scope, page)
  frame.pageTitle:SetText(entry and page.title or "???")
  if entry then
    frame.kind:SetText(entry.name and entry.name ~= page.title and "First met: " .. entry.name or "")
    frame.logged:SetText(LoggedLine(entry))
  else
    frame.kind:SetText("")
    frame.logged:SetText(scope == "account" and "Not yet met. Target one alive to fill in this page."
      or "Not yet met by this character. Target one alive.")
  end
  frame.zone:SetText(page.zone)
  frame.hint:SetText(page.hint)
  frame.note:SetText('"' .. page.note .. '"')
  ShowModel(page, entry)
end

local function RefreshTabs()
  for _, tab in ipairs(frame.tabs) do
    local color = tab.scope == scope and PAPER_DARK or PAPER_SHUT
    tab.paper:SetColorTexture(color[1], color[2], color[3], 1)
  end
end

local function Refresh()
  RefreshTabs()
  RefreshList()
  RefreshPage()
end

-- Selects a page by its place in the list, and scrolls the list to it.
function Journal.Select(index)
  selected = math.max(1, math.min(index, #ns.Pages.list))
  if selected <= offset then
    offset = selected - 1
  elseif selected > offset + ROWS then
    offset = selected - ROWS
  end
  if frame and frame:IsShown() then Refresh() end
end

-- Shows the account's journal or the character's, at the same page.
function Journal.ShowTab(newScope)
  scope = newScope
  if frame and frame:IsShown() then Refresh() end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------

-- Dark ink on paper: the game's own font objects (they know every alphabet),
-- without their bright color and shadow.
local function Ink(parent, font, color)
  local text = parent:CreateFontString(nil, "OVERLAY", font)
  text:SetTextColor(color[1], color[2], color[3])
  text:SetShadowColor(0, 0, 0, 0)
  return text
end

local function Paper(parent, color)
  local paper = CreateFrame("Frame", nil, parent)
  local texture = paper:CreateTexture(nil, "BACKGROUND")
  texture:SetAllPoints(paper)
  texture:SetColorTexture(color[1], color[2], color[3], 1)
  return paper
end

local function CreateRow(parent, i)
  local row = CreateFrame("Button", nil, parent)
  row:SetSize(LIST_W, ROW_H)
  row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
  row.mark = row:CreateTexture(nil, "ARTWORK")
  row.mark:SetAllPoints(row)
  row.mark:SetColorTexture(0.45, 0.27, 0.12, 0.28)
  local hover = row:CreateTexture(nil, "HIGHLIGHT")
  hover:SetAllPoints(row)
  hover:SetColorTexture(0.45, 0.27, 0.12, 0.15)
  row.label = Ink(row, "GameFontNormal", INK)
  row.label:SetPoint("LEFT", 10, 0)
  row.label:SetPoint("RIGHT", -6, 0)
  row.label:SetJustifyH("LEFT")
  row:SetScript("OnClick", function(self)
    PageTurn()
    Journal.Select(self.index)
  end)
  return row
end

-- The tabs stand on the list: the open one has the list's color.
local TABS = { { scope = "account", text = "Account" }, { scope = "character", text = "This character" } }

local function CreateTabs(f)
  local gap = 2
  local width = (LIST_W - gap * (#TABS - 1)) / #TABS
  f.tabs = {}
  for i, info in ipairs(TABS) do
    local tab = CreateFrame("Button", nil, f)
    tab:SetSize(width, TAB_H)
    tab:SetPoint("BOTTOMLEFT", f, "TOPLEFT", SIDE + (i - 1) * (width + gap), -TOP)
    tab.scope = info.scope
    tab.paper = tab:CreateTexture(nil, "BACKGROUND")
    tab.paper:SetAllPoints(tab)
    tab.label = Ink(tab, "GameFontNormalSmall", INK)
    tab.label:SetPoint("CENTER", 0, 0)
    tab.label:SetText(info.text)
    tab:SetScript("OnClick", function(self)
      PageTurn()
      Journal.ShowTab(self.scope)
    end)
    f.tabs[i] = tab
  end
end

local function CreateList(f)
  local pane = Paper(f, PAPER_DARK)
  pane:SetPoint("TOPLEFT", SIDE, -TOP)
  pane:SetPoint("BOTTOMLEFT", SIDE, BOTTOM)
  pane:SetWidth(LIST_W)
  f.rows = {}
  for i = 1, ROWS do f.rows[i] = CreateRow(pane, i) end
  pane:EnableMouseWheel(true)
  pane:SetScript("OnMouseWheel", function(_, delta)
    offset = offset - delta * 3
    RefreshList()
  end)
  f.list = pane
end

local function CreateModel(parent)
  local ok, model = pcall(CreateFrame, "PlayerModel", nil, parent)
  if not ok or not model then return nil end
  model:SetAllPoints(parent)
  model:Hide()
  Call(model, "SetScript", "OnModelLoaded", OnModelLoaded)
  return model
end

local function CreatePage(f)
  local pane = Paper(f, PAPER)
  pane:SetPoint("TOPLEFT", SIDE + LIST_W + 10, -TOP)
  pane:SetPoint("BOTTOMRIGHT", -SIDE, BOTTOM)

  f.pageTitle = Ink(pane, "GameFontNormalHuge", INK)
  f.pageTitle:SetPoint("TOP", 0, -14)
  f.zone = Ink(pane, "GameFontNormalSmall", FADED)
  f.zone:SetPoint("TOP", 0, -40)

  local box = CreateFrame("Frame", nil, pane)
  f.box = box
  box:SetSize(MODEL_W, MODEL_H)
  box:SetPoint("TOP", 0, -56)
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
  local help = Ink(pane, "GameFontNormalSmall", FADED)
  help:SetPoint("BOTTOM", 0, 8)
  help:SetText("Drag the creature to turn it, scroll to zoom.")

  f.kind = Ink(pane, "GameFontNormalSmall", FADED)
  f.kind:SetPoint("TOP", box, "BOTTOM", 0, -4)
  f.logged = Ink(pane, "GameFontNormal", INK)
  f.logged:SetPoint("TOP", box, "BOTTOM", 0, -20)
  f.hint = Ink(pane, "GameFontNormal", INK)
  f.hint:SetPoint("TOP", f.logged, "BOTTOM", 0, -12)
  f.hint:SetWidth(TEXT_W)
  f.note = Ink(pane, "GameFontNormal", FADED)
  f.note:SetPoint("TOP", f.hint, "BOTTOM", 0, -10)
  f.note:SetWidth(TEXT_W)
end

local function CreateWindow()
  local f = CreateFrame("Frame", FRAME_NAME, UIParent, "BackdropTemplate")
  f:SetSize(WIDTH, HEIGHT)
  f:SetPoint("CENTER")
  f:SetFrameStrata("HIGH")
  f:SetToplevel(true)
  if f.SetBackdrop then
    f:SetBackdrop({
      bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
      edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
      tile = true, tileSize = 32, edgeSize = 32,
      insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
  end
  f:EnableMouse(true)
  f:SetMovable(true)
  f:SetClampedToScreen(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  f:Hide()

  local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -6, -6)
  local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOP", 0, -18)
  title:SetText("Forever Field Journal")

  CreateTabs(f)
  CreateList(f)
  CreatePage(f)

  f.count = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.count:SetPoint("BOTTOMLEFT", SIDE + 6, 24)
  local function Turn(label, x, step)
    local button = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    button:SetSize(90, 22)
    button:SetPoint("BOTTOMRIGHT", x, 18)
    button:SetText(label)
    button:SetScript("OnClick", function()
      PageTurn()
      -- Past the last page comes the first, and the other way round.
      Journal.Select((selected - 1 + step) % #ns.Pages.list + 1)
    end)
    return button
  end
  f.next = Turn("Next", -SIDE, 1)
  f.previous = Turn("Previous", -SIDE - 94, -1)

  f:SetScript("OnUpdate", function(_, elapsed)
    UpdateModel(elapsed)
  end)
  -- A hidden model may drop its creature, so the page is filled on each show.
  f:SetScript("OnShow", function() ns.Try(Refresh) end)
  -- Last, so a window that failed halfway is not listed twice when the next
  -- /fj makes it again.
  tinsert(UISpecialFrames, FRAME_NAME)
  return f
end

-- Opens the journal, or closes it when it is open.
function Journal.Toggle()
  frame = frame or CreateWindow()
  if frame:IsShown() then frame:Hide() else frame:Show() end
end

-- A page was filled in just now: it is the one to read next. `new` says in
-- which journals; if it is not new in the one on show, the other one opens.
function Journal.OnNewPage(page, new)
  PageTurn()
  if not new[scope] then scope = new.account and "account" or "character" end
  for index, other in ipairs(ns.Pages.list) do
    if other == page then return Journal.Select(index) end
  end
end
