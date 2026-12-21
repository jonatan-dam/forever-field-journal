-- A line on the tooltip of a creature that has a page: whether it, or its kind
-- among those that share the page, is in the journal yet. It never names the
-- page or its hint, so a locked page gives nothing away. /fj tooltip turns it
-- off or on again.
--
-- It only tells: pointing at a creature does not fill in its page. When the
-- game hides who the creature is, there is no line.
local _, ns = ...

local Tooltip = {}
ns.Tooltip = Tooltip

local Read, IsMarker = ns.Probe.Read, ns.Probe.IsMarker

local DONE, MISSING = { 0.62, 0.55, 0.42 }, { 0.96, 0.80, 0.48 }

-- Whether the tooltip on show has the line: the game can build a tooltip again
-- without clearing it first.
local marked = false
-- The line itself, as { page, npcID, text, label }: label is the game's font string.
local line

-- What the line says for a creature of a page, and its color.
function Tooltip.Text(page, npcID)
  if not ns.Log.Entry("account", page) then return "Not in your field journal yet", MISSING end
  if not ns.Log.Entry("character", page) then return "Not in this character's field journal yet", MISSING end
  if not page.encounter then
    if not ns.Log.Kind("account", page, npcID) then return "This kind is not in your field journal yet", MISSING end
    if not ns.Log.Kind("character", page, npcID) then
      return "This kind is not in this character's field journal yet", MISSING
    end
  end
  return "In your field journal", DONE
end

-- Whether the fields of a table are hidden. A failing check counts as hidden.
local function TableHidden(data)
  if not issecrettable then return false end
  local ok, secret = pcall(issecrettable, data)
  return not ok or secret
end

-- The GUID of the creature the tooltip is about, or nil when it is hidden. The
-- data may be hidden as a whole, or only the GUID in it.
local function TooltipGUID(tooltip, data)
  if ns.Readable(data) and type(data) == "table" and not TableHidden(data) then
    local guid = data.guid
    if not ns.Readable(guid) then return nil end
    if guid ~= nil then return guid end
  end
  local _, unit = Read(tooltip.GetUnit, tooltip)
  if type(unit) ~= "string" or IsMarker(unit) then return nil end
  local guid = Read(UnitGUID, unit)
  if not IsMarker(guid) then return guid end
end

local function AddLine(tooltip, data)
  if marked or tooltip ~= GameTooltip or not ns.db or ns.db.tooltipHidden then return end
  if tooltip.IsForbidden and tooltip:IsForbidden() then return end
  local page, npcID = ns.Log.PageOf(TooltipGUID(tooltip, data))
  if not page then return end
  local text, color = Tooltip.Text(page, npcID)
  tooltip:AddLine(text, color[1], color[2], color[3])
  marked = true
  local count = Read(tooltip.NumLines, tooltip)
  local label = type(count) == "number" and _G["GameTooltipTextLeft" .. count]
  line = label and { page = page, npcID = npcID, text = text, label = label } or nil
end

-- A page was filled in, or a kind on it met, just now. The creature was most
-- likely clicked, so its tooltip is still up: the line is put right. Only while
-- the font string still holds the line, because the game may have built the
-- tooltip again.
function Tooltip.OnNewPage(page)
  if not marked or not line or line.page ~= page then return end
  if Read(line.label.GetText, line.label) ~= line.text then return end
  local text, color = Tooltip.Text(page, line.npcID)
  line.label:SetText(text)
  line.label:SetTextColor(color[1], color[2], color[3])
  line.text = text
end

-- After the addons that register while they load, so the line comes below
-- theirs. It cannot be taken back, so AddLine looks at the setting itself.
ns.OnEvent("PLAYER_LOGIN", function()
  local kind = Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit
  if not GameTooltip or not kind or not TooltipDataProcessor or not TooltipDataProcessor.AddTooltipPostCall then return end
  GameTooltip:HookScript("OnTooltipCleared", function() marked, line = false, nil end)
  TooltipDataProcessor.AddTooltipPostCall(kind, function(...) ns.Try(AddLine, ...) end)
end)

-- Turns the line on or off.
function Tooltip.Enable(on) ns.db.tooltipHidden = not on end

ns.AddCommand("tooltip", "/fj tooltip - turn the journal's line on creature tooltips off or on", function()
  Tooltip.Enable(ns.db.tooltipHidden)
  ns.Print(ns.db.tooltipHidden and "no line on creature tooltips. /fj tooltip turns it on again."
    or "creature tooltips say whether the creature is in your journal.")
end)
