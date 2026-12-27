
# Dialog

Dialog is the reusable-object form of [Popup](popup.md). It appears in
the center of the Window and the user must choose a button. Nothing
shows until `dialog:Show()`.

```lua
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
        {
            Title = "Cancel",
            Variant = "Tertiary",
            Callback = function()
                print("Cancelled!")
            end,
        },
    },
})

dialog:Show()
```

`SeoulUI:Dialog(config)` delegates to the current Window and returns
`nil` (with a warning) before a Window exists or when the config is not
a table.

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Dialog"` | Card title |
| `Icon` | string/number | `nil` | Lucide name, `rbxassetid://...`, or asset id |
| `IconThemed` | boolean | `false` | Tint a Lucide icon with the accent; asset icons are never tinted |
| `Content` | string | `nil` | Wrapped body text |
| `Buttons` | table | one OK button | Up to 3 button tables; extras warn and are ignored |

Button fields: `Title` (default `"OK"`), `Icon`, `Variant`
(`Primary`, `Secondary` default, `Tertiary`, `Destructive`), and
`Callback`. The config is copied at create time; later edits to the
original table do not change the dialog.

## Methods

| Method | Returns | Description |
| --- | --- | --- |
| `dialog:Show()` | boolean | Queue/show the dialog; `false` when already open, destroyed, or the Window is destroyed. Reusable after close, including re-`Show()` from its own button Callback |
| `dialog:Close()` | boolean | Programmatic close without firing a button Callback; safe whether queued, showing, or already closed |
| `dialog:IsOpen()` | boolean | Whether it is queued or showing |
| `dialog:Destroy()` | boolean | Close it and disable reuse |

Dialogs and Popups share one modal queue and never stack; outside tap,
Escape, and the header X do not dismiss them.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
