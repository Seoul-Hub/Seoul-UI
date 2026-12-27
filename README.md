![Seoul UI showcase](assets/showcase.svg)

# Seoul UI

A midnight-blue Roblox UI library with a clean, WindUI-style API: a Window
with a fixed Home page, sidebar Tabs, Tab Sections, Groups, Search, Settings,
Notifications, and a full set of Elements.

![Version](https://img.shields.io/badge/version-0.1.0%20beta-3570E8)
![Status](https://img.shields.io/badge/status-beta-45D8F2)
![License](https://img.shields.io/badge/license-MIT-1C356E)

> **Status: v0.1.0 beta.** Seoul UI is usable today, but expect refinements
> before 1.0. The Key System is planned and marked **Coming Soon**; it is not
> available yet. See [Beta status and limitations](#beta-status-and-limitations).

## Features

- Window with fixed Home, sidebar Tabs and TabGroups, Tab Sections, Groups,
  Search, built-in Settings, Notifications log, launcher, resize, and
  `BlockGameInput`
- 15 Elements: Dropdown, Toggle, Tracker, Code, Slider, Button, Input,
  Keybind, Information, Paragraph, Colorpicker, Divider, Segmented,
  CardGrid, and Pager
- Popup, reusable Dialog, and modern Notification toasts with `Kind`
- Built-in Config system with named snapshots, Auto Save, and Auto Load,
  driven by per-element `Flag`s
- Three built-in themes — Midnight Blue, Seoul Midnight, and Seoul Violet —
  plus a custom Theme API (`AddTheme` / `SetTheme`)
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

A complete demonstration is available in [`Example.lua`](Example.lua).

## Structure

```text
Window -> Tab -> Tab Section -> Group -> Element
```

- A **Window** is created with `SeoulUI:CreateWindow({...})`. It owns the
  sidebar, Home, Search, Settings, Notifications, Popup/Dialog queue, and
  `BlockGameInput`.
- A **Tab** is a sidebar page (`Window:Tab({...})`); Tabs can be collected
  under a sidebar heading with `Window:TabGroup({ Title = "Menu" })`.
- A **Tab Section** is an inner page of a Tab (`Tab:Section({...})`) with
  `Layout = "TwoColumn"` or `"OneColumn"`.
- A **Group** is a titled box inside a Section (`Section:Group({...})`);
  `Column = 1` or `2` picks the side in a TwoColumn Section.
- **Elements** are created on a Group, and can also be placed directly on a
  Tab or a Tab Section. A Tracker on a Tab renders above the Section buttons
  and stays visible across Sections; on a Section it renders below the
  buttons, only on that page.

Two fixed rules:

- **Home is fixed built-in content** (profile, Session Stats, Game
  Information, Executor, Join the community). Elements cannot be added to
  Home; place Trackers and other Elements on a Tab, Tab Section, or Group.
  `Home = false` in `CreateWindow` omits Home entirely.
- **`BlockGameInput` is a `CreateWindow` option only** (default `true`).
  When on, clicks, taps, and scroll over the Window do not pass through to
  the game. There is no Settings toggle for it; set it when creating the
  Window.

Creating an element never fires its Callback. User interaction fires Callback
through a protected call. `Lock()` blocks user interaction only, never
programmatic `Set()` or config Load.

## Elements

Every Element below is available on Tab, Tab Section, and Group containers.
Value Elements accept `Flag = "UniqueName"` for the Config system; display
Elements (Tracker, Code, Information, Paragraph, Divider, CardGrid) and
Button are never
saved. Full props and methods are in the linked docs page for each Element.

### Dropdown

Single- or multi-select with merged search. With `Multi = true`, `Value` and
the Callback value are tables of selected titles.

```lua
Group:Dropdown({
    Title = "Select Map",
    Desc = "Choose a farming map",
    Icon = "map",
    Values = { "Lobby", { Title = "Map 1", Icon = "map" } },
    Value = "Lobby",
    Multi = false,
    Search = true,
    Flag = "Map",
    Callback = function(value)
        print("Map:", value)
    end,
})
```

[Dropdown docs](docs/elements/dropdown.md)

### Toggle

On/off switch. `Validate` can refuse a user change by returning
`false, "reason"`.

```lua
Group:Toggle({
    Title = "Auto Farm",
    Desc = "Farm the selected target",
    Icon = "play",
    Value = false,
    Flag = "AutoFarm",
    Validate = function(value)
        if value then
            return false, "Select a map first"
        end
        return true
    end,
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})
```

[Toggle docs](docs/elements/toggle.md)

### Tracker

Display-only status panel with up to 3 columns. Use static `Columns`, or a
`Data` function with `Refresh` for live values. No Callback, no Flag.

```lua
Section:Tracker({
    Title = "Status",
    Icon = "activity",
    RightText = "Lobby",
    RightIcon = "map-pin",
    Refresh = 1,
    Data = function()
        return {
            RightText = "Lobby",
            Columns = {
                {
                    Title = "Auto Farm",
                    Rows = {
                        { Label = "State", Value = "Idle" },
                    },
                },
            },
        }
    end,
})
```

[Tracker docs](docs/elements/tracker.md)

### Code

Displays text with a copy button. Code never executes the text it shows.

```lua
Group:Code({
    Title = "Loadstring",
    Icon = "code",
    Code = 'loadstring(game:HttpGet("..."))()',
    Copy = true,
    Callback = function()
        print("Copied")
    end,
})
```

[Code docs](docs/elements/code.md)

### Slider

Numeric value with drag track and an editable value box.

```lua
Group:Slider({
    Title = "Heal When",
    Desc = "Team HP threshold",
    Icon = "heart-pulse",
    Min = 5,
    Max = 95,
    Value = 40,
    Step = 1,
    Suffix = "%",
    Flag = "HealWhen",
    Callback = function(value)
        print("Heal When:", value)
    end,
})
```

[Slider docs](docs/elements/slider.md)

### Button

An action row. Variants: `Primary`, `Secondary` (default), `Tertiary`, and
`Destructive`. Buttons have no Flag.

```lua
Group:Button({
    Title = "Server Hop",
    Desc = "Join another server",
    Icon = "server",
    Variant = "Secondary",
    Callback = function()
        print("Server Hop")
    end,
})
```

[Button docs](docs/elements/button.md)

### Input

Single-line `Input` or multi-line `Textarea`. Callback fires once when
editing finishes and the value changed, not on every keystroke.

```lua
Group:Input({
    Title = "Config Name",
    Desc = "Name for the next snapshot",
    Icon = "pencil",
    Value = "",
    Placeholder = "Type here",
    Type = "Input",
    Flag = "ConfigName",
    Callback = function(value)
        print("Config Name:", value)
    end,
})
```

[Input docs](docs/elements/input.md)

### Keybind

Click the field to capture a key; Escape or an outside click cancels.

```lua
Group:Keybind({
    Title = "Toggle Key",
    Desc = "Show or hide the Window",
    Icon = "keyboard",
    Value = Enum.KeyCode.RightShift,
    Flag = "ToggleKey",
    Callback = function(key)
        print("Toggle Key:", key)
    end,
})
```

[Keybind docs](docs/elements/keybind.md)

### Information

Plain information block: bold `Title` and wrapped muted `Desc`, no box of
its own. Text sizes default to Title 14 / Desc 13; pass exact metrics
(`TitleTextSize = 12, DescTextSize = 11, TitleHeight = 18,
DescLineHeight = 15`) to match a reference layout.

```lua
Group:Information({
    Title = "Farm Information",
    Desc = "Pick a map and grass first.",
})
```

[Information docs](docs/elements/information.md)

### Paragraph

An information box with optional image, thumbnail, and up to 3 Buttons.
There is no `Style` option; for a plain information block use Information
above.

```lua
Group:Paragraph({
    Title = "Auto Farm Information",
    Desc = "Choose a map and grass first.",
    Icon = "info",
    Buttons = {
        {
            Title = "Open Guide",
            Icon = "book-open",
            Callback = function()
                print("Open Guide")
            end,
        },
    },
})
```

[Paragraph docs](docs/elements/paragraph.md)

### Colorpicker

Saturation/value, hue, transparency, hex, and RGB inputs in a modal with
Apply/Cancel draft behavior. Config stores hex plus transparency.

```lua
Group:Colorpicker({
    Title = "Accent Color",
    Desc = "Choose the menu accent color",
    Icon = "palette",
    Value = Color3.fromRGB(53, 112, 232),
    Transparency = 0,
    Flag = "AccentColor",
    Callback = function(color, transparency)
        print("Accent Color:", color, transparency)
    end,
})
```

[Colorpicker docs](docs/elements/colorpicker.md)

### Divider

A page-level grouping divider: line, centered title, line. Display-only, no
Callback and no Flag. An empty `Title` renders one full-width line.

```lua
Section:Divider({ Title = "Live Session" })
```

[Divider docs](docs/elements/divider.md)

### Segmented

Single-select pill row (at most 6 options). Values are plain strings or
`{ Title, Icon, Value }` tables; `Value` may also be a 1-based index.
Clicking the already-selected pill never re-fires Callback.

```lua
Group:Segmented({
    Title = "Farm Target",
    Values = { "Wild", "Enraged", "Keeper" },
    Value = "Wild",
    Flag = "FarmTarget",
    Callback = function(value)
        print("Farm Target:", value)
    end,
})
```

[Segmented docs](docs/elements/segmented.md)

### CardGrid

Slot cards in a grid. Each item has an optional `Image`/`Icon`, `Title`,
`Desc`, and a small `Meta` line; empty slots show `EmptyText`. Callback
receives `(slot, item)`, with `item` nil for an empty slot. Display/action
only: Flag is ignored, nothing is saved.

```lua
Group:CardGrid({
    Title = "Party",
    Columns = 3,
    Slots = 6,
    EmptyText = "Empty slot",
    Items = {
        {
            Title = "Scovello Lv.21",
            Desc = "Scorch - Headstrong",
            Meta = "HP 39",
            Icon = "flame",
            Value = "scovello",
        },
    },
    Callback = function(slot, item)
        print("Slot:", slot, item and item.Title or "Empty slot")
    end,
})
```

[CardGrid docs](docs/elements/cardgrid.md)

### Pager

Previous / label / next row. Numeric mode steps `Value` between `Min` and
`Max`; `Values` mode steps through a list and Callback receives the selected
entry's value. `Format` formats the center label; at a bound the arrow dims
unless `Wrap = true`.

```lua
Group:Pager({
    Title = "Team",
    Value = 1,
    Min = 1,
    Max = 6,
    Format = "Team %d",
    Flag = "Team",
    Callback = function(value)
        print("Team:", value)
    end,
})
```

[Pager docs](docs/elements/pager.md)

## Custom example: Party with CardGrid + Pager

Party is **not** a library Element. It is a custom feature you build yourself
from generic Elements — here Information, a CardGrid for the
six team slots, and a Pager for switching teams. Your own code owns the data:
refresh the grid with `SetItems`/`SetSlot` when the team changes, and react
to slot clicks and page changes in the Callbacks.

```lua
local PartyGroup = EleonsSection:Group({
    Title = "Party",
    Icon = "users",
    HeaderAction = {
        Title = "Open Eleon Storage",
        Icon = "archive", IconSize = 24,
        Width = 180, Height = 36, Y = 12,
        Callback = function()
            print("Open storage")
        end,
    },
})

PartyGroup:Information({
    Title = "Party Information",
    Desc = "Your active team. Party Eleons cannot be released.",
    TitleTextSize = 12, DescTextSize = 11,
    TitleHeight = 18, DescLineHeight = 15,
})

local PartyGrid = PartyGroup:CardGrid({
    Title = "Party",
    Columns = 3,
    Slots = 6,
    EmptyText = "Empty slot",
    CardHeight = 80, Gap = 8, ImageSize = 64,
    Padding = 8, TextGap = 8,
    TitleY = 8, DescY = 28, MetaY = 46,
    TitleTextSize = 13, DescTextSize = 11,
    MetaTextSize = 11, EmptyTextSize = 12,
    EmptyX = 16, EmptyY = 30,
    Background = "Tab", HoverBackground = "SheetTop",
    MetaColor = "Dim",
    Items = {
        {
            Title = "Scovello Lv.21",
            Desc = "Scorch - Headstrong",
            Meta = "HP 39",
            Icon = "flame",
            Value = "scovello",
        },
        {
            Title = "Telafold Lv.19",
            Desc = "Readjust - Imaginative",
            Meta = "HP 56",
            Icon = "sprout",
            Value = "telafold",
        },
    },
    Callback = function(slot, item)
        -- Open your own slot picker here.
        print("Party slot:", slot, item and item.Title or "Empty slot")
    end,
})

PartyGroup:Pager({
    Title = "Team",
    Compact = true, LabelWidth = 90,
    Value = 1,
    Min = 1,
    Max = 6,
    Format = "Team %d",
    Flag = "PartyTeam",
    Callback = function(value)
        -- Load team `value` in your code, then refresh the grid:
        -- PartyGrid:SetItems(teams[value])
        print("Team:", value)
    end,
})
```

## Themes

![Seoul UI themes](assets/showcase-themes.svg)

Built-in themes are **Midnight Blue** (default), **Seoul Midnight**, and
**Seoul Violet**. Pick one at Window creation with `Theme = "Seoul Violet"`,
or switch live. Themes are an API for script makers; there is intentionally
no theme picker in Settings.

```lua
SeoulUI:SetTheme("Seoul Violet")

SeoulUI:AddTheme({
    Name = "My Theme",
    Accent = "#3570E8",
    Background = "#050B1D",
    Panel = "#0E1C3F",
})

SeoulUI:SetTheme("My Theme")
local name, tokens = SeoulUI:GetTheme()
print(name, tokens.Accent)
print(SeoulUI:GetThemes())
```

Partial custom themes inherit Midnight Blue. Unknown tokens and invalid
values warn instead of silently applying. Built-in themes and the active
theme cannot be removed. See [Themes](docs/themes.md) for gradient accents
and `OnThemeChanged`.

## Config and Flag

Give a value Element a unique `Flag` to include it in Config; unflagged
Elements are never saved, and duplicate Flags warn and are not registered.

- Named configs are manual snapshots: Save creates or overwrites, Copy
  duplicates, Load applies, Delete asks for confirmation.
- Auto Save writes a hidden session after flagged changes; Auto Load
  restores it when the script executes again.
- Loading fires each Element Callback so features start immediately.
- Configs are versioned JSON in the executor workspace under
  `SeoulUI/<Folder>/config/`.

Every Window ships Settings in this order:

1. **Config** — Save, Copy, Load, Delete, Auto Save, Auto Load
2. **Game Optimized** — Black/White Screen, FPS Cap, FPS Boost
3. **General** — Show/Hide Key, Auto Execute, Auto Hide UI, Auto Rejoin,
   UI Scale, Click Sound, Confirm Close, Reset Settings

See [Configs](docs/configs.md).

## Notification

A modern toast in the bottom-right corner, also entered into the
Notifications log opened from the Window bell. `Kind` is `Info`, `Success`,
`Warning`, or `Error` and drives the semantic color and default icon.

```lua
SeoulUI:Notify({
    Title = "Config Saved",
    Content = "Your settings have been saved.",
    Icon = "check",
    Duration = 3,
    Kind = "Success",
})
```

Identical repeats merge into the existing toast and restart its timer
(anti-spam); the toast itself shows **no ×N count badge** — the repeat count
only appears on the row in the Notifications log. Hovering a toast pauses
its progress. `Window:Notify(config)` is also available and returns a handle
with `Close()`. See [Notification](docs/notification.md).

## Dialog and Popup

Popup is a one-shot modal in the center of the Window; Dialog is the
reusable-object form. Outside tap, Escape, and the header X do not dismiss
them — a button must be chosen. Popups and Dialogs share one queue and run
sequentially. Maximum 3 buttons; no buttons creates one OK button.

```lua
Window:Popup({
    Title = "Close My Hub?",
    Icon = "triangle-alert",
    Content = "The menu will be unloaded completely.",
    Buttons = {
        {
            Title = "Cancel",
            Variant = "Tertiary",
            Callback = function()
                -- Keep the Window open.
            end,
        },
        {
            Title = "Close",
            Variant = "Destructive",
            Callback = function()
                Window:Destroy()
            end,
        },
    },
})

local dialog = Window:Dialog({
    Icon = "bird",
    IconThemed = true,
    Title = "Dialog Title",
    Content = "Content Text",
    Buttons = {
        {
            Title = "Confirm",
            Icon = "check",
            Variant = "Primary",
            Callback = function()
                print("Confirmed!")
            end,
        },
    },
})

dialog:Show()
```

See [Popup](docs/popup.md) and [Dialog](docs/dialog.md).

## Icons

Most `Icon` fields accept a Lucide name (`"map-pin"`), an
`"rbxassetid://..."` string, or a numeric asset id. Lucide glyphs follow the
theme and selected state; asset icons are never tinted. Icons are loaded at
runtime from lucide-roblox; if that download fails, letter-chip fallbacks
keep the UI usable. See [Icons](docs/icons.md).

## Key System — Coming Soon

Key System is planned for a future release. It is **not available in
v0.1.0 beta**, and there is no supported `KeySystem` prop or API yet. Do not
copy a placeholder Key System configuration into production code; it will
not protect a script. See [Key System](docs/key-system.md).

## Beta status and limitations

Honest limits of v0.1.0 beta:

- The API may still change before 1.0; pin your expectations to this beta.
- Android and executor coverage is **not fully tested yet**. The UI is
  Android-aware (scaling, scrolling Section buttons), but not every
  executor/Android combination has been verified in game.
- Optional executor functions degrade honestly when missing (see the table
  below) instead of pretending to work.
- Key System is Coming Soon, not built.

## Executor requirements

| Feature | Needs |
| --- | --- |
| Config save/load | `writefile` / `readfile` / `makefolder` |
| Copy buttons | `setclipboard` or an equivalent |
| FPS Cap | `setfpscap` |
| Auto Execute | `queue_on_teleport` + `AutoExecuteCode` |
| GUI outside PlayerGui | `gethui` (falls back to PlayerGui) |
| Executor name in Home | `identifyexecutor` |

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
- [Code](docs/elements/code.md)
- [Slider](docs/elements/slider.md)
- [Button](docs/elements/button.md)
- [Input](docs/elements/input.md)
- [Keybind](docs/elements/keybind.md)
- [Information](docs/elements/information.md)
- [Paragraph](docs/elements/paragraph.md)
- [Colorpicker](docs/elements/colorpicker.md)
- [Divider](docs/elements/divider.md)
- [Segmented](docs/elements/segmented.md)
- [CardGrid](docs/elements/cardgrid.md)
- [Pager](docs/elements/pager.md)

## Roadmap

- [ ] Key System — **Coming Soon**
- [ ] Documentation website
- [ ] 1.0 stable API

## License

MIT — see [LICENSE](LICENSE).
