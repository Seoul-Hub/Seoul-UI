# Tracker

```lua
local state = "Idle"

local Tracker = Section:Tracker({
    Title = "Status",
    Icon = "activity",
    RightText = "Lobby",
    RightIcon = "map-pin",
    Refresh = 1,
    Data = function()
        return {
            RightText = "Lobby",
            Columns = {
                {
                    Title = "Auto Farm",
                    Rows = {
                        { Label = "State", Value = state },
                    },
                },
            },
        }
    end,
})
```

Use static `Columns` instead of `Data` for fixed values. Maximum 3 columns.
Tracker is display-only: no Callback and no Flag.

Methods: `Set(column, label, value)`, `SetRightText`, `SetRightIcon`,
`SetTitle`, `SetIcon`, `SetPosition`, `SetWidth`, `SetVisible`, and
`Destroy`.

---

[← Documentation index](../README.md) · [Repository](../../README.md)
