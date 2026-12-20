-- The notice: a slip of paper that shows for a few seconds when a page is
-- filled in while the journal is closed, with the creature's name and how much
-- of the chapter is done. For a great boss (a page with a tale) it stays longer,
-- writes the name larger and makes a sound.
-- /fj notice turns it off or on again; the line in chat stays either way.
--
-- Display only: a plain frame that takes no clicks, so it is never in the way
-- in a fight. Nothing secure, nothing that touches action bars.
local ADDON, ns = ...

local Notice = {}
ns.Notice = Notice

-- The slip is drawn for this size by tools/render-book.js.
local WIDTH, HEIGHT = 340, 85
local TOP = -150 -- from the top of the screen, below the game's own messages
local TEXT_W = 290
local FADE_IN, STAY, STAY_GREAT, FADE_OUT = 0.25, 4, 8, 1 -- in seconds
local INK, FADED = { 0.22, 0.13, 0.06 }, { 0.45, 0.34, 0.22 } -- as in the journal

local frame

-- How strong the notice is, so many seconds after it came: nil once it is over.
local function Strength(seconds, stay)
  if seconds < FADE_IN then return seconds / FADE_IN end
  local left = FADE_IN + stay + FADE_OUT - seconds
  if left <= 0 then return nil end
  return math.min(1, left / FADE_OUT)
end

local function OnUpdate(self, elapsed)
  self.seconds = self.seconds + elapsed
  local strength = Strength(self.seconds, self.stay)
  if strength then self:SetAlpha(strength) else self:Hide() end
end

local function Fanfare()
  if type(PlaySound) ~= "function" then return end
  pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE or 878)
end

local function Create()
  local f = CreateFrame("Frame", nil, UIParent)
  f:SetSize(WIDTH, HEIGHT)
  f:SetPoint("TOP", UIParent, "TOP", 0, TOP)
  f:SetFrameStrata("HIGH")
  f:EnableMouse(false)
  f:Hide()
  local paper = f:CreateTexture(nil, "BACKGROUND")
  paper:SetAllPoints()
  paper:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Textures\\Slip")

  local function Line(font, color, y)
    local text = f:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint("TOP", 0, -y)
    text:SetWidth(TEXT_W)
    text:SetWordWrap(false)
    text:SetTextColor(color[1], color[2], color[3])
    text:SetShadowColor(0, 0, 0, 0)
    return text
  end
  f.kind = Line("GameFontNormalSmall", FADED, 16)
  f.title = Line("GameFontNormalLarge", INK, 30)
  f.greatTitle = Line("GameFontNormalHuge", INK, 29)
  f.count = Line("GameFontNormalSmall", FADED, 52)
  f:SetScript("OnUpdate", OnUpdate)
  return f
end

-- Shows that a page was filled in. `new` says in which journals, as
-- Log.Target gives it; `filled` of `total` is the count of its chapter. A
-- notice still on show is replaced.
function Notice.Show(page, new, filled, total)
  if ns.db.noticeHidden then return end
  frame = frame or Create()
  local kind = page.rare and "New page, a rare one" or "New page"
  if not new.account then kind = "New page for this character" end
  local great, count = page.tale ~= nil, ("%s, %d of %d"):format(page.chapter.title, filled, total)
  if great then
    kind = new.account and "A great foe is beaten" or "A great foe is beaten, new for this character"
    count = count .. ". There is more to read."
  end
  frame.kind:SetText(kind)
  frame.title:SetText(great and "" or page.title)
  frame.greatTitle:SetText(great and page.title or "")
  frame.count:SetText(count)
  frame.seconds, frame.stay = 0, great and STAY_GREAT or STAY
  frame:SetAlpha(0)
  frame:Show()
  if great then Fanfare() end
end

-- Puts the notice away, as when the journal is opened to read the page.
function Notice.Hide()
  if frame then frame:Hide() end
end

-- Turns the notices on or off.
function Notice.Enable(on)
  ns.db.noticeHidden = not on
  if not on then Notice.Hide() end
end

ns.AddCommand("notice", "/fj notice - turn the notice for a new page off or on", function()
  Notice.Enable(ns.db.noticeHidden)
  ns.Print(ns.db.noticeHidden and "no notice for new pages, only a line in chat. /fj notice turns it on again."
    or "new pages show a notice.")
end)
