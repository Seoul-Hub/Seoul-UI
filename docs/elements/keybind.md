# Keybind

```lua
local Keybind = Group:Keybind({
    Title = "Toggle Key",
    Desc = "Show or hide the Window",
    Icon = "keyboard",
    Value = Enum.KeyCode.RightShift,
    Flag = "ToggleKey",
    Locked = false,
    Callback = function(key)
        print(key)
    end,
})
```

Click the field to capture a key. Escape or an outside click cancels.
Config stores the KeyCode name and loads it back as an Enum.

Methods: `Set`, `SetTitle`, `SetDesc`, `SetIcon`, `SetPosition`, `SetWidth`,
`SetVisible`, `Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](../README.md) · [Repository](../../README.md)
