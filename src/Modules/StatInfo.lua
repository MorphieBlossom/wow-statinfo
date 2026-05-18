local _, addon = ...

local StatInfo = {}
addon.StatInfo = StatInfo

local UPDATE_INTERVAL = 0.2
local COLOR_NEUTRAL = { r = 1.0, g = 1.0, b = 1.0 }
local COLOR_HIGHER  = { r = 0.4, g = 1.0, b = 0.4 }
local COLOR_LOWER   = { r = 1.0, g = 0.4, b = 0.4 }
local COLOR_LABEL   = { r = 0.75, g = 0.75, b = 0.75 }

-- Each entry knows how to read the raw numeric value (used for combat delta
-- comparisons) and how to format it for display.
local STAT_DEFS = {
  primary = {
    type = "primary",
    GetValue = function()
      local idx = 1 -- fallback STR
      local specIdx = GetSpecialization and GetSpecialization()
      if specIdx and GetSpecializationInfo then
        local _, _, _, _, _, primaryStat = GetSpecializationInfo(specIdx)
        if primaryStat and primaryStat > 0 then idx = primaryStat end
      end
      local stat = UnitStat("player", idx)
      return stat or 0
    end,
    GetDefaultLabel = function()
      local specIdx = GetSpecialization and GetSpecialization()
      local idx = 1
      if specIdx and GetSpecializationInfo then
        local _, _, _, _, _, primaryStat = GetSpecializationInfo(specIdx)
        if primaryStat and primaryStat > 0 then idx = primaryStat end
      end
      if idx == 1 then return "STR"
      elseif idx == 2 then return "AGI"
      elseif idx == 4 then return "INT"
      else return "PRI" end
    end,
    Format = function(v)
      if v >= 1000 then
        return string.format("%.1fk", v / 1000)
      end
      return string.format("%d", v)
    end,
  },
  haste = {
    type = "secondary",
    GetValue = function() return GetHaste and GetHaste() or 0 end,
    Format = function(v) return string.format("%.2f%%", v) end,
  },
  crit = {
    type = "secondary",
    GetValue = function() return GetCritChance and GetCritChance() or 0 end,
    Format = function(v) return string.format("%.2f%%", v) end,
  },
  mastery = {
    type = "secondary",
    GetValue = function() return GetMasteryEffect and GetMasteryEffect() or 0 end,
    Format = function(v) return string.format("%.2f%%", v) end,
  },
  versatility = {
    type = "secondary",
    GetValue = function()
      if GetCombatRatingBonus and CR_VERSATILITY_DAMAGE_DONE then
        return GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_DONE) or 0
      end
      return 0
    end,
    Format = function(v) return string.format("%.2f%%", v) end,
  },
  speed = {
    type = "special",
    GetValue = function()
      if GetSpeedFromRating then return GetSpeedFromRating() or 0 end
      if GetCombatRatingBonus and CR_SPEED then return GetCombatRatingBonus(CR_SPEED) or 0 end
      return 0
    end,
    Format = function(v) return string.format("%.2f%%", v) end,
  },
  leech = {
    type = "special",
    GetValue = function() return GetLifesteal and GetLifesteal() or 0 end,
    Format = function(v) return string.format("%.2f%%", v) end,
  },
  avoidance = {
    type = "special",
    GetValue = function() return GetAvoidance and GetAvoidance() or 0 end,
    Format = function(v) return string.format("%.2f%%", v) end,
  },
}
StatInfo.defs = STAT_DEFS

local function S(key) return addon.MBLib.Settings:Get(key) end

local function GetStatLabel(key)
  local override = S("Stat_" .. key .. "_Name")
  if override and override ~= "" then return override end
  local def = STAT_DEFS[key]
  if def and def.GetDefaultLabel then return def.GetDefaultLabel() end
  return key:upper()
end

local function GetFontFromSettings()
  local fontName = S("Display_FontType")
  local fontSize = tonumber(S("Display_FontSize")) or 14
  local outline = S("Display_FontOutline") or "OUTLINE"
  if outline == "NONE" then outline = "" end

  local fontPath
  if addon.MBLib.Fonts then
    local map = addon.MBLib.Fonts._fontMap
    if map and map[fontName] then fontPath = map[fontName] end
    if not fontPath and addon.MBLib.Fonts.LSM and addon.MBLib.Fonts.LSM.Fetch then
      local ok, p = pcall(function() return addon.MBLib.Fonts.LSM:Fetch("font", fontName) end)
      if ok and p then fontPath = p end
    end
  end
  if not fontPath then fontPath = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF" end
  return fontPath, fontSize, outline
end

local function GetOrderedStatKeys()
  local showSpecial = S("Display_ShowSpecialStats")
  local entries = {}
  for _, info in ipairs(addon.StatInfo_StatKeys) do
    local key = info.key
    local def = STAT_DEFS[key]
    local enabled = S("Stat_" .. key .. "_Enabled")
    local isSpecial = def and def.type == "special"
    if enabled and (not isSpecial or showSpecial) then
      table.insert(entries, {
        key = key,
        order = tonumber(S("Stat_" .. key .. "_Order")) or info.order,
      })
    end
  end
  table.sort(entries, function(a, b)
    if a.order == b.order then return a.key < b.key end
    return a.order < b.order
  end)
  local keys = {}
  for _, e in ipairs(entries) do table.insert(keys, e.key) end
  return keys
end

local function ColorText(text, color)
  return addon.MBLib.Utils:GetTextWithColor(text, color)
end

local function FormatStat(key, value, baseline)
  local def = STAT_DEFS[key]
  if not def then return "" end
  local label = GetStatLabel(key)
  local valueStr = def.Format(value)
  local color = COLOR_NEUTRAL
  if baseline ~= nil then
    if value > baseline then color = COLOR_HIGHER
    elseif value < baseline then color = COLOR_LOWER end
  end
  return ColorText(label .. ":", COLOR_LABEL) .. " " .. ColorText(valueStr, color)
end

function StatInfo:CaptureBaseline()
  self.baseline = {}
  for key, def in pairs(STAT_DEFS) do
    self.baseline[key] = def.GetValue()
  end
end

function StatInfo:ClearBaseline()
  self.baseline = nil
end

local function EnsureFrame()
  if StatInfo.frame then return StatInfo.frame end

  local f = CreateFrame("Frame", "StatInfoFrame", UIParent)
  f:SetSize(1, 1)
  f:SetFrameStrata("MEDIUM")

  f.texts = {}
  StatInfo.frame = f
  return f
end

local function GetOrCreateText(f, idx)
  if f.texts[idx] then return f.texts[idx] end
  local fs = f:CreateFontString(nil, "OVERLAY")
  fs:SetJustifyH("LEFT")
  fs:SetJustifyV("MIDDLE")
  f.texts[idx] = fs
  return fs
end

function StatInfo:Refresh()
  local f = EnsureFrame()
  if not f then return end

  local orientation = S("Display_Orientation") or "HORIZONTAL"
  local spacing = tonumber(S("Display_Spacing")) or 14
  local fontPath, fontSize, outline = GetFontFromSettings()

  local keys = GetOrderedStatKeys()

  for i, fs in ipairs(f.texts) do
    if i > #keys then fs:Hide() end
  end

  local prev
  for i, key in ipairs(keys) do
    local fs = GetOrCreateText(f, i)
    fs:SetFont(fontPath, fontSize, outline)
    local value = STAT_DEFS[key].GetValue()
    local baseline = self.baseline and self.baseline[key] or nil
    fs:SetText(FormatStat(key, value, baseline))
    fs:Show()
    fs:ClearAllPoints()
    if not prev then
      fs:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    elseif orientation == "VERTICAL" then
      fs:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -spacing)
    else
      fs:SetPoint("LEFT", prev, "RIGHT", spacing, 0)
    end
    prev = fs
  end

  local posX = tonumber(S("Display_PosX")) or 0
  local posY = tonumber(S("Display_PosY")) or 0
  f:ClearAllPoints()
  f:SetPoint("CENTER", UIParent, "CENTER", posX, posY)

  if #keys == 0 then f:Hide() else f:Show() end
end

local function OnUpdate(self, elapsed)
  self.elapsed = (self.elapsed or 0) + elapsed
  if self.elapsed < UPDATE_INTERVAL then return end
  self.elapsed = 0
  StatInfo:Refresh()
end

local function HandleEvent(_, event)
  if event == "PLAYER_REGEN_DISABLED" then
    StatInfo:CaptureBaseline()
  elseif event == "PLAYER_REGEN_ENABLED" then
    StatInfo:ClearBaseline()
  end
  StatInfo:Refresh()
end

function StatInfo:Init()
  if self._initialized then return end
  self._initialized = true

  local f = EnsureFrame()

  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("PLAYER_REGEN_DISABLED")
  f:RegisterEvent("PLAYER_REGEN_ENABLED")
  f:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
  f:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
  f:RegisterEvent("UNIT_STATS")
  f:RegisterEvent("COMBAT_RATING_UPDATE")
  f:RegisterEvent("MASTERY_UPDATE")
  f:SetScript("OnEvent", HandleEvent)
  f:SetScript("OnUpdate", OnUpdate)

  addon.MBLib.Commands:Add("name", {
    desc = "Rename a stat label. Usage: /statinfo name <stat key> <new label>",
    usage = "<stat key> <new label>",
    func = function(arg)
      if not arg or arg == "" then return end
      local key, rest = arg:match("^(%S+)%s+(.+)$")
      if not key or not rest then return end
      if not STAT_DEFS[key] then
        print("|cffff8000StatInfo|r unknown stat key: " .. key .. ". Valid keys: primary, haste, crit, mastery, versatility, speed, leech, avoidance.")
        return true
      end
      addon.MBLib.Settings:Set("Stat_" .. key .. "_Name", rest)
      StatInfo:Refresh()
      return true
    end,
  })

  addon.MBLib.Commands:Add("reset", {
    desc = "Reset stat labels to their defaults.",
    func = function()
      for _, info in ipairs(addon.StatInfo_StatKeys) do
        addon.MBLib.Settings:Set("Stat_" .. info.key .. "_Name", info.name)
      end
      StatInfo:Refresh()
      return true
    end,
  })

  self:Refresh()
end
