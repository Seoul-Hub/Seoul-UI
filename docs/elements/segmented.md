# Segmented

Single-select pill row, at most 6 options. Values accept plain strings and
`{ Title, Icon, Value }` tables (Icon is a Lucide name, `"rbxassetid://..."`,
or a numeric asset id; asset icons are never tinted). `Value` may be an
option value or a 1-based index; it defaults to the first option.

```lua
local Segmented = Group:Segmented({
    Title = "Farm Target",
    Desc = "What Auto Farm should target",
    Values = { "Wild", "Enraged", "Keeper" },
    Value = "Wild",
    Flag = "FarmTarget",
    Locked = false,
    Callback = function(value)
        print("Farm Target:", value)
    end,
})
```

Creating or refreshing never fires Callback, and clicking the
already-selected pill never re-fires it. An option can be individually
locked with `Locked = true` in its table. Lock blocks clicks, never `Set()`,
so config Load always applies.

Methods: `Set(value, fireCallback)`, `Refresh(values)`, `SetTitle`,
`SetDesc`, `SetIcon`, `SetPosition`, `SetWidth`, `SetVisible`, `Lock`,
`Unlock`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
