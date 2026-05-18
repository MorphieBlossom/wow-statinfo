local _, addon = ...

local function StatInfoRefresh()
  local si = addon.StatInfo
  if si and si.Refresh then pcall(function() si:Refresh() end) end
end

local STAT_KEYS = {
  { key = "primary",      name = "Primary",      order = 1, group = "Stats - Primary"   },
  { key = "haste",        name = "Haste",        order = 2, group = "Stats - Secondary" },
  { key = "crit",         name = "Crit",         order = 3, group = "Stats - Secondary" },
  { key = "mastery",      name = "Mastery",      order = 4, group = "Stats - Secondary" },
  { key = "versatility",  name = "Versatility",  order = 5, group = "Stats - Secondary" },
  { key = "speed",        name = "Speed",        order = 6, group = "Stats - Special"   },
  { key = "leech",        name = "Leech",        order = 7, group = "Stats - Special"   },
  { key = "avoidance",    name = "Avoidance",    order = 8, group = "Stats - Special"   },
}

addon.StatInfo_StatKeys = STAT_KEYS

local definitions = {
  {
    Key = "Display_Orientation",
    Name = "Orientation",
    Description = "Lay the stats out horizontally (left-to-right) or vertically (top-to-bottom).",
    Group = "Display",
    Type = "dropdown",
    Options = {
      { name = "Horizontal", value = "HORIZONTAL" },
      { name = "Vertical",   value = "VERTICAL"   },
    },
    Default = "HORIZONTAL",
    OnChange = StatInfoRefresh,
  },
  {
    Key = "Display_ShowSpecialStats",
    Name = "Show Special Stats",
    Description = "Include Speed, Leech and Avoidance in the display (individual stats can still be toggled below).",
    Group = "Display",
    Type = "checkbox",
    Default = false,
    OnChange = StatInfoRefresh,
  },
  {
    Key = "Display_PosX",
    Name = "Position X",
    Description = "Horizontal offset from the center of the screen (negative = left, positive = right).",
    Group = "Display",
    Type = "slider",
    Min = -1000,
    Max = 1000,
    Step = 1,
    Default = 0,
    OnChange = StatInfoRefresh,
  },
  {
    Key = "Display_PosY",
    Name = "Position Y",
    Description = "Vertical offset from the center of the screen (negative = down, positive = up).",
    Group = "Display",
    Type = "slider",
    Min = -1000,
    Max = 1000,
    Step = 1,
    Default = -200,
    OnChange = StatInfoRefresh,
  },
  {
    Key = "Display_FontSize",
    Name = "Font Size",
    Description = "Size of the stat text.",
    Group = "Display",
    Type = "slider",
    Min = 8,
    Max = 30,
    Step = 1,
    Default = 14,
    OnChange = StatInfoRefresh,
  },
  {
    Key = "Display_FontType",
    Name = "Font Type",
    Description = "Font family used for the stat text.",
    Group = "Display",
    Type = "dropdown",
    Options = { "Friz Quadrata TT" },
    Default = "Friz Quadrata TT",
    OnChange = StatInfoRefresh,
  },
  {
    Key = "Display_FontOutline",
    Name = "Font Outline",
    Description = "Outline style for the stat text.",
    Group = "Display",
    Type = "dropdown",
    Options = {
      { name = "None",                value = "NONE"              },
      { name = "Outline",             value = "OUTLINE"           },
      { name = "Thick Outline",       value = "THICKOUTLINE"      },
      { name = "Monochrome Outline",  value = "MONOCHROMEOUTLINE" },
    },
    Default = "OUTLINE",
    OnChange = StatInfoRefresh,
  },
  {
    Key = "Display_Spacing",
    Name = "Stat Spacing",
    Description = "Space between stats (pixels).",
    Group = "Display",
    Type = "slider",
    Min = 0,
    Max = 60,
    Step = 1,
    Default = 14,
    OnChange = StatInfoRefresh,
  },
}

for _, stat in ipairs(STAT_KEYS) do
  table.insert(definitions, {
    Key = "Stat_" .. stat.key .. "_Enabled",
    Name = stat.name .. " - Enabled",
    Description = "Show the '" .. stat.name .. "' stat in the display.",
    Group = stat.group,
    Type = "checkbox",
    Default = (stat.group ~= "Stats - Special"),
    OnChange = StatInfoRefresh,
  })
  table.insert(definitions, {
    Key = "Stat_" .. stat.key .. "_Order",
    Name = stat.name .. " - Order",
    Description = "Display order for the '" .. stat.name .. "' stat (lower = earlier).",
    Group = stat.group,
    Type = "slider",
    Min = 1,
    Max = #STAT_KEYS,
    Step = 1,
    Default = stat.order,
    OnChange = StatInfoRefresh,
  })
  table.insert(definitions, {
    Key = "Stat_" .. stat.key .. "_Name",
    Name = stat.name .. " - Display Name",
    Description = "Label shown for this stat. Change via: /statinfo name " .. stat.key .. " <new label>.",
    Group = stat.group,
    Type = "text",
    Default = stat.name,
    Hide = true,
  })
end

addon.MBLib.Settings:Add(definitions)
