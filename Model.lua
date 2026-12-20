-- /fj model [npcID]: can a creature's 3D model be drawn as a black
-- silhouette in Forever? Black light does it for most. Fire, ghosts and other
-- parts that glow by themselves ignore the light, so this window shows the
-- same creature several ways side by side, and the player reports which
-- panels come out black:
--   1. normal lighting (the reference)
--   2. black light, as the journal does it
--   3. black light and black fog close to the camera
--   4. black light without particles and glow
--   5. the client's shadow effect
--   6. all of these together
--   7. the fallback that needs no model: a "?" over a dark creature icon
-- Each panel says which method it uses and whether the model has it. The
-- methods found and each call's result are saved in ForeverFieldJournalDB.model.
--
-- Display only: plain PlayerModel frames, nothing secure, nothing that
-- touches action bars. Every model call runs under pcall.
local _, ns = ...

local Model = {}
ns.Model = Model

local FRAME_NAME = "ForeverFieldJournalModelTest"
local PANEL_W, PANEL_H, GAP = 150, 230, 6
local MODEL_H = 160
local MAX_NPC_ID = ns.GUID.MAX_NPC_ID

-- The model methods whose presence is saved, so later versions know what
-- the client offers.
Model.METHODS = {
  "SetCreature", "SetDisplayInfo", "GetDisplayInfo", "SetUnit", "ClearModel",
  "SetLight", "GetLight", "SetFogColor", "SetFogNear", "SetFogFar", "ClearFog",
  "SetFacing", "GetFacing", "SetRotation", "SetPosition", "SetModelScale", "SetCamDistanceScale",
  "SetPortraitZoom", "RefreshCamera", "SetKeepModelOnHide", "SetModelAlpha",
  "SetParticlesEnabled", "SetGlow", "SetShadowEffect", "SetDesaturation", "SetGradientMask",
}

-- Icons for the fallback panel, by the English family name the probe saved.
-- Other names (and other languages) get the generic beast icon.
local FAMILY_ICONS = {
  Wolf = "Ability_Hunter_Pet_Wolf", Bear = "Ability_Hunter_Pet_Bear", Cat = "Ability_Hunter_Pet_Cat",
  Boar = "Ability_Hunter_Pet_Boar", Spider = "Ability_Hunter_Pet_Spider", Raptor = "Ability_Hunter_Pet_Raptor",
  Crab = "Ability_Hunter_Pet_Crab", Crocolisk = "Ability_Hunter_Pet_Crocolisk",
  Gorilla = "Ability_Hunter_Pet_Gorilla", Hyena = "Ability_Hunter_Pet_Hyena", Owl = "Ability_Hunter_Pet_Owl",
  Bat = "Ability_Hunter_Pet_Bat", Scorpid = "Ability_Hunter_Pet_Scorpid", Turtle = "Ability_Hunter_Pet_Turtle",
  Tallstrider = "Ability_Hunter_Pet_TallStrider", ["Carrion Bird"] = "Ability_Hunter_Pet_Vulture",
  ["Wind Serpent"] = "Ability_Hunter_Pet_WindSerpent",
}
local GENERIC_ICON = "Ability_Hunter_BeastTaming"

-- The icon path for an English family name, or the generic one.
function Model.FamilyIcon(family)
  return "Interface\\Icons\\" .. (family and FAMILY_ICONS[family] or GENERIC_ICON)
end

---------------------------------------------------------------------------
-- Calling model methods safely
---------------------------------------------------------------------------

-- Whether the model has the method.
local function Has(model, method)
  return model ~= nil and type(model[method]) == "function"
end

-- Calls model:method(...) under pcall. Returns "ok", "missing" or "error",
-- and the error text when it is plain.
local function Call(model, method, ...)
  if not Has(model, method) then return "missing" end
  local ok, err = pcall(model[method], model, ...)
  if ok then return "ok" end
  return "error", ns.IsPlainText(tostring(err)) and tostring(err):sub(1, 200) or nil
end
Model.Call = Call

local function Black()
  if type(CreateColor) == "function" then
    local ok, color = pcall(CreateColor, 0, 0, 0, 1)
    if ok and color then return color end
  end
  return { r = 0, g = 0, b = 0, a = 1 }
end

local function Point(x, y, z)
  if type(CreateVector3D) == "function" then
    local ok, point = pcall(CreateVector3D, x, y, z)
    if ok and point then return point end
  end
  return { x = x, y = y, z = z }
end

-- Turns a model into a black silhouette: the way that works in Forever.
-- Returns what Call returns. The journal uses it too, on every frame, so the
-- light is made once.
local noLight
function Model.Darken(model)
  noLight = noLight or {
    omnidirectional = false,
    point = Point(0, 0, -1),
    ambientIntensity = 0,
    ambientColor = Black(),
    diffuseIntensity = 0,
    diffuseColor = Black(),
  }
  return Call(model, "SetLight", true, noLight)
end

-- The ways to darken a model. Each returns the calls it made and their results.
local DARKEN = {}

function DARKEN.lightTable(model)
  return { SetLight = { Model.Darken(model) } }
end

-- Near is not 0, in case the client takes that for no fog.
function DARKEN.fog(model)
  return {
    SetLight = { Model.Darken(model) },
    SetFogColor = { Call(model, "SetFogColor", 0, 0, 0) },
    SetFogNear = { Call(model, "SetFogNear", 0.01) },
    SetFogFar = { Call(model, "SetFogFar", 0.1) },
  }
end

function DARKEN.noEffects(model)
  return {
    SetLight = { Model.Darken(model) },
    SetParticlesEnabled = { Call(model, "SetParticlesEnabled", false) },
    SetGlow = { Call(model, "SetGlow", 0) },
  }
end

function DARKEN.shadow(model)
  return { SetShadowEffect = { Call(model, "SetShadowEffect", 1) } }
end

function DARKEN.all(model)
  local calls = {}
  for _, key in ipairs({ "fog", "noEffects", "shadow" }) do
    for method, call in pairs(DARKEN[key](model)) do calls[method] = call end
  end
  return calls
end

-- The panels, left to right. `uses` is the method the panel depends on.
Model.PANELS = {
  { key = "normal", title = "1. Normal light", uses = "SetCreature" },
  { key = "lightTable", title = "2. Black light", uses = "SetLight", darken = DARKEN.lightTable },
  { key = "fog", title = "3. With black fog", uses = "SetFogColor", darken = DARKEN.fog },
  { key = "noEffects", title = "4. No particles, glow", uses = "SetParticlesEnabled", darken = DARKEN.noEffects },
  { key = "shadow", title = "5. Shadow effect", uses = "SetShadowEffect", darken = DARKEN.shadow },
  { key = "all", title = "6. All together", uses = "SetLight", darken = DARKEN.all },
  { key = "fallback", title = "7. Fallback icon" },
}

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------

local frame

-- All models turn together when a panel is dragged.
local facing = 0
local function TurnAll(delta)
  facing = facing + delta
  for _, panel in ipairs(frame.panels) do
    if panel.model then Call(panel.model, "SetFacing", facing) end
  end
end

-- Calls turn(delta), in radians, while the panel is dragged sideways.
function Model.EnableTurning(panel, turn)
  if type(GetCursorPosition) ~= "function" then return end
  panel:EnableMouse(true)
  local lastX
  panel:SetScript("OnMouseDown", function()
    lastX = GetCursorPosition()
  end)
  panel:SetScript("OnMouseUp", function() lastX = nil end)
  panel:SetScript("OnHide", function() lastX = nil end)
  panel:SetScript("OnUpdate", function()
    if not lastX then return end
    local x = GetCursorPosition()
    if type(x) ~= "number" then return end
    turn((x - lastX) * 0.02)
    lastX = x
  end)
end

local function CreatePanel(parent, index, info)
  local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  panel:SetSize(PANEL_W, PANEL_H)
  panel:SetPoint("TOPLEFT", 14 + (index - 1) * (PANEL_W + GAP), -44)
  if panel.SetBackdrop then
    panel:SetBackdrop({
      bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
      edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      tile = true, tileSize = 16, edgeSize = 12,
      insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    panel:SetBackdropColor(0.55, 0.55, 0.6, 1) -- a light background, so a black shape stands out
  end
  panel.info = info

  local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  title:SetPoint("TOP", 0, -6)
  title:SetText(info.title)

  if info.key == "fallback" then
    local icon = panel:CreateTexture(nil, "ARTWORK")
    icon:SetSize(96, 96)
    icon:SetPoint("TOP", 0, -36)
    icon:SetVertexColor(0.2, 0.2, 0.2)
    panel.icon = icon
    local mark = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    mark:SetPoint("CENTER", icon, "CENTER", 0, 0)
    mark:SetText("?")
  else
    local ok, model = pcall(CreateFrame, "PlayerModel", nil, panel)
    if ok and model then
      model:SetSize(PANEL_W - 10, MODEL_H)
      model:SetPoint("TOP", 0, -22)
      panel.model = model
    end
    Model.EnableTurning(panel, TurnAll)
  end

  local status = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  status:SetPoint("BOTTOMLEFT", 6, 6)
  status:SetPoint("BOTTOMRIGHT", -6, 6)
  status:SetJustifyH("LEFT")
  panel.status = status
  return panel
end

local function CreateWindow()
  local f = CreateFrame("Frame", FRAME_NAME, UIParent, "BackdropTemplate")
  local count = #Model.PANELS
  f:SetSize(28 + count * PANEL_W + (count - 1) * GAP, PANEL_H + 84)
  f:SetPoint("CENTER")
  f:SetFrameStrata("DIALOG")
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

  f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  f.title:SetPoint("TOP", 0, -18)

  f.hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  f.hint:SetPoint("BOTTOM", 0, 16)
  f.hint:SetText("Drag a model to turn them all. Which panels show a black silhouette?")

  f.panels = {}
  for i, info in ipairs(Model.PANELS) do
    f.panels[i] = CreatePanel(f, i, info)
  end
  -- Last, so a window that failed halfway is not listed twice when the next
  -- /fj model makes it again.
  tinsert(UISpecialFrames, FRAME_NAME)
  return f
end

---------------------------------------------------------------------------
-- Showing a creature
---------------------------------------------------------------------------

-- The family the probe saved for this NPC ID, if any.
local function FamilyOf(npcID)
  local list = ns.db.probe
  if type(list) ~= "table" then return nil end
  for i = #list, 1, -1 do
    local e = list[i]
    if type(e) == "table" and e.npcID == npcID and ns.IsPlainText(e.family) and not ns.Probe.IsMarker(e.family) then
      return e.family
    end
  end
end

local function Lines(results)
  local lines = {}
  for method, result in pairs(results) do
    lines[#lines + 1] = method .. ": " .. result[1]
  end
  table.sort(lines)
  return lines
end

-- Fills one panel and returns what it found, for the saved report.
local function ShowPanel(panel, npcID, report)
  local info, model = panel.info, panel.model
  if info.key == "fallback" then
    local family = FamilyOf(npcID)
    panel.icon:SetTexture(Model.FamilyIcon(family))
    panel.status:SetText("needs no model\n" .. (family and ("family: " .. family) or "family unknown"))
    return
  end
  if not model then
    report.panels[info.key] = { created = false }
    panel.status:SetText(ns.Color("ff6060", "PlayerModel could not be made"))
    return
  end

  local present = Has(model, info.uses)
  local lines = { info.uses .. ": " .. (present and ns.Color("40ff40", "present") or ns.Color("ff6060", "missing")) }
  local entry = { created = true, uses = info.uses, present = present, calls = {} }
  report.panels[info.key] = entry

  Call(model, "ClearModel")
  local darken = info.darken
  -- Set before SetCreature, which may load the model at once.
  entry.onModelLoaded = Call(model, "SetScript", "OnModelLoaded", function(self)
    entry.loaded = true
    -- Some clients reset the light when the model loads, so it is set again.
    if darken then darken(self) end
    local ok, display = pcall(self.GetDisplayInfo, self)
    if ok and type(display) == "number" and ns.Readable(display) then entry.displayID = display end
  end)
  local result, err = Call(model, "SetCreature", npcID)
  entry.calls.SetCreature = { result, err }
  if darken then
    for method, call in pairs(darken(model)) do entry.calls[method] = call end
  end
  Call(model, "SetFacing", facing)

  for _, line in ipairs(Lines(entry.calls)) do
    if not line:find(": ok$") then lines[#lines + 1] = line end -- there is no room for them all
  end
  panel.status:SetText(table.concat(lines, "\n"))
end

-- Which methods a PlayerModel has (true or false for each name in
-- Model.METHODS); nil if the client cannot make one. The first panel with a
-- model answers: frames cannot be deleted, so no extra one is made.
local function MethodList()
  local model
  for _, panel in ipairs(frame.panels) do
    model = model or panel.model
  end
  if not model then return nil end
  local methods = {}
  for _, method in ipairs(Model.METHODS) do methods[method] = Has(model, method) end
  return methods
end

-- Every method the client gives a PlayerModel, for the saved report: the
-- names alone, sorted. Nil if the client does not let addons list them.
local function AllMethods()
  local model
  for _, panel in ipairs(frame.panels) do
    model = model or panel.model
  end
  if not model then return nil end
  local ok, names = pcall(function()
    local list = {}
    for name, value in pairs(getmetatable(model).__index) do
      if type(name) == "string" and type(value) == "function" then list[#list + 1] = name end
    end
    table.sort(list)
    return list
  end)
  return ok and names or nil
end

function Model.Show(npcID)
  frame = frame or CreateWindow()
  frame.title:SetText(("Silhouette test: NPC %d"):format(npcID))
  local report = { npcID = npcID, time = time and time() or nil, panels = {}, methods = MethodList(),
    allMethods = AllMethods() }
  ns.db.model = report
  for _, panel in ipairs(frame.panels) do
    local ok, err = pcall(ShowPanel, panel, npcID, report)
    if not ok then ns.ReportError(err) end
  end
  frame:Show()

  local missing = {}
  for _, method in ipairs(Model.METHODS) do
    if report.methods and not report.methods[method] then missing[#missing + 1] = method end
  end
  if not report.methods then
    ns.Print("this client cannot make a PlayerModel; only the fallback panel works.")
  else
    ns.Print(("model test for NPC %d. Methods missing: %s. Saved for /reload."):format(npcID,
      #missing > 0 and table.concat(missing, ", ") or "none"))
  end
  return report
end

---------------------------------------------------------------------------
-- The command
---------------------------------------------------------------------------

ns.AddCommand("model",
  "/fj model [NPC ID] - show a creature several ways to test silhouettes (default: the last probed creature)",
  function(rest)
    local npcID
    if rest == "" then
      npcID = ns.Probe and ns.Probe.LastNpcID()
      if not npcID then
        ns.Print("no creature probed yet: target one and /fj probe, or give an NPC ID, such as /fj model 299.")
        return
      end
    else
      npcID = rest:match("^%d+$") and tonumber(rest)
      if not npcID or npcID < 1 or npcID > MAX_NPC_ID then
        ns.Print("an NPC ID is a whole number, such as /fj model 299, not " .. ns.Quote(rest) .. ".")
        return
      end
    end
    Model.Show(npcID)
  end, true)
