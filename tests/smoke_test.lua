-- Smoke test: loads every addon file against a small mock of the WoW API and
-- drives the main code paths (events, slash commands, the probe, the model
-- window, logging a creature, the journal window). It catches typos and nil references, not real API behaviour.
-- Run from the repository root:  lua tests/smoke_test.lua
local ADDON = "ForeverFieldJournal"
local ns = {}
local output = {}
local frames = {}

-- The addon catches errors and reports them instead of failing, so the test
-- keeps every report for the whole run and checks them at the end.
local reports = {}       -- chat lines asking to report an error
local handlerErrors = {} -- messages sent to the game's error handler
function geterrorhandler()
  return function(message) handlerErrors[#handlerErrors + 1] = message end
end

local function log(text)
  assert(type(text) == "string", "chat got " .. type(text))
  output[#output + 1] = text
  if text:find("please report it") then reports[#reports + 1] = text end
end

---------------------------------------------------------------------------
-- Secret values
---------------------------------------------------------------------------

-- A stand-in for a value the game hides. The real one errors when compared,
-- tested or used in arithmetic; this one errors on everything a metatable
-- can catch, and its text gives it away if it ever reaches chat.
local function Refuse() error("attempt to use a secret value") end
local HIDDEN = setmetatable({}, {
  __tostring = function() return "<SECRET OBJECT>" end,
  __index = Refuse, __newindex = Refuse, __len = Refuse, __call = Refuse, __concat = Refuse,
  __eq = Refuse, __lt = Refuse, __le = Refuse, __add = Refuse, __sub = Refuse, __mul = Refuse,
  __div = Refuse, __unm = Refuse,
})
local function hiddenCheck(value) return rawequal(value, HIDDEN) end

---------------------------------------------------------------------------
-- Mock widgets
---------------------------------------------------------------------------

-- Model methods the client lacks, for the "missing" test. Checked on every
-- lookup, so the window made once can lose them later.
local modelMissing = {}

-- Widget methods the addon may call that the test does not need to watch.
-- Only these and the Mock methods below exist, so a misspelled method name
-- in the addon fails here as it would in game.
local NO_OP = {}
for _, name in ipairs({
  "SetSize", "SetFrameStrata", "SetToplevel", "SetBackdrop", "SetBackdropColor", "SetMovable",
  "SetClampedToScreen", "RegisterForDrag", "StartMoving", "StopMovingOrSizing", "ClearAllPoints",
  "SetJustifyH", "SetVertexColor", "SetWidth", "SetAllPoints", "SetTextColor", "SetShadowColor", "SetColorTexture",
  "EnableMouseWheel", "SetFrameLevel", "SetHighlightTexture",
  "SetFixedFrameStrata", "SetFixedFrameLevel", "SetHeight", "SetWordWrap",
  "SetAutoFocus", "SetFontObject", "SetMaxLetters", "SetMultiLine", "SetScrollChild", "SetDontSavePosition",
}) do NO_OP[name] = function() end end

-- What a PlayerModel offers here beyond the Mock methods: every method the
-- addon looks for, unless a test takes it away through modelMissing.
local MODEL_ONLY = {}
for _, name in ipairs({ "SetDisplayInfo", "SetUnit", "GetLight", "ClearFog", "GetFacing", "SetRotation",
  "SetPosition", "SetModelScale", "RefreshCamera", "SetKeepModelOnHide",
  "SetModelAlpha", "SetDesaturation", "SetGradientMask" }) do
  MODEL_ONLY[name] = function() end
end
local MODEL_METHODS = { SetCreature = true, GetDisplayInfo = true, GetModelFileID = true, ClearModel = true, SetLight = true,
  SetFogColor = true, SetFogNear = true, SetFogFar = true, SetFacing = true,
  SetPortraitZoom = true, SetCamDistanceScale = true, SetParticlesEnabled = true, SetGlow = true,
  SetShadowEffect = true }

local world
local artUsed = {} -- the addon's own images asked for
local Mock = {}
Mock.__index = function(self, key)
  local isModel = rawget(self, "kind") == "PlayerModel"
  if isModel and modelMissing[key] then return nil end
  if isModel and MODEL_ONLY[key] then return MODEL_ONLY[key] end
  if MODEL_METHODS[key] and not isModel then return nil end
  return Mock[key] or NO_OP[key]
end

local function NewObject(kind, name)
  local o = setmetatable({ kind = kind, name = name, shown = true, text = "", scripts = {} }, Mock)
  frames[#frames + 1] = o
  if name then _G[name] = o end
  return o
end

function Mock:SetScript(event, fn) self.scripts[event] = fn end
function Mock:GetScript(event) return self.scripts[event] end
function Mock:Fire(event, ...)
  local fn = self.scripts[event]
  if fn then fn(self, ...) end
end
function Mock:Show()
  if not self.shown then
    self.shown = true
    self:Fire("OnShow")
  end
end
function Mock:Hide()
  if self.shown then
    self.shown = false
    self:Fire("OnHide")
  end
end
function Mock:IsShown() return self.shown end
function Mock:SetShown(shown)
  assert(type(shown) == "boolean", "SetShown needs a boolean")
  if shown then self:Show() else self:Hide() end
end
function Mock:SetScale(scale)
  assert(type(scale) == "number" and scale > 0, "SetScale needs a number above 0")
  self.scale = scale
end
function Mock:GetScale() return self.scale or 1 end
-- Where the test dropped it, in its own scale.
function Mock:GetCenter() return self.centerX, self.centerY end
function Mock:SetUserPlaced(placed) self.userPlaced = placed end
function Mock:SetChecked(on)
  assert(type(on) == "boolean", "SetChecked needs a boolean")
  self.checked = on
end
function Mock:GetChecked() return self.checked end
-- An edit box: one has the keyboard at a time.
local focused
function Mock:SetFocus()
  assert(self.kind == "EditBox" and self.shown, "only a shown edit box can be typed in")
  focused = self
  self:Fire("OnEditFocusGained")
end
function Mock:ClearFocus()
  assert(self.kind == "EditBox", "ClearFocus is for edit boxes")
  if focused == self then
    focused = nil
    self:Fire("OnEditFocusLost")
  end
end
function Mock:HighlightText(first, last)
  if first == 0 and last == 0 then self.selected = nil else self.selected = self.text end
end
-- The player types over what is in the box.
function Mock:Type(text)
  assert(focused == self, "the box has no focus")
  self.text = text
  self:Fire("OnTextChanged", true)
end
function Mock:GetName() return self.name end
function Mock:SetText(text)
  assert(text == nil or type(text) == "string" or type(text) == "number", "SetText got " .. type(text))
  self.text = text
  if self.kind == "EditBox" then self:Fire("OnTextChanged", false) end
end
function Mock:GetText() return self.text end
function Mock:SetAlpha(alpha)
  assert(type(alpha) == "number" and alpha >= 0 and alpha <= 1, "SetAlpha needs 0 to 1")
  self.alpha = alpha
end
function Mock:GetStringWidth() return 6 * #self.text end
function Mock:EnableMouse(on) self.mouse = on end
local ANCHORS = { TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true, RIGHT = true,
  BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true }
function Mock:SetPoint(point, relativeTo, relativePoint, x, y)
  assert(ANCHORS[point], "SetPoint: unknown anchor " .. tostring(point))
  if type(relativePoint) == "string" then assert(ANCHORS[relativePoint], "SetPoint: unknown anchor " .. relativePoint) end
  self.x, self.y = x, y
end
function Mock:CreateFontString() return NewObject("FontString") end
function Mock:CreateTexture() return NewObject("Texture") end
function Mock:SetTexture(path)
  assert(type(path) == "string", "SetTexture needs a path")
  if path:find("^Interface\\AddOns\\") then artUsed[path] = true end
  self.texture = path
end
function Mock:RegisterEvent(event)
  assert(type(event) == "string")
  self.events = self.events or {}
  self.events[event] = true
end
function Mock:UnregisterEvent(event)
  if self.events then self.events[event] = nil end
end

-- PlayerModel: what the addon asked for is kept, so the tests can check it.
-- SetLight accepts only the table form, as a modern client would.
function Mock:SetCreature(id)
  assert(type(id) == "number" and id >= 1 and id == math.floor(id), "SetCreature needs an NPC ID")
  self.creature = id
  self.asked = (self.asked or 0) + 1
  if not world.slowModel and world.slowCreature ~= id then self:Load() end
end
-- The client has the model: it gets its display ID, loses its light (a load
-- may reset it) and announces it, unless `silent`.
function Mock:Load(silent)
  self.display, self.light = 1000 + self.creature, nil
  self.file = world.files and world.files[self.creature] or 500
  if not silent then self:Fire("OnModelLoaded") end
end
function Mock:GetDisplayInfo() return self.display or 0 end
function Mock:GetModelFileID() return self.file end
-- The display ID stays if world.staleDisplay is set.
function Mock:ClearModel()
  self.creature = nil
  if not world.staleFile then self.file = nil end
  if not world.staleDisplay then self.display = nil end
end
function Mock:SetLight(enabled, light, ...)
  assert(type(enabled) == "boolean", "SetLight: enabled must be a boolean")
  if type(light) ~= "table" then error("Usage: self:SetLight(enabled, light)") end
  self.light = light
end
function Mock:SetFogColor(r, g, b) self.fog = { r, g, b } end
function Mock:SetFogNear(near) self.fogNear = near end
function Mock:SetFogFar(far) self.fogFar = far end
function Mock:SetParticlesEnabled(on)
  assert(type(on) == "boolean", "SetParticlesEnabled needs a boolean")
  self.particles = on
end
function Mock:SetGlow(glow) self.glow = glow end
function Mock:SetShadowEffect(strength) self.shadow = strength end
function Mock:SetPortraitZoom(zoom)
  assert(type(zoom) == "number" and zoom >= 0 and zoom <= 1, "SetPortraitZoom needs 0 to 1")
  self.zoom, self.light = zoom, nil -- the worst case: moving the camera resets the light
end
function Mock:SetCamDistanceScale(scale)
  assert(type(scale) == "number" and scale > 0, "SetCamDistanceScale needs a number above 0")
  self.distance = scale
end
function Mock:SetFacing(facing)
  assert(type(facing) == "number", "SetFacing needs a number")
  self.facing = facing
end

---------------------------------------------------------------------------
-- Mock API
---------------------------------------------------------------------------

UIParent = NewObject("Frame", "UIParent")
UIParent.centerX, UIParent.centerY = 800, 450
C_AddOns = { GetAddOnMetadata = function(addon, field)
  assert(addon == ADDON and field == "Version", "unknown metadata")
  return "1.2.3"
end }
function GetLocale() return "enUS" end
-- The game's options: the page given, and the one opened.
local optionsPage, optionsOpened, inLockdown
Settings = {
  RegisterCanvasLayoutCategory = function(panel, name)
    assert(type(panel) == "table" and type(name) == "string", "a page needs a frame and a name")
    return { panel = panel, GetID = function() return 77 end }
  end,
  RegisterAddOnCategory = function(category) optionsPage = category.panel end,
  OpenToCategory = function(id) optionsOpened = id end,
}
function InCombatLockdown() return inLockdown or false end
DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) log(text) end }
UISpecialFrames = {}
SlashCmdList = {}
tinsert = table.insert

-- noModel: the client cannot make a PlayerModel. slowModel: SetCreature does
-- not load the model by itself, as for a creature the client does not know yet.
world = { noModel = false, slowModel = false }
function CreateFrame(kind, name)
  if kind == "PlayerModel" and world.noModel then error("unknown frame type PlayerModel") end
  return NewObject(kind, name)
end

local clock = 1000
function time() return clock end
function date(format, t)
  assert(type(format) == "string" and type(t) == "number", "date needs a format and a time")
  return "DATE" .. t
end
local sounds = 0
SOUNDKIT = { IG_ABILITY_PAGE_TURN = 836 }
function PlaySound(id)
  assert(type(id) == "number", "PlaySound needs a sound ID")
  sounds = sounds + 1
end
local cursorX, cursorY = 0, 0
function GetCursorPosition() return cursorX, cursorY end

-- A minimap 140 wide, centered at 500, 400 in its own scale.
Minimap = { GetWidth = function() return 140 end, GetCenter = function() return 500, 400 end,
  GetEffectiveScale = function() return 0.5 end }
GameTooltip = { lines = {}, shown = false }
function GameTooltip:SetOwner(owner, anchor)
  assert(owner and anchor == "ANCHOR_LEFT")
  self.lines = {}
end
function GameTooltip:AddLine(text, r, g, b)
  assert(type(text) == "string" and r and g and b, "AddLine needs a text and a color")
  self.lines[#self.lines + 1] = text
  _G["GameTooltipTextLeft" .. #self.lines]:SetText(text)
end
function GameTooltip:NumLines() return #self.lines end
for i = 1, 8 do NewObject("FontString", "GameTooltipTextLeft" .. i) end
function GameTooltip:HookScript(event, fn)
  assert(event == "OnTooltipCleared", "unknown tooltip script " .. event)
  self.cleared = fn
end
function GameTooltip:IsForbidden() return self.forbidden or false end
function GameTooltip:GetUnit() return self.unitName, self.unit end
Enum = { TooltipDataType = { Unit = 2 } }
local tooltipCalls = {}
TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn)
  assert(kind == 2, "the tooltip line is for units")
  tooltipCalls[#tooltipCalls + 1] = fn
end }
function GameTooltip:Show() self.shown = true end
function GameTooltip:Hide() self.shown = false end

-- The target and the player. Each unit function reads this table, so a test
-- changes the world and probes again.
local target
local function wolf()
  return {
    exists = true, controlled = false, guid = "Creature-0-4372-0-21-299-00003A5E2F", name = "Young Wolf",
    creatureType = "Beast", family = "Wolf", classification = "normal", level = 3,
  }
end
local player = { combat = false, inInstance = false, instanceType = "none", mapID = 1429, mapName = "Elwynn Forest",
  parents = {} }
target = wolf()

function UnitExists(unit) return unit == "target" and target.exists or nil end
function UnitIsDead(unit) assert(unit == "target") return target.dead or false end
function UnitPlayerControlled() return target.controlled end
function UnitIsPlayer() return target.isPlayer end
local mouseoverGUID
function UnitGUID(unit)
  if unit == "mouseover" then return mouseoverGUID end
  assert(unit == "target")
  return target.guid
end
function UnitName() return target.name end
function UnitCreatureType() return target.creatureType end
function UnitCreatureFamily()
  if target.family == "BREAK" then error("family lookup broke") end
  return target.family
end
function UnitClassification() return target.classification end
function UnitLevel() return target.level end
function UnitAffectingCombat(unit) assert(unit == "player") return player.combat end
function IsInInstance() return player.inInstance, player.instanceType end
function GetRealZoneText() return player.mapName end
-- The instance ID is the 8th value; outside instances it is the continent's.
function GetInstanceInfo()
  return player.mapName, player.instanceType, 1, "Normal", 5, 0, false, player.instanceID or 0, 5
end
C_Map = {
  GetBestMapForUnit = function(unit) assert(unit == "player") return player.mapID end,
  GetMapInfo = function(id)
    assert(type(id) == "number", "GetMapInfo needs a number")
    if player.secretMapInfo then return player.secretMapInfo end
    return { mapID = id, name = player.mapName, parentMapID = player.parents[id] }
  end,
}
C_Secrets = { ShouldUnitIdentityBeSecret = function() return false end }

---------------------------------------------------------------------------
-- Load the addon
---------------------------------------------------------------------------

local before = {}
for key in pairs(_G) do before[key] = true end

-- tools/run-lua.js passes the TOC's file list (fengari's io cannot read
-- files); another Lua reads the TOC itself.
local files, rootFiles = TOC_FILES, ROOT_LUA_FILES
if not files then
  files = {}
  for line in io.lines(ADDON .. ".toc") do
    if line:match("%.lua%s*$") and not line:match("^%s*#") then files[#files + 1] = line:match("^%s*(.-)%s*$") end
  end
end
assert(#files > 0, "no Lua files in the toc")
-- Every Lua file in the root is in the TOC, and Core.lua loads before the
-- files that use it.
local position = {}
for i, file in ipairs(files) do position[file] = i end
for _, file in ipairs(rootFiles or {}) do
  assert(position[file], file .. " is not in the toc")
end
local ORDER = { "GUID.lua", "Core.lua", "Pages.lua", "PagesEasternKingdoms.lua", "PagesKalimdor.lua",
  "PagesAcrossTheSea.lua", "PagesDungeons.lua", "PagesRaids.lua",
  "Probe.lua", "Model.lua", "Log.lua", "Journal.lua", "Notice.lua", "Tooltip.lua",
  "Check.lua", "MinimapButton.lua", "CopyBox.lua", "Options.lua" }
for i, file in ipairs(ORDER) do
  assert(position[file], "the toc lacks " .. file)
  assert(i == 1 or position[ORDER[i - 1]] < position[file], "toc load order: " .. file)
end
for _, file in ipairs(files) do
  local chunk = assert(loadfile(file))
  chunk(ADDON, ns)
end
-- The wolf these tests target stands for a creature without a page.
ns.Pages.byNpc[299], ns.Pages.byNpc[1922] = nil, nil

local eventFrame
for _, f in ipairs(frames) do
  if f.scripts.OnEvent then eventFrame = f end
end
assert(eventFrame, "no event frame")

local failures = 0
local function check(cond, msg)
  if not cond then
    failures = failures + 1
    print("FAIL: " .. msg)
  end
end
local function logged(pattern, from)
  for i = from or 1, #output do
    if output[i]:find(pattern) then return true end
  end
  return false
end
local function fire(event, ...) eventFrame:Fire("OnEvent", event, ...) end
local function slash(msg)
  local mark = #output + 1
  SlashCmdList.FIELDJOURNAL(msg)
  return mark
end
-- The chat lines since a mark, joined.
local function since(mark) return table.concat(output, "\n", mark) end

---------------------------------------------------------------------------
-- Slash commands and saved variables
---------------------------------------------------------------------------

check(SLASH_FIELDJOURNAL1 == "/fj" and SLASH_FIELDJOURNAL2 == "/fieldjournal", "both slash commands registered")
local m = slash("probe")
check(logged("not loaded yet", m) and ns.db == nil, "commands wait for the saved variables")
m = #output + 1
fire("ENCOUNTER_END", 99999, "Somebody", 1, 5, 1)
fire("BOSS_KILL", 227, "High Interrogator Gerstahn")
check(ns.db == nil and #output < m, "so do won boss fights")

-- Saved variables from an older or damaged file: wrong types are reset.
ForeverFieldJournalDB = { probeAuto = "yes", probe = 5, model = "x", check = 1, pages = true, fights = "x", keep = 1,
  tab = 5, windowX = "left", windowSize = {} }
ForeverFieldJournalCharDB = { pages = "x", keep = 2 }
fire("ADDON_LOADED", "SomeOtherAddon")
check(ns.db == nil, "another addon's ADDON_LOADED is ignored")
fire("ADDON_LOADED", ADDON)
check(ns.db == ForeverFieldJournalDB, "settings loaded")
check(ns.db.probeAuto == false and ns.db.probe == nil and ns.db.model == nil and ns.db.check == nil and ns.db.pages == nil
  and ns.db.fights == nil and ns.db.tab == "character" and ns.db.windowX == 0 and ns.db.windowSize == 100,
  "damaged saved values are reset")
check(ns.charDb == ForeverFieldJournalCharDB and ns.charDb.pages == nil and ns.charDb.keep == 2,
  "the character's saved values too")
check(eventFrame.events.PLAYER_TARGET_CHANGED == true, "PLAYER_TARGET_CHANGED registered")
check(eventFrame.events.ADDON_LOADED == nil, "ADDON_LOADED unregistered once loaded")

m = slash("  HELP  ")
check(logged("/fj %- open", m) and logged("/fj help", m) and logged("/fj notice", m) and logged("/fj fights", m),
  "/fj help lists the commands")
check(not logged("/fj probe", m) and not logged("/fj model", m) and not logged("/fj check", m), "but not those for testing")
m = slash("help Testing")
check(logged("/fj probe", m) and logged("/fj model", m) and logged("/fj check", m) and not logged("/fj notice", m),
  "/fj help testing lists those")
m = slash("bogus|cffff0000")
check(logged('unknown command "bogus||cffff0000"', m), "unknown commands are echoed quoted, got " .. since(m))

---------------------------------------------------------------------------
-- Probe: a normal target
---------------------------------------------------------------------------

m = slash("probe")
local list = ns.db.probe
check(type(list) == "table" and #list == 1, "one probe entry saved")
local e = list[1] or {}
check(e.guid == "Creature-0-4372-0-21-299-00003A5E2F" and e.kind == "Creature" and e.npcID == 299, "GUID and NPC ID saved")
check(e.name == "Young Wolf" and e.creatureType == "Beast" and e.family == "Wolf", "name, type and family saved")
check(e.classification == "normal" and e.level == 3, "classification and level saved")
check(e.mapID == 1429 and e.mapName == "Elwynn Forest" and e.zoneText == "Elwynn Forest", "zone saved")
check(e.inCombat == false and e.inInstance == false and e.instanceType == "none", "combat and instance saved")
check(e.time == 1000 and e.how == "manual" and e.identitySecret == false and e.controlled == false, "time and how saved")
print("--- probe line ---\n" .. since(m))
check(logged("#1 Young Wolf %- npc 299 %(Creature%), Beast / Wolf, level 3 normal, Elwynn Forest, out of combat$", m),
  "probe summary line")

-- In combat, in an instance.
player.combat, player.inInstance, player.instanceType = true, true, "party"
clock = 1001
m = slash("probe")
e = ns.db.probe[2]
check(e.inCombat == true and e.inInstance == true and e.instanceType == "party", "combat and instance state saved")
check(logged("in combat", m), "in combat shown")
player.combat, player.inInstance, player.instanceType = false, false, "none"

---------------------------------------------------------------------------
-- Probe: hidden, failing and missing values
---------------------------------------------------------------------------

issecretvalue = hiddenCheck
target.guid, target.name = HIDDEN, HIDDEN
m = slash("probe")
e = ns.db.probe[#ns.db.probe]
check(e.guid == "SECRET" and e.name == "SECRET", "secret GUID and name stored as SECRET")
check(e.npcID == nil and e.kind == nil, "no NPC ID from a secret GUID")
check(e.creatureType == "Beast", "readable values still stored next to secret ones")
check(logged("hidden", m) and logged("guid=SECRET", m) and logged("name=SECRET", m), "secret values listed in chat")
check(not logged("SECRET OBJECT"), "a secret value never reaches chat")
print("--- probe line, secret GUID and name ---\n" .. since(m))

-- The secret check itself failing counts as hidden.
issecretvalue = function(value) if rawequal(value, HIDDEN) then error("cannot check") end return false end
slash("probe")
e = ns.db.probe[#ns.db.probe]
check(e.guid == "SECRET" and e.name == "SECRET", "a failing secret check counts as secret")
issecretvalue = hiddenCheck

-- A failing call, a missing function and a secret map table.
target = wolf()
target.family = "BREAK"
local realSecrets = C_Secrets
C_Secrets = nil
issecrettable = function(t) return t == player.secretMapInfo end
player.secretMapInfo = { name = "Hidden Map" }
slash("probe")
e = ns.db.probe[#ns.db.probe]
check(e.family == "ERROR", "a failing call is stored as ERROR")
check(e.identitySecret == "MISSING", "a missing function is stored as MISSING")
check(e.mapName == "SECRET", "a secret map table is stored as SECRET")
check(e.npcID == 299, "a readable GUID still gives the NPC ID")
C_Secrets, issecrettable, player.secretMapInfo = realSecrets, nil, nil

-- Client text that is not plain text is saved but not printed.
target = wolf()
target.name = "Wolf|cffff0000\n/run x"
m = slash("probe")
check(logged("%(not plain text%)", m) and not logged("/run", m), "a name that is not plain text stays out of chat")

-- A malformed GUID is kept and marked.
target = wolf()
target.guid = "Creature-junk"
slash("probe")
e = ns.db.probe[#ns.db.probe]
check(e.kind == "MALFORMED" and e.npcID == nil, "a malformed GUID is marked")

---------------------------------------------------------------------------
-- Probe: what is skipped
---------------------------------------------------------------------------

local count = #ns.db.probe
target = wolf()
target.exists = false
m = slash("probe")
check(#ns.db.probe == count and logged("no target", m), "no target, no entry")

target = wolf()
target.controlled = true
m = slash("probe")
check(#ns.db.probe == count and logged("players and their pets are skipped", m), "player-controlled targets skipped")

-- A player whose control flag is hidden is still skipped by the GUID.
target = wolf()
target.controlled, target.guid, target.name = HIDDEN, "Player-970-0002FD64", "Someone"
m = slash("probe")
check(#ns.db.probe == count and not logged("Someone", m), "a player found by GUID is skipped")

-- A pet found by GUID is skipped too: its name was chosen by a player.
target = wolf()
target.controlled, target.guid, target.name = HIDDEN, "Pet-0-4234-0-6610-165189-0202F0E28B", "Fluffy"
m = slash("probe")
check(#ns.db.probe == count and not logged("Fluffy", m), "a pet found by GUID is skipped")

-- Nothing proves a creature and UnitIsPlayer says yes: skipped.
target = wolf()
target.controlled, target.guid, target.name, target.isPlayer = HIDDEN, HIDDEN, "Someone", true
m = slash("probe")
check(#ns.db.probe == count and not logged("Someone", m), "a player found by UnitIsPlayer is skipped")

-- Nothing can tell: the entry is kept, but a readable name is withheld.
target.isPlayer = HIDDEN
m = slash("probe")
e = ns.db.probe[#ns.db.probe]
check(#ns.db.probe == count + 1 and e.name == "WITHHELD" and e.isPlayer == "SECRET" and e.guid == "SECRET",
  "an unknown target's readable name is withheld")
check(logged("%(withheld%)", m) and not logged("Someone", m), "a withheld name stays out of chat")
target.isPlayer = false
slash("probe")
check(ns.db.probe[#ns.db.probe].name == "WITHHELD", "not a player is not enough: it could be a player's pet")
count = #ns.db.probe

-- Everything hidden at once: every field is SECRET and nothing errors. The
-- stand-in catches arithmetic, joining, indexing and length; comparisons
-- and truth tests with a non-table cannot be caught by a metatable, so the
-- code rule (check first, then use) is what guards those.
local saved = { UnitExists, UnitPlayerControlled, UnitIsPlayer, UnitGUID, UnitName, UnitCreatureType,
  UnitCreatureFamily, UnitClassification, UnitLevel, UnitAffectingCombat, IsInInstance, GetRealZoneText, time,
  C_Map.GetBestMapForUnit, C_Secrets.ShouldUnitIdentityBeSecret }
local function hide() return HIDDEN, HIDDEN end
UnitExists, UnitPlayerControlled, UnitIsPlayer, UnitGUID, UnitName, UnitCreatureType = hide, hide, hide, hide, hide, hide
UnitCreatureFamily, UnitClassification, UnitLevel, UnitAffectingCombat, IsInInstance = hide, hide, hide, hide, hide
GetRealZoneText, time, C_Map.GetBestMapForUnit, C_Secrets.ShouldUnitIdentityBeSecret = hide, hide, hide, hide
m = slash("probe")
e = ns.db.probe[#ns.db.probe]
local notSecret = {}
for _, field in ipairs({ "guid", "name", "creatureType", "family", "classification", "level", "identitySecret",
  "mapID", "zoneText", "inCombat", "inInstance", "instanceType", "controlled", "isPlayer", "time" }) do
  if e[field] ~= "SECRET" then notSecret[#notSecret + 1] = field .. "=" .. tostring(e[field]) end
end
check(#ns.db.probe == count + 1 and #notSecret == 0, "everything hidden is stored as SECRET, except: "
  .. table.concat(notSecret, ", "))
check(e.mapName == nil and e.npcID == nil, "no map name or NPC ID from hidden values")
check(not logged("SECRET OBJECT"), "nothing hidden reaches chat")
UnitExists, UnitPlayerControlled, UnitIsPlayer, UnitGUID, UnitName, UnitCreatureType = saved[1], saved[2], saved[3],
  saved[4], saved[5], saved[6]
UnitCreatureFamily, UnitClassification, UnitLevel, UnitAffectingCombat, IsInInstance = saved[7], saved[8], saved[9],
  saved[10], saved[11]
GetRealZoneText, time, C_Map.GetBestMapForUnit, C_Secrets.ShouldUnitIdentityBeSecret = saved[12], saved[13], saved[14],
  saved[15]
count = #ns.db.probe

---------------------------------------------------------------------------
-- Probe: automatic mode, the cap and clearing
---------------------------------------------------------------------------

target = wolf()
m = slash("probe auto")
check(ns.db.probeAuto == true and logged("automatic probe", m), "/fj probe auto turns it on")
fire("PLAYER_TARGET_CHANGED")
check(#ns.db.probe == count + 1 and ns.db.probe[#ns.db.probe].how == "auto", "a new target is probed automatically")
target.exists = false
m = #output + 1
fire("PLAYER_TARGET_CHANGED")
check(#ns.db.probe == count + 1 and #output == m - 1, "clearing the target in auto mode records and prints nothing")
target = wolf()
slash("probe auto off")
fire("PLAYER_TARGET_CHANGED")
check(ns.db.probeAuto == false and #ns.db.probe == count + 1, "/fj probe auto off stops it")
slash("probe auto on")
check(ns.db.probeAuto == true, "/fj probe auto on")
slash("probe auto")
check(ns.db.probeAuto == false, "/fj probe auto toggles")
m = slash("probe auto maybe|x")
check(ns.db.probeAuto == false and logged('"maybe||x"', m), "a wrong auto option is refused and quoted")
m = slash("probe nonsense")
check(logged("unknown probe option", m), "unknown probe option")

for i = 1, 1005 do
  clock = 2000 + i
  slash("probe")
end
list = ns.db.probe
check(#list == 1000, "at most 1000 entries kept, got " .. #list)
check(list[1000].time == 3005 and list[1].time == 2006, "the newest entries are kept, newest last")

m = slash("probe clear")
check(#ns.db.probe == 0 and logged("cleared 1000 probe entries", m), "/fj probe clear empties the list")

---------------------------------------------------------------------------
-- Model window
---------------------------------------------------------------------------

m = slash("model")
check(logged("no creature probed yet", m), "/fj model without a probe asks for one")
m = slash("model abc")
check(logged('not "abc"', m), "a non-number NPC ID is refused")
m = slash("model 0")
check(logged('not "0"', m), "NPC ID 0 is refused")
m = slash("model 99999999999")
check(logged('not "99999999999"', m), "a huge NPC ID is refused")
check(_G.ForeverFieldJournalModelTest == nil, "no window opens for a refused NPC ID")

-- A saved NPC ID out of range is not used as the default.
ns.db.probe = { { npcID = 1e40 } }
m = slash("model")
check(logged("no creature probed yet", m), "an out-of-range saved NPC ID is ignored")
ns.db.probe = {}

-- With every model method present: the last probed creature by default.
-- The newest probe of it has a hidden family; the older one's is used.
target = wolf()
slash("probe")
target.family = HIDDEN
slash("probe")
target = wolf()
m = slash("model")
local window = _G.ForeverFieldJournalModelTest
check(window and window.shown, "the model window opens")
local report = ns.db.model
check(report and report.npcID == 299, "the last probed NPC ID is used, got " .. tostring(report and report.npcID))
check(report.methods and report.methods.SetLight == true and report.methods.SetFogColor == true
  and report.methods.SetCreature == true, "present methods are saved")
local panels = window.panels
check(#panels == 7, "seven panels")
for i = 1, 6 do
  check(panels[i].model and panels[i].model.creature == 299, "panel " .. i .. " shows the creature")
end
local tableLight = panels[2].model.light
check(tableLight and tableLight.ambientIntensity == 0 and tableLight.diffuseIntensity == 0
  and tableLight.ambientColor.r == 0, "the table form asks for black light")
check(report.panels.lightTable.calls.SetLight[1] == "ok", "the table form succeeds on this client")
check(panels[1].model.light == nil, "the normal panel keeps its light")
local fogModel = panels[3].model
check(fogModel.fog and fogModel.fog[1] == 0 and fogModel.fogNear < fogModel.fogFar and fogModel.fogFar < 1
  and fogModel.light, "black fog close in, and black light")
check(panels[4].model.particles == false and panels[4].model.glow == 0 and panels[4].model.light, "no particles, no glow")
check(panels[5].model.shadow == 1 and panels[5].model.light == nil, "the shadow effect on its own")
local every = panels[6].model
check(every.light and every.fog and every.particles == false and every.shadow == 1, "all of them together")
check(panels[1].model.fog == nil and panels[1].model.particles == nil and panels[1].model.shadow == nil,
  "the normal panel is left alone")
check(report.allMethods == nil, "a client that does not list its methods is fine")
check(report.panels.normal.loaded == true and report.panels.normal.displayID == 1299, "model load and display ID saved")
check(panels[2].status.text:find("SetLight: |cff40ff40present"), "panel says the method is present")
check(panels[7].icon.texture == "Interface\\Icons\\Ability_Hunter_Pet_Wolf", "the fallback shows the family icon")
check(logged("Methods missing: none", m), "chat says no method is missing")

-- Dragging a panel turns every model.
cursorX = 100
panels[2]:Fire("OnMouseDown")
cursorX = 150
panels[2]:Fire("OnUpdate")
panels[2]:Fire("OnMouseUp")
check(panels[1].model.facing == 1 and panels[4].model.facing == 1, "dragging turns all models")
cursorX = 300
panels[2]:Fire("OnUpdate")
check(panels[1].model.facing == 1, "the models stop turning when the mouse is released")

-- With the lighting and fog methods missing.
modelMissing = { SetLight = true, GetLight = true, SetFogColor = true, SetFogNear = true, SetFogFar = true,
  ClearFog = true }
m = slash("model 1922")
report = ns.db.model
check(report.npcID == 1922 and panels[1].model.creature == 1922, "an NPC ID can be given")
check(report.methods.SetLight == false and report.methods.SetFogColor == false and report.methods.SetCreature == true,
  "missing methods are saved")
check(report.panels.lightTable.present == false and report.panels.lightTable.calls.SetLight[1] == "missing",
  "the light panel records the missing method")
check(report.panels.fog.calls.SetFogColor[1] == "missing", "the fog panel records the missing method")
check(panels[2].status.text:find("SetLight: |cffff6060missing"), "panel says the method is missing")
check(logged("Methods missing: SetLight, GetLight, SetFogColor, SetFogNear, SetFogFar, ClearFog", m),
  "chat lists the missing methods, got " .. since(m))
check(panels[7].icon.texture == "Interface\\Icons\\Ability_Hunter_BeastTaming", "an unknown family gets the beast icon")
modelMissing = {}

-- A client that cannot make a PlayerModel at all. The window is made once,
-- so a second copy of Model.lua, sharing the addon's namespace, makes a new
-- one; its /fj model command is caught instead of added.
world.noModel = true
local modelCommand
local ns2 = setmetatable({ AddCommand = function(_, _, run) modelCommand = run end }, { __index = ns })
assert(loadfile("Model.lua"))(ADDON, ns2)
m = #output + 1
modelCommand("299")
local window2 = _G.ForeverFieldJournalModelTest
check(window2 ~= window and window2.shown, "the second window opens")
check(ns.db.model.methods == nil and ns.db.model.panels.normal.created == false, "no model is recorded as such")
check(window2.panels[1].status.text:find("PlayerModel could not be made"), "the panel says no model could be made")
check(logged("cannot make a PlayerModel", m), "chat says only the fallback works")
check(window2.panels[7].icon.texture ~= nil, "the fallback panel still works")
world.noModel = false

---------------------------------------------------------------------------
-- Logging creatures
---------------------------------------------------------------------------

local BOAR, SPOTTED = "dunmorogh-crag-boar", "dunmorogh-snow-leopard"
local TOTAL = #ns.Pages.list
local DUN_MOROGH, LOCH_MODAN = ns.Pages.byMap[1426], ns.Pages.byMap[1432]
local IN_DUN_MOROGH = #DUN_MOROGH.pages
local function boar(npcID, name)
  return {
    exists = true, controlled = false, guid = ("Creature-0-4372-0-21-%d-00003A5E2F"):format(npcID or 1125),
    name = name or "Crag Boar", creatureType = "Beast", family = "Boar", classification = "normal", level = 5,
  }
end
player.mapName = "Dun Morogh"
ns.db.probeAuto = false
local function counts() return ns.Log.Count("account"), (ns.Log.Count("character")) end
local function countsAre(account, character)
  local a, c = counts()
  return a == account and c == character
end
check(ns.db.pages == nil and countsAre(0, 0), "no page is filled in at first")

-- What must not fill in a page.
m = #output + 1
target = wolf()
fire("PLAYER_TARGET_CHANGED")
target = boar()
target.guid = HIDDEN
fire("PLAYER_TARGET_CHANGED")
target.guid = nil
fire("PLAYER_TARGET_CHANGED")
target.guid = "Creature-junk"
fire("PLAYER_TARGET_CHANGED")
target.guid = "Pet-0-4234-0-6610-1125-0202F0E28B"
fire("PLAYER_TARGET_CHANGED")
target.guid = "Player-970-0002FD64"
fire("PLAYER_TARGET_CHANGED")
check(countsAre(0, 0) and #output == m - 1,
  "a creature without a page, a hidden or bad GUID, a pet and a player log nothing")
target = boar()
target.dead = true
fire("PLAYER_TARGET_CHANGED")
check(countsAre(0, 0) and #output == m - 1, "a corpse logs nothing")

clock, sounds = 5000, 0
target = boar(708, "Small Crag Boar")
fire("PLAYER_TARGET_CHANGED")
local page = ns.db.pages and ns.db.pages[BOAR]
check(page and page.npcID == 708 and page.time == 5000 and page.name == "Small Crag Boar" and page.zone == "Dun Morogh",
  "a creature with a page is logged with its ID, time, name and zone")
check(logged("new page: Crag Boar %(Dun Morogh, 1 of " .. IN_DUN_MOROGH .. "%)", m) and sounds == 1, "a new page is announced, got " .. since(m))

-- The notice: it comes, stays a while and goes by itself.
local notice
for _, f in ipairs(frames) do
  if f.kind and type(f.kind) == "table" and f.count and f.title then notice = f end
end
check(notice and notice.shown and notice.mouse == false, "a new page shows a notice that takes no clicks")
check(notice.title.text == "Crag Boar" and notice.kind.text == "New page"
  and notice.count.text == "Dun Morogh, 1 of " .. IN_DUN_MOROGH, "with its name and the count, got " .. notice.count.text)
check(notice.alpha == 0, "it starts unseen")
notice:Fire("OnUpdate", 0.125)
check(notice.alpha == 0.5, "fades in")
notice:Fire("OnUpdate", 2)
check(notice.alpha == 1 and notice.shown, "stays")
notice:Fire("OnUpdate", 2.625)
check(math.abs(notice.alpha - 0.5) < 0.001, "fades out, got " .. notice.alpha)
notice:Fire("OnUpdate", 1)
check(not notice.shown, "and is gone")

local mine = ns.charDb.pages and ns.charDb.pages[BOAR]
check(mine and mine ~= page and mine.npcID == 708 and mine.time == 5000, "the character's journal has it too")

m, clock = #output + 1, 6000
target = boar(1125)
fire("PLAYER_TARGET_CHANGED")
check(ns.db.pages[BOAR] == page and page.time == 5000 and page.npcID == 708 and mine.time == 5000,
  "a lookalike does not log the page again")

-- But it is another kind, and the page covers five.
do
  local function kinds(scope) return #ns.Log.Kinds(scope or "account", ns.Pages.byID[BOAR]) end
  check(kinds() == 2 and kinds("character") == 2 and page.met[1125].time == 6000 and page.met[1125].name == "Crag Boar"
    and page.met[1125].zone == "Dun Morogh" and mine.met[1125], "it is added to the kinds met")
  check(since(m):find("new kind: Crag Boar (Crag Boar, 2 of 5).", 1, true) and not since(m):find("new page"),
    "which chat says, got " .. since(m))
  check(not notice.shown, "without a notice")
  m = #output + 1
  fire("PLAYER_TARGET_CHANGED")
  check(kinds() == 2 and #output < m, "once")
  target.name = HIDDEN
  mine.met = "damaged"
  check(kinds("character") == 1, "a damaged list is left out")
  fire("PLAYER_TARGET_CHANGED")
  check(kinds("character") == 2 and mine.met[1125].name == nil
    and logged("new kind for this character: another one %(Crag Boar, 2 of 5%)", m), "and replaced, got " .. since(m))
  mine.met[1126], mine.met[299], mine.met.x = "damaged", { time = 1 }, {}
  check(kinds("character") == 2, "damaged kinds and strangers are not counted")
  -- Three IDs of one creature are one kind.
  local HORSE = ns.Pages.byID["elwynnforest-horse"]
  check(HORSE.kinds == 2 and ns.Pages.byID[BOAR].kinds == 5, "a creature with several IDs is one kind")
  ns.charDb.pages[HORSE.id] = { npcID = 252087, met = { [385] = {}, [269691] = {}, [270310] = { name = "Farholde Steed" } } }
  local met = ns.Log.Kinds("character", HORSE)
  check(#met == 2 and met[1].npcID == 252087 and met[2].name == "Farholde Steed" and ns.Log.Kind("character", HORSE, 385),
    "also when it was met under two of them")
  ns.charDb.pages[HORSE.id] = nil
  ns.db.pages[BOAR].met, ns.charDb.pages[BOAR].met = nil, nil
end
target = boar(1125)

-- Another character: the account's page stays as it was, its own fills in.
local firstCharacter = ns.charDb
ns.charDb = {}
check(countsAre(1, 0), "another character starts with an empty journal")
target.dead = true
fire("PLAYER_TARGET_CHANGED")
check(countsAre(1, 0), "a corpse does not count for it either")
target.dead = false
m = #output + 1
fire("PLAYER_TARGET_CHANGED")
ns.db.pages[BOAR].met = nil
check(countsAre(1, 1) and ns.charDb.pages[BOAR].npcID == 1125 and ns.charDb.pages[BOAR].time == 6000
  and ns.db.pages[BOAR] == page and page.npcID == 708, "it logs its own first meeting")
check(logged("new page for this character: Crag Boar %(Dun Morogh, 1 of " .. IN_DUN_MOROGH .. "%)", m), "and says so, got " .. since(m))
check(notice.shown and notice.alpha == 0 and notice.kind.text == "New page for this character", "so does the notice")
m = slash("notice")
check(ns.db.noticeHidden == true and not notice.shown and logged("no notice", m), "/fj notice hides it")
ns.Notice.Show(ns.Pages.byID[BOAR], { account = true }, 1, 2)
check(not notice.shown, "and keeps it away")
m = slash("notice")
check(ns.db.noticeHidden == false and logged("show a notice", m), "/fj notice turns it on again")
ns.Notice.Show(ns.Pages.byID["elwynnforest-mother-fang"], { account = true }, 1, 2)
check(notice.shown and notice.kind.text == "New page, a rare one", "a rare page says so")
notice:Fire("OnUpdate", 60)
check(not notice.shown, "a long wait between frames ends it too")
do -- a great boss: larger, longer, with a sound
  local sound, realPlay = nil, PlaySound
  PlaySound = function(id) sound = id end
  ns.Notice.Show(ns.Pages.byID["onyxiaslair-onyxia"], { account = true, character = true }, 1, 1)
  check(notice.greatTitle.text == "Onyxia" and notice.title.text == "" and notice.kind.text == "A great foe is beaten"
    and notice.count.text == "Onyxia's Lair, 1 of 1. There is more to read." and type(sound) == "number",
    "a great boss has a grander notice")
  notice:Fire("OnUpdate", 7)
  check(notice.shown and notice.alpha == 1, "that stays longer")
  notice:Fire("OnUpdate", 3)
  check(not notice.shown, "but not for good")
  sound = nil
  ns.Notice.Show(ns.Pages.byID["onyxiaslair-onyxia"], { character = true }, 1, 1)
  check(notice.kind.text:find("new for this character"), "and says when it is only the character's")
  sound = nil
  ns.Notice.Show(ns.Pages.byID["elwynnforest-mother-fang"], { account = true }, 1, 2)
  check(notice.title.text == "Mother Fang" and notice.greatTitle.text == "" and sound == nil, "the next one is an ordinary one")
  notice:Fire("OnUpdate", 60)
  PlaySound = realPlay
end
ns.charDb = firstCharacter
ns.Journal.ShowTab("account")

-- Everything but the GUID hidden: the page fills in with what is known.
target = boar(1201)
target.name, target.dead = HIDDEN, HIDDEN
local realTime, realZone = time, GetRealZoneText
time, GetRealZoneText = hide, hide
fire("PLAYER_TARGET_CHANGED")
time, GetRealZoneText = realTime, realZone
page = ns.db.pages[SPOTTED]
check(page and page.npcID == 1201 and page.time == nil and page.name == nil and page.zone == nil,
  "hidden details are left out, not saved")

---------------------------------------------------------------------------
-- The journal window
---------------------------------------------------------------------------

local function select(id)
  for i, p in ipairs(ns.Pages.list) do
    if p.id == id then ns.Journal.Select(i) return i end
  end
end
check(_G.ForeverFieldJournalFrame == nil, "the window is not made before it is needed")
check(notice.shown, "the last new page's notice is still up")
m = slash("")
local journal = _G.ForeverFieldJournalFrame
check(not notice.shown, "opening the journal puts the notice away")
check(journal and journal.shown and #output == m - 1, "/fj opens the journal")
check(journal.pageTitle.text == "Snow Leopard", "it opens at the newest page, got " .. tostring(journal.pageTitle.text))
check(journal.logged.text == "Logged", "a page with no known time or zone, got " .. tostring(journal.logged.text))
check(journal.count.text == "2 of " .. IN_DUN_MOROGH, "the chapter's count, got " .. tostring(journal.count.text))

-- A filled-in page shows the creature that was met, in normal light.
local boarRow = select(BOAR)
check(journal.pageTitle.text == "Crag Boar" and journal.kind.text == "First met: Small Crag Boar", "title and name")
check(journal.logged.text == "Logged DATE5000, Dun Morogh", "time and zone, got " .. tostring(journal.logged.text))
check(journal.lit.shown and journal.lit.creature == 708 and not journal.dark.shown, "the lit model shows")
check(journal.lit.light == nil and not journal.icon.shown, "it is not darkened, and covers no icon")
check(journal.rows[boarRow].label.text:find("Crag Boar") and journal.rows[boarRow].mark.shown, "its row is named and marked")

-- A locked page gives nothing away but the silhouette, the hint and the note.
local wendigo = select("dunmorogh-wendigo")
local secretPage = ns.Pages.list[wendigo]
check(journal.dark.shown and journal.dark.creature == secretPage.model and not journal.lit.shown, "the silhouette shows")
check(journal.dark.light and journal.dark.light.ambientIntensity == 0 and journal.dark.light.diffuseIntensity == 0,
  "the silhouette is dark")
check(journal.hint.text == secretPage.hint and journal.note.text:find(secretPage.note, 1, true), "hint and note")
for _, f in ipairs({ journal.pageTitle, journal.kind, journal.logged, journal.hint, journal.note,
  journal.rows[wendigo].label }) do
  check(not f.text:find("Wendigo"), "a locked page names no creature, got " .. f.text)
end
check(journal.rows[wendigo].label.text:find("???", 1, true), "its row shows ???")

-- Targeting it while the journal is open fills the page in at once.
select(BOAR)
target = boar(1135, "Wendigo")
fire("PLAYER_TARGET_CHANGED")
check(journal.pageTitle.text == "Wendigo" and journal.kind.text == "" and journal.lit.creature == 1135,
  "the open journal turns to the new page")
check(not notice.shown, "and no notice covers it")

-- A page with several kinds: the arrows turn to the others that were met.
do
  select(BOAR)
  check(not journal.kindBefore.shown and not journal.kindAfter.shown and journal.zone.text == "Dun Morogh, 1 of 5 kinds met",
    "one kind met, nothing to turn to, got " .. journal.zone.text)
  clock, target = 6100, boar(1689, "Scarred Crag Boar")
  fire("PLAYER_TARGET_CHANGED")
  check(journal.zone.text == "Dun Morogh, 2 of 5 kinds met" and journal.lit.creature == 1689
    and journal.kind.text == "Also met: Scarred Crag Boar" and journal.logged.text == "Logged DATE6100, Dun Morogh",
    "the open page shows the new kind, got " .. journal.kind.text)
  check(journal.kindBefore.shown and journal.kindAfter.shown, "and the arrows")
  journal.kindAfter:Fire("OnClick")
  check(journal.lit.creature == 708 and journal.kind.text == "First met: Small Crag Boar"
    and journal.logged.text == "Logged DATE5000, Dun Morogh", "they go round to the first")
  journal.kindBefore:Fire("OnClick")
  check(journal.lit.creature == 1689, "and back")
  select("dunmorogh-wendigo")
  check(not journal.kindAfter.shown, "another page has none")
  target = boar(1126, "Large Crag Boar")
  fire("PLAYER_TARGET_CHANGED")
  check(journal.pageTitle.text == "Wendigo", "a new kind of a page that is not open turns no page")
  select(BOAR)
  check(journal.lit.creature == 708 and journal.zone.text:find("3 of 5"), "a page opens at the first kind")
  select("dunmorogh-rabbit")
  check(journal.zone.text == "Dun Morogh" and not journal.kindAfter.shown, "a locked page does not say how many kinds it has")
  ns.db.pages[BOAR].met, ns.charDb.pages[BOAR].met = nil, nil
  clock, target = 6000, boar(1135, "Wendigo")
  select("dunmorogh-wendigo")
end

-- The two tabs: a page the account has and this character has not.
local character, account = journal.tabs[1], journal.tabs[2]
check(account.scope == "account" and character.scope == "character", "a tab for each journal, the character's first")
ns.charDb.pages["dunmorogh-wendigo"] = nil
character:Fire("OnClick")
check(journal.pageTitle.text == "???" and journal.dark.shown and not journal.lit.shown,
  "the character's tab shows the page locked")
check(character.line.shown and not account.line.shown, "the open journal's name is underlined")
check(journal.logged.text:find("by this character") and journal.rows[wendigo].label.text:find("???", 1, true),
  "and its row, got " .. journal.logged.text)
check(journal.count.text == "2 of " .. IN_DUN_MOROGH, "with the character's count, got " .. journal.count.text)
account:Fire("OnClick")
check(journal.pageTitle.text == "Wendigo" and journal.lit.shown and not journal.dark.shown
  and journal.count.text == "3 of " .. IN_DUN_MOROGH, "the account's tab shows it filled in")
select(BOAR)
fire("PLAYER_TARGET_CHANGED")
check(journal.pageTitle.text == "Wendigo" and journal.logged.text == "Logged DATE6000, Dun Morogh"
  and ns.charDb.pages["dunmorogh-wendigo"], "the open journal turns to it")
ns.charDb.pages["dunmorogh-wendigo"].time = 7000
ns.Journal.Select(wendigo)
check(journal.logged.text:find("DATE7000"), "in the tab where it is new")
account:Fire("OnClick")
check(journal.logged.text:find("DATE6000"), "each tab has its own first meeting")

-- Turning pages goes round, and dragging turns the model.
ns.Journal.Select(1)
journal.previous:Fire("OnClick")
local LAST, SECOND = ns.Pages.chapters[#ns.Pages.chapters], ns.Pages.chapters[2]
local function shownRow(item)
  for i, row in ipairs(journal.rows) do if row.shown and row.item == item then return i, row end end
end
local _, lastRow = shownRow(LAST.pages[#LAST.pages])
check(journal.heading.label.text == LAST.title and lastRow and lastRow.mark.shown,
  "previous from the first page is the last page of the last chapter")
journal.next:Fire("OnClick")
check(journal.heading.label.text == "Dun Morogh" and journal.rows[1].mark.shown and not journal.rows[2].mark.shown,
  "next from the last page is the first")
ns.Journal.Select(IN_DUN_MOROGH)
journal.next:Fire("OnClick")
check(journal.heading.label.text == SECOND.title and journal.zone.text == SECOND.title and journal.rows[1].mark.shown
  and journal.rows[1].number.text == "1", "next from a chapter's last page opens the next chapter")
check(journal.count.text == "0 of " .. #SECOND.pages, "with its own count, got " .. journal.count.text)
ns.Journal.Select(1)
journal.rows[2]:Fire("OnClick")
check(journal.rows[2].mark.shown, "a click on a row selects it")

-- The rare creatures stand last, under a heading.
local timber = ns.Pages.byID["dunmorogh-timber"]
local heading
for i, row in ipairs(journal.rows) do
  if row.item == "Rare" then heading = i end
end
check(heading and journal.rows[heading].label.text == "Rare" and not journal.rows[heading].mouse
  and journal.rows[heading].number.text == "" and not journal.rows[heading].mark.shown, "a heading before the rare creatures")
check(heading and not journal.rows[heading - 1].item.rare and journal.rows[heading + 1].item.rare
  and journal.rows[heading + 1].number.text == tostring(heading), "right before the first, and not counted as a page")
select(timber.id)
check(journal.zone.text == "Dun Morogh, rare" and journal.pageTitle.text == "???" and journal.dark.creature == 1132,
  "a rare creature's page says so, and keeps its name to itself")
target = boar(1132, "Timber")
target.classification = "rare"
m = #output + 1
fire("PLAYER_TARGET_CHANGED")
check(journal.pageTitle.text == "Timber" and journal.lit.creature == 1132 and logged("new page: Timber", m),
  "meeting it fills its page in")
ns.db.pages[timber.id], ns.charDb.pages[timber.id] = nil, nil
select(BOAR)
local HILLSBRAD = ns.Pages.byMap[1424]
ns.Journal.Select(HILLSBRAD.first)
check(#HILLSBRAD.pages + 1 <= ns.Journal.ROWS, "a chapter that fits without scrolling")
journal.list:Fire("OnMouseWheel", -1)
check(journal.rows[1].item == HILLSBRAD.pages[1] and not journal.more.shown, "a list that fits does not scroll, and has no sign of more")
select(BOAR)
journal.rows[2]:Fire("OnClick")

-- The contents page: chapters under their continent, each with its count.
local rows = journal.rows
journal.heading:Fire("OnClick")
check(journal.heading.label.text == "Contents" and journal.count.text == "3 of " .. TOTAL,
  "the zone's name opens the contents, got " .. journal.heading.label.text .. ", " .. journal.count.text)
check(rows[1].label.text == "Eastern Kingdoms" and not rows[1].mouse and not rows[1].mark.shown, "a heading is no button")
check(rows[2].label.text == "Dun Morogh" and rows[2].count.text == "3 of " .. IN_DUN_MOROGH and rows[2].mark.shown
  and rows[2].mouse, "the chapter being read is marked")
local lochModan = shownRow(LOCH_MODAN)
check(lochModan and rows[lochModan].label.text == "Loch Modan" and rows[lochModan].count.text == "0 of " .. #LOCH_MODAN.pages
  and not rows[lochModan].mark.shown, "another chapter")
check(rows[2].number.text == "" and journal.pageTitle.text ~= "", "the right page stays as it was")
character:Fire("OnClick")
check(journal.heading.label.text == "Contents", "changing journals keeps the contents open")
account:Fire("OnClick")
rows[lochModan]:Fire("OnClick")
check(journal.heading.label.text == "Loch Modan" and journal.contents.label.text == "Contents" and rows[1].mark.shown
  and rows[1].mouse and rows[1].count.text == "" and journal.hint.text == LOCH_MODAN.pages[1].hint,
  "a click on a chapter opens its first page")
rows[4]:Fire("OnClick")
journal.contents:Fire("OnClick")
check(journal.contents.label.text == "Back" and rows[lochModan].mark.shown, "the word Contents opens it too")
journal.contents:Fire("OnClick")
check(journal.heading.label.text == "Loch Modan" and rows[4].mark.shown, "and Back returns to the page")
journal.contents:Fire("OnClick")
rows[2]:Fire("OnClick")
check(journal.heading.label.text == "Dun Morogh" and rows[2].mark.shown, "a chapter opens where it was left")

-- The search: zones, and only creatures that are in the journal on show.
do
  local box, search = journal.searchBox, journal.search
  local function found()
    local titles = {}
    for _, row in ipairs(rows) do
      if row.shown then titles[#titles + 1] = row.label.text end
    end
    return table.concat(titles, ", ")
  end
  check(not box.shown and search.label.text == "Search", "no search at first")
  search:Fire("OnClick")
  check(box.shown and focused == box and not journal.heading.shown and search.label.text == "Back" and found() == ""
    and journal.nothing.text:find("Write the name") and journal.count.text == "", "the word Search opens it, ready to type in")
  local title = journal.pageTitle.text
  box:Type(" LEOPARD ")
  check(found() == "Creatures, Snow Leopard" and rows[2].count.text == "Dun Morogh" and journal.count.text == "1 found"
    and journal.nothing.text == "" and journal.pageTitle.text == title, "it finds a page by its title, got " .. found())
  rows[2]:Fire("OnClick")
  check(journal.pageTitle.text == "Snow Leopard" and box.shown and rows[2].mark.shown and focused == nil,
    "a click shows the page beside the list, and gives the keyboard back")
  search:Fire("OnClick")
  check(not box.shown and journal.heading.shown and journal.heading.label.text == "Dun Morogh", "Back goes to its chapter")
  search:Fire("OnClick")
  check(box.text == " LEOPARD " and box.selected == box.text and found():find("Snow Leopard"), "the last search is still there")
  box:Type("small crag")
  check(found() == "Creatures, Crag Boar", "it finds a page by the name of a kind met, got " .. found())
  ns.db.pages[BOAR].met = { [1689] = { name = "НАРЁ Écaille" } }
  box:Type("нарё é")
  check(found() == "Creatures, Crag Boar", "in capitals of other alphabets too, got " .. found())
  rows[2]:Fire("OnClick")
  check(journal.lit.creature == 1689 and box.selected == nil, "and shows that kind")
  ns.db.pages[BOAR].met[1125] = {}
  ns.Journal.OnNewKind(ns.Pages.byID["dunmorogh-wendigo"], 1135)
  journal.kindAfter:Fire("OnClick")
  check(journal.lit.creature == 708, "kinds met later do not change which one is on show")
  ns.db.pages[BOAR].met = nil
  box:SetFocus()
  box:Type("rabbit")
  check(found() == "" and journal.nothing.text:find("Nothing found") and journal.count.text == "0 found"
    and not journal.nothing.text:lower():find("rabbit"), "a creature not met yet is not found")
  ns.db.pages["dunmorogh-rabbit"] = {}
  character:Fire("OnClick")
  check(found() == "" and box.shown, "nor one that only the other journal has")
  account:Fire("OnClick")
  check(found() == "Creatures, Rabbit", "which the other journal finds")
  ns.db.pages["dunmorogh-rabbit"] = nil
  box:Type("%a.[")
  check(found() == "", "what is typed is no pattern")
  box:Type("loch m")
  check(found() == "Chapters, Loch Modan" and not rows[1].mouse and rows[2].count.text == "0 of " .. #LOCH_MODAN.pages,
    "it finds chapters, got " .. found())
  rows[2]:Fire("OnClick")
  check(not box.shown and journal.heading.label.text == "Loch Modan", "and a click opens one")
  search:Fire("OnClick")
  box:Fire("OnEscapePressed")
  check(focused == nil and journal.shown, "Esc first gives the keyboard back")
  box:SetFocus()
  journal.contents:Fire("OnClick")
  check(not box.shown and focused == nil and journal.heading.label.text == "Contents", "the contents end the search")
  search:Fire("OnClick")
  journal.close:Fire("OnClick")
  check(focused == nil, "closing the journal gives the keyboard back")
  player.mapID = 1455
  slash("")
  check(not box.shown and journal.heading.shown, "and it never opens at the search")
  box.text, player.mapID = "", 1429
  box:Fire("OnTextChanged", false)
  select(BOAR)
end

-- A list longer than the page has a word that turns it, and stops at its end.
local BARRENS = ns.Pages.byMap[1413]
ns.Journal.Select(BARRENS.first)
check(journal.heading.label.text == "The Barrens" and #BARRENS.pages > ns.Journal.ROWS and journal.more.shown
  and journal.more.label.text == "More" and rows[1].item == BARRENS.pages[1], "a long chapter says that there is more")
local bottom = rows[ns.Journal.ROWS].item
journal.more:Fire("OnClick")
check(rows[1].item == bottom, "and turns to the rest, with one row still in view")
for _ = 1, 20 do journal.list:Fire("OnMouseWheel", -1) end
check(rows[ns.Journal.ROWS].item == BARRENS.pages[#BARRENS.pages] and journal.more.label.text == "To the top",
  "scrolling stops at the last page")
journal.more:Fire("OnClick")
check(rows[1].item == BARRENS.pages[1] and journal.more.label.text == "More", "from where it goes back to the top")
ns.Journal.Select(BARRENS.first + #BARRENS.pages - 1)
check(shownRow(BARRENS.pages[#BARRENS.pages]), "the selected page is in view")
journal.heading:Fire("OnClick")
check(shownRow(BARRENS) and rows[shownRow(BARRENS)].mark.shown and journal.more.shown, "so is its chapter in the contents")
for _ = 1, 20 do journal.list:Fire("OnMouseWheel", 1) end
local far = rows[ns.Journal.ROWS].item
journal.more:Fire("OnClick")
check(rows[1].item == far, "More turns the contents too")
character:Fire("OnClick")
check(rows[1].item == far, "changing journals keeps the place in the list")
account:Fire("OnClick")
journal.heading:Fire("OnClick")
journal.close:Fire("OnClick")
player.mapID = 1413
slash("")
check(shownRow(BARRENS.pages[#BARRENS.pages]) and journal.more.label.text == "To the top",
  "a long chapter opens again where it was left")
ns.Journal.Select(DUN_MOROGH.first + 1)

-- Opening the journal in a zone with a chapter opens that chapter.
local function reopen(mapID)
  player.mapID = mapID
  if journal.shown then journal.close:Fire("OnClick") end
  slash("")
  return journal.heading.label.text
end
check(reopen(1432) == "Loch Modan", "in Loch Modan it opens there")
local left = shownRow(LOCH_MODAN.pages[4])
check(left and rows[left].mark.shown, "where it was left")
check(reopen(1455) == "Loch Modan", "in a zone without pages it opens where it was left")
player.parents = { [9001] = 9000, [9000] = 1426 }
check(reopen(9001) == "Dun Morogh", "a cave's map leads to its zone")
player.parents = { [9001] = 9001 }
check(reopen(9001) == "Dun Morogh", "a map without a chapter around it changes nothing")
player.parents = {}
check(reopen(HIDDEN) == "Dun Morogh" and reopen(nil) == "Dun Morogh", "nor does a hidden map or none")
journal.heading:Fire("OnClick")
check(reopen(1426) == "Dun Morogh", "it never opens at the contents")
local realMap = C_Map
C_Map = nil
check(reopen(1432) == "Dun Morogh", "a client without maps opens where it was left")
C_Map = realMap

-- Hiding and showing the whole interface (Alt-Z) is not opening the journal.
player.mapID = 1432
journal:Fire("OnShow")
check(journal.heading.label.text == "Dun Morogh", "the interface coming back turns no page")
journal.heading:Fire("OnClick")
journal:Fire("OnShow")
check(journal.heading.label.text == "Contents", "and leaves the contents open")

-- A page filled in while the journal is closed is the one it opens at, even
-- when it stands in another zone's chapter: a bear met in Loch Modan.
journal.close:Fire("OnClick")
check(not journal.shown, "the cross closes the journal")
player.mapID, target = 1432, boar(1188, "Grizzled Black Bear")
fire("PLAYER_TARGET_CHANGED")
slash("")
check(journal.pageTitle.text == "Black Bear" and journal.kind.text == "First met: Grizzled Black Bear"
  and journal.heading.label.text == "Dun Morogh", "a new page comes before the zone, got " .. journal.pageTitle.text)
check(reopen(1432) == "Loch Modan", "but only once")
ns.db.pages["dunmorogh-black-bear"], ns.charDb.pages["dunmorogh-black-bear"] = nil, nil
player.mapID = 1429

-- In a dungeon the game hides every creature, and gives no map. The pages are
-- boss fights, and winning one fills its page in.
do
  local DEPTHS = ns.Pages.byInstance[230]
  local GERSTAHN, RING = "blackrockdepths-high-interrogator-gerstahn", "blackrockdepths-ring-of-law"
  local function filled(id) return ns.db.pages[id], ns.charDb.pages[id] end
  local function locked(id)
    local a, c = filled(id)
    return a == nil and c == nil
  end
  player.inInstance, player.instanceType, player.instanceID = true, "party", 230
  player.mapName = "Blackrock Depths"
  check(reopen(nil) == "Blackrock Depths", "in the dungeon it opens there, without a map")
  ns.Journal.Select(ns.Pages.byID[GERSTAHN].index)
  check(journal.pageTitle.text == "???" and journal.logged.text:find("Win the fight") and journal.dark.creature == 9018,
    "a locked boss page says how to fill it in")
  character:Fire("OnClick")
  check(journal.logged.text:find("by this character. Win the fight"), "in the character's journal too")
  account:Fire("OnClick")
  journal.close:Fire("OnClick")

  -- What must not fill in a page.
  m = #output + 1
  target = boar(9018, "High Interrogator Gerstahn")
  fire("PLAYER_TARGET_CHANGED")
  fire("ENCOUNTER_END", 227, "High Interrogator Gerstahn", 1, 5, 0)
  fire("ENCOUNTER_END", 227, "High Interrogator Gerstahn", 1, 5)
  fire("ENCOUNTER_END", 227, "High Interrogator Gerstahn", 1, 5, HIDDEN)
  fire("ENCOUNTER_END", HIDDEN, HIDDEN, HIDDEN, HIDDEN, 1)
  fire("BOSS_KILL", HIDDEN, HIDDEN)
  fire("BOSS_KILL")
  fire("BOSS_KILL", "227", "High Interrogator Gerstahn")
  check(locked(GERSTAHN) and #output < m, "a target, a lost fight and hidden values fill in nothing")

  -- A won fight that no page knows is kept once, so the player can report it.
  m = slash("fights")
  check(logged("no won boss fight", m) and ns.db.fights == nil, "at first there is none")
  clock, m = 8900, #output + 1
  fire("ENCOUNTER_END", 99999, "Somebody", 1, 5, 0)
  check(ns.db.fights == nil and #output < m, "a lost fight is not kept")
  fire("ENCOUNTER_END", 99999, "Somebody", 1, 5, 1)
  local kept = ns.db.fights[99999]
  check(kept and kept.name == "Somebody" and kept.zone == "Blackrock Depths" and kept.instanceID == 230 and kept.time == 8900,
    "a won one is kept")
  check(logged("does not know. /fj fights", m), "and the player is told")
  m = #output + 1
  fire("BOSS_KILL", 99999, "Somebody")
  check(ns.db.fights[99999] == kept and #output < m, "once for each fight")
  fire("BOSS_KILL", 99990, HIDDEN)
  check(ns.db.fights[99990] and ns.db.fights[99990].name == nil, "a hidden name is left out")
  fire("ENCOUNTER_END", 99991, nil, 1, 5, 1)
  fire("BOSS_KILL", 99991, "Late Name")
  check(ns.db.fights[99991].name == "Late Name", "the second event can bring the name")
  ns.db.fights[99991] = nil
  ns.db.fights.x, ns.db.fights[5], ns.db.fights[227] = {}, "damaged", { name = "Known by now" }
  ns.db.fights[6] = { name = "|cff", zone = 5, instanceID = {} }
  ns.db.fights[7], ns.db.fights[math.huge], ns.db.fights[7.5] = { name = "Half", instanceID = 230.5 }, {}, {}
  slash("fights")
  local copy = _G.ForeverFieldJournalCopyBox
  local list = copy.box.text
  check(copy.shown and focused == copy.box and copy.box.selected == list
    and list:find("^Forever Field Journal, 1.2.3, enUS\n"), "/fj fights shows a box to copy from, got " .. list)
  copy.box:Type("x")
  check(copy.box.text == list and copy.box.selected == list, "typing in it changes nothing")
  copy.box.selected = nil
  copy.box:Fire("OnMouseUp")
  check(copy.box.selected == list, "a click keeps it all selected")
  copy.box:Fire("OnEscapePressed")
  check(not copy.shown and focused == nil, "Esc closes it")
  do
    local realLocale, realAddOns = GetLocale, C_AddOns
    GetLocale, C_AddOns = function() return HIDDEN end, nil
    check(ns.CopyBox.About() == "Forever Field Journal", "a client that does not tell its version or language")
    GetLocale, C_AddOns = realLocale, realAddOns
  end
  check(list:find("99990 %(no name%), Blackrock Depths %(230%).*99999 Somebody, Blackrock Depths %(230%)") and list:find("\n6 %(no name%)")
    and list:find("\n7 Half") and not list:find("230.5") and not list:find("inf") and not list:find("7%.5")
    and not list:find("damaged") and not list:find("Known by now") and not list:find("|cff|"), "it lists them, got " .. list)
  ns.db.fights = {}
  for i = 1, 100 do ns.db.fights[i + 100000] = {} end
  fire("BOSS_KILL", 99999, "Somebody")
  check(ns.db.fights[99999] == nil, "there is an end to it")
  ns.db.fights[100001], ns.db.fights[227] = "damaged", {}
  fire("BOSS_KILL", 99999, "Somebody")
  check(ns.db.fights[99999] and not ns.db.fights[100001] and not ns.db.fights[227], "damaged and known ones make room")
  ns.db.fights = nil

  clock = 9000
  fire("ENCOUNTER_END", 227, "High Interrogator Gerstahn", 1, 5, 1)
  local a, c = filled(GERSTAHN)
  check(a and c and a.npcID == 9018 and a.time == 9000 and a.name == "High Interrogator Gerstahn"
    and a.zone == "Blackrock Depths" and c.npcID == 9018, "a won fight fills its page in, in both journals")
  check(logged(("new page: High Interrogator Gerstahn %%(Blackrock Depths, 1 of %d%%)"):format(#DEPTHS.pages), m), "and says so")
  m, clock = #output + 1, 9100
  fire("BOSS_KILL", 227, "High Interrogator Gerstahn")
  check(filled(GERSTAHN).time == 9000 and #output < m, "the second event for one fight changes nothing")
  slash("")
  check(journal.pageTitle.text == "High Interrogator Gerstahn" and journal.lit.creature == 9018
    and journal.logged.text == "Logged DATE9000, Blackrock Depths" and journal.kind.text == "", "the journal opens at the page")

  -- A client in another language names the fight in it.
  ns.charDb.pages[GERSTAHN].name, ns.db.pages[GERSTAHN].name = "Grossinquisitorin", "Grossinquisitorin"
  ns.Journal.Select(ns.Pages.byID[GERSTAHN].index)
  check(journal.pageTitle.text == "High Interrogator Gerstahn" and journal.kind.text == "", "a fight is not somebody first met")

  -- BOSS_KILL alone is enough, and so is a fight whose name is hidden.
  fire("BOSS_KILL", 230, HIDDEN)
  check(filled(RING) and filled(RING).name == nil and filled(RING).npcID == 10096 and journal.pageTitle.text == "Ring of Law"
    and journal.lit.creature == 10096, "a hidden name is left out, and the open journal turns to the page")

  -- A hidden instance, or a client that cannot tell, falls back on the map.
  ns.Journal.Select(1)
  player.instanceID = HIDDEN
  check(reopen(1432) == "Loch Modan", "a hidden instance falls back on the map")
  local realInfo = GetInstanceInfo
  GetInstanceInfo = nil
  check(reopen(1426) == "Dun Morogh", "and so does a client without the function")
  GetInstanceInfo = realInfo

  -- The game may know one fight by several IDs: each of them fills the page in.
  local AKUMAI, CHILLHOWL = "blackfathomdeeps-akumai", "barrowdeeps-chillhowl"
  for _, encounterID in ipairs({ 226, 2767, 2910 }) do
    ns.db.pages[AKUMAI], ns.charDb.pages[AKUMAI] = nil, nil
    fire("BOSS_KILL", encounterID, "Aku'mai")
    check(filled(AKUMAI) and filled(AKUMAI).npcID == 4829, "fight " .. encounterID .. " fills in its page")
  end

  -- An ID that no list has: the name finds the page. A hidden name finds nothing.
  local EMPEROR, SNEED = "blackrockdepths-emperor-dagran-thaurissan", "thedeadmines-sneed"
  fire("ENCOUNTER_END", 2790, "Emperor Dagran Thaurissan", 1, 5, 1)
  check(filled(EMPEROR), "the Emperor's fight fills in his page by the ID the game gave")
  fire("ENCOUNTER_END", 99998, HIDDEN, 1, 5, 1)
  fire("ENCOUNTER_END", 99998, nil, 1, 5, 1)
  fire("ENCOUNTER_END", 99998, "Sneed", 1, 5, 0)
  check(locked(SNEED), "an unknown fight with no name, or a lost one, fills in nothing")
  fire("ENCOUNTER_END", 99998, "Sneed", 1, 5, 1)
  check(filled(SNEED) and filled(SNEED).npcID == 643, "an unknown ID is looked up by the fight's name")
  ns.db.fights, ns.db.pages[SNEED], ns.charDb.pages[SNEED] = nil, nil, nil
  m = #output + 1
  fire("ENCOUNTER_END", 99998, "Sneed", 1, 5, 1)
  check(filled(SNEED) and ns.db.fights[99998].name == "Sneed" and logged("new page: Sneed", m) and not logged("does not know", m),
    "its ID is kept, without asking for a report")
  ns.db.fights = nil

  -- A great boss has a tale. A locked page only says that there is one.
  player.instanceType, player.instanceID, player.mapName = "raid", 3052, "Barrow Deeps"
  check(reopen(nil) == "Barrow Deeps", "in a raid it opens there")
  local great = ns.Pages.byID[CHILLHOWL]
  ns.Journal.Select(great.index)
  check(journal.kind.text:find("more to read") and journal.tale.text == "", "a locked page keeps its tale back")
  fire("ENCOUNTER_END", 3491, "Chillhowl", 1, 10, 1)
  check(journal.pageTitle.text == "Chillhowl" and journal.tale.text == great.tale and journal.kind.text == "",
    "once the boss is beaten, the tale shows")
  ns.Journal.Select(ns.Pages.byID[RING].index)
  check(journal.tale.text == "", "other pages have none")

  for _, id in ipairs({ GERSTAHN, RING, AKUMAI, CHILLHOWL, EMPEROR, SNEED }) do ns.db.pages[id], ns.charDb.pages[id] = nil, nil end
  player.inInstance, player.instanceType, player.instanceID = false, "none", nil
  player.mapName, player.mapID = "Dun Morogh", 1429
  target = boar()
  ns.Journal.Select(DUN_MOROGH.first + 1)
end

-- The help line shows only while the cursor is on the creature.
check(not journal.help.shown, "no help line at first")
journal.box:Fire("OnEnter")
check(journal.help.shown, "pointing at the creature shows how to turn it")
journal.box:Fire("OnLeave")
check(not journal.help.shown, "and only then")
journal.box:Fire("OnEnter")
reopen(1429)
check(not journal.help.shown, "closing the journal takes it away")

-- A locked model that cannot be darkened is never shown: it would give the
-- creature away.
modelMissing = { SetLight = true }
select("dunmorogh-rabbit")
check(not journal.dark.shown and not journal.lit.shown and journal.icon.shown and journal.mark.shown,
  "without SetLight the ? icon shows instead")
modelMissing = { SetCreature = true }
select(BOAR)
check(not journal.lit.shown and journal.icon.shown and not journal.mark.shown, "a met creature's icon has no ?")
modelMissing = {}

-- A creature that glows would show through the silhouette: its locked page
-- never asks for the model, and once met it shows like any other.
do
  local DROUGHT = "thousandneedles-ravaging-drought-elemental"
  local page = ns.Pages.byID[DROUGHT]
  select("dunmorogh-rabbit")
  local darkAsked, litAsked = journal.dark.asked, journal.lit.asked
  journal.box:Fire("OnEnter")
  check(journal.help.shown, "the help line shows over a silhouette")
  select(DROUGHT)
  check(not journal.help.shown, "but there is nothing to turn on a page without a model")
  journal.box:Fire("OnEnter")
  check(not journal.help.shown, "even when the cursor comes back")
  check(not journal.dark.shown and not journal.lit.shown and journal.icon.shown and journal.mark.shown,
    "a locked page of a glowing creature shows the ? icon")
  check(journal.dark.creature == nil and journal.lit.creature == nil, "and neither model keeps a creature")
  journal:Fire("OnUpdate", 5)
  journal.box:Fire("OnMouseWheel", 1)
  journal.dark:Fire("OnModelLoaded")
  check(journal.dark.asked == darkAsked and journal.lit.asked == litAsked and not journal.dark.shown and journal.mark.shown,
    "and no model is asked for later")
  for _, saved in ipairs({ ns.db, ns.charDb }) do
    saved.pages[DROUGHT] = { npcID = page.model, time = 6500, name = "Ravaging Drought Elemental" }
  end
  select(DROUGHT)
  check(journal.lit.shown and journal.lit.creature == page.model and journal.lit.light == nil
    and not journal.mark.shown, "a glowing creature that was met shows in normal light")
  ns.db.pages[DROUGHT], ns.charDb.pages[DROUGHT] = nil, nil
  select("dunmorogh-rabbit")
  check(journal.dark.shown and journal.dark.light and not journal.mark.shown, "the next page has its silhouette")
end

-- A model that is slow to load: the icon shows, and the client is asked again.
local dark, lit = journal.dark, journal.lit
local function tick(seconds) journal:Fire("OnUpdate", seconds or 0.02) end
local function loading() return journal.icon.shown and journal.mark.shown and dark.shown end
world.slowModel = true
select("dunmorogh-rabbit")
local asked = dark.asked
check(loading(), "the ? icon shows while the model loads")
tick(1)
check(dark.asked == asked, "the client is not asked again at once")
tick(2)
check(dark.asked == asked + 1 and loading(), "after a while it is")
dark:Fire("OnModelLoaded")
check(loading(), "a load without a model does not count")
dark:Load()
check(dark.light and dark.shown and not journal.icon.shown and not journal.mark.shown,
  "once loaded it is darkened and the icon goes")
tick(10)
check(dark.asked == asked + 1, "a loaded model is not asked for again")

-- A load the client does not announce is noticed, and never stays lit.
select("dunmorogh-leper-gnome")
dark:Load(true)
check(dark.light == nil and loading(), "an unannounced load")
tick()
check(dark.light and not journal.icon.shown and not journal.mark.shown, "is darkened and counts on the next frame")
dark.light = nil
tick()
check(dark.light ~= nil, "a loaded silhouette is kept dark too")

-- From one locked page to another: the first one's late load, or the display
-- ID it left behind, is not taken for the second one's model.
select("dunmorogh-wendigo")
select("dunmorogh-rabbit")
dark:Fire("OnModelLoaded")
check(loading(), "a late load of the page before does not count")
dark:Load()
world.staleDisplay = true
select("dunmorogh-leper-gnome")
tick()
check(dark.display == 1721 and loading(), "a stale display ID does not count")
select("dunmorogh-rabbit")
check(dark.shown and not journal.icon.shown, "unless it is the same creature's, as when changing tabs")
world.staleDisplay = false

select("dunmorogh-frostmane-troll")
asked = dark.asked
for _ = 1, 20 do tick(3) end
check(dark.asked == asked + 4, "five tries at most, got " .. dark.asked - asked + 1)
dark:Load(true)
tick()
check(dark.light and not journal.icon.shown, "a load after the last try still counts")

select("dunmorogh-rabbit")
select(BOAR)
asked = dark.asked
tick(3)
check(dark.asked == asked, "a page turned away from is not asked for")
dark:Fire("OnModelLoaded")
check(journal.icon.shown and lit.light == nil, "a late load of another page's model changes nothing")
world.slowModel = false

-- A load that fails to darken hides the model, even if it worked before.
select("dunmorogh-rabbit")
modelMissing = { SetLight = true }
tick()
check(not dark.shown and loading() == false and journal.icon.shown and journal.mark.shown, "it can be hidden later on too")
modelMissing = {}
dark:Load()
tick()
check(not dark.shown and journal.icon.shown, "and stays hidden")

-- Dragging turns the model; another page starts facing front again.
select("dunmorogh-rabbit")
cursorX = 0
journal.box:Fire("OnMouseDown")
cursorX = 50
journal.box:Fire("OnUpdate")
journal.box:Fire("OnMouseUp")
check(dark.facing == 1, "dragging turns the model")
dark.facing = 0
dark:Load()
check(dark.facing == 1, "a load keeps the facing")
select(BOAR)
check(lit.facing == 0, "the next page faces front")

-- The wheel zooms the creature, locked or not, and a load keeps the zoom.
local function wheel(delta, times)
  for _ = 1, times or 1 do journal.box:Fire("OnMouseWheel", delta) end
end
check(lit.zoom == 0 and lit.distance == 1, "a page starts with the whole creature")
wheel(1, 3)
check(math.abs(lit.zoom - 0.3) < 0.001 and lit.distance == 1, "scrolling up zooms in")
wheel(1, 50)
check(lit.zoom == 1, "as far as its face")
wheel(-1, 12)
check(lit.zoom == 0 and math.abs(lit.distance - 1.4) < 0.001, "scrolling down zooms out past the whole creature")
wheel(-1, 50)
check(lit.zoom == 0 and lit.distance == 2, "but not without end")
select("dunmorogh-rabbit")
check(dark.zoom == 0 and dark.distance == 1, "the next page is not zoomed")
wheel(1, 2)
dark.zoom = 0
dark:Load()
check(math.abs(dark.zoom - 0.2) < 0.001 and dark.light, "a silhouette zooms too, and a load keeps its zoom")
wheel(1)
check(dark.light ~= nil, "zooming keeps it dark")
world.slowModel = true
select("dunmorogh-leper-gnome")
wheel(1, 2)
dark.zoom = 0
dark:Load(true)
tick()
check(math.abs(dark.zoom - 0.2) < 0.001 and dark.light, "an unannounced load keeps the zoom too")
world.slowModel = false
select("dunmorogh-rabbit")
modelMissing = { SetPortraitZoom = true, SetCamDistanceScale = true }
wheel(1)
check(dark.shown, "a client without zoom still shows the creature")
modelMissing = {}
select(BOAR)
slash("")
check(not journal.shown, "/fj closes the journal")

-- Damaged saved pages: a wrong entry is locked, wrong fields are left out.
ns.db.pages = {
  [BOAR] = { npcID = 299, time = "soon", name = "Boar|cffff0000", zone = 7 },
  [SPOTTED] = "yes",
  ["no-such-page"] = { npcID = 1 },
}
player.mapID = 1455 -- no chapter
slash("")
check(ns.Log.Count("account") == 1 and journal.pageTitle.text == "Crag Boar", "a damaged entry still opens its page")
check(journal.lit.creature == ns.Pages.byID[BOAR].model and journal.kind.text == "" and journal.logged.text == "Logged",
  "its wrong fields are left out")

-- A creature that has moved to another page since it was met: its old page stays
-- filled in, but does not put the creature's name under another one's model.
local OLD, NEW = "wetlands-highland-spider", "wetlands-fen-creeper"
ns.db.pages[OLD] = { npcID = 260808, name = "Highland Horror", time = 6600, zone = "Wetlands" }
select(OLD)
check(journal.pageTitle.text == "Highland Spider" and journal.lit.creature == ns.Pages.byID[OLD].model
  and journal.kind.text == "", "a moved creature's name leaves its old page")
check(journal.logged.text:find("Wetlands", 1, true), "which stays filled in, with its zone")
check(not ns.Log.Entry("account", ns.Pages.byID[NEW]), "and its new page is still to be found")
ns.db.pages[OLD] = nil
slash("")

-- More pages than rows, and a client without PlayerModel: a second copy of
-- Journal.lua with its own page list.
world.noModel = true
local many = {}
for i = 1, 40 do
  many[i] = { id = "page-" .. i, title = "Title " .. i, npcs = { i }, model = i, hint = "h", note = "n", index = i }
end
local zone = { title = "Zone", continent = "Continent", mapID = 1, first = 1, pages = many }
for i, p in ipairs(many) do p.chapter, p.rare, p.kinds = zone, i > 10 or nil, 1 end
local ns3 = setmetatable({ Pages = { list = many, chapters = { zone }, byNpc = {}, byID = {}, byMap = {}, byInstance = {},
  byEncounter = {}, byFightName = {}, KindOf = ns.Pages.KindOf },
  OnEvent = function() end, AddCommand = function() end },
  { __index = ns })
assert(loadfile("Log.lua"))(ADDON, setmetatable({ OnEvent = function() end, AddCommand = function() end }, {
  __index = ns3, __newindex = function(_, key, value) rawset(ns3, key, value) end }))
assert(loadfile("Journal.lua"))(ADDON, ns3)
ns3.Journal.Toggle()
local long = _G.ForeverFieldJournalFrame
check(long.tabs[1].scope == "character" and long.tabs[1].line.shown and not long.tabs[2].line.shown,
  "the journal opens on the character's pages")
check(long ~= journal and long.shown and long.icon.shown and long.mark.shown, "without PlayerModel the ? icon shows")
check(long.rows[1].item.index == 1 and long.rows[ns.Journal.ROWS].shown, "every row is used")
long.list:Fire("OnMouseWheel", -1)
check(long.rows[1].item.index == 4, "the wheel scrolls the list")
long.list:Fire("OnMouseWheel", -100)
check(long.rows[ns.Journal.ROWS].item.index == 40, "the list stops at its end")
ns3.Journal.Select(1)
check(long.rows[1].item.index == 1 and long.rows[1].mark.shown, "selecting a page scrolls to it")
long.previous:Fire("OnClick")
check(long.rows[ns.Journal.ROWS].item.index == 40 and long.rows[ns.Journal.ROWS].mark.shown, "also at the other end")
ns3.Journal.Select(11)
check(long.rows[1].item == "Rare" and long.rows[2].mark.shown, "going up to the first rare page shows its heading too")
ns3.Journal.Select(ns.Journal.ROWS + 11)
check(long.rows[ns.Journal.ROWS].mark.shown, "going down counts the heading")
world.noModel = false

-- Every image the journal asks for is in the Textures folder. The game shows
-- a missing one as a green square.
local images, shipped = 0, {}
for _, name in ipairs(TEXTURE_FILES or {}) do shipped[name] = true end
for path in pairs(artUsed) do
  images = images + 1
  local name = path:match("^Interface\\AddOns\\ForeverFieldJournal\\Textures\\(%w+)$")
  check(name, "an image outside the addon's folder: " .. path)
  check(not TEXTURE_FILES or shipped[tostring(name) .. ".blp"], "a missing image: " .. path)
end
check(images == 5, "the journal and the notice use their five images, got " .. images)

---------------------------------------------------------------------------
-- The minimap button
---------------------------------------------------------------------------

check(_G.ForeverFieldJournalMinimapButton == nil, "no minimap button before login")
ns.db.minimapAngle = 0
fire("PLAYER_LOGIN")
local mini = _G.ForeverFieldJournalMinimapButton
check(mini and mini.shown and mini.x == 75 and math.abs(mini.y) < 0.001, "the button sits on the map's edge")
check(not journal.shown, "the journal is closed")
mini:Fire("OnClick")
check(journal.shown, "a click opens the journal")
mini:Fire("OnClick")
check(not journal.shown, "another closes it")

mini:Fire("OnEnter")
check(GameTooltip.shown and table.concat(GameTooltip.lines, "\n"):find("1 of " .. TOTAL), "its tooltip has the count")
mini:Fire("OnDragStart")
check(not GameTooltip.shown, "dragging hides the tooltip")
cursorX, cursorY = 250, 300 -- straight above the map's center, in screen pixels
mini:Fire("OnUpdate")
check(math.abs(ns.db.minimapAngle - 90) < 0.001 and math.abs(mini.x) < 0.001 and math.abs(mini.y - 75) < 0.001,
  "it follows the cursor, got " .. ns.db.minimapAngle)
mini:Fire("OnEnter")
check(not GameTooltip.shown, "no tooltip while it is dragged")
cursorX, cursorY = 400, 200 - 1e-14
Minimap.GetCenter = function() return 500, 400 + 1e-13 end
mini:Fire("OnUpdate")
check(ns.db.minimapAngle < 360, "an angle just below zero does not become 360")
Minimap.GetCenter = function() return 500, 400 end
cursorX, cursorY = 250, 100
mini:Fire("OnUpdate")
check(math.abs(ns.db.minimapAngle - 270) < 0.001, "an angle below the center stays positive")
mini:Fire("OnDragStop")
cursorX = 400
mini:Fire("OnUpdate")
check(math.abs(ns.db.minimapAngle - 270) < 0.001, "it stays where it is dropped")
mini:Fire("OnDragStart")
mini:Fire("OnHide")
mini:Fire("OnUpdate")
check(math.abs(ns.db.minimapAngle - 270) < 0.001, "hiding it ends a drag")

ns.db.minimapAngle = 45
GetMinimapShape = function() return "SQUARE" end
ns.MinimapButton.Update()
check(math.abs(mini.x - 75) < 0.001 and math.abs(mini.y - 75) < 0.001, "on a square map it sits in the corner")
GetMinimapShape = nil

m = slash("minimap")
check(ns.db.minimapHidden == true and not mini.shown and logged("button hidden", m), "/fj minimap hides it")
fire("PLAYER_LOGIN")
check(not mini.shown, "it stays hidden at the next login")
m = slash("minimap")
check(ns.db.minimapHidden == false and mini.shown and logged("button shown", m), "/fj minimap shows it again")
for _, bad in ipairs({ -5, 360, 0 / 0, 1 / 0 }) do
  ns.db.minimapAngle = bad
  ns.MinimapButton.Update()
  check(ns.db.minimapAngle == 200, "a damaged angle is reset: " .. tostring(bad))
end

---------------------------------------------------------------------------
-- The window's place and size, and the options page
---------------------------------------------------------------------------

do
  check(optionsPage and optionsPage.name == "Forever Field Journal", "the options page is made at login")
  slash("")
  check(journal.scale == 1 and journal.x == 0 and journal.y == 0, "the journal starts in the middle")
  -- Dropped with its center at 700, 500; the screen's is at 800, 450.
  journal.centerX, journal.centerY = 700, 500
  journal:Fire("OnDragStop")
  check(ns.db.windowX == -100 and ns.db.windowY == 50 and journal.x == -100 and journal.y == 50 and journal.userPlaced == false,
    "where it is dropped is kept")
  m = slash("size 80%")
  check(ns.db.windowSize == 80 and journal.scale == 0.8 and math.abs(journal.x + 125) < 0.001 and math.abs(journal.y - 62.5) < 0.001
    and logged("80 percent", m), "/fj size keeps its center in place, got " .. tostring(journal.x))
  journal.centerX, journal.centerY = 875, 625 -- the same place, in its own scale
  journal:Fire("OnDragStop")
  check(ns.db.windowX == -100 and ns.db.windowY == 50, "a smaller window is measured in its own scale")
  slash("size 500")
  check(ns.db.windowSize == 130, "no larger than fits")
  slash("size 1")
  check(ns.db.windowSize == 60, "no smaller than can be read")
  m = slash("size big|x")
  check(ns.db.windowSize == 60 and logged('not "big||x"', m), "a wrong size is refused and quoted")
  slash("size")
  check(ns.db.windowSize == 100 and ns.db.windowX == 0 and journal.scale == 1 and journal.x == 0, "/fj size alone puts it back")
  ns.db.windowX, ns.db.windowY, ns.db.windowSize = 0 / 0, 1 / 0, 0 / 0
  ns.Journal.SetSize(100)
  check(ns.db.windowX == 0 and ns.db.windowY == 0 and journal.x == 0, "a damaged place is reset")

  -- The tab the player chose opens first at the next login.
  journal.tabs[1]:Fire("OnClick")
  check(ns.db.tab == "character", "the tab is kept")
  ns.db.tab = "account"
  fire("PLAYER_LOGIN")
  slash("")
  slash("")
  check(journal.tabs[2].line.shown, "and opens first")
  ns.db.tab = "bogus"
  fire("PLAYER_LOGIN")
  check(journal.shown, "a damaged one changes nothing")
  journal.tabs[2]:Fire("OnClick")
  slash("")

  local page = optionsPage
  m = slash("options")
  check(optionsOpened == 77 and #output < m, "/fj options opens the page")
  optionsOpened, inLockdown = nil, true
  m = slash("options")
  check(optionsOpened == nil and logged("cannot open in combat", m), "but not in combat")
  inLockdown = false
  page:Show()
  check(#page.checks == 3 and page.checks[1].checked and page.checks[2].checked and page.checks[3].checked
    and page.size.text == "Size of the journal: 100%", "everything is on at first")
  ns.db.windowSize = 72.5
  page:Hide()
  page:Show()
  check(page.size.text:find("72%%"), "a damaged size is shown whole")
  ns.db.windowSize = 0 / 0
  page:Hide()
  page:Show()
  check(page.size.text:find("100%%") and ns.db.windowSize == 100, "or reset")
  for i, key in ipairs({ "minimapHidden", "noticeHidden", "tooltipHidden" }) do
    page.checks[i].checked = false
    page.checks[i]:Fire("OnClick")
    check(ns.db[key] == true, key .. " is set")
  end
  check(not mini.shown, "the minimap button goes at once")
  slash("notice")
  page:Hide()
  page:Show()
  check(page.checks[2].checked and not page.checks[1].checked, "the page shows what a command changed")
  for i = 1, 3 do
    page.checks[i].checked = true
    page.checks[i]:Fire("OnClick")
  end
  check(mini.shown and not ns.db.noticeHidden and not ns.db.tooltipHidden, "and they go on again")
  page.larger:Fire("OnClick")
  check(ns.db.windowSize == 110 and page.size.text:find("110%%"), "Larger")
  page.smaller:Fire("OnClick")
  page.smaller:Fire("OnClick")
  check(ns.db.windowSize == 90 and journal.scale == 0.9, "Smaller")
  page.reset:Fire("OnClick")
  check(ns.db.windowSize == 100 and page.size.text:find("100%%"), "Reset")
  m = #output + 1
  page.fights:Fire("OnClick")
  check(logged("no won boss fight", m), "the boss fights to report")

  -- A client without such options.
  local realSettings, open = Settings, nil
  Settings = nil
  local login
  local ns5 = setmetatable({ OnEvent = function(_, fn) login = fn end, AddCommand = function(_, _, fn) open = fn end },
    { __index = ns })
  assert(loadfile("Options.lua"))(ADDON, ns5)
  login()
  m = #output + 1
  open()
  check(logged("no options page", m), "a client without options pages says so")
  Settings = realSettings
end

---------------------------------------------------------------------------
-- The tooltip line
---------------------------------------------------------------------------

-- What the line says on the tooltip of a creature, or nil without one.
local function tip(data)
  GameTooltip.lines = {}
  if GameTooltip.cleared then GameTooltip.cleared() end
  for _, fn in ipairs(tooltipCalls) do fn(GameTooltip, data) end
  check(#GameTooltip.lines <= 1, "the line is there once")
  return GameTooltip.lines[1]
end
local function guidOf(npcID, kind) return ("%s-0-4372-0-21-%d-00003A5E2F"):format(kind or "Creature", npcID) end
check(#tooltipCalls > 0 and GameTooltip.cleared, "the line is set up at login")
do
  local accountPages, characterPages = ns.db.pages, ns.charDb.pages
  local output0, filled = #output, { [BOAR] = { npcID = 1125 } }
  ns.db.pages, ns.charDb.pages = nil, nil
  local RABBIT = "dunmorogh-rabbit"
  local text = tip({ guid = guidOf(721) })
  check(text == "Not in your field journal yet", "a creature not met yet, got " .. tostring(text))
  check(ns.db.pages == nil and ns.charDb.pages == nil and #output == output0, "pointing at it fills in nothing")
  ns.db.pages = filled
  check(tip({ guid = guidOf(1125) }) == "Not in this character's field journal yet", "met by another character")
  ns.charDb.pages = filled
  check(tip({ guid = guidOf(1125) }) == "In your field journal", "met")
  check(tip({ guid = guidOf(708) }) == "This kind is not in your field journal yet", "another kind on its page")
  ns.db.pages = { [BOAR] = { npcID = 1125, met = { [708] = {} } } }
  check(tip({ guid = guidOf(708) }) == "This kind is not in this character's field journal yet", "met by another character")
  target = boar(708, "Small Crag Boar")
  fire("PLAYER_TARGET_CHANGED")
  check(_G.GameTooltipTextLeft1.text == "In your field journal", "a click puts the tooltip right")
  filled[BOAR].met, ns.db.pages = nil, filled
  target = boar()
  check(tip({ guid = guidOf(721) }) == "Not in your field journal yet" and not ns.Log.Entry("account", ns.Pages.byID[RABBIT]),
    "another creature is not")

  -- Without a line: no page, not a creature, or hidden.
  for name, data in pairs({ ["a creature without a page"] = { guid = guidOf(299) }, ["a pet"] = { guid = guidOf(1125, "Pet") },
    ["a player"] = { guid = "Player-970-0002FD64" }, ["a bad GUID"] = { guid = 5 }, ["a hidden GUID"] = { guid = HIDDEN },
    ["no unit"] = {} }) do
    check(tip(data) == nil, "no line for " .. name)
  end
  check(tip(HIDDEN) == nil, "no line for hidden data")
  local realCheck = issecrettable
  issecrettable = function() return true end
  check(tip({ guid = guidOf(1125) }) == nil, "no line when the data's fields are hidden")
  issecrettable = realCheck

  -- Data without a GUID: the tooltip's unit is asked.
  GameTooltip.unitName, GameTooltip.unit, mouseoverGUID = "Crag Boar", "mouseover", guidOf(1125)
  check(tip({}) == "In your field journal", "the unit's GUID will do")
  mouseoverGUID = HIDDEN
  check(tip({}) == nil, "unless it is hidden")
  GameTooltip.unit = HIDDEN
  check(tip({}) == nil, "or the unit is")
  GameTooltip.unitName, GameTooltip.unit = nil, nil

  -- Built again without being cleared; another tooltip; a forbidden one.
  tip({ guid = guidOf(1125) })
  tooltipCalls[1](GameTooltip, { guid = guidOf(1125) })
  check(#GameTooltip.lines == 1, "a tooltip built again has no second line")
  GameTooltip.cleared()
  local other = { AddLine = function() error("not this one") end }
  tooltipCalls[1](other, { guid = guidOf(1125) })
  GameTooltip.forbidden = true
  check(tip({ guid = guidOf(1125) }) == nil, "a forbidden tooltip is left alone")
  GameTooltip.forbidden = nil

  -- The creature is clicked while its tooltip is up: the line is put right.
  ns.db.pages, ns.charDb.pages = nil, nil
  local label = _G.GameTooltipTextLeft1
  tip({ guid = guidOf(1125) })
  target = boar()
  fire("PLAYER_TARGET_CHANGED")
  check(label.text == "In your field journal", "a filled page puts the tooltip right, got " .. label.text)
  ns.db.pages, ns.charDb.pages = nil, nil
  tip({ guid = guidOf(721) })
  fire("PLAYER_TARGET_CHANGED")
  check(label.text == "Not in your field journal yet", "but not another creature's")
  ns.db.pages, ns.charDb.pages = nil, nil
  tip({ guid = guidOf(1125) })
  label.text = "Level 5 Beast"
  fire("PLAYER_TARGET_CHANGED")
  check(label.text == "Level 5 Beast", "nor a line that has become something else")
  ns.db.pages, ns.charDb.pages = nil, nil
  tip({ guid = guidOf(1125) })
  label.text = HIDDEN
  fire("PLAYER_TARGET_CHANGED")
  check(rawequal(label.text, HIDDEN), "nor a hidden one")
  label.text = ""

  -- A new page while the notice is fading starts it again.
  notice:Fire("OnUpdate", 5)
  ns.Notice.Show(ns.Pages.byID[RABBIT], { account = true }, 2, 3)
  check(notice.alpha == 0 and notice.title.text == "Rabbit", "a new notice replaces the last")
  ns.Notice.Hide()
  ns.db.pages, ns.charDb.pages = filled, filled

  m = slash("tooltip")
  check(ns.db.tooltipHidden == true and logged("no line", m) and tip({ guid = guidOf(1125) }) == nil, "/fj tooltip turns it off")
  m = slash("tooltip")
  check(ns.db.tooltipHidden == false and tip({ guid = guidOf(1125) }) ~= nil, "and on again")
  ns.db.pages, ns.charDb.pages = accountPages, characterPages
end

---------------------------------------------------------------------------
-- The page check
---------------------------------------------------------------------------

do
  local chapter = ns.Pages.byMap[1426] -- Dun Morogh
  local creatures = {}
  for _, page in ipairs(chapter.pages) do
    for _, npcID in ipairs(page.npcs) do creatures[#creatures + 1] = npcID end
  end
  local shared -- a page with two creatures or more
  for _, page in ipairs(chapter.pages) do
    if #page.npcs > 1 then shared = shared or page end
  end

  player.mapID, player.parents = 9999, {}
  m = slash("check")
  check(logged("no chapter for this zone", m) and ns.db.check == nil, "without a chapter nothing is checked")
  m = slash("check no|where")
  check(logged('no chapter called "no||where"', m), "an unknown zone is echoed quoted")
  m = slash("check stop")
  check(logged("no check is going on", m), "nothing to stop")

  -- The window is the only frame with slots.
  local function window()
    for _, f in ipairs(frames) do
      if rawget(f, "slots") then return f end
    end
  end
  local function wait(seconds)
    for _ = 1, math.floor(seconds / 0.125) do window():Fire("OnUpdate", 0.125) end
  end

  -- The zone the player is in, with every model at hand. One creature of a
  -- shared page has another shape.
  player.mapID = 1426
  world.files = { [shared.npcs[2]] = 501 }
  m = slash("check")
  check(logged(("models of %d creatures of Dun Morogh"):format(#creatures), m), "the player's zone, got " .. since(m))
  check(window().shown and #window().slots > 1, "the window shows")
  m = slash("check all")
  check(logged("going on already", m), "one check at a time")
  wait(60)
  check(not window().shown, "the window goes when it is done")
  check(logged(("Dun Morogh: %d creatures checked, 0 without a model, 1 pages with different models"):format(#creatures), m),
    "the summary, got " .. since(m))
  local saved = ns.db.check
  check(saved.time == time(), "when it was is saved")
  for _, npcID in ipairs(creatures) do
    local entry = saved.creatures[npcID]
    check(entry and entry.display == 1000 + npcID and entry.file == (world.files[npcID] or 500) and entry.tries == 1 and not entry.unsure,
      "creature " .. npcID .. " is saved")
  end

  -- The name of a group checks all its chapters.
  local raiders = 0
  for _, chapter in ipairs(ns.Pages.chapters) do
    if chapter.continent == "Raids" then
      for _, page in ipairs(chapter.pages) do raiders = raiders + #page.npcs end
    end
  end
  m = slash("check raids")
  check(raiders > 0 and logged(("models of %d creatures of Raids"):format(raiders), m), "a group is checked whole, got " .. since(m))
  wait(60)
  check(logged(("Raids: %d creatures checked"):format(raiders), m), "to its end")
  for npcID in pairs(saved.creatures) do
    if ns.Pages.byNpc[npcID].encounter then saved.creatures[npcID], saved.seen[npcID] = nil, nil end
  end

  -- Every model a creature comes with is kept, over all checks.
  local other = shared.npcs[1]
  check(#saved.seen[other] == 1 and saved.seen[other][1].file == 500 and saved.seen[other][1].display == 1000 + other,
    "the model is kept")
  world.files[other] = 502
  m = slash("check Dun Morogh")
  wait(60)
  check(#saved.seen[other] == 2 and saved.seen[other][2].file == 502, "another model is added")
  check(logged("1 creatures with more than one model so far", m), "and counted, got " .. since(m))
  m = slash("check Dun Morogh")
  wait(60)
  check(#saved.seen[other] == 2, "a model seen before is not added again")
  world.files[other] = nil

  -- Models that never come, but for one that comes late. Stopping keeps what
  -- was found, and an older result does not stay.
  world.slowModel = true
  m = slash("check dun morogh")
  wait(1)
  local late = window().slots[1]
  local lateID = late.model.creature
  check(lateID == creatures[1] and late.model.asked > 1, "a model that does not come is asked for again")
  late.model:Load(true)
  wait(0.5)
  check(saved.creatures[lateID] and saved.creatures[lateID].tries > 1, "a late model is saved")
  check(late.model.creature ~= lateID, "and the slot goes on")
  check(saved.creatures[creatures[2]] == nil, "an older result does not stay")
  window().close:Fire("OnClick")
  check(not window().shown and logged("stopped early: 1 creatures checked, 0 without", m), "the close button stops it")

  m = slash("check Dun Morogh")
  wait(5)
  check(next(saved.creatures) == nil, "a model that did not come gets a second round before it counts as missing")
  wait(600)
  check(not window().shown and logged(("%d creatures checked, %d without a model, 0 pages"):format(#creatures, #creatures), m),
    "all are missing in the end, got " .. since(m))
  check(saved.creatures[lateID].file == nil and saved.creatures[lateID].tries == 16,
    "a missing model is saved, with the tries of both rounds")

  -- One creature that does not come: its second round waits, though the queue
  -- is empty.
  world.slowModel, world.slowCreature = false, creatures[1]
  m = slash("check Dun Morogh")
  local slots = window().slots
  local function working()
    local count = 0
    for _, slot in ipairs(slots) do
      if slot.job then count = count + 1 end
    end
    return count
  end
  wait(3)
  check(working() == 1, "the others are done")
  wait(4)
  check(window().shown and working() == 0, "the second round gives the server time")
  wait(3)
  check(working() == 1 and saved.creatures[creatures[1]] == nil, "then it begins")
  wait(4)
  check(not window().shown and logged("creatures checked, 1 without a model", m), "and ends the check")
  world.slowCreature = nil

  -- A model that keeps its file when cleared: what it then shows may be the
  -- creature before's, so it is marked and proves nothing.
  world.slowModel, world.staleFile = true, true
  slots[1].model.file = 777
  m = slash("check Dun Morogh")
  wait(1)
  check(saved.creatures[creatures[1]].file == 777 and saved.creatures[creatures[1]].unsure, "a leftover file is marked")
  for _, model in ipairs(saved.seen[creatures[1]]) do
    check(model.file ~= 777, "and not kept among the creature's models")
  end
  slash("check stop")
  check(logged("0 pages with different models, %d+ unclear", m), "and reported, got " .. since(m))
  world.slowModel, world.staleFile = false, false
  for _, slot in ipairs(slots) do slot.model:ClearModel() end

  -- An error ends the check with a word about it, and the next one works.
  local text = window().text
  text.SetText = function() error("text broke") end
  m = slash("check Dun Morogh")
  window():Fire("OnUpdate", 0.125)
  check(not window().shown and logged("stopped because of an error", m) and logged("text broke", m), "an error ends the check")
  text.SetText = nil
  reports[#reports], handlerErrors[#handlerErrors] = nil, nil

  -- Results saved before the list of models existed start it, but for unsure
  -- and hidden ones; a damaged list is replaced.
  ns.db.check = { creatures = {
    [creatures[1]] = { file = 600, display = 601 },
    [creatures[2]] = { file = 602, display = 603, unsure = true },
    [creatures[3]] = { file = "SECRET", display = "SECRET" },
  } }
  ns.Check.Summary({ chapter })
  local seen = ns.db.check.seen
  check(seen[creatures[1]] and seen[creatures[1]][1].file == 600 and seen[creatures[1]][1].display == 601,
    "an older result starts the list")
  check(seen[creatures[2]] == nil and seen[creatures[3]] == nil, "but not an unsure or hidden one")
  seen[creatures[1]], seen[creatures[2]] = "x", { "y", { file = "z" } }
  slash("check Dun Morogh")
  wait(60)
  check(type(seen[creatures[1]]) == "table" and #seen[creatures[1]] == 1 and seen[creatures[1]][1].file == 500,
    "a damaged list is replaced")
  check(#seen[creatures[2]] == 1 and type(seen[creatures[2]][1].file) == "number"
    and ns.Check.Summary({ chapter }) == #creatures, "damaged models in a list are dropped")

  -- Damaged results do not take the models seen with them.
  ns.db.check.creatures = 5
  ns.Check.Summary({ chapter })
  check(ns.db.check.seen == seen and #seen[creatures[1]] == 1, "the models seen outlast damaged results")

  -- Damaged results are replaced, or left out of the counts.
  ns.db.check = { creatures = 5 }
  slash("check Dun Morogh")
  wait(60)
  saved = ns.db.check
  saved.creatures[creatures[1]] = "x"
  check(ns.Check.Summary({ chapter }) == #creatures - 1, "a damaged entry is not counted")

  -- Hidden IDs are saved as a marker.
  local model = window().slots[1].model
  local oldCheck = issecretvalue
  issecretvalue = hiddenCheck
  model.GetModelFileID = function() return HIDDEN end
  model.GetDisplayInfo = function() return HIDDEN end
  m = slash("check Dun Morogh")
  wait(60)
  check(saved.creatures[creatures[1]].file == "SECRET" and saved.creatures[creatures[1]].display == "SECRET",
    "a hidden ID is marked")
  check(not saved.creatures[creatures[1]].unsure and logged("pages with different models, %d+ unclear", m),
    "and counted as unclear, got " .. since(m))
  check(#saved.seen[creatures[1]] == 1, "and not kept among the creature's models")
  model.GetModelFileID, model.GetDisplayInfo = nil, nil
  issecretvalue = oldCheck

  -- A creature the client refuses.
  model.SetCreature = function() error("no such creature") end
  slash("check Dun Morogh")
  wait(120)
  local refused = 0
  for _, npcID in ipairs(creatures) do
    local entry = saved.creatures[npcID]
    if entry.error and entry.error:find("no such creature") then refused = refused + 1 end
  end
  check(refused >= 1 and not window().shown, "a refusal is saved, got " .. refused)
  model.SetCreature = nil

  -- Every zone.
  local all = 0
  for _, page in ipairs(ns.Pages.list) do all = all + #page.npcs end
  m = slash("check ALL")
  wait(300)
  check(logged(("every chapter: %d creatures checked, 0 without"):format(all), m), "all zones, got " .. since(m))
  slash("check all")
  m = slash("check clear")
  check(ns.db.check == nil and not window().shown and logged("deleted", m), "/fj check clear")
  world.files = nil

  -- Clients without the means: another copy makes its window anew.
  for _, case in ipairs({ "noModel", "noFile" }) do
    local run
    local ns4 = setmetatable({ AddCommand = function(_, _, fn) run = fn end }, { __index = ns })
    assert(loadfile("Check.lua"))(ADDON, ns4)
    world.noModel = case == "noModel"
    modelMissing.GetModelFileID = case == "noFile" or nil
    m = #output + 1
    run("Dun Morogh")
    check(logged("cannot make a model", m) and ns.db.check == nil, case .. ": says so")
    local made = #frames
    run("Dun Morogh")
    check(#frames == made, case .. ": no more frames the next time")
    world.noModel, modelMissing.GetModelFileID = false, nil
  end
end

---------------------------------------------------------------------------
-- Globals and errors
---------------------------------------------------------------------------

local allowed = { ForeverFieldJournalDB = true, SLASH_FIELDJOURNAL1 = true, SLASH_FIELDJOURNAL2 = true,
  ForeverFieldJournalCharDB = true, ForeverFieldJournalModelTest = true, ForeverFieldJournalFrame = true,
  ForeverFieldJournalMinimapButton = true, ForeverFieldJournalCopyBox = true,
  issecretvalue = true, issecrettable = true }
for key in pairs(_G) do
  if not before[key] and not allowed[key] then check(false, "unexpected global: " .. tostring(key)) end
end
local slashKeys = {}
for key in pairs(SlashCmdList) do slashKeys[#slashKeys + 1] = tostring(key) end
check(type(SlashCmdList.FIELDJOURNAL) == "function" and #slashKeys == 1,
  "the only SlashCmdList entry is FIELDJOURNAL, got " .. table.concat(slashKeys, ", "))

for _, message in ipairs(reports) do check(false, "unexpected error report: " .. message) end
for _, message in ipairs(handlerErrors) do check(false, "unexpected error: " .. message) end

print(failures == 0 and "smoke test passed" or (failures .. " smoke failures"))
os.exit(failures == 0 and 0 or 1)
