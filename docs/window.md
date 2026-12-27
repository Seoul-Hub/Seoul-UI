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
| `BlockGameInput` | boolean | Default `true`. Window clicks/taps/scroll do not pass to the game. `CreateWindow` option only; no Settings toggle |
| `AutoExecuteCode` | string | Code queued after teleport when supported |

Home opens from the sidebar logo. Every Window includes Settings:
Config, Game Optimized, and General.

`BlockGameInput` is set only here, in `CreateWindow` (default `true`). When
on, clicks, taps, and scroll over the Window do not pass through to the
game. It is not exposed as a Settings toggle.

## Home

Home is fixed built-in content (profile, Session Stats, Game Information,
Executor, Join the community). Elements cannot be added to Home — there is
no Home container or content slot; place Trackers and other Elements on a
Tab, Tab Section, or Group instead. `Home = false` omits Home entirely.

## Methods

`Tab`, `TabGroup`, `Popup`, `Dialog`, `Notify`, `SelectHome`,
`SelectTab`,
`SetTitle`, `SetTag`, `Show`, `Minimize`, `ToggleVisible`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
