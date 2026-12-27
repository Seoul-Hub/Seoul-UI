# Button

```lua
local Button = Group:Button({
    Title = "Server Hop",
    Desc = "Join another server",
    Icon = "server",
    Variant = "Secondary",
    Locked = false,
    Callback = function()
        print("Server Hop")
    end,
})
```

Variants: `Primary`, `Secondary` (default), `Tertiary`, and `Destructive`.
Buttons are actions, so they have no Flag.

Methods: `SetTitle`, `SetDesc`, `SetIcon`, `SetVariant`, `SetPosition`,
`SetWidth`, `SetVisible`, `Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
