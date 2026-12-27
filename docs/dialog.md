# Dialog

Dialog is the reusable-object form of Popup. It appears in the center of the
Window and the user must choose a button.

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

## Props

| Prop | Type | Default |
| --- | --- | --- |
| `Title` | string | `"Dialog"` |
| `Icon` | string/number | `nil` |
| `IconThemed` | boolean | `false` |
| `Content` | string | `nil` |
| `Buttons` | table | `{}` |

Button props are `Title`, `Icon`, `Variant`, and `Callback`. Variants are
`Primary`, `Secondary`, `Tertiary`, and `Destructive`. Maximum 3 buttons;
no buttons creates one OK button.

## Methods

| Method | Description |
| --- | --- |
| `dialog:Show()` | Queue/show the dialog; reusable after close |
| `dialog:Close()` | Programmatic close, safe in any state |
| `dialog:IsOpen()` | Whether it is queued or showing |
| `dialog:Destroy()` | Remove it from the queue and disable reuse |

`SeoulUI:Dialog(config)` delegates to the current Window.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
