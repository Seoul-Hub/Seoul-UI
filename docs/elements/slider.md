# Slider

```lua
local Slider = Group:Slider({
    Title = "Heal When",
    Desc = "Team HP threshold",
    Icon = "heart-pulse",
    Min = 5,
    Max = 95,
    Value = 40,
    Step = 1,
    Suffix = "%",
    Flag = "HealWhen",
    Locked = false,
    Callback = function(value)
        print(value)
    end,
})
```

The value box is editable. Lock blocks dragging and value-box editing, not
programmatic `Set()` or config Load.

Methods: `Set`, `SetMin`, `SetMax`, `SetTitle`, `SetDesc`, `SetIcon`,
`SetPosition`, `SetWidth`, `SetVisible`, `Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
