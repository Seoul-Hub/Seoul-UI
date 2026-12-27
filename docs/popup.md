# Popup

Popup is a one-shot modal in the center of the Window.

```lua
Window:Popup({
    Title = "Close Seoul Hub?",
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
```

Outside tap, Escape, and the header X do not dismiss a Popup; a button must
be chosen. Popups and Dialogs share one queue and run sequentially. Maximum
3 buttons; no buttons creates one OK button.

`SeoulUI:Popup(config)` delegates to the current Window.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
