-- Smoke test: loads every addon file against a small mock of the WoW API and
-- drives the main code paths (events, slash commands, the probe, the model
-- window). It catches typos and nil references, not real API behaviour.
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

local Mock = {}
Mock.__index = function(self, key)
  if rawget(self, "kind") == "PlayerModel" and modelMissing[key] then return nil end
  local method = Mock[key]
  if method then return method end
  -- Any other widget method (CamelCase) is a no-op; data fields stay nil.
  if type(key) == "string" and key:match("^%u") then
    return function() end
  end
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
function Mock:GetName() return self.name end
function Mock:SetText(text)
  assert(text == nil or type(text) == "string" or type(text) == "number", "SetText got " .. type(text))
  self.text = text
end
function Mock:GetText() return self.text end
local ANCHORS = { TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true, RIGHT = true,
  BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true }
function Mock:SetPoint(point, relativeTo, relativePoint)
  assert(ANCHORS[point], "SetPoint: unknown anchor " .. tostring(point))
  if type(relativePoint) == "string" then assert(ANCHORS[relativePoint], "SetPoint: unknown anchor " .. relativePoint) end
end
function Mock:CreateFontString() return NewObject("FontString") end
function Mock:CreateTexture() return NewObject("Texture") end
function Mock:SetTexture(path)
  assert(type(path) == "string", "SetTexture needs a path")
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
  self:Fire("OnModelLoaded")
end
function Mock:GetDisplayInfo() return self.creature and 1234 or 0 end
function Mock:ClearModel() self.creature = nil end
function Mock:SetLight(enabled, light, ...)
  assert(type(enabled) == "boolean", "SetLight: enabled must be a boolean")
  if type(light) ~= "table" then error("Usage: self:SetLight(enabled, light)") end
  self.light = light
end
function Mock:SetFogColor(r, g, b) self.fog = { r, g, b } end
function Mock:SetFogNear(near) self.fogNear = near end
function Mock:SetFogFar(far) self.fogFar = far end
function Mock:SetFacing(facing)
  assert(type(facing) == "number", "SetFacing needs a number")
  self.facing = facing
end

---------------------------------------------------------------------------
-- Mock API
---------------------------------------------------------------------------

UIParent = NewObject("Frame", "UIParent")
DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) log(text) end }
UISpecialFrames = {}
SlashCmdList = {}
tinsert = table.insert

local world = { noModel = false }
function CreateFrame(kind, name)
  if kind == "PlayerModel" and world.noModel then error("unknown frame type PlayerModel") end
  return NewObject(kind, name)
end

local clock = 1000
function time() return clock end
local cursorX = 0
function GetCursorPosition() return cursorX, 0 end

-- The target and the player. Each unit function reads this table, so a test
-- changes the world and probes again.
local target
local function wolf()
  return {
    exists = true, controlled = false, guid = "Creature-0-4372-0-21-299-00003A5E2F", name = "Young Wolf",
    creatureType = "Beast", family = "Wolf", classification = "normal", level = 3,
  }
end
local player = { combat = false, inInstance = false, instanceType = "none", mapID = 1429, mapName = "Elwynn Forest" }
target = wolf()

function UnitExists(unit) return unit == "target" and target.exists or nil end
function UnitPlayerControlled() return target.controlled end
function UnitGUID(unit) assert(unit == "target") return target.guid end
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
C_Map = {
  GetBestMapForUnit = function(unit) assert(unit == "player") return player.mapID end,
  GetMapInfo = function(id)
    assert(type(id) == "number", "GetMapInfo needs a number")
    if player.secretMapInfo then return player.secretMapInfo end
    return { mapID = id, name = player.mapName }
  end,
}
C_Secrets = { ShouldUnitIdentityBeSecret = function() return false end }

---------------------------------------------------------------------------
-- Load the addon
---------------------------------------------------------------------------

local before = {}
for key in pairs(_G) do before[key] = true end

local files = {}
if io and io.lines then
  for line in io.lines(ADDON .. ".toc") do
    if line:match("%.lua%s*$") then files[#files + 1] = line:match("^%s*(.-)%s*$") end
  end
else -- minimal Lua builds (e.g. fengari) have no io.lines
  files = { "GUID.lua", "Core.lua", "Probe.lua", "Model.lua" }
end
assert(#files == 4, "expected 4 files in the toc")
for _, file in ipairs(files) do
  local chunk = assert(loadfile(file))
  chunk(ADDON, ns)
end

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

-- Saved variables from an older or damaged file: wrong types are reset.
ForeverFieldJournalDB = { probeAuto = "yes", probe = 5, model = "x", keep = 1 }
fire("ADDON_LOADED", "SomeOtherAddon")
check(ns.db == nil, "another addon's ADDON_LOADED is ignored")
fire("ADDON_LOADED", ADDON)
check(ns.db == ForeverFieldJournalDB, "settings loaded")
check(ns.db.probeAuto == false and ns.db.probe == nil and ns.db.model == nil, "damaged saved values are reset")
check(eventFrame.events.PLAYER_TARGET_CHANGED == true, "PLAYER_TARGET_CHANGED registered")
check(eventFrame.events.ADDON_LOADED == nil, "ADDON_LOADED unregistered once loaded")

m = slash("")
check(logged("not built yet", m) and logged("/fj probe", m) and logged("/fj model", m), "/fj alone shows help")
m = slash("  HELP  ")
check(logged("/fj help", m) and logged("/fj probe", m) and logged("/fj model", m), "/fj help lists the commands")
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

for i = 1, 205 do
  clock = 2000 + i
  slash("probe")
end
list = ns.db.probe
check(#list == 200, "at most 200 entries kept, got " .. #list)
check(list[200].time == 2205 and list[1].time == 2006, "the newest entries are kept, newest last")

m = slash("probe clear")
check(#ns.db.probe == 0 and logged("cleared 200 probe entries", m), "/fj probe clear empties the list")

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
check(logged("not ", m) and ns.db.model == nil, "a huge NPC ID is refused")

-- With every model method present: the last probed creature by default.
slash("probe")
m = slash("model")
local window = _G.ForeverFieldJournalModelTest
check(window and window.shown, "the model window opens")
local report = ns.db.model
check(report and report.npcID == 299, "the last probed NPC ID is used, got " .. tostring(report and report.npcID))
check(report.methods and report.methods.SetLight == true and report.methods.SetFogColor == true
  and report.methods.SetCreature == true, "present methods are saved")
local panels = window.panels
check(#panels == 5, "five panels")
for i = 1, 4 do
  check(panels[i].model and panels[i].model.creature == 299, "panel " .. i .. " shows the creature")
end
local tableLight = panels[2].model.light
check(tableLight and tableLight.ambientIntensity == 0 and tableLight.diffuseIntensity == 0
  and tableLight.ambientColor.r == 0, "the table form asks for black light")
check(report.panels.lightTable.calls.SetLight[1] == "ok", "the table form succeeds on this client")
check(report.panels.lightPositional.calls.SetLight[1] == "error", "the positional form fails here and is recorded")
check(panels[1].model.light == nil, "the normal panel keeps its light")
local fogModel = panels[4].model
check(fogModel.fog and fogModel.fog[1] == 0 and fogModel.fogNear == 0 and fogModel.fogFar < 1, "black fog close in")
check(report.panels.normal.loaded == true and report.panels.normal.displayID == 1234, "model load and display ID saved")
check(panels[2].status.text:find("SetLight: |cff40ff40present"), "panel says the method is present")
check(panels[5].icon.texture == "Interface\\Icons\\Ability_Hunter_Pet_Wolf", "the fallback shows the family icon")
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
check(panels[5].icon.texture == "Interface\\Icons\\Ability_Hunter_BeastTaming", "an unknown family gets the beast icon")
modelMissing = {}

---------------------------------------------------------------------------
-- Globals and errors
---------------------------------------------------------------------------

local allowed = { ForeverFieldJournalDB = true, SLASH_FIELDJOURNAL1 = true, SLASH_FIELDJOURNAL2 = true,
  ForeverFieldJournalModelTest = true, issecretvalue = true, issecrettable = true }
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
