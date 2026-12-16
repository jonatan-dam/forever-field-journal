-- /fj check: does every creature in the journal have a 3D model, and do the
-- creatures that share a page look alike? For testing. It asks the client for
-- the models one after another and saves what came back in
-- ForeverFieldJournalDB.check, to be read outside the game.
--
-- The client asks the server about a creature the player has not met, and does
-- not show the model when the answer comes: it has to be asked again (Questie
-- and SilverDragon do). Both take the model's file ID as the sign that it is
-- there, because the display ID may still be the creature before's.
--
-- Two creatures with the same file have the same shape, though their colors
-- may differ. With the same display they look the same.
--
-- Display only: plain frames and PlayerModels, nothing secure, nothing that
-- touches action bars. The models are a few pixels wide, so the check gives no
-- creature away. Every model call runs under pcall.
local _, ns = ...

local Check = {}
ns.Check = Check

local SLOTS = 8 -- models loading side by side
local MODEL_SIZE = 4
-- Seconds from a model's arrival to reading it. It also keeps the questions to
-- the server to some 30 a second.
local SETTLE = 0.25
-- A creature that does not come is asked for again this often, and once more
-- after all the others, when the server has had time to answer.
local RETRY_SECONDS, MAX_TRIES = 0.5, 8

local Call = ns.Model.Call
local frame
local run -- the check going on: { name, chapters, queue, next, total, finished }

-- A whole number the model reports, 0 for none, or "SECRET" if it is hidden.
local function ReadID(model, method)
  local ok, id = pcall(model[method], model)
  if not ok then return 0 end
  if not ns.Readable(id) then return "SECRET" end
  return type(id) == "number" and id or 0
end

-- The saved results: { time, creatures = { [npcID] = entry }, uncleared }.
-- An entry has the model's `file` and `display` and how many `tries` it took;
-- without a file the model never came, and `error` says why if the client did.
-- `uncleared` counts the times a model kept its file when it was cleared: the
-- results cannot be trusted then.
local function Results()
  local saved = ns.db.check
  if type(saved) ~= "table" or type(saved.creatures) ~= "table" then
    saved = { creatures = {}, uncleared = 0 }
    ns.db.check = saved
  end
  if type(saved.uncleared) ~= "number" then saved.uncleared = 0 end
  return saved
end

-- How the pages of some chapters came out: creatures checked, creatures
-- without a model, and pages whose creatures have different model files.
function Check.Summary(chapters)
  local creatures = Results().creatures
  local checked, missing, mixed = 0, 0, 0
  for _, chapter in ipairs(chapters) do
    for _, page in ipairs(chapter.pages) do
      local first, differ
      for _, npcID in ipairs(page.npcs) do
        local entry = creatures[npcID]
        if type(entry) == "table" then
          checked = checked + 1
          if not entry.file then
            missing = missing + 1
          elseif not first then
            first = entry.file
          elseif entry.file ~= first then
            differ = true
          end
        end
      end
      if differ then mixed = mixed + 1 end
    end
  end
  return checked, missing, mixed
end

---------------------------------------------------------------------------
-- Loading the models
---------------------------------------------------------------------------

local function Ask(slot)
  slot.tries, slot.waited = slot.tries + 1, 0
  local result, err = Call(slot.model, "SetCreature", slot.job.npcID)
  if result ~= "ok" then slot.error = err or result end
end

-- Gives the slot the next creature in the queue, if there is one.
local function Start(slot)
  local job = run.queue[run.next]
  slot.job = job
  if not job then return end
  run.next = run.next + 1
  slot.tries, slot.settling, slot.error = 0, nil, nil
  Call(slot.model, "ClearModel")
  if ReadID(slot.model, "GetModelFileID") ~= 0 then
    local results = Results()
    results.uncleared = results.uncleared + 1
  end
  Ask(slot)
end

local function Finish(slot, entry)
  local job = slot.job
  entry.tries = slot.tries
  if not entry.file and not job.again then
    run.queue[#run.queue + 1] = { npcID = job.npcID, again = true }
  else
    Results().creatures[job.npcID] = entry
    run.finished = run.finished + 1
  end
  Start(slot)
end

local function Step(slot, elapsed)
  if not slot.job then return Start(slot) end -- another slot may have put one back
  local file = ReadID(slot.model, "GetModelFileID")
  if file ~= 0 then
    slot.settling = (slot.settling or 0) + elapsed
    if slot.settling >= SETTLE then
      Finish(slot, { file = file, display = ReadID(slot.model, "GetDisplayInfo") })
    end
    return
  end
  slot.settling = nil
  slot.waited = slot.waited + elapsed
  if slot.waited < RETRY_SECONDS then return end
  if slot.tries < MAX_TRIES then Ask(slot) else Finish(slot, { error = slot.error }) end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------

local function Stop()
  run = nil
  for _, slot in ipairs(frame.slots) do
    slot.job = nil
    Call(slot.model, "ClearModel")
  end
  frame:Hide()
end

local function Report(name, chapters)
  local checked, missing, mixed = Check.Summary(chapters)
  ns.Print(("%s: %d creatures checked, %d without a model, %d pages with different models. /reload saves it.")
    :format(name, checked, missing, mixed))
end

local function Update(elapsed)
  for _, slot in ipairs(frame.slots) do Step(slot, elapsed) end
  frame.text:SetText(("Checking %s: %d of %d creatures"):format(run.name, run.finished, run.total))
  if run.finished < run.total then return end
  local name, chapters = run.name, run.chapters
  Stop()
  Report(name, chapters)
end

-- Cancels the check. What it found so far is kept.
function Check.Cancel()
  if not run then return false end
  local name, chapters = run.name, run.chapters
  Stop()
  Report(name .. ", stopped early", chapters)
  return true
end

-- The window, or nil if the client cannot make a model that can be checked.
local function Create()
  local f = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
  f:Hide()
  f:SetSize(380, 54)
  f:SetPoint("TOP", UIParent, "TOP", 0, -60)
  f:SetFrameStrata("HIGH")
  if f.SetBackdrop then
    f:SetBackdrop({
      bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
      edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      tile = true, tileSize = 16, edgeSize = 12,
      insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    f:SetBackdropColor(0, 0, 0, 0.9)
  end
  f.slots = {}
  for i = 1, SLOTS do
    local ok, model = pcall(CreateFrame, "PlayerModel", nil, f)
    if not ok or not model or type(model.GetModelFileID) ~= "function" then return nil end
    model:SetSize(MODEL_SIZE, MODEL_SIZE)
    model:SetPoint("BOTTOMLEFT", 8 + (i - 1) * (MODEL_SIZE + 2), 8)
    f.slots[i] = { model = model }
  end
  f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  f.text:SetPoint("CENTER", -10, 0)
  f.close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  f.close:SetPoint("TOPRIGHT", -2, -2)
  f.close:SetScript("OnClick", function() ns.Try(Check.Cancel) end)
  f:SetScript("OnUpdate", function(_, elapsed)
    if not run then return end
    local ok, err = pcall(Update, elapsed)
    if ok then return end
    Stop()
    ns.ReportError(err)
  end)
  return f
end

-- Checks the creatures of some chapters. `name` is what to call them.
function Check.Start(name, chapters)
  frame = frame or Create()
  if not frame then
    ns.Print("this client cannot make a model that can be checked.")
    return
  end
  local queue = {}
  for _, chapter in ipairs(chapters) do
    for _, page in ipairs(chapter.pages) do
      for _, npcID in ipairs(page.npcs) do queue[#queue + 1] = { npcID = npcID } end
    end
  end
  local results = Results()
  results.time = time and time() or nil
  -- An older result must not pass for a new one if the check is stopped.
  for _, job in ipairs(queue) do results.creatures[job.npcID] = nil end
  run = { name = name, chapters = chapters, queue = queue, next = 1, total = #queue, finished = 0 }
  for _, slot in ipairs(frame.slots) do slot.job = nil end
  frame:Show()
  ns.Print(("checking the models of %d creatures of %s. /fj check stop ends it."):format(#queue, name))
end

---------------------------------------------------------------------------
-- The command
---------------------------------------------------------------------------

local function ChapterNamed(name)
  for _, chapter in ipairs(ns.Pages.chapters) do
    if chapter.title:lower() == name then return chapter end
  end
end

ns.AddCommand("check",
  "/fj check [zone, all, stop or clear] - test that the creatures of a zone have models (default: the zone you are in)",
  function(rest)
    local word = rest:lower()
    if word == "stop" then
      if not Check.Cancel() then ns.Print("no check is going on.") end
      return
    elseif word == "clear" then
      if run then Stop() end
      ns.db.check = nil
      ns.Print("the results of the checks are deleted.")
      return
    end
    if run then
      ns.Print("a check is going on already. /fj check stop ends it.")
      return
    end
    if word == "all" then
      Check.Start("every zone", ns.Pages.chapters)
      return
    end
    local chapter
    if word == "" then chapter = ns.Journal.PlayerChapter() else chapter = ChapterNamed(word) end
    if chapter then
      Check.Start(chapter.title, { chapter })
    elseif word == "" then
      ns.Print("the journal has no chapter for this zone. Name one, such as /fj check Dun Morogh, or /fj check all.")
    else
      ns.Print("the journal has no chapter called " .. ns.Quote(rest) .. ".")
    end
  end)
