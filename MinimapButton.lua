-- The button on the minimap's edge: a click opens or closes the journal, and
-- dragging moves it round the edge. /fj minimap hides it or shows it again.
--
-- Display only: a plain button, nothing secure, nothing that touches action
-- bars. Its place (an angle in degrees, counted from the right) and whether
-- it is hidden are account settings: ns.db.minimapAngle and minimapHidden.
local _, ns = ...

local MinimapButton = {}
ns.MinimapButton = MinimapButton

local BUTTON_NAME = "ForeverFieldJournalMinimapButton"
local ICON = "Interface\\Icons\\INV_Misc_Book_09" -- the same as the addon list's
local SIZE, EDGE = 31, 5 -- how far outside the map's edge its center lies

-- The game has atan2; Lua 5.3, which runs the tests, has it as atan.
local atan2 = math.atan2 or math.atan

local button

-- Puts the button at its saved angle. The test also refuses NaN.
local function Place()
  local angle = ns.db.minimapAngle
  if not (angle >= 0 and angle < 360) then
    angle = ns.DEFAULTS.minimapAngle
    ns.db.minimapAngle = angle
  end
  local radius = Minimap:GetWidth() / 2 + EDGE
  local x, y = math.cos(math.rad(angle)), math.sin(math.rad(angle))
  -- Addons that make the minimap square say so with this function.
  if type(GetMinimapShape) == "function" and GetMinimapShape() == "SQUARE" then
    local longest = math.max(math.abs(x), math.abs(y))
    x, y = x / longest, y / longest
  end
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", x * radius, y * radius)
end

-- While dragged: the angle from the map's center to the cursor.
local function Follow()
  local mapX, mapY = Minimap:GetCenter()
  local scale = Minimap:GetEffectiveScale()
  if not mapX or not mapY or not scale or scale == 0 then return end
  local x, y = GetCursorPosition()
  local angle = math.deg(atan2(y / scale - mapY, x / scale - mapX)) % 360
  -- A tiny negative angle comes out of % as 360 itself.
  ns.db.minimapAngle = angle < 360 and angle or 0
  Place()
end

local function ShowTooltip(self)
  if self:GetScript("OnUpdate") then return end -- being dragged
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:AddLine("Forever Field Journal", 1, 0.82, 0)
  GameTooltip:AddLine(("Pages filled in: %d of %d"):format(ns.Log.Count("account")), 1, 1, 1)
  GameTooltip:AddLine("Click to open or close. Drag to move.", 0.7, 0.7, 0.7)
  GameTooltip:AddLine("/fj minimap hides this button.", 0.7, 0.7, 0.7)
  GameTooltip:Show()
end

local function Create()
  local b = CreateFrame("Button", BUTTON_NAME, Minimap)
  b:SetSize(SIZE, SIZE)
  b:SetFrameStrata("MEDIUM")
  b:SetFrameLevel(8)
  -- So it stays above the map if an addon moves the map to another layer.
  if b.SetFixedFrameStrata then b:SetFixedFrameStrata(true) end
  if b.SetFixedFrameLevel then b:SetFixedFrameLevel(true) end
  b:RegisterForDrag("LeftButton")
  b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local back = b:CreateTexture(nil, "BACKGROUND")
  back:SetSize(20, 20)
  back:SetPoint("TOPLEFT", 7, -5)
  back:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetSize(17, 17)
  icon:SetPoint("TOPLEFT", 7, -6)
  icon:SetTexture(ICON)
  local border = b:CreateTexture(nil, "OVERLAY")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT", 0, 0)
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

  local function StopFollowing(self) self:SetScript("OnUpdate", nil) end
  b:SetScript("OnClick", function() ns.Try(ns.Journal.Toggle) end)
  b:SetScript("OnDragStart", function(self)
    GameTooltip:Hide()
    self:SetScript("OnUpdate", Follow)
  end)
  b:SetScript("OnDragStop", StopFollowing)
  b:SetScript("OnHide", StopFollowing)
  b:SetScript("OnEnter", ShowTooltip)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return b
end

-- Shows or hides the button, as the setting says.
function MinimapButton.Update()
  if not Minimap then return end
  if ns.db.minimapHidden then
    if button then button:Hide() end
    return
  end
  button = button or Create()
  Place()
  button:Show()
end

ns.OnEvent("PLAYER_LOGIN", function()
  if ns.db then MinimapButton.Update() end
end)

-- Turns the button on or off.
function MinimapButton.Enable(on)
  ns.db.minimapHidden = not on
  MinimapButton.Update()
end

ns.AddCommand("minimap", "/fj minimap - show or hide the button on the minimap", function()
  MinimapButton.Enable(ns.db.minimapHidden)
  ns.Print(ns.db.minimapHidden and "minimap button hidden. /fj minimap shows it again." or "minimap button shown.")
end)
