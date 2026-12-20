-- A small window with text to copy: addons cannot reach the clipboard, so the
-- text stands there selected, and the player presses Ctrl+C. Used for the boss
-- fights to report (/fj fights).
--
-- Display only: plain frames, nothing secure, nothing that touches action bars.
local ADDON, ns = ...

local CopyBox = {}
ns.CopyBox = CopyBox

local FRAME_NAME = "ForeverFieldJournalCopyBox"
local WIDTH, HEIGHT = 480, 280

local frame

-- What the text says about this copy of the journal, for a report: its version
-- and the client's language, which the names in the text are in.
function CopyBox.About()
  local read = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
  local about = { "Forever Field Journal" }
  local function Add(value)
    if ns.IsPlainText(value) and not ns.Probe.IsMarker(value) then about[#about + 1] = value end
  end
  Add((ns.Probe.Read(read, ADDON, "Version")))
  Add((ns.Probe.Read(GetLocale)))
  return table.concat(about, ", ")
end

-- Puts the text back when the player types over it, and selects it all.
local function OnTextChanged(self, byPlayer)
  if not byPlayer then return end
  self:SetText(frame.copy)
  self:HighlightText()
end

local function CreateWindow()
  local f = CreateFrame("Frame", FRAME_NAME, UIParent, "BackdropTemplate")
  f:SetSize(WIDTH, HEIGHT)
  f:SetPoint("CENTER")
  f:SetFrameStrata("DIALOG") -- above the journal and the game's options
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
  f.help = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.help:SetPoint("TOP", 0, -42)
  f.help:SetWidth(WIDTH - 60)

  local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 24, -84)
  scroll:SetPoint("BOTTOMRIGHT", -44, 22)
  local box = CreateFrame("EditBox", nil, scroll)
  box:SetMultiLine(true)
  box:SetMaxLetters(0)
  box:SetAutoFocus(false)
  box:SetFontObject("ChatFontNormal")
  box:SetWidth(WIDTH - 72)
  box:SetScript("OnTextChanged", OnTextChanged)
  box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  -- A click would put the cursor there and leave nothing selected to copy.
  box:SetScript("OnMouseUp", function(self) self:HighlightText() end)
  box:SetScript("OnEscapePressed", function() f:Hide() end)
  scroll:SetScrollChild(box)
  -- A click below the last line counts too.
  scroll:EnableMouse(true)
  scroll:SetScript("OnMouseUp", function()
    box:SetFocus()
    box:HighlightText()
  end)
  f.box = box
  f:SetScript("OnHide", function() box:ClearFocus() end)
  -- Last, so a window that failed halfway is not listed twice when the next
  -- one is made.
  tinsert(UISpecialFrames, FRAME_NAME)
  return f
end

-- Shows the text, all of it selected. It must be plain text in every line.
function CopyBox.Show(title, help, text)
  frame = frame or CreateWindow()
  frame.copy = text
  frame.title:SetText(title)
  frame.help:SetText(help)
  frame.box:SetText(text)
  frame:Show()
  frame.box:SetFocus()
  frame.box:HighlightText()
end
