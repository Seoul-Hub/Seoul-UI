
# Window

The Window is the root of the UI: sidebar (logo/Home, Tabs, profile),
header (Title, Tag, auto-detected game name, Search, notifications,
Settings, minimize/close), and the page area. Every Window includes the
built-in Home page (unless `Home = false`) and Settings (Config, Game
Optimized, General).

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

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Seoul Hub"` | Header and launcher title |
| `Tag` | table | `nil` | `{ Icon, Text }` badge beside the title; no badge without `Text` |
| `Logo` | string/number | planet mark | Lucide name, `rbxassetid://...`, or asset id; also shown in the avatar ring when the avatar is hidden |
| `Discord` | string | `""` | Text copied by Join the community on Home |
| `Home` | boolean | `true` | `false` omits Home; the logo becomes inert and the first Tab is shown |
| `NameType` | string | `"DisplayName"` | `"DisplayName"` (falls back to Username when empty) or `"Username"` |
| `SidebarProfile` | table | `{}` | `Avatar` / `Username` shown unless `false`; `Text` shown only when set (and not `false`) |
| `Folder` | string | `"SeoulHub"` | Config folder under `SeoulUI/`; see [Configs](configs.md) |
| `Theme` | string | current theme | Registered theme name applied before the Window builds; see [Themes](themes.md) |
| `Size` | UDim2 | `920×518` | Offset size, minimum 720×420, fitted/scaled to small screens |
| `ToggleKey` | Enum.KeyCode | RightShift | Show/hide key; changeable later in Settings |
| `ClickSound` | mixed | default click | `false`/`nil`/`true` = default click at 0.35 volume; number or `"rbxassetid://..."` = custom id; `{ Id, Volume, Enabled }` = full custom; only `{ Enabled = false }` mutes |
| `ConfirmClose` | boolean | `true` | Ask before destroying when the close button is pressed |
| `BlockGameInput` | boolean | `true` | Clicks/taps/scroll over the Window do not pass to the game. `CreateWindow` option only; no Settings toggle. Keyboard movement is never blocked |
| `GameTag` | string | auto | Overrides the Home game badge text; otherwise derived from the detected game name |
| `AutoExecuteCode` | string | `nil` | Code queued after teleport by the Settings Auto Execute toggle, when supported |

The game name, creator, and badge are auto-detected from the played
game; there is no custom `GameName` option.

## Home

Home opens from the sidebar logo or `Window:SelectHome()`. It is fixed
built-in content (profile with Name/Profile hide toggles, Session Stats,
Game Information, Executor, Join the community). Elements cannot be
added to Home — place Trackers and other Elements on a Tab, Tab Section,
or Group instead.

## Methods

| Method | Description |
| --- | --- |
| `Window:Tab(config)` | Create a sidebar Tab; see [Tab](tab.md) |
| `Window:TabGroup(config)` | Create a collapsible sidebar label |
| `Window:Popup(config)` | One-shot modal; returns boolean; see [Popup](popup.md) |
| `Window:Dialog(config)` | Reusable dialog object; see [Dialog](dialog.md) |
| `Window:Notify(config)` | Toast; returns a handle with `Close()`; see [Notification](notification.md) |
| `Window:SelectHome()` | Open Home; returns the Home page or `nil` when `Home = false` |
| `Window:SelectTab(title)` | Open the first Tab with that title (locked Tabs still open); prefer `Tab:Select()` |
| `Window:SetTitle(text)` | Change the header/launcher title |
| `Window:SetTag(tag)` | Replace or remove (`nil`) the Tag badge |
| `Window:Show()` / `Window:Minimize()` / `Window:ToggleVisible()` | Show or minimize to the launcher |
| `Window:Destroy()` | Close dropdowns, clear popups/notifications, disconnect handlers, destroy the GUI. Safe to call once; later calls do nothing |

`Window.ConfigManager` exposes the config API (see
[Configs](configs.md)). Creating a second Window destroys the previous
one first.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
