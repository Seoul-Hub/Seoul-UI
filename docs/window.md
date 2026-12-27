# Window

```lua
local Window = SeoulUI:CreateWindow({
    Title = "My Hub",
    Tag = { Icon = "sparkles", Text = "v0.1.0 beta" },
    Logo = "moon",
    Discord = "discord.gg/example",
    Home = true,
    NameType = "DisplayName",
    SidebarProfile = {
        Avatar = true,
        Username = true,
        Text = "v0.1.0 beta",
    },
    Folder = "MyHub",
    Theme = "Seoul Midnight",
    Size = UDim2.fromOffset(920, 518),
    ToggleKey = Enum.KeyCode.RightShift,
    ClickSound = false,
    ConfirmClose = true,
    BlockGameInput = true,
})
```

## Props

| Prop | Type | Default / meaning |
| --- | --- | --- |
| `Title` | string | `"Seoul UI"` |
| `Tag` | table | `{ Icon, Text }` badge beside the title |
| `Logo` | string/number | Lucide name, `rbxassetid://...`, or asset id |
| `Discord` | string | Text copied by Join the community |
| `Home` | boolean | `true`; `false` omits Home |
| `NameType` | string | `"DisplayName"` or `"Username"` |
| `SidebarProfile` | table | Avatar, Username, and Text visibility/content |
| `Folder` | string | Config folder under `SeoulUI/` |
| `Theme` | string/table | Registered theme or partial theme |
| `Size` | UDim2 | Default 920×518, fitted to small screens |
| `ToggleKey` | Enum.KeyCode | RightShift |
| `ClickSound` | mixed | `false` = default sound; `{ Enabled = false }` = muted |
| `ConfirmClose` | boolean | Ask before destroying |
| `BlockGameInput` | boolean | Window clicks/taps/scroll do not pass to the game |
| `AutoExecuteCode` | string | Code queued after teleport when supported |

Home opens from the sidebar logo. Every Window includes Settings:
Config, Game Optimized, and General.

## Home custom content

`Window.Home` is the built-in Home page as an element container. Elements
placed on it flow below the mandatory Home blocks (profile, Session Stats,
Game Information, Executor, Join the community):

```lua
Window.Home:Divider({ Title = "Live Session" })
Window.Home:Tracker({
    Title = "Tracker",
    Icon = "moon",
    RightText = "Lobby",
    RightIcon = "map-pin",
    Columns = {
        { Title = "", Rows = {
            { Label = "Level", Value = "Lv. 21" },
        } },
    },
})
```

`Window.Home` is `nil` when `Home = false`.

## Methods

`Tab`, `TabGroup`, `Home`, `Popup`, `Dialog`, `Notify`, `SelectHome`,
`SelectTab`,
`SetTitle`, `SetTag`, `Show`, `Minimize`, `ToggleVisible`, and `Destroy`.

---

[← Documentation index](README.md) · [Repository](../README.md)
