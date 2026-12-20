-- Game-facing glue: saved settings, chat helpers, the event hub and the slash
-- commands. Other files add their own /fj commands through ns.AddCommand and
-- react to events through ns.OnEvent.
local ADDON, ns = ...

local DEFAULTS = {
  probeAuto = false, -- /fj probe auto: probe each new target
  minimapHidden = false, -- /fj minimap
  noticeHidden = false, -- /fj notice
  tooltipHidden = false, -- /fj tooltip
  minimapAngle = 200, -- where the minimap button sits, in degrees
  tab = "character", -- the journal that opens first, one of Log.SCOPES
  windowX = 0, -- how far the journal's center lies from the screen's
  windowY = 0,
  windowSize = 100, -- /fj size: the journal's size in percent
}

ns.DEFAULTS = DEFAULTS

-- Saved lists that must be tables; anything else is dropped at load. The
-- first are the account's, the second the character's.
local SAVED_TABLES = { "probe", "model", "check", "pages", "fights" }
local CHAR_SAVED_TABLES = { "pages" }

---------------------------------------------------------------------------
-- Chat and text helpers
---------------------------------------------------------------------------

function ns.Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cffc8a165Field Journal:|r " .. msg)
end

-- Text the player typed, quoted for a chat line. Every "|" is doubled, so it
-- shows as typed instead of starting an escape code (a colour, link or
-- texture). A "||" the chat box already escaped is undone first, so it does
-- not show twice.
function ns.Quote(text)
  local plain = tostring(text):gsub("||", "|")
  return '"' .. (plain:gsub("|", "||")) .. '"'
end

-- Whether the game lets addons see a value. Forever runs on an engine that
-- can hide values from addons ("secret values"): a hidden one may only be
-- passed on, never compared, tested, used in arithmetic or as a table key.
-- A failing check counts as hidden.
function ns.Readable(value)
  if not issecretvalue or type(value) == "nil" then return true end
  local ok, secret = pcall(issecretvalue, value)
  return ok and not secret
end

-- Text safe for the chat box: a readable, non-empty string with no control
-- character and no "|" (which starts an escape code). The bytes are listed
-- rather than using %c, so letters of other alphabets pass whatever the locale.
function ns.IsPlainText(text)
  if type(text) ~= "string" or not ns.Readable(text) then return false end
  return text ~= "" and not text:find("[%z\1-\31\127|]")
end

-- Text in lowercase, to compare names. The game's own lower() knows only the
-- letters of English, so the capitals of Western European languages and of
-- Russian are turned here, byte by byte in UTF-8.
function ns.Lower(text)
  text = text:lower()
  text = text:gsub("\195([\128-\150\152-\158])", function(c) return "\195" .. string.char(c:byte() + 32) end)
  text = text:gsub("\208([\144-\159])", function(c) return "\208" .. string.char(c:byte() + 32) end)
  text = text:gsub("\208([\160-\175])", function(c) return "\209" .. string.char(c:byte() - 32) end)
  return (text:gsub("\208\129", "\209\145"))
end

function ns.Color(hex, text)
  return "|cff" .. hex .. text .. "|r"
end

---------------------------------------------------------------------------
-- Errors
---------------------------------------------------------------------------

-- An error goes to chat and to the game's error handler, once per message.
-- Chat because the game's own error display is off by default.
local reported = {}
function ns.ReportError(err)
  local message = tostring(err)
  if reported[message] then return end
  reported[message] = true
  -- "|" doubled, so error text cannot start an escape code in chat.
  ns.Print("error, please report it: " .. message:gsub("|", "||"))
  local handler = geterrorhandler and geterrorhandler()
  if handler then pcall(handler, message) end
end

-- Calls fn(...) and reports its error, if any.
function ns.Try(fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then ns.ReportError(err) end
end

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------

-- ns.AddCommand(name, usage, run, testing): "/fj <name> ..." calls run(rest),
-- where rest is the trimmed text after the name. Help lists commands in the
-- order they were added; those for testing only in /fj help testing.
local commands, commandOrder = {}, {}
function ns.AddCommand(name, usage, run, testing)
  assert(not commands[name], "command added twice: " .. name)
  commands[name] = run
  commandOrder[#commandOrder + 1] = { usage = usage, testing = testing or false }
end

local function PrintUsages(testing)
  for _, command in ipairs(commandOrder) do
    if command.testing == testing then DEFAULT_CHAT_FRAME:AddMessage("  " .. command.usage) end
  end
end

local function PrintHelp(topic)
  if topic == "testing" then
    ns.Print("commands for testing:")
    PrintUsages(true)
    return
  end
  ns.Print("commands (/fj or /fieldjournal):")
  DEFAULT_CHAT_FRAME:AddMessage("  /fj - open or close the journal")
  DEFAULT_CHAT_FRAME:AddMessage("  /fj help - this list; /fj help testing lists the commands for testing")
  PrintUsages(false)
end

SLASH_FIELDJOURNAL1 = "/fj"
SLASH_FIELDJOURNAL2 = "/fieldjournal"
SlashCmdList.FIELDJOURNAL = function(msg)
  if not ns.db then
    ns.Print("not loaded yet, try again in a moment.")
    return
  end
  msg = tostring(msg or ""):match("^%s*(.-)%s*$")
  local cmd, rest = msg:match("^(%S*)%s*(.-)$")
  cmd = cmd:lower()
  if cmd == "" then
    ns.Try(ns.Journal.Toggle)
  elseif cmd == "help" then
    PrintHelp(rest:lower())
  elseif commands[cmd] then
    ns.Try(commands[cmd], rest)
  else
    ns.Print("unknown command " .. ns.Quote(cmd) .. ".")
    PrintHelp()
  end
end

---------------------------------------------------------------------------
-- Saved variables
---------------------------------------------------------------------------

local function DropWrongTables(db, keys)
  for _, key in ipairs(keys) do
    if db[key] ~= nil and type(db[key]) ~= "table" then db[key] = nil end
  end
end

-- Saved settings, with anything missing or of the wrong type reset to its
-- default. ns.db is shared by the account, ns.charDb is this character's.
local function LoadSettings()
  if type(ForeverFieldJournalDB) ~= "table" then ForeverFieldJournalDB = {} end
  if type(ForeverFieldJournalCharDB) ~= "table" then ForeverFieldJournalCharDB = {} end
  local db = ForeverFieldJournalDB
  for key, value in pairs(DEFAULTS) do
    if type(db[key]) ~= type(value) then db[key] = value end
  end
  DropWrongTables(db, SAVED_TABLES)
  DropWrongTables(ForeverFieldJournalCharDB, CHAR_SAVED_TABLES)
  ns.db, ns.charDb = db, ForeverFieldJournalCharDB
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local events = CreateFrame("Frame")

local function SafeRegister(event)
  pcall(events.RegisterEvent, events, event)
end

-- An event for some units only, or for every unit on clients without unit events.
local function SafeRegisterUnit(event, ...)
  if events.RegisterUnitEvent and pcall(events.RegisterUnitEvent, events, event, ...) then return end
  SafeRegister(event)
end

-- Other files react to events through this frame:
--   ns.OnEvent(event, handler)          handler(event, ...)
--   ns.OnEvent(event, handler, "unit")  only for those units (up to two)
-- Core's own handling below runs first. The first call for an event decides
-- its units; later calls share that registration, so a handler for a unit
-- event should still check the unit it gets. Each handler runs on its own:
-- an error in one is reported once and does not stop the others.
local handlers = {}
function ns.OnEvent(event, handler, ...)
  if not handlers[event] then
    handlers[event] = {}
    if select("#", ...) > 0 then SafeRegisterUnit(event, ...) else SafeRegister(event) end
  end
  local list = handlers[event]
  list[#list + 1] = handler
end

local function CoreHandle(event, ...)
  local arg1 = ...
  if event == "ADDON_LOADED" then
    if arg1 ~= ADDON then return end
    LoadSettings()
    events:UnregisterEvent("ADDON_LOADED")
  end
end

events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(_, event, ...)
  local ok, err = pcall(CoreHandle, event, ...)
  if not ok then ns.ReportError(err) end
  local list = handlers[event]
  if list then
    for _, handler in ipairs(list) do
      ok, err = pcall(handler, event, ...)
      if not ok then ns.ReportError(err) end
    end
  end
end)
