# KXS Scoreboard

A dark navy themed multi-framework scoreboard for FiveM with job counters, performance stats, and server branding.

## Features

- Multi-framework support (QBCore, QBox, ESX) with automatic detection
- Configurable job category counters with animated updates
- Real-time performance stats (FPS, ping, player ID, in-game time)
- Server branding with custom logo and name
- Smooth show/hide animations
- Ping color indicators (good / medium / bad)
- Fully configurable colors, layout, and localization
- Keybind toggle (default: HOME) and `/scoreboard` command
- Always-visible mode and auto-hide timer options

## Installation

1. Place the `kxs-scoreboard` folder in your server's `resources` directory.
2. Add `ensure kxs-scoreboard` to your `server.cfg`.
3. Make sure `ox_lib` is started before this resource.

## Dependencies

- [ox_lib](https://github.com/overextended/ox_lib)
- One of the supported frameworks:
  - [qbx_core](https://github.com/Qbox-project/qbx_core) (QBox)
  - [qb-core](https://github.com/qbcore-framework/qb-core) (QBCore)
  - [es_extended](https://github.com/esx-framework/esx_core) (ESX)

## Configuration

All settings are in `shared/sh_config.lua`.

### General

| Option             | Default  | Description                          |
|--------------------|----------|--------------------------------------|
| `Config.Debug`     | `false`  | Enable debug prints                  |
| `Config.Framework` | `'auto'` | Framework override or `'auto'` detect|
| `Config.ToggleKey` | `'HOME'` | Keybind to toggle the scoreboard     |
| `Config.UpdateInterval` | `5000` | Data refresh interval in ms        |

### Branding

| Option               | Description                        |
|-----------------------|------------------------------------|
| `serverName`          | Display name at the top            |
| `logo`                | Path to logo image                 |
| `showLogo`            | Show or hide the logo              |
| `creditText`          | Credit badge text                  |
| `showCredit`          | Show or hide the credit badge      |

### Colors

| Option          | Description                      |
|-----------------|----------------------------------|
| `primary`       | Accent color for highlights      |
| `background`    | Main background color            |
| `border`        | Border color                     |
| `textPrimary`   | Primary text color               |
| `textSecondary` | Secondary/muted text color       |
| `pingGood`      | Ping color when < 50ms           |
| `pingMedium`    | Ping color when 50-99ms          |
| `pingBad`       | Ping color when >= 100ms         |

### Job Categories

Each category has:

| Field     | Description                                      |
|-----------|--------------------------------------------------|
| `id`      | Unique identifier                                |
| `label`   | Display name                                     |
| `enabled` | Whether to show this category                    |
| `icon`    | Font Awesome icon class                          |
| `color`   | Category accent color                            |
| `jobs`    | List of job names that count toward this category|

### Performance Stats

| Option         | Description                            |
|----------------|----------------------------------------|
| `showFPS`      | Show FPS counter                       |
| `showPing`     | Show ping display                      |
| `showPlayerId` | Show server player ID                  |
| `showTime`     | Show time display                      |
| `useRealTime`  | Use real clock instead of in-game time |

### Display

| Option          | Description                                      |
|-----------------|--------------------------------------------------|
| `topOffset`     | CSS offset from top of screen                    |
| `borderRadius`  | Corner rounding                                  |
| `animate`       | Enable slide-in/slide-out animations             |
| `alwaysVisible` | Keep scoreboard visible at all times             |
| `autoHideDelay` | Seconds before auto-hide (0 = disabled)          |

## Exports

### Client

| Export      | Description                          |
|-------------|--------------------------------------|
| `Show()`    | Show the scoreboard                  |
| `Hide()`    | Hide the scoreboard                  |
| `Toggle()`  | Toggle scoreboard visibility         |
| `IsVisible()` | Returns whether scoreboard is open |

```lua
exports['kxs-scoreboard']:Show()
exports['kxs-scoreboard']:Hide()
exports['kxs-scoreboard']:Toggle()
local visible = exports['kxs-scoreboard']:IsVisible()
```

### Server

| Export           | Description                              |
|------------------|------------------------------------------|
| `GetJobCounts()` | Returns table of category ID to count    |
| `GetServerInfo()`| Returns player count and max players     |

```lua
local counts = exports['kxs-scoreboard']:GetJobCounts()
local info = exports['kxs-scoreboard']:GetServerInfo()
```

## Commands

| Command             | Description              |
|---------------------|--------------------------|
| `/scoreboard`       | Toggle the scoreboard    |
| `/scoreboard_debug` | Print debug info to console |

## License

All rights reserved.
