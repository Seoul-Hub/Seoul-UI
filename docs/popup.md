
# Popup

Popup is a one-shot modal in the center of the Window: dimmed backdrop,
icon + title, wrapped content (long content scrolls inside the card),
and up to 3 buttons.

```lua
local shown = Window:Popup({
    Title = "Close Seoul Hub?",
    Icon = "triangle-alert",
    IconThemed = false,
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
            Icon = "x",
            Variant = "Destructive",
            Callback = function()
                Window:Destroy()
            end,
        },
    },
})
```

`SeoulUI:Popup(config)` delegates to the current Window and returns
`false` (with a warning) before a Window exists.

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Popup"` | Card title |
| `Icon` | string/number | `nil` | Lucide name, `rbxassetid://...`, or asset id |
| `IconThemed` | boolean | `false` | Tint a Lucide icon with the accent; asset icons are never tinted |
| `Content` | string | `""` | Wrapped body text |
| `Buttons` | table | one OK button | Up to 3 button tables; extras warn and are ignored |

Button fields: `Title` (default `"OK"`), `Icon`, `Variant`
(`Primary`, `Secondary` default, `Tertiary`, `Destructive`), and
`Callback`.

## Behavior

- Fully modal: outside tap, Escape, and the header X do not dismiss a
  Popup; a button must be chosen.
- Popups and Dialogs share one queue and run sequentially; calling
  Popup while one shows lines the next up behind it.
- On pick, the popup closes first, then the button Callback runs
  through a protected call, then the next queued popup shows — so a
  Callback may safely open another Popup or destroy the Window.
- Minimizing keeps the popup waiting inside the hidden Window.
- `Window:Popup` returns `true` when queued/shown, `false` when the
  config is not a table or the Window is destroyed. For a reusable
  object with `Show()`/`Close()`, see [Dialog](dialog.md).

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
