# Toggle

```lua
local Toggle = Group:Toggle({
    Title = "Auto Farm",
    Desc = "Farm the selected target",
    Icon = "play",
    Value = false,
    Flag = "AutoFarm",
    Locked = false,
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

`Validate` can refuse a user change by returning `false, "reason"`.

Methods: `Set(value, fireCallback)`, `Toggle`, `SetTitle`, `SetDesc`,
`SetPosition`, `SetWidth`, `SetVisible`, `Lock`, `Unlock`, `SetFlag`, and
`Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
