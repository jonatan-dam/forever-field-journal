-- The journal's page in the game's options, under AddOns. /fj options opens it.
-- Everything on it can be done with a /fj command as well, and both go through
-- the same functions.
--
-- Display only: plain frames. The game's options may not open in combat, so the
-- command does not try then.
local _, ns = ...

local Options = {}
ns.Options = Options

local LEFT = 16
local SIZE_STEP = 10 -- percent

-- Each checkbox: the setting it stands for is saved the other way round, as
-- "hidden", so a new player has everything on.
local CHECKS = {
  { hidden = "minimapHidden", text = "Show the button on the minimap", part = "MinimapButton" },
  { hidden = "noticeHidden", text = "Show a notice when a page fills in while the journal is closed", part = "Notice" },
  { hidden = "tooltipHidden", text = "Say on a creature's tooltip whether it is in the journal", part = "Tooltip" },
}

local panel, category

local function Text(parent, font, text, x, y)
  local line = parent:CreateFontString(nil, "ARTWORK", font)
  line:SetPoint("TOPLEFT", x, y)
  line:SetText(text)
  return line
end

local function Button(text, width, onClick)
  local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  button:SetSize(width, 22)
  button:SetText(text)
  button:SetScript("OnClick", function() ns.Try(onClick) end)
  return button
end

-- Shows the settings as they are now: a command may have changed them.
local function Refresh()
  for _, check in ipairs(panel.checks) do check:SetChecked(not ns.db[check.hidden]) end
  panel.size:SetText(("Size of the journal: %d%%"):format(ns.Journal.Size()))
end

local function CreateCheck(info, y)
  local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  check:SetSize(26, 26)
  check:SetPoint("TOPLEFT", LEFT, y)
  check.label = check:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  check.label:SetPoint("LEFT", check, "RIGHT", 4, 0)
  check.label:SetText(info.text)
  check.hidden = info.hidden
  check:SetScript("OnClick", function(self)
    ns.Try(ns[info.part].Enable, self:GetChecked() == true)
  end)
  return check
end

local function Resize(step)
  ns.Journal.SetSize(ns.Journal.Size() + step)
  Refresh()
end

local function CreatePanel()
  panel = CreateFrame("Frame")
  panel.name = "Forever Field Journal"
  panel:Hide()
  Text(panel, "GameFontNormalLarge", panel.name, LEFT, -16)
  Text(panel, "GameFontHighlightSmall", "Type /fj to open the journal, and /fj help for the commands.", LEFT, -38)
  panel.checks = {}
  for i, info in ipairs(CHECKS) do panel.checks[i] = CreateCheck(info, -32 - i * 30) end

  panel.size = Text(panel, "GameFontHighlight", "", LEFT + 4, -168)
  panel.smaller = Button("Smaller", 90, function() Resize(-SIZE_STEP) end)
  panel.smaller:SetPoint("TOPLEFT", LEFT, -188)
  panel.larger = Button("Larger", 90, function() Resize(SIZE_STEP) end)
  panel.larger:SetPoint("LEFT", panel.smaller, "RIGHT", 6, 0)
  panel.reset = Button("Reset size and place", 160, function()
    ns.Journal.ResetWindow()
    Refresh()
  end)
  panel.reset:SetPoint("LEFT", panel.larger, "RIGHT", 6, 0)

  Text(panel, "GameFontHighlight", "Boss fights you won that the journal does not know. A report helps to give them a page.",
    LEFT + 4, -236)
  panel.fights = Button("Boss fights to report", 180, ns.Log.ShowUnknownFights)
  panel.fights:SetPoint("TOPLEFT", LEFT, -256)
  panel:SetScript("OnShow", function() ns.Try(Refresh) end)
end

ns.OnEvent("PLAYER_LOGIN", function()
  if not ns.db or category then return end
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
  if not panel then CreatePanel() end
  local made = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
  Settings.RegisterAddOnCategory(made)
  category = made
end)

function Options.Open()
  if not category or not Settings.OpenToCategory then
    ns.Print("this client has no options page for addons. /fj help lists the commands.")
    return
  end
  if InCombatLockdown and InCombatLockdown() then
    ns.Print("the options cannot open in combat.")
    return
  end
  Settings.OpenToCategory(category.GetID and category:GetID() or category.ID)
end

ns.AddCommand("options", "/fj options - open the journal's page in the game's options", Options.Open)
