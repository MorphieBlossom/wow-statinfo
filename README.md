# wow-statinfo

World of Warcraft addon that shows your primary and secondary stats on screen, with live combat deltas highlighted in red and green.

### Version 1.0.0 - available for World of Warcraft ![Version](https://img.shields.io/badge/version-1.0.0-blue)

## Features

- **Primary stat** (Strength / Agility / Intellect) auto-detected from your active specialization, formatted in thousands (e.g. `22.4k`).
- **Secondary stats** (Haste, Crit, Mastery, Versatility) displayed as full percentages.
- **Special stats** (Speed, Leech, Avoidance) - opt-in via settings.
- **Combat deltas**: at the start of combat the current value of each stat is remembered. While in combat any change is highlighted in green (higher) or red (lower) until combat ends.
- **Layout**: horizontal or vertical orientation, with configurable spacing.
- **Positioning**: X/Y offsets relative to the center of the screen.
- **Per-stat configuration**: enable/disable each stat, choose its display order, and rename its label via `/statinfo name <key> <new label>`.

## Slash Commands

- `/statinfo` (or `/si`) - open the addon page.
- `/statinfo help` - list all commands.
- `/statinfo settings` - open the settings panel.
- `/statinfo name <key> <new label>` - rename a stat (keys: `primary`, `haste`, `crit`, `mastery`, `versatility`, `speed`, `leech`, `avoidance`).
- `/statinfo reset` - reset all stat labels to their defaults.

## Building from source

This addon embeds [MBLib](https://github.com/MorphieBlossom/wow-mblib) for its shared options screen, settings, slash commands and changelog plumbing.

```pwsh
# Fetch the latest MBLib release into ./src/Libraries/MBLib
pwsh ./mblib-update.ps1

# Build the redistributable zip into ./build
pwsh ./build.ps1
```
