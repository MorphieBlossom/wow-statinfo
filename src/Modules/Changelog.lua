local _, addon = ...

addon.MBLib.Changelog:Set({
  {
    version = "1.0.0",
    date = "2026-05-15",
    notify = true,
    categories = {
      ["New"] = {
        "Displays your primary stat (Strength / Agility / Intellect, auto-detected from your active specialization) formatted in thousands (e.g. 22.4k).",
        "Displays your secondary stats (Haste, Crit, Mastery, Versatility) as percentages.",
        "Optionally displays special stats (Speed, Leech, Avoidance) - toggle in settings.",
        "Setting to choose horizontal or vertical layout.",
        "Setting to position the display via X/Y offsets from the center of the screen.",
        "Per-stat settings to enable/disable each stat and choose its display order.",
        "Slash command '/statinfo name <key> <display name>' to rename any stat (e.g. '/statinfo name haste HST').",
        "Remembers each stat's value at the start of combat and colors it green (higher) or red (lower) in real time when it differs. Resets when combat ends.",
      },
    }
  },
})
