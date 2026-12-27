# Seoul UI

A midnight-blue Roblox UI library with a clean, WindUI-style API.

![Version](https://img.shields.io/badge/version-0.1.0%20beta-3570E8)
![Status](https://img.shields.io/badge/status-beta-45D8F2)
![License](https://img.shields.io/badge/license-MIT-1C356E)

> **Status: 0.1.0 beta.** Seoul UI is usable today, but expect refinements
> before 1.0. Information and Segmented are not built yet. Key System is
> planned and marked **Coming Soon**.

## Features

- Window with Home, sidebar Tabs, Tab Sections, Groups, Search, Settings,
  Notifications, launcher, resize, and Block Game Input
- Elements: Dropdown, Toggle, Tracker, Divider, Code, Slider, Button, Input,
  Keybind, Paragraph, and Colorpicker
- UI components: Popup, reusable Dialog, and modern Notification toasts
- Built-in Config system with named snapshots, Auto Save, and Auto Load
- Midnight Blue and Seoul Midnight themes, plus a custom Theme API
- Lucide, `rbxassetid://...`, and numeric asset icons
- Android-aware scaling and horizontally scrolling Section buttons

## Load

```lua
local SeoulUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua"))()
```

Loading the library only returns the `SeoulUI` table; it does not create a
Window by itself.

## Quick start

```lua
local SeoulUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua"))()

local Window = SeoulUI:CreateWindow({
    Title = "My Hub",
    Tag = { Icon = "sparkles", Text = "v0.1.0 beta" },
    Logo = "moon",
    Folder = "MyHub",
    Theme = "Seoul Midnight",
    ToggleKey = Enum.KeyCode.RightShift,
    ConfirmClose = true,
    BlockGameInput = true,
})

local Main = Window:Tab({
    Title = "Main",
    Icon = "house",
})

local Farm = Main:Section({
    Title = "Farm",
    Icon = "sprout",
    Layout = "TwoColumn",
})

local AutoFarm = Farm:Group({
    Title = "Auto Farm",
    Icon = "bot",
    Column = 1,
})

AutoFarm:Toggle({
    Title = "Auto Farm",
    Desc = "Farm the selected target",
    Icon = "play",
    Value = false,
    Flag = "AutoFarm",
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})

SeoulUI:Notify({
    Title = "Seoul UI",
    Content = "Window created successfully.",
    Icon = "check",
    Duration = 3,
    Kind = "Success",
})
```

A complete Battle + Preview demonstration is available in
[`Example.lua`](Example.lua).

## Structure

```text
Window -> Tab -> Tab Section -> Group -> Element
```

Elements can also be placed directly on a Tab or Tab Section. A Tracker on a
Tab renders above the Section buttons and stays visible across Sections; on
a Section it renders below the buttons, only on that page. Elements placed
on `Window.Home` flow below the built-in Home blocks, so a hub can add its
own Live Session divider and Tracker to Home.

## Documentation

Start with the [documentation index](docs/README.md).

### Getting started

- [Introduction](docs/introduction.md)
- [Load Seoul UI](docs/load.md)
- [Themes](docs/themes.md)
- [Window](docs/window.md)
- [Key System — Coming Soon](docs/key-system.md)

### UI

- [Tab](docs/tab.md)
- [Tab Section](docs/section.md)
- [Group](docs/group.md)
- [Dialog](docs/dialog.md)
- [Popup](docs/popup.md)
- [Notification](docs/notification.md)
- [Configs](docs/configs.md)
- [Icons](docs/icons.md)

### Elements

- [Dropdown](docs/elements/dropdown.md)
- [Toggle](docs/elements/toggle.md)
- [Tracker](docs/elements/tracker.md)
- [Divider](docs/elements/divider.md)
- [Code](docs/elements/code.md)
- [Slider](docs/elements/slider.md)
- [Button](docs/elements/button.md)
- [Input](docs/elements/input.md)
- [Keybind](docs/elements/keybind.md)
- [Paragraph](docs/elements/paragraph.md)
- [Colorpicker](docs/elements/colorpicker.md)

## Config and Settings

Every value element accepts `Flag = "UniqueName"`. Flagged elements are
saved and loaded by the built-in Config system; unflagged elements are never
saved. Creating an element never fires its Callback. `Lock()` blocks user
interaction only, never programmatic `Set()` or config Load.

Every Window ships Settings in this order:

1. **Config** — Save, Copy, Load, Delete, Auto Save, Auto Load
2. **Game Optimized** — Black/White Screen, FPS Cap, FPS Boost
3. **General** — Show/Hide Key, Auto Execute, Auto Hide UI, Auto Rejoin,
   UI Scale, Click Sound, Confirm Close, Reset Settings

Configs are versioned JSON in the executor workspace under
`SeoulUI/<Folder>/config/`.

## Roadmap

- [ ] Key System — **Coming Soon**
- [ ] Information element
- [ ] Segmented element
- [ ] Documentation website
- [ ] 1.0 stable API

## Executor requirements

| Feature | Needs |
| --- | --- |
| Config save/load | `writefile` / `readfile` / `makefolder` |
| Copy buttons | `setclipboard` or an equivalent |
| FPS Cap | `setfpscap` |
| Auto Execute | `queue_on_teleport` + `AutoExecuteCode` |
| GUI outside PlayerGui | `gethui` (falls back to PlayerGui) |
| Executor name in Home | `identifyexecutor` |

Icons are Lucide glyphs loaded at runtime from
[lucide-roblox](https://github.com/latte-soft/lucide-roblox). If the download
fails, icons fall back to letter chips and the UI still works.

## License

MIT — see [LICENSE](LICENSE).
